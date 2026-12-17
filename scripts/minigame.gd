extends Control
## Base de los minijuegos que se abren desde una franja: oscurece la pantalla y pone
## un panel en el centro con título. Cada minijuego llena `box` y maneja su teclado.

const Data = preload("res://scripts/data.gd")
const BG := Color("1a1024")
const MUTED := Color("ddd0e8")
const GOLD := Color("ffd34d")
const GREEN := Color("7ee081")
const RED := Color("ff5a5a")

var box: VBoxContainer


func build(title: String, color: Color) -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG
	sb.border_color = color
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	label(title, 28, color)


func label(text: String, font_size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", col)
	box.add_child(l)
	return l


func button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(on_press)
	box.add_child(b)
	return b


## El teclado es del minijuego mientras está abierto: el espacio no le pega a la calavera.
func _unhandled_key_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close()
		else:
			key(event)


func key(_event: InputEventKey) -> void:
	pass


func close() -> void:
	hide()
