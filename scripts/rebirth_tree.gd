extends Control
## Pantalla del árbol de renacer: los Puntos de Renacer, el botón para renacer
## y los nodos del árbol (mejoras permanentes), unidos como una constelación: Renacido
## en el centro y cuatro ramas hacia afuera, cada una con su estrella misteriosa al final.
## Las estrellas (star_node.gd) flotan y cambian de color según su estado.
## Un nodo no se ve hasta que compraste alguno de los que lo desbloquean.
## Cada nodo tiene niveles: se clickea de nuevo para subirlo.

const Data = preload("res://scripts/data.gd")
const SpaceBg = preload("res://scripts/space_bg.gd")
const StarNode = preload("res://scripts/star_node.gd")
const MUTED := Color("ddd0e8")
const GOLD := Color("ffd34d")
const MARGIN := Vector2(110, 80)   # del borde del tablero a las estrellas
## Color de cada estrella según su estado
const MAXED := GOLD                # al máximo
const CAN_BUY := Color("4da3ff")   # te alcanza (comprada o no)
const OWNED := Color("b06bff")     # comprada, todavía no alcanza para el nivel siguiente
const TOO_EXPENSIVE := Color("ff4d5e")   # sin comprar y no te alcanza
const MYSTERY := Color("8f86b8")   # estrella del final de una rama sin completar

