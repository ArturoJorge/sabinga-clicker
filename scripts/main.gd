extends Control
## Pantalla principal. Toda la UI se arma por código para que el proyecto
## sea fácil de leer; después podés pasarla a escenas (.tscn) si preferís.
## Izquierda: calavera + anillo de dedos. Centro: un escenario por mejora.
## Derecha: tienda.

const Data = preload("res://scripts/data.gd")
const SkullScript = preload("res://scripts/skull.gd")
const SkullBg = preload("res://scripts/skull_bg.gd")
const RingScript = preload("res://scripts/finger_ring.gd")
const RevealScript = preload("res://scripts/reveal.gd")
const TreeScript = preload("res://scripts/rebirth_tree.gd")
const OptionsScript = preload("res://scripts/options.gd")
const TacoScript = preload("res://scripts/golden_taco.gd")
const UfoScript = preload("res://scripts/ufo.gd")
## Minijuego de cada productor que tiene botón en su franja (Data.MINIGAMES)
const MINIGAME_SCRIPTS := {
	"pancakes": preload("res://scripts/pancakes.gd"),
	"mariachi": preload("res://scripts/serenata.gd"),
	"hacker": preload("res://scripts/hackeo.gd"),
	"papu": preload("res://scripts/awards.gd"),
}
const Fx = preload("res://scripts/fx.gd")

const BG := Color("1a1024")
const PANEL := Color("261833")
const MUTED := Color("ddd0e8")
const TOO_EXPENSIVE := Color("ff8a94")   # precio que no te alcanza, como en el árbol
const ACCENT := Color("ff6ad5")
const GOLD := Color("ffd34d")
## Con 100 % de crítico o más, color del número según cuántos críticos salieron (x10, x20...);
## los que se pasan de la lista son multicolor.
const CRIT_COLORS := [ACCENT, Color("5ad1ff"), Color("7ee081"), GOLD, Color("ff7a3d")]

const STRIP_H := 144
const ICON_PX := 48
const MAX_ICONS := 30           # íconos visibles por franja; el label muestra el total
const FLOOR_TOP := 0.6          # el 40 % de abajo del fondo es el suelo donde se paran
const PLACE_W := 480.0          # ancho típico de una franja, para repartir los íconos sin que se pisen

var _points_label: Label
var _sps_label: Label
var _stats_label: Label
var _toast: RichTextLabel
var _toast_tween: Tween
var _flash: ColorRect
var _skull: Control
var _skull_area: Control
var _shop := {}          # gen_id -> {button, cost, owned}
var _globals := {}       # global_id -> {button, level}
var _strips := {}        # gen_id -> {root, icons, label}  (todos menos el dedo, que va en el anillo)
var _reveal: Control
var _tree: Control
var _ring: Control
var _rebirth_label: Label
var _tree_btn: Button
var _mods_box: GridContainer
var _metals_box: GridContainer
var _metals_toggle: Button
var _hover: PanelContainer
var _hover_label: Label
var _buffs_label: RichTextLabel
var _summon_btn: Button
var _sacrifice_btn: Button
var _minigames := {}     # gen_id -> {screen, button}
var _ufo: Control
var _auto_clicks := 0.0
var _auto_sum := 0.0       # lo que juntaron los clicks automáticos desde el último número mostrado
var _auto_crits := 0
var _auto_wait := 0.0
var _space_held := false
var _buy_amount := 1     # cuántas unidades compra cada click en la tienda; 0 = todas las que alcancen
var _info: PanelContainer
var _info_text: RichTextLabel
var _info_gen := ""      # mejora que muestra el panel de información; "" = cerrado
var _ring_info_btn: Button
var _t := 0.0


func _ready() -> void:
	theme = preload("res://assets/theme.tres")   # letras con borde oscuro en todo el juego
	_build_ui()
	Game.units_bought.connect(_on_units_bought)
	Game.global_bought.connect(_on_global_bought)
	Game.new_modifier.connect(func(unit: Dictionary) -> void: _reveal.show_unit(unit))
	Game.perk_bought.connect(func(_id: String) -> void: _refresh_scenes())
	Game.reborn.connect(_on_reborn)
	Game.game_reset.connect(func() -> void: get_tree().reload_current_scene())
	Game.unit_upgraded.connect(_on_unit_upgraded)
	Game.sacrificed.connect(_refresh_scenes)
	Game.powerup.connect(func(id: String, secs: float) -> void:
		var pu: Dictionary = Data.POWERUPS[id]
		_show_toast("[color=#%s][b]¡%s![/b][/color] %s%s" % [pu.color.to_html(false), pu.name.to_upper(), Game.buff_desc(id),
				" durante %d s" % secs if secs > 0.0 else ""])
		_flash_screen(pu.color))
	_refresh_scenes()
	if Game.offline_gain >= 1.0:
		_show_toast("Mientras no estabas, las calaveras juntaron [color=#ff6ad5]%s[/color] Sabinga Points" % Data.fmt(Game.offline_gain))


