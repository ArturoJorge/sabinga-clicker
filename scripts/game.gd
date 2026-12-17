extends Node
## Estado global del juego (autoload "Game").
## Guarda puntos, unidades compradas (cada una con su modificador) y la partida.

## Unidades de una misma compra (x1, x10, x100 o Máx), todas de la misma mejora.
signal units_bought(bought: Array)
signal global_bought(id: String)
## Salió un modificador que nunca había salido (la UI lo muestra en grande).
signal new_modifier(unit: Dictionary)
signal perk_bought(id: String)
## Se borró toda la partida desde Opciones.
signal game_reset
## Se clickeó un taco dorado: arrancó un bono (seconds = 0 si fue instantáneo).
signal powerup(id: String, seconds: float)
## Se pagó para que aparezca un taco dorado (nodo Taquero).
signal taco_summoned
signal reborn(gained: int)
## El Ovni devolvió una unidad con mejor calidad.
signal unit_upgraded(unit: Dictionary)
## Se sacrificaron Ofrendas: esas unidades ya no existen.
signal sacrificed

const Data = preload("res://scripts/data.gd")

const SAVE_PATH := "user://sabinga_save.json"
const COST_GROWTH := 1.15
const BASE_MOD_CHANCE := 0.12      # 12% de que una compra salga con modificador
const LUCK_MOD_CHANCE := 0.025     # +2.5% por punto de Suerte
const MAX_MOD_CHANCE := 0.6
const LUCK_RARE_BONUS := 0.15      # cada punto de Suerte sube +15% el peso de rarezas >= 2
const BASE_CRIT := 0.02
const CRIT_MULT := 10.0            # cada crítico acumulado suma otro x10: x10, x20, x30...
const BASE_CRIT_CAP := 0.5         # +100% por nivel de Golpe letal
const OFFLINE_RATE := 0.5          # mientras no jugás producís al 50% (+10% por nivel de Reloj de arena)
const OFFLINE_CAP_SECONDS := 8 * 3600

var points := 0.0
var total_earned := 0.0
var total_clicks := 0
## Nivel de cada mejora global: {"amuleto": 2, "vela:2": 1, ...} (":2" = tier 2)
var globals := {}
## Combinaciones mejora+calidad que ya salieron ("geko:resonante"), para la
## revelación de calidad nueva: cada mejora descubre sus calidades por separado.
var seen_mods: Array = []
## Cada unidad es independiente: {"gen": "taco", "mod": "dorado", "metal": 2} (metal: índice de Data.METALS)
var units: Array = []
## Renacer: lo que sobrevive a renacer.
var rebirth_points := 0
var rebirth_total := 0       # Puntos de Renacer ganados en total (estadística)
var rebirths := 0
var perks := {}              # nivel de cada nodo del árbol: {"medula": 3, ...}
var curses_on := false       # con Exorcismo comprado, elegir en Opciones que igual salgan Malditos
var buffs := {}              # bonos del taco dorado activos: id -> segundos que quedan (no se guarda)
var serenata_mult := 1       # lo que dio la última serenata (vale mientras dura su bono)
var sacrifice_mult := 1.0    # lo que dieron el último sacrificio y la última torre de panqueques
var tower_mult := 1.0
var award_gen := ""          # ganador de los Sabinga Awards (vale mientras dura su bono)
var cooldowns := {}          # minijuego -> segundos de espera que quedan (no se guarda)
var summon_cd := 0.0         # segundos hasta poder invocar otro taco (no se guarda)
var run_earned := 0.0        # puntos ganados en esta vida (define cuántos Puntos de Renacer das)
var run_time := 0.0          # segundos de esta vida, también los que no jugaste

## Lo que se ganó offline al cargar (la UI lo muestra una vez)
var offline_gain := 0.0

# Cachés: se recalculan solo al comprar/cargar, no cada frame.
var _sps := 0.0
var _click := 1.0
var _resonant := 0.0
var _crit := BASE_CRIT
var _counts := {}          # gen_id -> cantidad
var _groups := {}          # gen_id -> {mod_id -> {n, sps, click}}: cuánto produce cada grupo, sin bonos del taco
var _metals := {}          # gen_id -> {material -> cantidad}
var _cursed := 0

var _rng := RandomNumberGenerator.new()
var _autosave := 0.0


