extends SceneTree
## Prueba rápida sin ventana:
##   godot --headless --path . -s res://tests/smoke.gd

const Data = preload("res://scripts/data.gd")

var _frame := 0


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame < 3:
		return false
	var game = root.get_node("Game")
	game.reset_game()

	# 1) Distribución de modificadores con Suerte 0 y con Suerte 10
	for luck in [0, 10]:
		game.globals = {"vela": luck}
		var counts := {}
		for i in 100000:
			var m: String = game.roll_modifier()
			counts[m] = counts.get(m, 0) + 1
		var parts := PackedStringArray()
		for id in Data.MODIFIERS:
			parts.append("%s %.1f%%" % [id, counts.get(id, 0) / 1000.0])
		print("Suerte %d -> %s" % [luck, ", ".join(parts)])
	game.globals = {}

	# Números grandes: después de Dc siguen AA, AB... AZ, BA
	for e in [[1234567.0, "1.23M"], [2e33, "2.00Dc"], [2e36, "2.00AA"], [2e39, "2.00AB"], [2e111, "2.00AZ"], [2e114, "2.00BA"]]:
		assert(Data.fmt(e[0]) == e[1], "%s != %s" % [Data.fmt(e[0]), e[1]])

	# 2) Simular compras y clicks
	game.points = 1e7
	for i in 40:
		game.buy("dedo")
		game.buy("geko")
		game.buy("taco")
	for i in 100:
		game.click()
	print("Unidades: %d | sps %.1f | click %.1f | crit %.0f%% | puntos %.0f" % [
		game.units.size(), game.sps(), game.click_value(), game.crit_chance() * 100, game.points])
	assert(game.count_of("taco") == 40)
	assert(game.sps() > 0.0)

	# 3) Guardar y cargar
	var before: int = game.units.size()
	game.save_game()
	game.load_game()
	assert(game.units.size() == before)
	print("Guardado/carga OK")

	# 4) Partidas viejas: ids de generadores renombrados se migran
	var f := FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"units": [{"gen": "becario", "mod": "normal"}, {"gen": "altar", "mod": "normal"}], "time": 0}))
	f.close()
	game.load_game()
	assert(game.count_of("geko") == 1 and game.units.size() == 1)
	f = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"amulets": 3, "units": [{"gen": "taco", "mod": "dorado"}], "time": 0}))
	f.close()
	game.load_game()
	assert(game.level("amuleto") == 3)
	assert(game.seen_mods == ["taco:dorado"])
	f = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)   # la Calavera de azúcar pasó a ser el Catboy
	f.store_string(JSON.stringify({"units": [{"gen": "calavera", "mod": "normal"}], "seen_mods": ["calavera:dorado"], "time": 0}))
	f.close()
	game.load_game()
	assert(game.count_of("catboy") == 1 and game.seen_mods == ["catboy:dorado"])
	print("Migración OK")

	# La Ofrenda global es ahora el Trébol, y los nodos con niveles que desbloqueaban se partieron
	f = FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"globals": {"ofrenda": 4, "ofrenda:2": 1}, "perks": {"altares": 2, "taquero": 3}, "time": 0}))
	f.close()
	game.load_game()
	assert(game.globals == {"trebol": 4, "trebol:2": 1})
	assert(game.perks == {"tier2": 1, "tier3": 1, "taquero": 1, "delivery": 2})
	assert(game.tier_open(3) and not game.tier_open(4))
	game.save_game()
	game.load_game()
	assert(game.perks == {"tier2": 1, "tier3": 1, "taquero": 1, "delivery": 2})
	for p in Data.TREE:
		assert(ResourceLoader.exists("res://assets/perks/%s.png" % p.id), "falta el ícono de " + p.id)
	# Ofrenda: la Suerte (velas y Malditas) la potencia, y ella a los Catboys
	game.perks = {"ofrenda_suerte": 2, "ofrenda_catboy": 1}
	game.globals = {"vela": 3}
	game.units = [{"gen": "ofrenda", "mod": "normal"}, {"gen": "ofrenda", "mod": "maldito"}, {"gen": "catboy", "mod": "normal"}]
	game._recalc()
	assert(game.luck() == 4)
	assert(is_equal_approx(game.sps(), 600.0 * 1.5 * 1.4 + 1400.0 * 1.08))

	# Producciones nuevas y sus nodos
	for g in Data.GENERATORS:
		assert(ResourceLoader.exists(g.icon), "falta el ícono de " + g.id)
	game.reset_game()
	game.points = 1e15
	game.buy("papu")
	assert(game.count_of("papu") == 1)
	game.reset_game()
	game.points = 1e12
	game.buy("halcon")
	for i in 10: game.buy("geko")
	game.points = 0.0
	var base_sps: float = game._sps
	game.perks["halcon_geko"] = 1
	game._recalc()
	var halcon_sps: float = game._sps - base_sps
	# el halcón (con su modificador, sea cual sea) sube 40%: la diferencia es 40% de su parte
	assert(halcon_sps > 0.0, "Ojo de halcón no suma")
	game.perks.erase("halcon_geko")
	game._recalc()
	print("Producciones nuevas OK")

	# 5) Mejoras globales
	game.reset_game()
	var click0: float = game.click_value()
	game.points = 1e6
	assert(game.buy_global("hueso"))
	assert(is_equal_approx(game.click_value(), click0 * 2.0))
	for i in 20:
		game.points = 1e12
		game.buy_global("reloj")
	assert(game.level("reloj") == 5 and game.global_maxed("reloj"))
	assert(is_equal_approx(game.offline_rate(), 1.0))
	game.points = 0.0
	assert(not game.buy_global("vela"))
	# la vela da Suerte y el amuleto producción
	game.globals = {"vela": 2}
	assert(game.luck() == 2)
	game.units = [{"gen": "geko", "mod": "normal"}]
	game.globals = {"amuleto": 2}
	game._recalc()
	assert(game.luck() == 0 and is_equal_approx(game.sps(), 1.2))
	# tiers: cerrados sin el nodo; con él se compran, se suman y se guardan
	game.points = 1e30
	assert(not game.buy_global("amuleto:2"))
	game.perks = {"tier2": 1}
	assert(game.buy_global("amuleto:2") and not game.buy_global("amuleto:3"))
	assert(is_equal_approx(game.sps(), 1.2 * 1.25))
	assert(game.buy_global("hueso:2") and not game.buy_global("hueso:2"))
	game.globals["vela:2"] = 3
	assert(game.luck() == 6)
	game.save_game()
	game.load_game()
	assert(game.level("amuleto:2") == 1 and game.level("hueso:2") == 1)
	print("Mejoras globales OK")

	# 5b) Compra de varias: cuesta lo mismo que de a una, y Máx gasta todo lo que alcanza
	game.reset_game()
	var one_by_one := 0.0
	for i in 10:
		one_by_one += game.cost_of("geko") * pow(1.15, i)
	assert(is_equal_approx(game.bulk_cost("geko", 10), one_by_one))
	game.points = one_by_one * 0.99
	assert(game.buy("geko", 10).is_empty() and game.units.is_empty() and game.max_affordable("geko") == 9)
	game.points = 100.0
	assert(game.max_affordable("geko") == 1)
	game.points = 99.0
	assert(game.max_affordable("geko") == 0 and game.buy("geko", 0).is_empty())
	game.points = 1e6
	var most: int = game.max_affordable("geko")
	assert(game.buy("geko", most).size() == most and game.count_of("geko") == most)
	assert(game.points >= 0.0 and game.points < game.cost_of("geko"))

	# 5c) Los grupos del botón de información suman la producción total
	game.units = []
	for g in Data.GENERATORS:
		for m in Data.MODIFIERS:
			game.units.append({"gen": g.id, "mod": m})
	game.globals = {"hueso": 2, "amuleto": 3}
	game._recalc()
	var g_sps := 0.0
	var g_click := 0.0
	for g in Data.GENERATORS:
		for grp in game.groups_of(g.id).values():
			g_sps += grp.sps
			g_click += grp.click
	assert(is_equal_approx(g_sps, game.sps()))
	assert(g_click < game.click_value() and g_click > game.click_value() * 0.99)   # falta solo el click base

	# 5d) Críticos acumulados: 250% = dos seguros y a veces un tercero; el tope lo sube el árbol
	game.reset_game()
	game.units = []
	for i in 124:
		game.units.append({"gen": "geko", "mod": "afortunado"})
	game._recalc()
	assert(is_equal_approx(game.crit_chance(), 0.5))
	game.perks = {"critico": 5}
	game._recalc()
	assert(is_equal_approx(game.crit_chance(), 2.5))
	var seen_crits := {}
	for i in 200:
		var r: Dictionary = game.click()
		seen_crits[r.crits] = true
		assert(is_equal_approx(r.amount, game.click_value() * 10.0 * r.crits))
	assert(seen_crits.size() == 2 and seen_crits.has(2) and seen_crits.has(3))
	print("Compra múltiple, información y críticos OK")

	# 6) Calidad nueva: avisa solo la primera vez de cada modificador
	game.reset_game()
	var news := []
	game.new_modifier.connect(func(u): news.append(u.mod))
	game.globals = {"vela": 100}   # suerte alta: casi todo sale con modificador
	game.points = 1e15
	for i in 300:
		game.buy("dedo")
		game.buy("geko")
	var distinct := {}
	for u in game.units:
		if u.mod != "normal":
			distinct[u.gen + ":" + u.mod] = true
	assert(news.size() == distinct.size())   # una vez por cada mejora+calidad, no por calidad
	assert(news.size() > game.mod_weights().size())
	print("Calidades nuevas avisadas: %d (mejora+calidad)" % news.size())

	# 7) Los íconos de una franja no se pisan mientras haya lugar
	var Main = load("res://scripts/main.gd")
	var spots: Array = Main.place_icons(6, 123)   # en el suelo entran ~8 en fila: 6 deben quedar sueltos
	var px := 48.0
	var w: float = Main.PLACE_W - px - 16.0
	var h: float = Main.STRIP_H * (1.0 - Main.FLOOR_TOP) - 8.0
	for a in spots.size():
		for b in range(a + 1, spots.size()):
			var d: Vector2 = (spots[a] - spots[b]) * Vector2(w, h)
			assert(absf(d.x) >= px or absf(d.y) >= px)
	assert(Main.place_icons(30, 123).size() == 30)
	assert(Main.place_icons(6, 123) == spots)   # determinista
	print("Lugares de íconos OK")

	# 8) Renacer y árbol
	game.reset_game()
	var odds: Dictionary = game.mod_odds()
	var sum := 0.0
	for k in odds:
		sum += odds[k]
	assert(is_equal_approx(sum, 1.0) and not odds.has("espectral"))
	game.points = 1e9
	game.buy("geko")
	game.buy_global("vela")
	game._add(400000.0)                  # los puntos cuestan 100K, 125K, 156K (=381K) -> 3
	game.run_time = 600.0                # media vida cobra un cuarto
	assert(game.earned_rebirth() == 3 and game.pending_rebirth() == 0 and is_equal_approx(game.rebirth_share(), 0.25))
	game.run_time = 5000.0
	assert(game.pending_rebirth() == 3)
	var gained: int = game.rebirth()
	assert(gained == 3 and game.rebirth_points == gained and game.units.is_empty() and game.globals.is_empty())
	assert(game.run_time == 0.0 and game.points == 0.0 and game.pending_rebirth() == 0 and game.rebirth() == 0)
	assert(is_equal_approx(game.missing_for_next_point(), 100000.0 * 1.1))   # cada renacer encarece un 10 %
	assert(not game.buy_perk("medula"))  # pide Renacido primero
	assert(game.buy_perk("renacido") and game.perk_level("renacido") == 1 and game.perk_cost("renacido") == 5)
	assert(is_equal_approx(game.point_cost(0), 100000.0 * 1.1 * 1.2))   # y cada nivel del árbol, un 20 %
	var cost0: float = game.point_cost(0)
	for lvl in range(1, 6):   # Renacer fértil siempre abarata
		game.perks["fertil"] = lvl
		assert(game.point_cost(0) < cost0)
		cost0 = game.point_cost(0)
	game.perks.erase("fertil")
	game.rebirth_points = 100
	assert(game.buy_perk("renacido") and game.perk_level("renacido") == 2)   # niveles
	assert(game.buy_perk("ojo") and game.buy_perk("ojo") and game.luck() == 4)
	assert(game.buy_perk("estrella") and game.buy_perk("espectral") and game.buy_perk("exorcismo"))
	assert(not game.buy_perk("exorcismo"))   # nivel máximo 1
	odds = game.mod_odds()
	assert(odds.has("espectral") and not odds.has("maldito"))
	var left: int = game.rebirth_points
	game.run_time = 77.0
	game.save_game()
	game.load_game()
	assert(game.run_time >= 77.0 and game.run_time < 90.0)
	assert(game.perk_level("ojo") == 2 and game.rebirths == 1 and game.rebirth_points == left)

	# nodos que cruzan mejoras: Gekos +2/s por cada Ajolote
	game.perks = {"geko_ajolote": 1}
	game.units = [{"gen": "geko", "mod": "normal"}, {"gen": "ajolote", "mod": "normal"}, {"gen": "ajolote", "mod": "normal"}]
	game._recalc()
	assert(is_equal_approx(game.sps(), (1.0 + 4.0) + 2 * 260.0))

	# partidas con el árbol viejo (lista de nodos) pasan a nivel 1
	var f2 := FileAccess.open(game.SAVE_PATH, FileAccess.WRITE)
	f2.store_string(JSON.stringify({"perks": ["renacido", "ojo", "borrado"], "time": 0}))
	f2.close()
	game.load_game()
	assert(game.perks == {"renacido": 1, "ojo": 1})

	# Estrellas misteriosas: se abren con toda su rama al máximo (no con las otras) y no tienen tope
	game.reset_game()
	assert(not game.perk_open("dedo_eterno") and game.hold_rate() == 0.0)
	for p in Data.TREE:
		if Data.branch(p.id) == "puno" and not p.has("star"):
			game.perks[p.id] = p["max"]
	assert(game.branch_progress("dedo_eterno") == Vector2i(9, 9) and game.skull_level() == 5)
	assert(game.perk_open("dedo_eterno") and not game.perk_open("herencia") and not game.perk_open("coleccion") and not game.perk_open("hermandad"))
	game.perks.puno -= 1
	assert(not game.perk_open("dedo_eterno"))
	game.perks.puno += 1
	game.rebirth_points = 1000000
	for i in 12:
		assert(game.buy_perk("dedo_eterno"))
	assert(game.hold_rate() == 65.0 and not game.perk_maxed("dedo_eterno"))
	game.save_game()
	game.load_game()
	assert(game.perk_level("dedo_eterno") == 12)   # cargar no le pone tope
	game.units = [{"gen": "fantasma", "mod": "normal"}]
	game.rebirths = 10
	game.seen_mods = ["geko:dorado", "taco:dorado"]
	game.perks = {"herencia": 2, "coleccion": 5}
	game._recalc()
	assert(is_equal_approx(game.sps(), 18500.0 * 2.0 * 1.1))
	# Click: niveles de la calavera (en orden) y Envión. Hermandad cuenta productores distintos.
	game.perks = {"calavera1": 1, "calavera2": 1, "calavera3": 1, "impulso": 2, "hermandad": 1}
	game.units = [{"gen": "geko", "mod": "normal"}, {"gen": "geko", "mod": "normal"}, {"gen": "taco", "mod": "normal"}]
	game._recalc()
	assert(game.skull_level() == 3 and is_equal_approx(game.sps(), 10.0 * 1.2))
	assert(is_equal_approx(game.click_value(), 1.2 * 12.0 + 0.02 * 12.0))
	# Materiales: cada unidad sortea el suyo, solo entre los abiertos, y multiplica lo suyo
	game.perks = {}
	assert(range(1000).all(func(_i): return game.roll_metal() == 0))
	game.perks = {"metal1": 1, "metal3": 1}
	var rolled := {}
	for i in 20000:
		var metal: int = game.roll_metal()
		rolled[metal] = rolled.get(metal, 0) + 1
	assert(rolled.size() == 3 and absf(rolled[1] / 20000.0 - 0.25) < 0.02 and absf(rolled[3] / 20000.0 - 0.08) < 0.02)
	game.units = [{"gen": "geko", "mod": "dorado", "metal": 3}, {"gen": "geko", "mod": "normal", "metal": 0}]
	game._recalc()
	assert(is_equal_approx(game.sps(), 5.0 * 12.0 + 1.0) and game.metals_of("geko") == {3: 1, 0: 1})
	game.save_game()
	game.load_game()
	assert(game.units[0].metal == 3 and game.units[1].metal == 0)   # cargar no vuelve a sortear
	assert(Data.unit_name(game.units[0]) == "Geko de oro" and Data.unit_name(game.units[1]) == "Geko")
	# Exorcismo se puede apagar, y la elección se guarda
	game.perks = {"exorcismo": 1}
	assert(not game.mod_odds().has("maldito"))
	game.set_curses(true)
	game.load_game()
	assert(game.curses_on and game.mod_odds().has("maldito"))
	game.set_curses(false)
	assert(not game.mod_odds().has("maldito"))

	# taco dorado: x20 por click mientras dura
	game.reset_game()
	var c0: float = game.click_value()
	game.activate_powerup("frenesi")
	assert(is_equal_approx(game.click_value(), c0 * 20.0) and game.buff_left("frenesi") == 60.0)
	# dos tacos distintos: los dos bonos a la vez; el mismo otra vez suma tiempo
	game.units = [{"gen": "geko", "mod": "normal"}]
	game._recalc()
	game.activate_powerup("lluvia")
	assert(is_equal_approx(game.click_value(), c0 * 20.0) and is_equal_approx(game.sps(), 7.0))
	game.activate_powerup("frenesi")
	assert(game.buff_left("frenesi") == 120.0)
	game._process(200.0)
	assert(game.buffs.is_empty() and is_equal_approx(game.click_value(), c0))
	var before_loot: float = game.points
	game.activate_powerup("botin")
	assert(game.points > before_loot and game.buffs.is_empty())
	# los bonos con unlock salen recién con su nodo
	assert(not game.powerups_available().has("manos"))
	game.activate_powerup("suerte")
	assert(game.mod_chance() == 1.0)
	game.buffs = {}
	# Taquero: paga, aparece un taco, y hay que esperar
	var summoned := []
	game.taco_summoned.connect(func(): summoned.append(1))
	game.points = 1e6
	assert(not game.summon_taco())          # sin el nodo
	game.perks = {"taquero": 1}
	assert(game.summon_taco() and summoned.size() == 1 and game.summon_cd == 300.0)
	assert(not game.summon_taco())          # en espera
	game._process(301.0)
	assert(game.summon_taco())
	# Minijuegos. Ovni: elige algo mejorable y lo devuelve con una calidad de más rareza
	game.reset_game()
	assert(game.pick_abducted().is_empty())
	game.units = [{"gen": "geko", "mod": "sabinga"}, {"gen": "taco", "mod": "brillante"}]
	game._recalc()
	var taken: Dictionary = game.pick_abducted()
	assert(is_same(taken, game.units[1]))           # SABINGA ya es legendario: no se puede mejorar
	var sps0: float = game.sps()
	game.upgrade_unit(taken)
	assert(Data.MODIFIERS[game.units[1].mod].rarity >= 2 and not is_equal_approx(game.sps(), sps0))
	# Serenata: multiplica producción y clicks según los aciertos, y pide espera
	game.units = [{"gen": "mariachi", "mod": "normal"}]
	game._recalc()
	sps0 = game.sps()
	c0 = game.click_value()
	assert(game.minigame_ready("mariachi") and game.finish_serenata(0.8) == 3)
	assert(is_equal_approx(game.sps(), sps0 * 3.0) and is_equal_approx(game.click_value(), c0 * 3.0))
	assert(not game.minigame_ready("mariachi") and game.buff_desc("serenata").begins_with("x3"))
	game._process(200.0)
	assert(is_equal_approx(game.sps(), sps0) and game.minigame_ready("mariachi"))
	assert(game.finish_serenata(0.2) == 0 and game.buffs.is_empty())
	# Hackeo: se paga al empezar; ganar devuelve la apuesta y otro tanto
	assert(game.start_hack(Data.HACKS[0]) == 0.0)   # sin sABINGA no hay hackeo
	game.units = [{"gen": "hacker", "mod": "normal"}]
	game._recalc()
	game.points = 0.0
	assert(game.start_hack(Data.HACKS[0]) == 0.0)   # sin plata tampoco
	game.points = 1e15
	game.run_earned = 0.0
	var bet: float = game.start_hack(Data.HACKS[0])
	assert(bet > 0.0 and is_equal_approx(game.points, 1e15 - bet))
	game.win_hack(bet)
	assert(is_equal_approx(game.points, 1e15 + bet) and is_equal_approx(game.run_earned, bet))
	assert(game.start_hack(Data.HACKS[0]) == 0.0)   # en espera
	# Awards: solo el premiado produce x3, y vuelve a lo normal al terminar
	game.units = [{"gen": "papu", "mod": "normal"}, {"gen": "geko", "mod": "normal"}]
	game._recalc()
	sps0 = game.sps()
	assert(game.pick_nominees().size() == 2)
	game.give_award("papu")
	assert(is_equal_approx(game.sps(), 4.0e8 * 3.0 + 1.0) and game.buff_desc("premio").begins_with("El Papu"))
	game._process(100.0)
	assert(is_equal_approx(game.sps(), sps0))
	for id in ["serenata", "premio"]:
		assert(not game.powerups_available().has(id))   # no salen del taco dorado
	# Sacrificio: se va la mitad de las Ofrendas (para arriba), primero las peores
	game.units = [{"gen": "ofrenda", "mod": "dorado"}, {"gen": "geko", "mod": "normal"}]
	for i in 4:
		game.units.append({"gen": "ofrenda", "mod": "normal" if i < 2 else "brillante"})
	game._recalc()
	assert(game.sacrifice() and not game.sacrifice())   # la segunda espera
	assert(game.units == [{"gen": "ofrenda", "mod": "dorado"}, {"gen": "geko", "mod": "normal"}, {"gen": "ofrenda", "mod": "brillante"}])
	assert(is_equal_approx(game.sps(), (600.0 * 7.0 + 1.0) * 1.3) and game.buff_desc("sacrificio").begins_with("x1.3"))
	game._process(301.0)
	assert(is_equal_approx(game.sps(), 600.0 * 7.0 + 1.0))
	# una Ofrenda de diamante vale más que una brillante: se va la brillante
	game.units = [{"gen": "ofrenda", "mod": "normal", "metal": 4}, {"gen": "ofrenda", "mod": "brillante", "metal": 0}]
	game._recalc()
	assert(game.sacrifice() and game.units == [{"gen": "ofrenda", "mod": "normal", "metal": 4}])
	game.units = [{"gen": "ofrenda", "mod": "dorado"}, {"gen": "geko", "mod": "normal"}, {"gen": "ofrenda", "mod": "brillante"}]
	game._recalc()
	game.buffs = {}
	# Panqueques: +10 % por cada uno; sin ninguno no hay bono
	assert(game.finish_pancakes(0) == 1.0 and game.buffs.is_empty())
	assert(is_equal_approx(game.finish_pancakes(15), 2.5) and is_equal_approx(game.sps(), (600.0 * 7.0 + 1.0) * 2.5))
	game.buffs = {}
	print("Minijuegos OK")
	# truco "pondis": todo el árbol al máximo
	game.unlock_all_perks()
	assert(game.perk_level("ancestral") == 1 and game.perk_level("renacido") == 5 and game.powerups_available().has("suerte"))
	game.reset_game()
	print("Renacer OK | odds: %s" % odds)
	game.points = 5.0
	game.admin_boost()
	assert(is_equal_approx(game.points, 5e7))
	game.points = 0.0
	game.admin_boost()
	assert(is_equal_approx(game.points, 1e7))
	print("Truco admin OK")
	game.reset_game()
	print("SMOKE OK")
	return true