func _process(delta: float) -> void:
	_t += delta
	_points_label.text = "%s Sabinga Points" % Data.fmt(floorf(Game.points))
	_sps_label.text = "%s por segundo   ·   %s por click" % [Data.fmt(Game.sps()), Data.fmt(Game.click_value())]
	for g in Data.GENERATORS:
		var e: Dictionary = _shop[g.id]
		var n := _buy_amount if _buy_amount > 0 else maxi(Game.max_affordable(g.id), 1)
		var cost := Game.bulk_cost(g.id, n)
		e.cost.text = Data.fmt(cost)
		e.owned.text = "Tenés %d" % Game.count_of(g.id) + ("  (+%d)" % n if n > 1 else "")
		var can := Game.points >= cost
		e.button.disabled = not can
		e.icon.modulate.a = 1.0 if can else 0.5
		e.cost.add_theme_color_override("font_color", GOLD if can else TOO_EXPENSIVE)
	for gl in Data.ALL_GLOBALS:
		var b: Button = _globals[gl.id].button
		b.visible = Game.tier_open(gl.tier)
		var maxed := Game.global_maxed(gl.id)
		var lvl := Game.level(gl.id)
		_globals[gl.id].level.text = "%d" % lvl if lvl > 0 else ""
		b.tooltip_text = "%s (nivel %d%s)
%s
%s" % [gl.name, lvl, "/%d" % gl["max"] if gl["max"] > 0 else "",
				gl.desc, "Nivel máximo" if maxed else "Precio: " + Data.fmt(Game.global_cost(gl.id))]
		b.disabled = maxed or Game.points < Game.global_cost(gl.id)
		_globals[gl.id].icon.modulate.a = 0.5 if b.disabled else 1.0
	_update_buffs(delta)
	_update_summon()
	_update_minigames()
	_rebirth_label.text = "%d Puntos de Renacer" % Game.rebirth_points
	var pending := Game.pending_rebirth()
	_tree_btn.text = "Árbol de renacer" + ("  (+%d al renacer)" % pending if pending > 0 else "")
	_animate_icons()
	_update_info()
	_update_hover()


## Espacio también le pega a la calavera (una vez por apretada).
func _unhandled_key_input(event: InputEvent) -> void:
	if event.keycode != KEY_SPACE or event.echo:
		return
	_space_held = event.pressed and not _covered() and not _reveal.visible
	if _space_held:
		_skull.hit(_skull_point())


## Hay otra pantalla encima del juego (el árbol o un minijuego).
func _covered() -> bool:
	return _tree.visible or _minigames.values().any(func(m): return m.screen.visible)


func _skull_point() -> Vector2:
	return _skull.get_global_rect().get_center() + Vector2(randf_range(-40, 40), randf_range(-40, 40))


# --- Eventos ----------------------------------------------------------------

func _on_skull_clicked(global_pos: Vector2) -> void:
	var r := Game.click()
	_show_click(global_pos, r.amount, r.crits)


func _show_click(global_pos: Vector2, amount: float, crits: int) -> void:
	if crits > 0:
		# con crítico asegurado la palabra sobra: lo dice el color
		var text := ("+" if Game.crit_chance() >= 1.0 else "¡CRÍTICO! +") + Data.fmt(amount)
		var rainbow := crits > CRIT_COLORS.size()
		_float_text(global_pos, text, Color.WHITE if rainbow else CRIT_COLORS[crits - 1], mini(26 + 4 * crits, 46), rainbow)
	else:
		_float_text(global_pos, "+" + Data.fmt(amount), Color.WHITE, 22)


func _on_units_bought(bought: Array) -> void:
	_refresh_scenes()
	var unit: Dictionary = bought[0]
	var g := Data.gen(unit.gen)
	if bought.size() > 1:
		_toast_bulk(g, bought)
		return
	var m: Dictionary = Data.MODIFIERS[unit.mod]
	if unit.mod == "normal":
		var metal: int = unit.get("metal", 0)
		_show_toast("[color=#%s]%s[/color]" % [Data.METALS[metal].color.to_html(false),
				"%s (x%d producción)" % [Data.unit_name(unit), int(Data.METALS[metal].mult)] if metal > 0 else g.name + " (normal)"])
		return
	if Game.is_new_quality(unit):
		return   # calidad nueva: la muestra la revelación en el centro de la pantalla
	_show_toast("¡%s [color=#%s][b]%s[/b][/color]!\n[font_size=15][color=#bba7c9]%s[/color][/font_size]"
			% [Data.unit_name(unit), m.color.to_html(false), m.name.to_upper(), m.desc])
	if m.rarity >= 2:
		_flash_screen(m.color)


