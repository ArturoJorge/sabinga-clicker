extends "res://scripts/minigame.gd"
## Torre de panqueques: caen del cielo y hay que agarrarlos con el plato (mouse, flechas o A D).
## Cada uno queda en la torre, que al crecer deja menos tiempo para llegar al siguiente.

const SECONDS := 30.0
const EVERY := 0.9              # segundos entre panqueques
const FALL := Vector2(210, 330) # px por segundo al empezar y al terminar
const BOARD := Vector2(480, 420)
const PLATE_Y := 396.0
const KEY_SPEED := 560.0
const CAKE := Vector2(72, 16)
const LAYER := 8.0              # lo que sube la torre con cada uno
const REACH := 50.0             # margen para agarrarlo, a cada lado del plato
const MAX_STEP := 260.0         # lo más lejos que cae uno del anterior: siempre se llega

var _falling: Array = []        # Vector2: centro de cada panqueque
var _tower: Array = []          # corrimiento de cada uno respecto del plato
var _x := BOARD.x / 2.0
var _last_x := BOARD.x / 2.0
var _t := 0.0
var _next := 0.0
var _playing := false
var _board: Control
var _info: Label
var _btn: Button


func _ready() -> void:
	build("Lluvia de panqueques", Color("f2b25c"))
	_info = label("", 16, MUTED)
	_board = Control.new()
	_board.custom_minimum_size = BOARD
	_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.clip_contents = true
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_draw_board)
	box.add_child(_board)
	_btn = button("", func() -> void: close() if _playing or not Game.minigame_ready("pancakes") else _start())


func open() -> void:
	_playing = false
	_reset()
	_info.text = "Agarrá los panqueques con el plato: mouse, flechas o A D"
	_btn.text = "Empezar"
	show()


func _reset() -> void:
	_falling = []
	_tower = []
	_t = 0.0
	_next = 0.0
	_x = BOARD.x / 2.0
	_last_x = _x
	_board.queue_redraw()


func _start() -> void:
	_reset()
	_playing = true
	_btn.text = "Terminar"


func _input(event: InputEvent) -> void:
	if _playing and event is InputEventMouseMotion:
		_x = _board.get_local_mouse_position().x


func _process(delta: float) -> void:
	if not visible or not _playing:
		return
	_t += delta
	var dir := int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	_x = clampf(_x + dir * KEY_SPEED * delta, CAKE.x / 2.0, BOARD.x - CAKE.x / 2.0)
	if _t < SECONDS and _t >= _next:
		_next += EVERY
		_last_x = clampf(_last_x + randf_range(-MAX_STEP, MAX_STEP), CAKE.x / 2.0, BOARD.x - CAKE.x / 2.0)
		_falling.append(Vector2(_last_x, -CAKE.y))
	var speed := lerpf(FALL.x, FALL.y, minf(_t / SECONDS, 1.0))
	var keep := []
	for p in _falling:
		var before: float = p.y
		p.y += speed * delta
		var top := _top()
		if before < top and p.y >= top and absf(p.x - _x) <= REACH:
			_tower.append(clampf(p.x - _x, -14.0, 14.0))
			Sfx.play("hit", 0.0, minf(0.8 + 0.03 * _tower.size(), 1.8))
		elif p.y < BOARD.y + CAKE.y:
			keep.append(p)
	_falling = keep
	_info.text = "%d panqueques  ·  x%s  ·  %d s" % [_tower.size(), Data.fmt(1.0 + Data.PANCAKE_BONUS * _tower.size()), ceili(maxf(SECONDS - _t, 0.0))]
	_board.queue_redraw()
	if _t >= SECONDS and _falling.is_empty():
		_finish()


## Altura donde se apoya el próximo panqueque.
func _top() -> float:
	return PLATE_Y - CAKE.y / 2.0 - LAYER * _tower.size()


func _finish() -> void:
	_playing = false
	var mult := Game.finish_pancakes(_tower.size())
	_info.text = "Torre de %d: ¡x%s a todo por %d s!" % [_tower.size(), Data.fmt(mult), int(Game.powerup_seconds("torre"))] if mult > 1.0 else "Ni un panqueque: hoy no hay desayuno"
	_btn.text = "Volver"


## Irse antes cobra la torre como está (y ya hay que esperar para la próxima).
func close() -> void:
	if _playing:
		_finish()
	hide()


func _draw_board() -> void:
	_board.draw_rect(Rect2(Vector2.ZERO, BOARD), Color("2b1b3d"))
	for i in 6:   # cielo en franjas
		_board.draw_rect(Rect2(0, BOARD.y * i / 6.0, BOARD.x, BOARD.y / 6.0), Color("5a3b6e").lerp(Color("ffb37a"), i / 6.0) * Color(1, 1, 1, 0.35))
	var x := roundf(_x)
	_board.draw_rect(Rect2(x - 48, PLATE_Y, 96, 4), Color("f4f0ff"))
	_board.draw_rect(Rect2(x - 36, PLATE_Y + 4, 72, 4), Color("b9add0"))
	for i in _tower.size():
		_draw_cake(Vector2(x + roundf(_tower[i]), PLATE_Y - CAKE.y / 2.0 - LAYER * i), i == _tower.size() - 1)
	for p in _falling:
		_draw_cake(p.round(), true)


## Un panqueque en píxeles de 4: borde oscuro, masa y, si se ve de arriba, dulce de leche.
func _draw_cake(c: Vector2, topped: bool) -> void:
	var o := c - CAKE / 2.0
	_board.draw_rect(Rect2(o + Vector2(4, 0), CAKE - Vector2(8, 0)), Color("5c2c12"))
	_board.draw_rect(Rect2(o + Vector2(0, 4), CAKE - Vector2(0, 8)), Color("5c2c12"))
	_board.draw_rect(Rect2(o + Vector2(4, 4), CAKE - Vector2(8, 8)), Color("f2b25c"))
	_board.draw_rect(Rect2(o + Vector2(4, 8), Vector2(CAKE.x - 8, 4)), Color("c97a35"))
	if topped:
		_board.draw_rect(Rect2(o + Vector2(16, 0), Vector2(36, 4)), Color("a34f1c"))
		_board.draw_rect(Rect2(o + Vector2(24, 4), Vector2(8, 4)), Color("a34f1c"))
