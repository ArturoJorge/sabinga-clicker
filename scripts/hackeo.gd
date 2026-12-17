extends "res://scripts/minigame.gd"
## Hackeo de sABINGA: elegís cuánto apostar y tipeás el código antes de que se acabe el
## tiempo. Si llegás, recuperás la apuesta y ganás otro tanto; si no, la perdés.

const HACKER := Color("7bdc5a")
const CHARS := "abcdefghjkmnpqrstuvwxyz23456789"   # sin las que se confunden (i l o 0 1)
const WRONG_SECONDS := 0.5     # cada tecla equivocada quita tiempo

var _info: Label
var _code_label: RichTextLabel
var _bar: ProgressBar
var _bets: Array = []      # un botón por hackeo de Data.HACKS
var _close_btn: Button
var _code := ""
var _typed := 0
var _left := 0.0
var _bet := 0.0
var _playing := false


func _ready() -> void:
	build("Hackeo", HACKER)
	_info = label("", 16, MUTED)
	_info.custom_minimum_size = Vector2(460, 0)
	_code_label = RichTextLabel.new()
	_code_label.bbcode_enabled = true
	_code_label.fit_content = true
	_code_label.scroll_active = false
	_code_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_code_label.add_theme_font_size_override("normal_font_size", 38)
	box.add_child(_code_label)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 14)
	var fill := StyleBoxFlat.new()
	fill.bg_color = HACKER
	_bar.add_theme_stylebox_override("fill", fill)
	box.add_child(_bar)
	for h in Data.HACKS:
		_bets.append(button("", _start.bind(h)))
	_close_btn = button("Volver", close)


func open() -> void:
	_playing = false
	_info.text = "Elegí un objetivo. Si tipeás el código a tiempo, ganás lo que apostaste."
	_show_code(false)
	for b in _bets:
		b.visible = true
	show()


func _show_code(on: bool) -> void:
	_code_label.visible = on
	_bar.visible = on


func _start(hack: Dictionary) -> void:
	_bet = Game.start_hack(hack)
	if _bet <= 0.0:
		return
	_code = ""
	for i in hack.length:
		_code += CHARS[randi() % CHARS.length()]
	_typed = 0
	_left = hack.seconds
	_bar.max_value = _left
	_playing = true
	_info.text = "%s: ¡tipeá el código!" % hack.name
	for b in _bets:
		b.visible = false
	_show_code(true)
	_refresh_code()


func _process(delta: float) -> void:
	if not visible:
		return
	if not _playing:
		for i in _bets.size():
			var h: Dictionary = Data.HACKS[i]
			var bet := Game.hack_bet(h)
			_bets[i].text = "%s · apostás %s · %d letras en %d s" % [h.name, Data.fmt(bet), h.length, int(h.seconds)]
			_bets[i].disabled = Game.points < bet or not Game.minigame_ready("hacker")
		return
	_left -= delta
	_bar.value = _left
	if _left <= 0.0:
		_end(false)


func key(event: InputEventKey) -> void:
	if not _playing or event.unicode == 0:
		return
	if char(event.unicode).to_lower() == _code[_typed]:
		_typed += 1
		Sfx.play("click", 0.0, 1.0 + 0.04 * _typed)
		_refresh_code()
		if _typed == _code.length():
			_end(true)
	else:
		_left -= WRONG_SECONDS
		Sfx.play("hit", 0.0, 0.6)


func _refresh_code() -> void:
	_code_label.text = "[center][color=#7bdc5a]%s[/color][color=#ffffff]%s[/color][/center]" % [_code.left(_typed), _code.substr(_typed)]


func _end(won: bool) -> void:
	_playing = false
	_show_code(false)
	if won:
		Game.win_hack(_bet)
		Sfx.play("quality")
		_info.text = "¡Adentro! Ganaste %s Sabinga Points" % Data.fmt(_bet)
	else:
		_info.text = "Te rastrearon. Perdiste %s Sabinga Points" % Data.fmt(_bet)


## Salir en medio del hackeo es perder la apuesta (ya está pagada).
func close() -> void:
	_playing = false
	hide()