## Compra de varias: cuántas salieron de cada calidad.
func _toast_bulk(g: Dictionary, bought: Array) -> void:
	var counts := {}
	for u in bought:
		counts[u.mod] = counts.get(u.mod, 0) + 1
	var parts := PackedStringArray()
	for id in Data.MODIFIERS:
		if counts.has(id):
			parts.append("[color=#%s]%d %s[/color]" % [Data.MODIFIERS[id].color.to_html(false), counts[id], Data.MODIFIERS[id].name])
	var metals := {}
	for u in bought:
		metals[u.metal] = metals.get(u.metal, 0) + 1
	var line := _metals_bbcode(metals)
	_show_toast("%s +%d\n[font_size=15]%s[/font_size]" % [g.name, bought.size(), " · ".join(parts) + ("\n" + line if line != "" else "")])


## "2 Bronce · 1 Oro", cada uno de su color; "" si no hay ninguno.
static func _metals_bbcode(counts: Dictionary) -> String:
	var parts := PackedStringArray()
	for i in range(1, Data.METALS.size()):
		if counts.has(i):
			parts.append("[color=#%s]%d %s[/color]" % [Data.METALS[i].color.to_html(false), counts[i], Data.METALS[i].name])
	return " · ".join(parts)


## Bonos activos del taco dorado: una línea con cada uno y su tiempo.
func _update_buffs(delta: float) -> void:
	var parts := PackedStringArray()
	for id in Game.buffs:
		var pu: Dictionary = Data.POWERUPS[id]
		parts.append("[color=#%s]%s %d s[/color]" % [pu.color.to_html(false), pu.name, ceili(Game.buffs[id])])
	_buffs_label.text = "[center]" + "   ·   ".join(parts) + "[/center]"
	_buffs_label.visible = not parts.is_empty()
	_auto_click(delta)


## La calavera se clickea sola con Mil manos y al mantenerla presionada con Dedo eterno.
func _auto_click(delta: float) -> void:
	if _covered() or _reveal.visible:   # otra pantalla encima: hay que volver a apretar
		_skull.held = false
		_space_held = false
	var rate := Data.AUTO_CLICKS if Game.buff_left("manos") > 0.0 else 0.0
	if _skull.held or _space_held:
		rate += Game.hold_rate()
	_auto_clicks = _auto_clicks + delta * rate if rate > 0.0 else 0.0
	while _auto_clicks >= 1.0:
		_auto_clicks -= 1.0
		var r := Game.click()
		_auto_sum += r.amount
		_auto_crits = maxi(_auto_crits, r.crits)
	# como mucho 10 números por segundo, cada uno con lo que se juntó: más no se leen
	_auto_wait -= delta
	if _auto_sum > 0.0 and _auto_wait <= 0.0:
		_show_click(_skull_point(), _auto_sum, _auto_crits)
		_skull.poke(0.4)
		_auto_sum = 0.0
		_auto_crits = 0
		_auto_wait = 0.1


## Botón del Taquero en la franja de los Tacos: precio o espera.
func _update_summon() -> void:
	_summon_btn.visible = Game.has_perk("taquero")
	if not _summon_btn.visible:
		return
	if Game.summon_cd > 0.0:
		_summon_btn.text = "Taco dorado en %d s" % ceili(Game.summon_cd)
	else:
		_summon_btn.text = "Invocar taco dorado · %s" % Data.fmt(Game.summon_cost())
	_summon_btn.disabled = Game.summon_cd > 0.0 or Game.points < Game.summon_cost()


## Botones de los minijuegos en sus franjas: listo o cuánto falta.
func _update_minigames() -> void:
	_ufo.paused = _covered() or _reveal.visible
	for id in _minigames:
		var b: Button = _minigames[id].button
		var cd: float = Game.cooldowns.get(id, 0.0)
		b.text = Data.MINIGAMES[id].button + (" en %d s" % ceili(cd) if cd > 0.0 else "")
		b.disabled = not Game.minigame_ready(id)
	var wait: float = Game.cooldowns.get("ofrenda", 0.0)
	var n := Game.sacrifice_count()
	_sacrifice_btn.text = Data.MINIGAMES.ofrenda.button + (" en %d s" % ceili(wait) if wait > 0.0
			else " %d · x%s" % [n, Data.fmt(1.0 + Data.SACRIFICE_BONUS * n)])
	_sacrifice_btn.disabled = not Game.minigame_ready("ofrenda")


