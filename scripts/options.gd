extends PanelContainer
## Panel de Opciones: volumen, Malditos (con Exorcismo comprado), trucos y reiniciar la partida.
## Trucos: apretá el botón y después escribí con el teclado:
##   "admin" -> plata x10.000.000      "taco" -> aparece el taco dorado
##   "ovni" -> viene el Ovni a abducir una unidad
##   "pondis" -> todo el árbol de renacer al nivel máximo

const CHEAT_CODE := "admin"

var _cheat_btn: Button
var _curses: CheckButton
var _typed := ""
var _listening := false


func _ready() -> void:
	visible = false
	z_index = 15
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("261833")
	sb.border_color = Color("ff6ad5")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(16)
	add_theme_stylebox_override("panel", sb)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	custom_minimum_size = Vector2(300, 0)
	offset_left = -330
	offset_right = -30
	offset_top = 60

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.add_child(_label("Opciones", 20, Color("ff6ad5")))
	for pair in [["Música", "Music"], ["Efectos", "SFX"]]:
		box.add_child(_label(pair[0], 15, Color("ddd0e8")))
		var s := HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = Sfx.volume(pair[1])
		s.focus_mode = Control.FOCUS_NONE
		var bus: String = pair[1]
		s.value_changed.connect(func(v: float) -> void: Sfx.set_volume(bus, v))
		if bus == "SFX":   # que se escuche cómo queda al soltar el control
			s.drag_ended.connect(func(_changed: bool) -> void: Sfx.play("click"))
		box.add_child(s)

	_curses = CheckButton.new()
	_curses.text = "Que salgan Malditos"
	_curses.tooltip_text = "Producen x0.5 pero dan +1 Suerte. Tenés Exorcismo, así que podés elegir."
	_curses.focus_mode = Control.FOCUS_NONE
	_curses.toggled.connect(Game.set_curses)
	box.add_child(_curses)

	_cheat_btn = Button.new()
	_cheat_btn.text = "Trucos"
	_cheat_btn.focus_mode = Control.FOCUS_NONE
	_cheat_btn.pressed.connect(func() -> void:
		_listening = true
		_typed = ""
		_cheat_btn.text = "Escribí el código…")
	box.add_child(_cheat_btn)

	var confirm := ConfirmationDialog.new()
	confirm.title = "Reiniciar partida"
	confirm.dialog_text = "Vas a perder TODO: puntos, mejoras, Puntos de Renacer,\nel árbol y las calidades descubiertas.\nNo se puede deshacer."
	confirm.ok_button_text = "Borrar todo"
	confirm.cancel_button_text = "Cancelar"
	confirm.confirmed.connect(Game.reset_game)
	add_child(confirm)
	var reset := Button.new()
	reset.text = "Reiniciar partida"
	reset.focus_mode = Control.FOCUS_NONE
	reset.add_theme_color_override("font_color", Color("ff8a94"))
	reset.pressed.connect(func() -> void:
		confirm.popup_centered()
		confirm.get_cancel_button().grab_focus())   # Enter o espacio sin querer no borran nada
	box.add_child(reset)

	var close := Button.new()
	close.text = "Cerrar"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(hide)
	box.add_child(close)
	visibility_changed.connect(func() -> void:
		_stop_listening()
		_curses.visible = Game.has_perk("exorcismo")
		_curses.set_pressed_no_signal(Game.curses_on)
		reset_size())


func _unhandled_key_input(event: InputEvent) -> void:
	if not _listening or not event.is_pressed() or not event is InputEventKey:
		return
	var ch := char(event.unicode).to_lower() if event.unicode > 0 else ""
	if ch.is_empty():
		return
	_typed = (_typed + ch).right(6)   # el código más largo ("pondis")
	if _typed.ends_with("pondis"):
		Game.unlock_all_perks()
		_stop_listening()
		_cheat_btn.text = "¡Árbol completo!"
	elif _typed.ends_with(CHEAT_CODE):
		Game.admin_boost()
		_stop_listening()
		_cheat_btn.text = "¡Plata x10.000.000!"
	elif _typed.ends_with("taco"):
		get_tree().call_group("golden_taco", "spawn")
		_stop_listening()
		_cheat_btn.text = "¡Taco dorado!"
	elif _typed.ends_with("ovni"):
		get_tree().call_group("ufo", "abduct")
		_stop_listening()
		_cheat_btn.text = "¡Ovni!"
	get_viewport().set_input_as_handled()


func _stop_listening() -> void:
	_listening = false
	_typed = ""
	if _cheat_btn:
		_cheat_btn.text = "Trucos"


func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l