func _ready() -> void:
	_rng.randomize()
	load_game()


func _process(delta: float) -> void:
	for id in buffs.keys():
		buffs[id] -= delta
		if buffs[id] <= 0.0:
			buffs.erase(id)
			if id == "premio":
				_recalc()
	for id in cooldowns:
		cooldowns[id] = maxf(cooldowns[id] - delta, 0.0)
	summon_cd = maxf(summon_cd - delta, 0.0)
	run_time += delta
	if _sps > 0.0:
		_add(sps() * delta)
	_autosave += delta
	if _autosave >= 30.0:
		_autosave = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# --- Consultas -------------------------------------------------------------

## Los bonos que valen para la producción y los clicks.
func all_buff() -> float:
	return (float(serenata_mult) if buff_left("serenata") > 0.0 else 1.0) \
			* (sacrifice_mult if buff_left("sacrificio") > 0.0 else 1.0) \
			* (tower_mult if buff_left("torre") > 0.0 else 1.0)
func sps_buff() -> float: return (Data.RAIN_MULT if buff_left("lluvia") > 0.0 else 1.0) * all_buff()
func click_buff() -> float: return (Data.FRENZY_MULT if buff_left("frenesi") > 0.0 else 1.0) * all_buff()
## Qué hace un bono, con el número o el ganador puesto.
func buff_desc(id: String) -> String:
	var desc: String = Data.POWERUPS[id].desc
	match id:
		"serenata": return desc % serenata_mult
		"sacrificio": return desc % Data.fmt(sacrifice_mult)
		"torre": return desc % Data.fmt(tower_mult)
		"premio": return desc % Data.gen(award_gen).name
	return desc
func sps() -> float: return _sps * sps_buff()
func click_value() -> float: return (_click + _resonant) * click_buff()
func buff_left(id: String) -> float: return buffs.get(id, 0.0)
func powerup_seconds(id: String) -> float:
	var s: float = Data.POWERUPS[id].seconds
	return s + 35.0 * perk_level("festin") if s > 0.0 and not Data.POWERUPS[id].has("minigame") else s
## Bonos que puede dar un taco ahora (los de "unlock" piden su nodo del árbol).
func powerups_available() -> Array:
	var ids := []
	for id in Data.POWERUPS:
		var p: Dictionary = Data.POWERUPS[id]
		if not p.has("minigame") and (not p.has("unlock") or has_perk(p.unlock)):
			ids.append(id)
	return ids
func summon_cost() -> float: return maxf(_sps * Data.SUMMON_SECONDS, 1000.0)
func summon_cooldown() -> float: return Data.SUMMON_COOLDOWN * pow(0.75, perk_level("delivery"))
## Segundos hasta el próximo taco dorado (al azar; Antojo lo acorta).
func taco_wait() -> float:
	return _rng.randf_range(Data.TACO_EVERY.x, Data.TACO_EVERY.y) / (1.0 + 0.3 * perk_level("antojo"))
func crit_chance() -> float: return _crit
func crit_cap() -> float: return BASE_CRIT_CAP + perk_level("critico")
func count_of(gen_id: String) -> int: return _counts.get(gen_id, 0)
func metals_of(gen_id: String) -> Dictionary: return _metals.get(gen_id, {})
func groups_of(gen_id: String) -> Dictionary: return _groups.get(gen_id, {})
func luck() -> int: return global_sum("vela") + _cursed + 2 * perk_level("ojo")
func perk_level(id: String) -> int: return perks.get(id, 0)
func has_perk(id: String) -> bool: return perk_level(id) > 0
func perk_cost(id: String) -> int:
	var p := Data.perk(id)
	return roundi(p.cost * pow(p.growth, perk_level(id)))
func perk_maxed(id: String) -> bool:
	var top: int = Data.perk(id)["max"]
	return top > 0 and perk_level(id) >= top
## Cuántos nodos de la rama de esa estrella están al máximo, y cuántos son.
func branch_progress(star_id: String) -> Vector2i:
	var done := Vector2i.ZERO
	for p in Data.TREE:
		if not p.has("star") and Data.branch(p.id) == Data.branch(star_id):
			done += Vector2i(int(perk_maxed(p.id)), 1)
	return done