func _on_unit_upgraded(unit: Dictionary) -> void:
	_refresh_scenes()
	var m: Dictionary = Data.MODIFIERS[unit.mod]
	_show_toast("El Ovni devolvió: %s [color=#%s][b]%s[/b][/color]" % [Data.unit_name(unit), m.color.to_html(false), m.name.to_upper()])
	_flash_screen(m.color)


func _on_reborn(gained: int) -> void:
	_refresh_scenes()
	_show_toast("Renaciste: [color=#ffd34d]+%d Puntos de Renacer[/color]" % gained)


func _on_global_bought(id: String) -> void:
	_refresh_scenes()
	var gl := Data.global(id)
	_show_toast("[color=#ffd34d]%s[/color] nivel %d: %s" % [gl.name, Game.level(id), gl.desc])


# --- Feedback visual ----------------------------------------------------------

func _float_text(global_pos: Vector2, text: String, col: Color, size: int, rainbow := false) -> void:
	if _covered():   # Mil manos sigue clickeando con otra pantalla abierta: sin números encima
		return
	var l := _label(text, size, col)
	l.add_theme_color_override("font_outline_color", BG)
	l.add_theme_constant_override("outline_size", 6)
	l.z_index = 10
	add_child(l)
	l.position = global_pos - global_position + Vector2(randf_range(-30, 10), -20)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y - 90, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.3)
	if rainbow:
		t.tween_method(func(h: float) -> void: l.add_theme_color_override("font_color", Color.from_hsv(fmod(h, 1.0), 0.6, 1.0)), 0.0, 2.0, 1.2)
	t.chain().tween_callback(l.queue_free)


func _show_toast(bbcode: String) -> void:
	_toast.text = "[center]" + bbcode + "[/center]"
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.5)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func _flash_screen(col: Color) -> void:
	_flash.color = Color(col, 0.35)
	var t := create_tween()
	t.tween_property(_flash, "color:a", 0.0, 0.6)


# --- Escenarios ---------------------------------------------------------------

## Reconstruye los íconos de cada franja desde Game (al comprar y al cargar).
func _refresh_scenes() -> void:
	_stats_label.text = "Suerte %d   ·   Prob. de modificador %d%%\nCrítico %d%% (máximo %d%%)" % [
		Game.luck(), roundi(Game.mod_chance() * 100), roundi(Game.crit_chance() * 100), roundi(Game.crit_cap() * 100)]
	_ring_info_btn.visible = Game.count_of("dedo") > 0
	_skull.level = Game.skull_level()
	_refresh_mods()
	for key in _strips:
		var s: Dictionary = _strips[key]
		var g := Data.gen(key)
		var owned: Array = []   # en orden de compra
		for u in Game.units:
			if u.gen == key:
				owned.append(u)
		s.root.visible = not owned.is_empty()
		s.label.text = "%s ×%d" % [g.name, owned.size()]
		var icons: Control = s.icons
		for c in icons.get_children():
			c.queue_free()
		var tex: Texture2D = load(g.icon)
		var spots := place_icons(mini(owned.size(), MAX_ICONS), hash(key))
		var placed: Array = []
		for i in spots.size():
			placed.append({"i": i, "fx": spots[i].x, "fy": spots[i].y, "unit": owned[i]})
		placed.sort_custom(func(a, b): return a.fy < b.fy)   # los de más abajo van adelante
		for p in placed:
			var r := TextureRect.new()
			r.texture = tex
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.size = Vector2.ONE * ICON_PX
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE   # el hover lo resuelve _update_hover
			r.set_meta("p", p)
			r.set_meta("unit", p.unit)
			r.material = Fx.outline_for(p.unit.mod, p.unit.get("metal", 0))
			icons.add_child(r)


## Tabla de modificadores: los que pueden salir con su probabilidad por compra,
## y los bloqueados (se desbloquean en el árbol de renacer).
func _refresh_mods() -> void:
	for c in _mods_box.get_children():
		c.queue_free()
	var odds := Game.mod_odds()
	for id in Data.MODIFIERS:
		var m: Dictionary = Data.MODIFIERS[id]
		var known := odds.has(id)
		var name_l := _label(m.name if known or not m.has("unlock") else "???", 13, m.color if known else MUTED)
		var desc_l := _label(m.desc if known else ("Árbol: " + Data.perk(m.unlock).name if m.has("unlock") else "No sale"), 13, MUTED)
		desc_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var pct_l := _label(_pct(odds[id]) if known else "—", 13, Color.WHITE if known else MUTED)
		pct_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		for l in [name_l, desc_l, pct_l]:
			_mods_box.add_child(l)
	for c in _metals_box.get_children():
		c.queue_free()
	_metals_toggle.visible = Game.has_perk("metal1")
	for i in range(1, Data.METALS.size()):
		var metal: Dictionary = Data.METALS[i]
		var open := Game.has_perk("metal%d" % i)
		_metals_box.add_child(_label(metal.name if open else "???", 13, metal.color if open else MUTED))
		var desc_l := _label("x%d producción" % int(metal.mult) if open else "Árbol: " + Data.perk("metal%d" % i).name, 13, MUTED)
		desc_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_metals_box.add_child(desc_l)
		_metals_box.add_child(_label(_pct(metal.chance) if open else "—", 13, Color.WHITE if open else MUTED))