var _points: Label
var _missing: Label
var _labels := {}    # perk_id -> {box, name, level}
var _card: PanelContainer   # detalle de la estrella que tiene el cursor encima
var _card_name: Label
var _card_desc: Label
var _card_cost: Label
var _dust: Array = []       # estrellitas de adorno del tablero: [pos, fase, tamaño]
var _t := 0.0
var _rebirth_btn: Button
var _confirm: ConfirmationDialog
var _board: Control
var _origin := Vector2.ZERO        # el centro del árbol, en px del tablero
var _nodes := {}     # perk_id -> StarNode
var _view: Control   # ventana recortada donde se mueve y escala el tablero
var _zoom := 1.0
var _dragging := false
const ZOOM_MIN := 0.4
const ZOOM_OPEN := 0.7             # al abrir no se aleja más que esto: lo que no entra se ve arrastrando
const ZOOM_TEXT := 0.6             # más lejos los textos se pisarían: quedan solo los íconos y el detalle
const ZOOM_MAX := 2.5


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var bg := SpaceBg.new()
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 8)
	box.add_child(head)
	head.add_child(_label("Árbol de renacer   ", 28, Color("ff6ad5")))
	var icon := TextureRect.new()
	icon.texture = load(Data.REBIRTH_ICON)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(32, 32)
	head.add_child(icon)
	_points = _label("", 20, GOLD)
	head.add_child(_points)
	_missing = _label("", 16, MUTED)
	box.add_child(_missing)

	# El tablero: un Control de tamaño fijo dentro de una ventana recortada.
	# Rueda o pellizco: zoom; arrastrar el fondo: mover; doble click: centrar.
	var area := Rect2()
	for p in Data.TREE:
		area = area.expand(p.pos)
	_origin = MARGIN - area.position
	_view = Control.new()
	_view.clip_contents = true
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_view.gui_input.connect(_on_view_input)
	_view.resized.connect(_fit_board)
	box.add_child(_view)
	_board = Control.new()
	_board.size = area.size + MARGIN * 2.0
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_draw_links)
	_view.add_child(_board)
	var legend := HBoxContainer.new()
	legend.alignment = BoxContainer.ALIGNMENT_CENTER
	legend.add_theme_constant_override("separation", 22)
	box.add_child(legend)
	for e in [["Te alcanza", CAN_BUY], ["No te alcanza", TOO_EXPENSIVE], ["Comprada", OWNED], ["Al máximo", MAXED]]:
		legend.add_child(_label("● " + e[0], 15, e[1].lightened(0.2)))
	legend.add_child(_label("Rueda: zoom  ·  arrastrar: mover  ·  doble click: centrar", 14, MUTED))
	for p in Data.TREE:
		_nodes[p.id] = _make_node(p)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 220:
		_dust.append([Vector2(rng.randf(), rng.randf()) * _board.size, rng.randf() * TAU, rng.randi_range(1, 3)])

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	box.add_child(buttons)
	_rebirth_btn = Button.new()
	_rebirth_btn.custom_minimum_size = Vector2(260, 40)
	_rebirth_btn.add_theme_font_size_override("font_size", 18)
	_rebirth_btn.pressed.connect(func() -> void: _confirm.popup_centered())
	buttons.add_child(_rebirth_btn)
	var close := Button.new()
	close.text = "Volver"
	close.custom_minimum_size = Vector2(140, 40)
	close.add_theme_font_size_override("font_size", 18)
	close.pressed.connect(hide)
	buttons.add_child(close)

	_card = PanelContainer.new()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.visible = false
	add_child(_card)
	var card_box := VBoxContainer.new()
	card_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(card_box)
	_card_name = _label("", 20, Color.WHITE)
	_card_desc = _label("", 17, Color("e8def0"))
	_card_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_desc.custom_minimum_size = Vector2(300, 0)
	_card_cost = _label("", 17, GOLD)
	for l in [_card_name, _card_desc, _card_cost]:
		card_box.add_child(l)

	_confirm = ConfirmationDialog.new()
	_confirm.title = "Renacer"
	_confirm.ok_button_text = "Renacer"
	_confirm.cancel_button_text = "Todavía no"
	_confirm.confirmed.connect(func() -> void: Game.rebirth())
	add_child(_confirm)

	Game.perk_bought.connect(func(id: String) -> void:
		refresh()
		if _nodes.has(id):
			_nodes[id].burst())
	Game.reborn.connect(func(_n: int) -> void: refresh())
	visibility_changed.connect(refresh)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_board.queue_redraw()   # las líneas siguen a las estrellas, que flotan
	for id in _labels:
		var l: Control = _labels[id].box
		var star: bool = Data.perk(id).has("star")
		l.visible = _nodes[id].visible and (_zoom >= ZOOM_TEXT or star)
		l.position = (_board.position + (_nodes[id].center() + Vector2(0, _nodes[id].r + 5.0)) * _zoom - Vector2(l.size.x / 2.0, 0)).round()
		if star:   # si la estrella quedó fuera de cuadro, su cartel espera en el borde
			l.position = l.position.clamp(Vector2.ZERO, _view.size - l.size)
	_update_card()
	var n := Game.pending_rebirth()
	_rebirth_btn.text = "Renacer (+%d)" % n
	_rebirth_btn.disabled = n < 1
	_missing.text = "Faltan %s Sabinga Points para el próximo punto  ·  cada renacer y cada mejora del árbol los encarecen" % Data.fmt(Game.missing_for_next_point())
	if Game.rebirth_share() < 1.0:
		_missing.text = "Esta vida lleva %d min: renacer ahora da el %d%% de sus %d puntos (todos a los %d min)" % [
				int(Game.run_time / 60.0), int(Game.rebirth_share() * 100.0), Game.earned_rebirth(), int(Data.REBIRTH_FULL_SECONDS / 60.0)]
	_rebirth_btn.tooltip_text = "Juntaste %s Sabinga en esta vida." % Data.fmt(Game.run_earned)
	_confirm.dialog_text = ("Ganás %d Puntos de Renacer%s.\nPerdés tus Sabinga Points, las mejoras de producción y las globales.\nTe quedan el árbol y las calidades descubiertas."
			% [n, " (de %d: esta vida es muy corta)" % Game.earned_rebirth() if Game.rebirth_share() < 1.0 else ""])