## Dedo eterno: clicks por segundo al mantener presionada la calavera.
func hold_rate() -> float: return 5.0 + 5.0 * perk_level("dedo_eterno") if has_perk("dedo_eterno") else 0.0
## Nivel de la calavera: 0 (hueso) a 5 (cósmica).
func skull_level() -> int:
	var n := 0
	while n < Data.SKULL_MULT.size() and has_perk("calavera%d" % (n + 1)):
		n += 1
	return n
func mod_available(mod_id: String) -> bool:
	var m: Dictionary = Data.MODIFIERS[mod_id]
	return not m.has("unlock") or has_perk(m.unlock)
func level(global_id: String) -> int: return globals.get(global_id, 0)
## Suma de nivel x efecto de una mejora global en todos sus tiers.
func global_sum(base_id: String) -> int:
	var sum := 0
	var values: Array = Data.global(base_id).values
	for i in values.size():
		sum += level(Data.tier_id(base_id, i + 1)) * values[i]
	return sum
func tier_open(tier: int) -> bool: return tier == 1 or has_perk("tier%d" % tier)
func seen_key(unit: Dictionary) -> String: return "%s:%s" % [unit.gen, unit.mod]
func is_new_quality(unit: Dictionary) -> bool:
	return unit.mod != "normal" and not seen_mods.has(seen_key(unit))
func offline_rate() -> float: return OFFLINE_RATE + 0.01 * global_sum("reloj") + 0.5 * perk_level("memoria")

func cost_of(gen_id: String) -> float:
	return Data.gen(gen_id).cost * pow(COST_GROWTH, count_of(gen_id)) * pow(0.9, perk_level("regateo"))

## Precio de comprar n unidades seguidas (cada una cuesta x1.15 más que la anterior).
func bulk_cost(gen_id: String, n: int) -> float:
	return cost_of(gen_id) * (pow(COST_GROWTH, n) - 1.0) / (COST_GROWTH - 1.0)

## Cuántas unidades alcanzan con los puntos que tenés.
func max_affordable(gen_id: String) -> int:
	var raw := log(points * (COST_GROWTH - 1.0) / cost_of(gen_id) + 1.0) / log(COST_GROWTH)
	var n := clampi(int(raw), 0, 4000) + 1   # el logaritmo redondea: se prueba uno más y se baja
	while n > 0 and bulk_cost(gen_id, n) > points:
		n -= 1
	return n

func global_cost(global_id: String) -> float:
	var g := Data.global(global_id)
	return g.cost * pow(g.growth, level(global_id)) * pow(0.8, perk_level("eco"))

func global_maxed(global_id: String) -> bool:
	var g := Data.global(global_id)
	return g["max"] > 0 and level(global_id) >= g["max"]

func mod_chance() -> float:
	if buff_left("suerte") > 0.0:
		return 1.0
	var extra := 0.06 * perk_level("estrella")
	return minf(BASE_MOD_CHANCE + luck() * LUCK_MOD_CHANCE + extra, MAX_MOD_CHANCE + extra)


## Peso de cada modificador que puede salir ahora (sin "normal").
func mod_weights() -> Dictionary:
	var weights := {}
	for id in Data.MODIFIERS:
		var m: Dictionary = Data.MODIFIERS[id]
		if m.weight <= 0 or not mod_available(id):
			continue
		if id == "maldito" and has_perk("exorcismo") and not curses_on:
			continue
		var w := float(m.weight)
		if m.rarity >= 2:
			w *= 1.0 + luck() * LUCK_RARE_BONUS
			w *= 1.0 + perk_level("fortuna")
			if buff_left("suerte") > 0.0:
				w *= 3.0
		weights[id] = w
	return weights


## Probabilidad de cada resultado en una compra, incluido "normal". Suma 1.
func mod_odds() -> Dictionary:
	var weights := mod_weights()
	var total := 0.0
	for id in weights:
		total += weights[id]
	var odds := {"normal": 1.0 - mod_chance()}
	for id in weights:
		odds[id] = mod_chance() * weights[id] / total
	return odds


## Sabinga que cuesta el Punto de Renacer número k de esta vida. Sube dentro de la vida,
## con cada nivel del árbol y con cada renacer hecho.
func point_cost(k: int) -> float:
	return Data.REBIRTH_BASE * pow(Data.REBIRTH_GROWTH, k) * rebirth_hardness()


