extends Control
## Revelación de calidad nueva: la primera vez que una mejora sale con una calidad, la
## mejora aparece en el centro de la pantalla con su calidad y rayos de luz del
## color de la calidad detrás. Se cierra con un click o sola a los pocos segundos.
## Si salen varias seguidas, se muestran una tras otra.

const Data = preload("res://scripts/data.gd")
const Fx = preload("res://scripts/fx.gd")
const SHOW_SECONDS := 3.5
const MIN_SECONDS := 1.0   # antes de esto los clicks no la cierran (que se llegue a ver)
const RAYS := 14

var _queue: Array = []
var _color := Color.WHITE
var _t := 0.0
var _left := 0.0
var _center: VBoxContainer
var _icon: TextureRect
var _title: Label
var _name: Label
var _desc: Label
var _hint: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_center = VBoxContainer.new()
	_center.alignment = BoxContainer.ALIGNMENT_CENTER
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title = _add_label("¡CALIDAD NUEVA!", 22)
	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.custom_minimum_size = Vector2(192, 192)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center.add_child(_icon)
	_name = _add_label("", 44)
	_desc = _add_label("", 20)
	_hint = _add_label("(click para seguir)", 13)


func show_unit(unit: Dictionary) -> void:
	_queue.append(unit)
	if not visible:
		_next()


func _next() -> void:
	if _queue.is_empty():
		visible = false
		return
	var unit: Dictionary = _queue.pop_front()
	Sfx.play("quality")
	var g := Data.gen(unit.gen)
	var m: Dictionary = Data.MODIFIERS[unit.mod]
	_color = m.color
	_icon.texture = load(g.icon)
	_icon.material = Fx.outline_for(unit.mod, unit.get("metal", 0))
	_name.text = "%s %s" % [Data.unit_name(unit), m.name.to_upper()]
	_name.add_theme_color_override("font_color", _color)
	_desc.text = m.desc
	_left = SHOW_SECONDS
	_hint.modulate.a = 0.0
	visible = true
	# entra con un "pop"
	_center.pivot_offset = size / 2.0
	_center.scale = Vector2.ONE * 0.4
	modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(_center, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.2)


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	_left -= delta
	_hint.modulate.a = 0.6 if _can_close() else 0.0
	if _left <= 0.0:
		_next()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		accept_event()   # bloquea el click siempre, para no clickear la calavera de atrás
		if _can_close():
			_next()


func _can_close() -> bool:
	return SHOW_SECONDS - _left >= MIN_SECONDS


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.7))
	var c := size / 2.0
	var reach := size.length()
	# rayos que giran, del color de la calidad
	for i in RAYS:
		var a := _t * 0.4 + TAU * i / RAYS
		var half := 0.09
		draw_colored_polygon(PackedVector2Array([
			c, c + Vector2.from_angle(a - half) * reach, c + Vector2.from_angle(a + half) * reach,
		]), Color(_color, 0.22))
	# halo: círculos concéntricos que laten
	var pulse := 0.5 + 0.5 * sin(_t * 4.0)
	for i in 4:
		draw_circle(c, 70.0 + i * 30.0 + pulse * 10.0, Color(_color, 0.12))


func _add_label(text: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	_center.add_child(l)
	return l