func refresh() -> void:
	_points.text = "%d Puntos de Renacer" % Game.rebirth_points
	for id in _nodes:
		var lvl := Game.perk_level(id)
		var node: BaseButton = _nodes[id]
		node.color = _state_color(id)
		node.owned = lvl > 0
		var open := Game.perk_open(id)
		node.visible = open or Data.perk(id).has("star")   # las del final se ven desde el principio, como misterio
		node.icon = _icon(id if open else "misterio")
		node.disabled = not open or Game.perk_maxed(id) or Game.rebirth_points < Game.perk_cost(id)
		var l: Dictionary = _labels[id]
		l.name.text = Data.perk(id).name if open else "???"
		l.level.text = "MÁX" if Game.perk_maxed(id) else "%s  ·  cuesta %d" % [_level_text(id), Game.perk_cost(id)]
		if not open and node.visible:
			var done := Game.branch_progress(id)
			l.level.text = "Rama: %d/%d" % [done.x, done.y]
		l.level.add_theme_color_override("font_color", node.color.lightened(0.35))
		l.box.reset_size()


func _level_text(id: String) -> String:
	var top: int = Data.perk(id)["max"]
	return "%d/%d" % [Game.perk_level(id), top] if top > 0 else "Nivel %d" % Game.perk_level(id)


func _icon(id: String) -> Texture2D:
	return load("res://assets/perks/%s.png" % id)


func _state_color(id: String) -> Color:
	if not Game.perk_open(id):
		return MYSTERY
	if Game.perk_maxed(id):
		return MAXED
	if Game.rebirth_points >= Game.perk_cost(id):
		return CAN_BUY
	return OWNED if Game.has_perk(id) else TOO_EXPENSIVE


## Detalle al lado de la estrella que tiene el cursor encima.
func _update_card() -> void:
	var id := ""
	for k in _nodes:
		if _nodes[k].is_hovered() and _nodes[k].visible:
			id = k
	_card.visible = id != ""
	if id == "":
		return
	var p := Data.perk(id)
	var col := _state_color(id)
	_card_name.text = "%s  %s" % [p.name, _level_text(id)]
	_card_name.add_theme_color_override("font_color", col.lightened(0.35))
	_card_desc.text = p.desc + (" (por nivel)" if p["max"] != 1 and id != "dedo_eterno" else "")
	var missing := Game.perk_cost(id) - Game.rebirth_points
	_card_cost.text = "Nivel máximo" if Game.perk_maxed(id) else "Cuesta %d%s" % [Game.perk_cost(id), "  ·  te faltan %d" % missing if missing > 0 else "  ·  click para comprar"]
	if not Game.perk_open(id):
		var done := Game.branch_progress(id)
		_card_name.text = "???"
		_card_desc.text = "Algo muy poderoso duerme acá. Llevá al máximo toda esta rama para despertarlo."
		_card_cost.text = "%d de %d mejoras al máximo" % [done.x, done.y]
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("0d0a22")
	sb.border_color = col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(12)
	_card.add_theme_stylebox_override("panel", sb)
	_card.reset_size()
	var at: Vector2 = _nodes[id].get_global_transform() * (_nodes[id].size / 2.0) - global_position
	var gap := 44.0 * _zoom
	var pos := at + Vector2(gap, -_card.size.y / 2.0)
	if pos.x + _card.size.x > size.x:   # sin lugar a la derecha: va a la izquierda
		pos.x = at.x - gap - _card.size.x
	_card.position = pos.clamp(Vector2.ZERO, size - _card.size)


## Centra el tablero, alejado lo justo para que entre (sin pasar de ZOOM_OPEN).
func _fit_board() -> void:
	var need := _board.size + Vector2(0, 26)   # lugar para los rayos de arriba y el texto de la última fila
	var fit := _view.size / need
	_zoom = clampf(minf(fit.x, fit.y), ZOOM_OPEN, 1.0)
	_apply_zoom()
	_board.position = (_view.size - need * _zoom) / 2.0 + Vector2(0, 6)


func _zoom_at(p: Vector2, factor: float) -> void:
	var z := clampf(_zoom * factor, ZOOM_MIN, ZOOM_MAX)
	_board.position = p - (p - _board.position) * (z / _zoom)
	_zoom = z
	_apply_zoom()
	_clamp_board()