## Cuánto más caros son los puntos. Renacer fértil no cuenta como nivel: sus últimos
## niveles abaratarían menos de lo que encarecen.
func rebirth_hardness() -> float:
	var levels := 0
	for id in perks:
		if id != "fertil":
			levels += perks[id]
	return pow(Data.REBIRTH_PER_LEVEL, levels) * pow(Data.REBIRTH_PER_REBIRTH, rebirths) / (1.0 + 0.5 * perk_level("fertil"))


## Parte de los puntos que cobra esta vida según cuánto lleva: 1.0 desde los 20 minutos.
func rebirth_share() -> float:
	return pow(minf(run_time / Data.REBIRTH_FULL_SECONDS, 1.0), 2.0)


## Cuántos puntos da renacer ahora.
func pending_rebirth() -> int:
	return int(earned_rebirth() * rebirth_share())


## Puntos que junta esta vida, sin mirar cuánto duró: se van pagando en orden con lo ganado.
func earned_rebirth() -> int:
	var n := 0
	var spent := 0.0
	while n < 10000 and spent + point_cost(n) <= run_earned:
		spent += point_cost(n)
		n += 1
	return n


## Sabinga que faltan juntar en esta vida para el próximo punto.
func missing_for_next_point() -> float:
	var need := 0.0
	for i in earned_rebirth() + 1:
		need += point_cost(i)
	return maxf(need - run_earned, 0.0)


## Se ve en el árbol: ya tiene nivel, o alguno de sus req tiene nivel 1+.
func perk_open(id: String) -> bool:
	var p := Data.perk(id)
	if has_perk(id) or p.req.is_empty():
		return true
	if p.has("star"):
		var done := branch_progress(id)
		return done.x == done.y
	for r in p.req:
		if has_perk(r):
			return true
	return false


# --- Acciones --------------------------------------------------------------

## Con más de 100% de crítico hay uno seguro y el resto es la chance del siguiente:
## 250% = dos críticos, y 50% de que sean tres.
func click() -> Dictionary:
	total_clicks += 1
	var amount := click_value()   # incluye el x20 del taco dorado
	var crits := int(_crit) + int(_rng.randf() < fmod(_crit, 1.0))
	if crits > 0:
		amount *= CRIT_MULT * crits
	_add(amount)
	return {"amount": amount, "crits": crits}


func buy(gen_id: String, n := 1) -> Array:
	var cost := bulk_cost(gen_id, n)
	if n < 1 or points < cost:
		return []
	points -= cost
	var bought := []
	for i in n:
		var unit := {"gen": gen_id, "mod": roll_modifier(), "metal": roll_metal()}
		if unit.mod == "maldito":
			_cursed += 1   # su Suerte ya vale para las que siguen en la misma compra
		bought.append(unit)
	units.append_array(bought)
	_recalc()
	units_bought.emit(bought)   # antes de marcar las nuevas: la UI pregunta is_new_quality
	for unit in bought:
		_discover(unit)
	return bought


func _discover(unit: Dictionary) -> void:
	if is_new_quality(unit):
		seen_mods.append(seen_key(unit))
		_recalc()   # Colección cósmica
		new_modifier.emit(unit)


func buy_global(global_id: String) -> bool:
	var cost := global_cost(global_id)
	if points < cost or global_maxed(global_id) or not tier_open(Data.global(global_id).tier):
		return false
	points -= cost
	globals[global_id] = level(global_id) + 1
	_recalc()
	global_bought.emit(global_id)
	return true


func buy_perk(id: String) -> bool:
	if Data.perk(id).is_empty() or not perk_open(id) or perk_maxed(id) or rebirth_points < perk_cost(id):
		return false
	rebirth_points -= perk_cost(id)
	perks[id] = perk_level(id) + 1
	_recalc()
	save_game()
	perk_bought.emit(id)
	return true


## Renacer: cambia todo lo de esta vida por Puntos de Renacer.
## Se conservan el árbol, las calidades descubiertas y las estadísticas totales.
func rebirth() -> int:
	var gained := pending_rebirth()
	if gained < 1:
		return 0
	rebirth_points += gained
	rebirth_total += gained
	rebirths += 1
	points = 100.0 * pow(10.0, perk_level("bolsillo")) if has_perk("bolsillo") else 0.0
	run_earned = 0.0
	run_time = 0.0
	units = []
	globals = {}
	_recalc()
	save_game()
	reborn.emit(gained)
	return gained