static func _pct(x: float) -> String:
	return "%.1f%%" % (x * 100.0) if x >= 0.001 else "%.2f%%" % (x * 100.0)


## Botón "i": abre o cierra el panel con las calidades que tenés y lo que produce cada grupo.
func _make_info_btn(gen_id: String) -> Button:
	var b := Button.new()
	b.text = "i"
	b.tooltip_text = "Información: " + Data.gen(gen_id).name
	b.custom_minimum_size = Vector2(28, 28)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		_info_gen = "" if _info_gen == gen_id else gen_id
		_info.position = b.get_global_rect().end - global_position + Vector2(6, -28))
	return b


func _update_info() -> void:
	_info.visible = _info_gen != "" and Game.count_of(_info_gen) > 0
	if not _info.visible:
		_info_gen = ""
		return
	var text := _info_bbcode(_info_gen)
	if text != _info_text.text:
		_info_text.text = text
		_info.reset_size()
	_info.position = _info.position.clamp(Vector2.ZERO, (size - _info.size).max(Vector2.ZERO))


func _info_bbcode(gen_id: String) -> String:
	var groups := Game.groups_of(gen_id)
	var rows := ""
	var sps := 0.0
	var click := 0.0
	for id in Data.MODIFIERS:
		if not groups.has(id):
			continue
		var m: Dictionary = Data.MODIFIERS[id]
		var grp: Dictionary = groups[id]
		sps += grp.sps
		click += grp.click
		rows += "[cell][color=#%s]%s ×%d[/color]   [/cell][cell]%s[/cell]" % [
				m.color.to_html(false), m.name, grp.n, _output(grp.sps, grp.click)]
	var metals := _metals_bbcode(Game.metals_of(gen_id))
	return "[b]%s ×%d[/b]\nTotal: %s\n%s\n[table=2]%s[/table]" % [
			Data.gen(gen_id).name, Game.count_of(gen_id), _output(sps, click), metals + "\n" if metals != "" else "", rows]


## "1.2K/s · 300 por click", con los bonos activos del taco dorado.
static func _output(sps: float, click: float) -> String:
	var parts := PackedStringArray()
	if sps > 0.0:
		parts.append("%s/s" % Data.fmt(sps * Game.sps_buff()))
	if click > 0.0:
		parts.append("%s por click" % Data.fmt(click * Game.click_buff()))
	return " · ".join(parts)


## Cartel que sigue al cursor sobre un ícono de una franja o un dedo del anillo:
## dice qué mejora es y qué modificador tiene.
func _update_hover() -> void:
	var hit: Dictionary = {}
	if not _reveal.visible and not _covered():
		var mp := get_global_mouse_position()
		var cands: Array = []
		for key in _strips:
			if _strips[key].icons.is_visible_in_tree():
				cands.append_array(_strips[key].icons.get_children())
		cands.append_array(_ring.fingers())
		for i in range(cands.size() - 1, -1, -1):   # el último dibujado es el de adelante
			var r: Control = cands[i]
			if r.has_meta("unit") and not r.is_queued_for_deletion() and r.get_global_rect().has_point(mp):
				hit = r.get_meta("unit")
				break
	_hover.visible = not hit.is_empty()
	if hit.is_empty():
		return
	var m: Dictionary = Data.MODIFIERS[hit.mod]
	var metal: int = hit.get("metal", 0)
	_hover_label.text = "%s · %s\n%s%s" % [Data.unit_name(hit), m.name, m.desc,
			"\n%s: x%d producción" % [Data.METALS[metal].name, int(Data.METALS[metal].mult)] if metal > 0 else ""]
	_hover_label.add_theme_color_override("font_color", m.color)
	_hover.reset_size()
	var pos := get_global_mouse_position() - global_position + Vector2(18, 18)
	_hover.position = pos.clamp(Vector2.ZERO, size - _hover.size)