## Al acercar, el texto crece con el tablero; al alejar no baja de su tamaño normal.
func _apply_zoom() -> void:
	_board.scale = Vector2.ONE * _zoom
	var k := maxf(_zoom, 1.0)
	for l in _labels.values():
		l.name.add_theme_font_size_override("font_size", roundi(15 * k))
		l.level.add_theme_font_size_override("font_size", roundi(13 * k))
		l.box.reset_size()


## Que siempre quede al menos un pedazo del tablero a la vista.
func _clamp_board() -> void:
	var s := _board.size * _zoom
	var keep := 80.0
	_board.position = _board.position.clamp(Vector2(keep, keep) - s, _view.size - Vector2(keep, keep))


func _on_view_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(e.position, 1.15)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(e.position, 1.0 / 1.15)
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			if e.double_click:
				_fit_board()
			_dragging = e.pressed
	elif e is InputEventMouseMotion and _dragging:
		_board.position += e.relative
		_clamp_board()
	elif e is InputEventMagnifyGesture:
		_zoom_at(e.position, e.factor)
	elif e is InputEventPanGesture:
		_board.position -= e.delta * 20.0
		_clamp_board()


func _make_node(p: Dictionary) -> BaseButton:
	var b := StarNode.new()
	b.icon = _icon(p.id)
	b.home = p.pos + _origin
	if p.has("star"):
		b.r = 40.0
	var id: String = p.id
	b.pressed.connect(func() -> void: Game.buy_perk(id))
	_board.add_child(b)

	var plate := PanelContainer.new()   # fondo oscuro: las líneas no cruzan el texto
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.02, 0.09, 0.8)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	plate.add_theme_stylebox_override("panel", sb)
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation", -6)
	plate.add_child(lines)
	var name_l := _label(p.name, 15, Color.WHITE)
	var level_l := _label("", 13, Color.WHITE)
	lines.add_child(name_l)
	lines.add_child(level_l)
	_view.add_child(plate)   # fuera del tablero: el texto no se escala con el zoom, así queda nítido
	_labels[id] = {"box": plate, "name": name_l, "level": level_l}
	return b


func _draw_links() -> void:
	for d in _dust:
		var tw := 0.25 + 0.35 * maxf(sin(_t * 1.3 + d[1]), 0.0)
		_board.draw_rect(Rect2((d[0] + Vector2(sin(_t * 0.2 + d[1]), cos(_t * 0.25 + d[1])) * 6.0).round(), Vector2.ONE * d[2]), Color(1, 1, 1, tw))
	# solo hay línea desde nodos comprados: lo que está más adelante sigue oculto
	for p in Data.TREE:
		for r in p.req:
			if not Game.has_perk(r):
				continue
			var from: BaseButton = _nodes[r]
			var to: BaseButton = _nodes[p.id]
			var dir: Vector2 = (to.center() - from.center()).normalized()
			var a: Vector2 = from.center() + dir * (from.r + 6.0)
			var b: Vector2 = to.center() - dir * (to.r + 6.0)
			var hot: bool = from.is_hovered() or to.is_hovered()
			if Game.has_perk(p.id):
				var col: Color = from.color.lerp(to.color, 0.5).lightened(0.3)
				_board.draw_line(a, b, Color(col, 0.3 if hot else 0.14), 8.0, true)
				_board.draw_line(a, b, Color(col, 1.0 if hot else 0.75), 2.0, true)
				# una chispa viaja por la línea
				var f := fposmod(_t * 0.25 + hash(p.id + r) % 100 / 100.0, 1.0)
				_board.draw_circle(a.lerp(b, f), 2.5, Color(1, 1, 1, sin(f * PI)))
			else:
				_board.draw_dashed_line(a, b, Color(to.color.lightened(0.3), 1.0 if hot else 0.6), 2.0, 7.0)


func _label(text: String, font_size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	return l