## Taco dorado clickeado: un bono al azar entre los disponibles.
func collect_taco() -> String:
	var ids := powerups_available()
	var id: String = ids[_rng.randi() % ids.size()]
	activate_powerup(id)
	return id


func activate_powerup(id: String) -> void:
	var secs := powerup_seconds(id)
	if id == "botin":
		_add(maxf(_sps * Data.LOOT_SECONDS, click_value() * 100.0))
	else:
		buffs[id] = buff_left(id) + secs   # otro bono igual suma tiempo; distintos corren a la vez
	powerup.emit(id, secs)


# --- Minijuegos -------------------------------------------------------------

func minigame_ready(id: String) -> bool: return count_of(id) > 0 and cooldowns.get(id, 0.0) <= 0.0
func start_cooldown(id: String) -> void: cooldowns[id] = Data.MINIGAMES[id].cooldown


## Ovni: una unidad al azar que todavía puede mejorar ({} si no hay). Primero se sortea
## la mejora y después la unidad, para que no salgan siempre las que más compraste.
func pick_abducted() -> Dictionary:
	var by_gen := {}
	for u in units:
		if not _better_mods(u).is_empty():
			by_gen.get_or_add(u.gen, []).append(u)
	if by_gen.is_empty():
		return {}
	var list: Array = by_gen.values()[_rng.randi() % by_gen.size()]
	return list[_rng.randi() % list.size()]


## Calidades de una rareza más alta que la de la unidad, con su peso en el sorteo.
func _better_mods(unit: Dictionary) -> Dictionary:
	var weights := mod_weights()
	for id in weights.keys():
		if id == "maldito" or Data.MODIFIERS[id].rarity <= Data.MODIFIERS[unit.mod].rarity:
			weights.erase(id)
	return weights


func upgrade_unit(unit: Dictionary) -> void:
	unit.mod = _weighted(_better_mods(unit))
	_recalc()
	unit_upgraded.emit(unit)
	_discover(unit)


## Serenata: accuracy es la parte de notas acertadas (0 a 1). Devuelve el multiplicador (0 = nada).
func finish_serenata(accuracy: float) -> int:
	start_cooldown("mariachi")
	for prize in Data.SERENATA_PRIZES:
		if accuracy >= prize[0]:
			serenata_mult = prize[1]
			activate_powerup("serenata")
			return serenata_mult
	return 0


## Ofrendas que se van en un sacrificio: la mitad, para arriba.
func sacrifice_count() -> int: return ceili(count_of("ofrenda") / 2.0)


## Para ordenar de peor a mejor: la rareza más el material, y a igualdad lo que produce.
func _quality(unit: Dictionary) -> Array:
	var m: Dictionary = Data.MODIFIERS[unit.mod]
	var metal: int = unit.get("metal", 0)
	return [m.rarity + metal, m.mult * Data.METALS[metal].mult]


## Sacrifica la mitad de las Ofrendas, primero las de peor calidad: cada una suma +10 % a todo por un rato.
func sacrifice() -> bool:
	if not minigame_ready("ofrenda"):
		return false
	var n := sacrifice_count()
	var worst := units.filter(func(u: Dictionary) -> bool: return u.gen == "ofrenda")
	worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _quality(a) < _quality(b))
	var doomed := worst.slice(0, n)
	units = units.filter(func(u: Dictionary) -> bool:
		if not doomed.has(u):
			return true
		doomed.erase(u)   # saca una sola de las iguales
		return false)
	_recalc()
	sacrifice_mult = 1.0 + Data.SACRIFICE_BONUS * n
	start_cooldown("ofrenda")
	sacrificed.emit()
	activate_powerup("sacrificio")
	return true


## Panqueques: cada uno de la torre suma +10 % a todo por un rato. Devuelve el multiplicador (1 = nada).
func finish_pancakes(caught: int) -> float:
	start_cooldown("pancakes")
	tower_mult = 1.0 + Data.PANCAKE_BONUS * caught
	if caught > 0:
		activate_powerup("torre")
	return tower_mult


func hack_bet(hack: Dictionary) -> float:
	return maxf((_sps + _click + _resonant) * 60.0 * hack.minutes, 1000.0)