## Lugares de los íconos de una franja, como fracciones (x, y) del suelo.
## Cada ícono prueba varios lugares al azar y se queda con el que menos se pisa
## con los anteriores; si ya no hay lugar libre, se superpone lo menos posible.
## Es determinista (misma semilla, mismos lugares): los íconos no saltan al comprar otro.
static func place_icons(count: int, seed: int) -> Array[Vector2]:
	const TRIES := 40
	var w := PLACE_W - ICON_PX - 16.0                     # rango en px donde puede ir la esquina
	var h := STRIP_H * (1.0 - FLOOR_TOP) - 8.0
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var px: Array[Vector2] = []
	var out: Array[Vector2] = []
	for i in count:
		# primero lugares al azar (se ve natural); si ninguno está libre, recorre el suelo
		# en una grilla para no perder huecos que el azar no encontró
		var cands: Array[Vector2] = []
		for t in TRIES:
			cands.append(Vector2(rng.randf() * w, rng.randf() * h))
		for gy in 3:
			for gx in int(w / 8.0) + 1:
				cands.append(Vector2(gx * 8.0, gy * h / 2.0))
		var best := cands[0]
		var best_overlap := INF
		for c in cands:
			var overlap := 0.0
			for q in px:
				overlap += maxf(0.0, ICON_PX - absf(c.x - q.x)) * maxf(0.0, ICON_PX - absf(c.y - q.y))
			if overlap < best_overlap:
				best_overlap = overlap
				best = c
			if overlap == 0.0:
				break
		px.append(best)
		out.append(Vector2(best.x / w, best.y / h))
	return out


## Bob en px enteros, con fase propia por ícono. Cada bicho se mueve a su modo.
func _animate_icons() -> void:
	for key in _strips:
		var icons: Control = _strips[key].icons
		if not icons.is_visible_in_tree():
			continue
		var w := icons.size.x
		for r in icons.get_children():
			var p: Dictionary = r.get_meta("p")
			var ph: float = p.i * 1.7
			var base := Vector2(8.0 + p.fx * (w - ICON_PX - 16.0), STRIP_H * FLOOR_TOP - ICON_PX + 6.0 + p.fy * (STRIP_H * (1.0 - FLOOR_TOP) - 8.0))
			var off := Vector2.ZERO
			match key:
				"geko": off.x = roundf(sin(_t * 1.3 + ph) * 3.0)
				"pez": off.y = roundf(sin(_t * 1.1 + ph) * 3.0)
				"taco": off.y = -2.0 if fposmod(_t * 0.8 + ph, 1.0) < 0.15 else 0.0
				_: off.y = roundf(sin(_t * 2.0 + ph))
			r.position = (base + off).round()


