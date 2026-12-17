extends "res://scripts/minigame.gd"
## Serenata del Mariachi: caen notas por cuatro cuerdas y hay que tocarlas cuando llegan
## a la línea (flechas, D F J K o click en la cuerda). Según los aciertos da un bono.

const NOTES := 24
const FALL := 1.5          # segundos que tarda una nota en llegar a la línea
const WINDOW := 0.17       # margen para acertar, antes o después
const LANE := 84.0
const BOARD := Vector2(LANE * 4, 360)
const LINE_Y := 310.0
const LANE_KEYS := [[KEY_LEFT, KEY_D], [KEY_DOWN, KEY_F], [KEY_UP, KEY_J], [KEY_RIGHT, KEY_K]]
const LANE_NAMES := ["←", "↓", "↑", "→"]
const LANE_COLORS := [Color("ff6ad5"), Color("5ad1ff"), Color("7ee081"), Color("ffa94d")]
const PITCHES := [0.75, 0.9, 1.0, 1.2]

var _notes: Array = []     # {t, lane, state}: state 0 cayendo, 1 acertada, -1 errada
var _t := 0.0
var _wrong := 0
var _playing := false
var _flash := [0.0, 0.0, 0.0, 0.0]
var _board: Control
var _info: Label
var _btn: Button


func _ready() -> void:
	build("Serenata", Color("ffa94d"))
	_info = label("", 16, MUTED)
	_board = Control.new()
	_board.custom_minimum_size = BOARD
	_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.draw.connect(_draw_board)
	_board.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_hit(clampi(int(e.position.x / LANE), 0, 3)))
	box.add_child(_board)
	_btn = button("", func() -> void: close() if _playing or not Game.minigame_ready("mariachi") else _start())


func open() -> void:
	_playing = false
	_notes = []
	_info.text = "Tocá cada nota cuando llega a la línea: flechas, D F J K o click"
	_btn.text = "Empezar"
	_board.queue_redraw()
	show()


func _start() -> void:
	_notes = []
	var t := FALL + 0.5
	for i in NOTES:
		_notes.append({"t": t, "lane": randi() % 4, "state": 0})
		t += 0.25 if randf() < 0.3 else 0.5
	_t = 0.0
	_wrong = 0
	_playing = true
	_btn.text = "Abandonar"


func _process(delta: float) -> void:
	if not visible or not _playing:
		return
	_t += delta
	for i in 4:
		_flash[i] = maxf(_flash[i] - delta * 5.0, 0.0)
	for n in _notes:
		if n.state == 0 and _t > n.t + WINDOW:
			n.state = -1
	_info.text = "%d / %d notas" % [_hits(), NOTES]
	_board.queue_redraw()
	if _t > _notes.back().t + 0.6:
		_finish()


func key(event: InputEventKey) -> void:
	for i in 4:
		if event.keycode in LANE_KEYS[i]:
			_hit(i)


func _hit(lane: int) -> void:
	if not _playing:
		return
	_flash[lane] = 1.0
	for n in _notes:
		if n.lane == lane and n.state == 0 and absf(_t - n.t) <= WINDOW:
			n.state = 1
			Sfx.play("hit", 0.0, PITCHES[lane])
			return
	_wrong += 1   # apretar sin nota descuenta: si no, alcanza con apretar todo el tiempo


func _hits() -> int:
	return _notes.filter(func(n): return n.state == 1).size()


func _finish() -> void:
	_playing = false
	var accuracy := maxf(_hits() - _wrong * 0.5, 0.0) / NOTES
	var mult := Game.finish_serenata(accuracy)
	_info.text = "%d / %d notas%s: %s" % [_hits(), NOTES, " · %d de más" % _wrong if _wrong > 0 else "",
			"¡x%d a todo por %d s!" % [mult, int(Game.powerup_seconds("serenata"))] if mult > 0 else "el público se fue"]
	_btn.text = "Volver"


## Abandonar a mitad de camino cuenta como cero: si no, se podría reintentar hasta que salga.
func close() -> void:
	if _playing:
		_playing = false
		Game.finish_serenata(0.0)
	hide()


func _draw_board() -> void:
	var font := get_theme_default_font()
	for i in 4:
		var x := i * LANE
		_board.draw_rect(Rect2(x + 2, 0, LANE - 4, BOARD.y), Color("261833").lerp(LANE_COLORS[i], 0.06 + 0.25 * _flash[i]))
		_board.draw_rect(Rect2(x + LANE / 2 - 1, 0, 2, BOARD.y), Color(1, 1, 1, 0.12))
		_board.draw_rect(Rect2(x + 10, LINE_Y - 12, LANE - 20, 24), LANE_COLORS[i], false, 3.0)
		_board.draw_string(font, Vector2(x, BOARD.y - 10), LANE_NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, LANE, 20, Color.WHITE)
	for n in _notes:
		if n.state == 1:
			continue
		var y: float = roundf((1.0 - (n.t - _t) / FALL) * LINE_Y)
		if y < 0.0 or y > BOARD.y:
			continue
		var col: Color = LANE_COLORS[n.lane] if n.state == 0 else Color(0.4, 0.4, 0.4, 0.6)
		var r := Rect2(n.lane * LANE + 14, y - 8, LANE - 28, 16)
		_board.draw_rect(r, col)
		_board.draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), col.lightened(0.5))