## Paga la apuesta. Devuelve lo apostado (0 = no se pudo).
func start_hack(hack: Dictionary) -> float:
	var bet := hack_bet(hack)
	if not minigame_ready("hacker") or points < bet:
		return 0.0
	points -= bet
	start_cooldown("hacker")
	return bet


func win_hack(bet: float) -> void:
	points += bet    # lo apostado vuelve (no cuenta como ganado) y además ganás otro tanto
	_add(bet)


## Hasta 3 mejoras distintas, al azar entre las que tenés.
func pick_nominees() -> Array:
	var owned := _counts.keys()
	var out := []
	while out.size() < 3 and not owned.is_empty():
		out.append(owned.pop_at(_rng.randi() % owned.size()))
	return out


func give_award(gen_id: String) -> void:
	if not minigame_ready("papu"):
		return
	start_cooldown("papu")
	award_gen = gen_id
	buffs.erase("premio")   # un solo ganador a la vez: el tiempo no se suma
	activate_powerup("premio")
	_recalc()


## Taquero: pagar para que aparezca un taco dorado (con espera entre usos).
func summon_taco() -> bool:
	if not has_perk("taquero") or summon_cd > 0.0 or points < summon_cost():
		return false
	points -= summon_cost()
	summon_cd = summon_cooldown()
	taco_summoned.emit()
	return true


## Opciones: con Exorcismo comprado, dejar que salgan Malditos (o no).
func set_curses(on: bool) -> void:
	curses_on = on
	save_game()
	perk_bought.emit("")   # la UI vuelve a mostrar las probabilidades


## Truco: todo el árbol al nivel máximo.
func unlock_all_perks() -> void:
	for p in Data.TREE:
		perks[p.id] = maxi(p["max"], perk_level(p.id) if p.has("star") else 0)   # las infinitas quedan como estaban, ya abiertas
	_recalc()
	save_game()
	perk_bought.emit("")


## La mecánica central: cada compra sortea un modificador.
## Paso 1: ¿sale con modificador? (prob. que sube con la Suerte)
## Paso 2: ¿cuál? sorteo ponderado; la Suerte infla el peso de los raros.
func roll_modifier() -> String:
	if _rng.randf() >= mod_chance():
		return "normal"
	return _weighted(mod_weights())


## El otro sorteo de cada compra: de qué material sale (0 = ninguno).
func roll_metal() -> int:
	var r := _rng.randf()
	for i in range(1, Data.METALS.size()):
		if has_perk("metal%d" % i):
			r -= Data.METALS[i].chance
			if r < 0.0:
				return i
	return 0


func _weighted(weights: Dictionary) -> String:
	var total := 0.0
	for id in weights:
		total += weights[id]
	var r := _rng.randf() * total
	for id in weights:
		r -= weights[id]
		if r <= 0.0:
			return id
	return "brillante"


# --- Cálculo de producción ---------------------------------------------------