# --- Construcción de la UI ------------------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	margin.add_child(row)

	# Columna izquierda: contador + calavera con su anillo de dedos
	var left_panel := PanelContainer.new()
	left_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.1
	row.add_child(left_panel)
	var skull_bg := SkullBg.new()
	left_panel.add_child(skull_bg)
	var left := VBoxContainer.new()
	left_panel.add_child(left)

	_points_label = _label("", 34, Color.WHITE)
	_points_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_points_label)
	_sps_label = _label("", 16, MUTED)
	_sps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_sps_label)
	var rb := HBoxContainer.new()
	rb.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(rb)
	var rb_icon := TextureRect.new()
	rb_icon.texture = load(Data.REBIRTH_ICON)
	rb_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rb_icon.custom_minimum_size = Vector2(20, 20)
	rb.add_child(rb_icon)
	_rebirth_label = _label("", 15, GOLD)
	rb.add_child(_rebirth_label)

	_buffs_label = RichTextLabel.new()
	_buffs_label.bbcode_enabled = true
	_buffs_label.fit_content = true
	_buffs_label.scroll_active = false
	_buffs_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buffs_label.add_theme_font_size_override("normal_font_size", 16)
	_buffs_label.visible = false
	left.add_child(_buffs_label)

	_toast = RichTextLabel.new()
	_toast.bbcode_enabled = true
	_toast.fit_content = true
	_toast.scroll_active = false
	_toast.custom_minimum_size = Vector2(0, 56)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_font_size_override("normal_font_size", 20)
	_toast.add_theme_font_size_override("bold_font_size", 20)
	_toast.modulate.a = 0.0
	left.add_child(_toast)

	# Control simple (no Box) para que la sacudida de la calavera no la pise el layout
	_skull_area = Control.new()
	_skull_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_skull_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_child(_skull_area)
	_skull = SkullScript.new()
	skull_bg.skull = _skull
	_skull.clicked.connect(_on_skull_clicked)
	_skull_area.add_child(_skull)
	_ring = RingScript.new()
	_ring.skull = _skull
	_skull_area.add_child(_ring)
	_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_skull_area.resized.connect(_layout_skull)
	_ring_info_btn = _make_info_btn("dedo")   # los dedos no tienen franja: su botón va acá
	_skull_area.add_child(_ring_info_btn)
	_ring_info_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 6)

	_stats_label = _label("", 15, MUTED)
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_stats_label)

	# Pestañas plegables: qué modificadores y materiales pueden salir y con qué probabilidad.
	# Una abierta a la vez: las dos juntas no dejan lugar para la calavera.
	var tabs := HBoxContainer.new()
	left.add_child(tabs)
	var boxes := {}   # botón -> tabla
	for title in ["Modificadores", "Materiales"]:
		var b := Button.new()
		b.text = "▸ " + title
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_color_override("font_color", MUTED)
		tabs.add_child(b)
		var table := GridContainer.new()
		table.columns = 3
		table.add_theme_constant_override("h_separation", 12)
		table.visible = false
		left.add_child(table)
		boxes[b] = table
		b.pressed.connect(func() -> void:
			for other: Button in boxes:
				boxes[other].visible = other == b and not boxes[other].visible
				other.text = ("▾ " if boxes[other].visible else "▸ ") + other.text.substr(2))
	_metals_toggle = boxes.keys()[1]
	_mods_box = boxes.values()[0]
	_metals_box = boxes.values()[1]

	# Columna del medio: un escenario por mejora
	var mid := ScrollContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_stretch_ratio = 1.4
	mid.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(mid)
	var strips_box := VBoxContainer.new()
	strips_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strips_box.add_theme_constant_override("separation", 8)
	mid.add_child(strips_box)
	for g in Data.GENERATORS:
		if g.id != "dedo":
			_strips[g.id] = _make_strip(strips_box, g.id)
	_summon_btn = _make_strip_btn("taco", func() -> void: Game.summon_taco())   # nodo Taquero
	_summon_btn.visible = false
	_sacrifice_btn = _make_strip_btn("ofrenda", func() -> void: Game.sacrifice())
	_sacrifice_btn.tooltip_text = "Perdés la mitad de tus Ofrendas, primero las de peor calidad.\nCada una suma +%d%% a la producción y los clicks por %d s." % [
			roundi(Data.SACRIFICE_BONUS * 100), int(Data.POWERUPS.sacrificio.seconds)]

	# Columna derecha: tienda
	var right := _make_panel(row, "Tienda")
	var opt_btn := Button.new()   # en la fila del título "Tienda", a la derecha
	opt_btn.text = "Opciones"
	opt_btn.focus_mode = Control.FOCUS_NONE
	right.get_child(0).add_child(opt_btn)
	opt_btn.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE)
	_tree_btn = Button.new()
	_tree_btn.icon = load(Data.REBIRTH_ICON)
	_tree_btn.expand_icon = true
	_tree_btn.add_theme_constant_override("icon_max_width", 24)
	_tree_btn.custom_minimum_size = Vector2(0, 40)
	_tree_btn.focus_mode = Control.FOCUS_NONE
	_tree_btn.pressed.connect(func() -> void: _tree.show())
	right.add_child(_tree_btn)
	var amounts := HBoxContainer.new()
	amounts.add_child(_label("Comprar", 15, MUTED))
	right.add_child(amounts)
	var group := ButtonGroup.new()
	for n in [1, 10, 100, 0]:
		var b := Button.new()
		b.text = "x%d" % n if n > 0 else "Máx"
		b.tooltip_text = "" if n > 0 else "Todas las que alcancen con tus puntos"
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = n == _buy_amount
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _buy_amount = n)
		amounts.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var shop_box := VBoxContainer.new()
	shop_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_box.add_theme_constant_override("separation", 6)
	scroll.add_child(shop_box)

	# Mejoras globales: una fila de botones cuadrados por tier (el detalle va en el tooltip)
	shop_box.add_child(_label("Mejoras globales", 15, MUTED))
	var grid := GridContainer.new()
	grid.columns = Data.GLOBALS.size()
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	shop_box.add_child(grid)
	for gl in Data.ALL_GLOBALS:
		var id: String = gl.id
		var b := Button.new()
		var icon := TextureRect.new()   # aparte del botón, para que el metal del tier sea solo del dibujo
		icon.texture = load(gl.icon)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.material = Fx.outline_for("normal", gl.tier)
		b.add_child(icon)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		b.custom_minimum_size = Vector2(56, 56)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: Game.buy_global(id))
		grid.add_child(b)
		var lvl_l := _label("", 13, GOLD)
		lvl_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lvl_l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		b.add_child(lvl_l)
		lvl_l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lvl_l.offset_right = -4
		_globals[id] = {"button": b, "level": lvl_l, "icon": icon}

	shop_box.add_child(_label("Producción", 15, MUTED))
	for g in Data.GENERATORS:
		var id: String = g.id
		_shop[id] = _make_shop_button(shop_box, g.name, g.desc, g.icon, func() -> void:
			Game.buy(id, _buy_amount if _buy_amount > 0 else Game.max_affordable(id)))

	_info = PanelContainer.new()
	var isb := StyleBoxFlat.new()
	isb.bg_color = Color(BG, 0.96)
	isb.border_color = ACCENT
	isb.set_border_width_all(2)
	isb.set_corner_radius_all(8)
	isb.set_content_margin_all(12)
	_info.add_theme_stylebox_override("panel", isb)
	_info.tooltip_text = "Click para cerrar"
	_info.visible = false
	_info.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			_info_gen = "")
	add_child(_info)
	_info_text = RichTextLabel.new()
	_info_text.bbcode_enabled = true
	_info_text.fit_content = true
	_info_text.scroll_active = false
	_info_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_info_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.add_child(_info_text)

	var taco := TacoScript.new()
	add_child(taco)
	taco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ufo = UfoScript.new()
	add_child(_ufo)
	_ufo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for id in MINIGAME_SCRIPTS:
		var screen: Control = MINIGAME_SCRIPTS[id].new()
		add_child(screen)
		_minigames[id] = {"screen": screen, "button": _make_strip_btn(id, func() -> void: screen.open())}
	_tree = TreeScript.new()
	add_child(_tree)
	_reveal = RevealScript.new()
	add_child(_reveal)

	var options := OptionsScript.new()
	add_child(options)
	opt_btn.pressed.connect(func() -> void: options.visible = not options.visible)

	_hover = PanelContainer.new()
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(BG, 0.92)
	hsb.set_corner_radius_all(6)
	hsb.set_content_margin_all(8)
	_hover.add_theme_stylebox_override("panel", hsb)
	_hover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hover.visible = false
	_hover.z_index = 20
	_hover_label = _label("", 15, Color.WHITE)
	_hover.add_child(_hover_label)
	add_child(_hover)

	# Destello de pantalla para rarezas (encima de todo, no bloquea clicks)
	_flash = ColorRect.new()
	_flash.color = Color(0, 0, 0, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Calavera centrada, con lugar para dos anillos de dedos alrededor.
func _layout_skull() -> void:
	var area := _skull_area.size
	# el dibujo entra en el lado (radio = lado / 2); dos anillos ocupan ~70 px más afuera
	var side := clampf((minf(area.x, area.y) / 2.0 - 70.0) * 2.0, 160.0, 340.0)
	_skull.custom_minimum_size = Vector2.ONE * side
	_skull.size = Vector2.ONE * side
	_skull.rest_pos = ((area - _skull.size) / 2.0).round()


func _make_strip(parent: Control, key: String) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = Vector2(0, STRIP_H)
	root.clip_contents = true
	parent.add_child(root)

	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path := "res://assets/scenes/%s.png" % key
	if ResourceLoader.exists(path):
		bg.texture = load(path)
	root.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if bg.texture == null:   # sin escenario todavía: un fondo liso
		var fill := ColorRect.new()
		fill.color = PANEL
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(fill)
		fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var icons := Control.new()
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(icons)
	icons.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var label := _label("", 15, Color.WHITE)
	label.position = Vector2(44, 8)
	root.add_child(label)
	var info_btn := _make_info_btn(key)
	info_btn.position = Vector2(8, 6)
	root.add_child(info_btn)
	return {"root": root, "icons": icons, "label": label}


## Botón de acción de una franja, arriba a la derecha.
func _make_strip_btn(key: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	_strips[key].root.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 6)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN   # crece hacia la izquierda al cambiar el texto
	return b


func _make_panel(parent: Control, title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", sb)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_label(title, 22, ACCENT))
	return box


func _make_shop_button(parent: Control, title: String, desc: String, icon_path: String, on_press: Callable) -> Dictionary:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 62)
	b.tooltip_text = desc
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	parent.add_child(b)

	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 10)
	b.add_child(h)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 8
	h.offset_right = -12
	h.minimum_size_changed.connect(func() -> void:   # una descripción larga agranda la fila
		b.custom_minimum_size.y = maxf(62.0, h.get_combined_minimum_size().y + 8.0))

	var icon := TextureRect.new()
	icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(48, 48)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(icon)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(info)
	info.add_child(_label(title, 16, Color.WHITE))
	var d := _label(desc, 13, MUTED)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(d)

	var price := VBoxContainer.new()
	price.alignment = BoxContainer.ALIGNMENT_CENTER
	price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(price)
	var cost_l := _label("", 16, GOLD)
	cost_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price.add_child(cost_l)
	var owned_l := _label("", 13, MUTED)
	owned_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price.add_child(owned_l)

	return {"button": b, "cost": cost_l, "owned": owned_l, "icon": icon}


func _label(text: String, font_size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	return l