func _recalc() -> void:
	var synergy := 1.0
	var crit := BASE_CRIT
	var sps_sum := 0.0
	var click_sum := 1.0          # el click base vale 1
	var resonant := 0.0
	_counts.clear()
	_groups.clear()
	_metals.clear()
	_cursed = 0
	for u in units:
		_counts[u.gen] = _counts.get(u.gen, 0) + 1
		if u.mod == "maldito":
			_cursed += 1   # acá y no más abajo: la Suerte ya se usa en los bonos
		if not _groups.has(u.gen):
			_groups[u.gen] = {}
		if not _groups[u.gen].has(u.mod):
			_groups[u.gen][u.mod] = {"n": 0, "power": 0.0}
		_groups[u.gen][u.mod].n += 1
		var metal: int = u.get("metal", 0)
		_groups[u.gen][u.mod].power += Data.METALS[metal].mult
		var metals: Dictionary = _metals.get_or_add(u.gen, {})
		metals[metal] = metals.get(metal, 0) + 1

	# Nodos del árbol que cruzan mejoras: extra por unidad según cuántas tenés de otra
	var extra_sps := {"geko": 2.0 * perk_level("geko_ajolote") * count_of("ajolote")}
	var extra_click := {"dedo": 0.2 * perk_level("dedo_geko") * count_of("geko")}
	var bonus := {
		"taco": 1.0 + 0.02 * perk_level("taco_pez") * count_of("pez"),
		"ofrenda": 1.0 + 0.05 * perk_level("ofrenda_suerte") * luck(),
		"catboy": 1.0 + 0.04 * perk_level("ofrenda_catboy") * count_of("ofrenda"),
		"mariachi": 1.0 + 0.1 * perk_level("mariachi_cal") * count_of("catboy"),
		"halcon": 1.0 + 0.04 * perk_level("halcon_geko") * count_of("geko"),
		"juan": 1.0 + 0.1 * perk_level("juan_ruido") * count_of("mariachi"),
		"cerdo": 1.0 + 0.04 * perk_level("cerdo_taco") * count_of("taco"),
		"dragon": 1.0 + 0.06 * perk_level("dragon_halcon") * count_of("halcon"),
		"ovni": 1.0 + 0.04 * perk_level("ovni_cerdo") * count_of("cerdo"),
	}

	if buff_left("premio") > 0.0:
		bonus[award_gen] = bonus.get(award_gen, 1.0) * Data.AWARD_MULT

	for gen_id in _groups:
		var g := Data.gen(gen_id)
		var b: float = bonus.get(gen_id, 1.0)
		var u_sps: float = (g.sps + extra_sps.get(gen_id, 0.0)) * b
		var u_click: float = (g.click + extra_click.get(gen_id, 0.0)) * b
		for mod_id in _groups[gen_id]:
			var grp: Dictionary = _groups[gen_id][mod_id]
			var n: int = grp.n
			grp.sps = u_sps * Data.MODIFIERS[mod_id].mult * grp.power   # power = unidades x su material
			grp.click = u_click * Data.MODIFIERS[mod_id].mult * grp.power
			grp.resonant = 0.0
			sps_sum += grp.sps
			click_sum += grp.click
			match mod_id:
				"sinergico":
					synergy += 0.05 * n
				"afortunado":
					crit += 0.02 * n
				"resonante":
					grp.resonant = 3.0 * (u_sps + u_click) * grp.power
					resonant += grp.resonant
				"espectral":
					crit += 0.02 * n
				"cosmico":
					synergy += 0.25 * n

	var click_mult := pow(2.0, perk_level("puno"))
	for i in skull_level():
		click_mult *= Data.SKULL_MULT[i]
	for gl in Data.ALL_GLOBALS:   # cada tier multiplica por separado
		var tier_value: int = gl.values[gl.tier - 1]
		if gl.id.begins_with("amuleto"):
			synergy *= 1.0 + 0.01 * tier_value * level(gl.id)
		elif gl.id.begins_with("hueso"):
			click_mult *= pow(tier_value, level(gl.id))
	synergy *= 1.0 + 0.2 * perk_level("renacido")
	synergy *= 1.0 + 0.5 * perk_level("medula")
	synergy *= pow(2.0, perk_level("legado"))
	synergy *= 1.0 + 0.01 * perk_level("coleccion") * seen_mods.size()
	synergy *= 1.0 + 0.1 * perk_level("hermandad") * _counts.size()
	synergy *= 1.0 + 0.05 * perk_level("herencia") * rebirths
	synergy *= 1.0 + 0.01 * perk_level("papu_awards") * count_of("papu")
	crit += 0.01 * global_sum("trebol")
	_sps = sps_sum * synergy
	_click = click_sum * synergy * click_mult + 0.01 * perk_level("impulso") * _sps
	_resonant = resonant * synergy
	_crit = minf(crit, crit_cap())
	for gen_id in _groups:   # lo que muestra el botón de información, ya con todos los multiplicadores
		for grp in _groups[gen_id].values():
			grp.sps *= synergy
			grp.click = (grp.click * click_mult + grp.resonant) * synergy


func _add(amount: float) -> void:
	points += amount
	total_earned += amount
	run_earned += amount


# --- Guardado ---------------------------------------------------------------

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"points": points,
		"total_earned": total_earned,
		"total_clicks": total_clicks,
		"globals": globals,
		"seen_mods": seen_mods,
		"units": units,
		"rebirth_points": rebirth_points,
		"rebirth_total": rebirth_total,
		"rebirths": rebirths,
		"perks": perks,
		"curses_on": curses_on,
		"run_earned": run_earned,
		"run_time": run_time,
		"time": Time.get_unix_time_from_system(),
	}))


func load_game() -> void:
	units = []
	if FileAccess.file_exists(SAVE_PATH):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			points = float(data.get("points", 0.0))
			total_earned = float(data.get("total_earned", 0.0))
			total_clicks = int(data.get("total_clicks", 0))
			run_earned = float(data.get("run_earned", total_earned))   # partidas de antes del renacer: todo es esta vida
			run_time = float(data.get("run_time", Data.REBIRTH_FULL_SECONDS))   # partidas de antes: cobran todo
			rebirth_points = int(data.get("rebirth_points", 0))
			rebirths = int(data.get("rebirths", 0))
			curses_on = bool(data.get("curses_on", false))
			perks = {}
			var saved_perks = data.get("perks", {})
			if saved_perks is Array:   # partidas de antes de los niveles: cada nodo comprado queda en nivel 1
				var as_levels := {}
				for id in saved_perks:
					as_levels[str(id)] = 1
				saved_perks = as_levels
			# nodos que se partieron en varios: cada nivel viejo pasa a ser su nodo
			for i in int(saved_perks.get("altares", 0)):
				saved_perks["tier%d" % (i + 2)] = 1
			if int(saved_perks.get("taquero", 0)) > 1 and not saved_perks.has("delivery"):
				saved_perks["delivery"] = int(saved_perks.taquero) - 1
			for id in saved_perks:
				var p := Data.perk(str(id))
				if not p.is_empty():
					var lvl := maxi(int(saved_perks[id]), 0)
					perks[str(id)] = mini(lvl, p["max"]) if p["max"] > 0 else lvl
			rebirth_total = int(data.get("rebirth_total", rebirth_points))
			globals = {}
			var saved_globals = data.get("globals", {})
			if saved_globals is Dictionary:
				for id in saved_globals:
					var gid := str(id).replace("ofrenda", "trebol")   # la Ofrenda global pasó a ser el Trébol
					if not Data.global(gid).is_empty():
						globals[gid] = int(saved_globals[id])
			if data.has("amulets"):   # partidas de antes de las mejoras globales
				globals["amuleto"] = int(data.amulets)
			for u in data.get("units", []):
				if not u is Dictionary:
					continue
				var gid := str(u.get("gen", ""))
				gid = Data.LEGACY_IDS.get(gid, gid)
				if not Data.gen(gid).is_empty() and Data.MODIFIERS.has(u.get("mod", "")):
					# las unidades de antes de los materiales sortean el suyo ahora
					units.append({"gen": gid, "mod": u.mod, "metal": clampi(int(u.metal), 0, Data.METALS.size() - 1) if u.has("metal") else roll_metal()})
			seen_mods = []
			for k in data.get("seen_mods", []):
				var parts := str(k).split(":")   # las partidas viejas guardaban solo "dorado": se descartan
				if parts.size() == 2:
					parts[0] = Data.LEGACY_IDS.get(parts[0], parts[0])
					k = "%s:%s" % [parts[0], parts[1]]
				if parts.size() == 2 and not Data.gen(parts[0]).is_empty() and Data.MODIFIERS.has(parts[1]):
					seen_mods.append(str(k))
			for u in units:   # lo que ya tenés cuenta como visto
				if is_new_quality(u):
					seen_mods.append(seen_key(u))
			_recalc()
			var elapsed := clampf(Time.get_unix_time_from_system() - float(data.get("time", 0.0)), 0.0, OFFLINE_CAP_SECONDS)
			run_time += elapsed
			offline_gain = _sps * elapsed * offline_rate()
			_add(offline_gain)
			return
	_recalc()


## Truco para probar: multiplica la plata x10.000.000 (si tenés 0, cuenta como 1).
func admin_boost() -> void:
	points = maxf(points, 1.0) * 10000000.0


func reset_game() -> void:
	points = 0.0
	total_earned = 0.0
	total_clicks = 0
	run_earned = 0.0
	run_time = 0.0
	rebirth_points = 0
	rebirth_total = 0
	offline_gain = 0.0
	curses_on = false
	buffs = {}
	cooldowns = {}
	summon_cd = 0.0
	rebirths = 0
	perks = {}
	globals = {}
	seen_mods = []
	units = []
	_recalc()
	save_game()
	game_reset.emit()
