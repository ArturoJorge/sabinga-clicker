extends Control
## El Ovni: cada tanto cruza la pantalla llevándose una de tus unidades. Si lo clickeás
## antes de que se vaya, la devuelve con mejor calidad; si no, vuelve como estaba.

const Data = preload("res://scripts/data.gd")
const Fx = preload("res://scripts/fx.gd")
const SIZE := 96.0
const CARGO := 44.0

var paused := false        # con otra pantalla abierta no aparece ni se le acaba el tiempo
var _wait := 0.0
var _age := -1.0           # < 0: no está
var _unit: Dictionary
var _ship: TextureButton
var _cargo: TextureRect


func _ready() -> void:
	add_to_group("ufo")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wait = randf_range(Data.UFO_EVERY.x, Data.UFO_EVERY.y)
	_cargo = TextureRect.new()
	_cargo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cargo.size = Vector2.ONE * CARGO
	_cargo.pivot_offset = _cargo.size / 2.0
	_cargo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cargo)
	_ship = TextureButton.new()
	_ship.texture_normal = load(Data.gen("ovni").icon)
	_ship.ignore_texture_size = true
	_ship.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_ship.size = Vector2.ONE * SIZE
	_ship.pivot_offset = _ship.size / 2.0
	_ship.focus_mode = Control.FOCUS_NONE
	_ship.button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT
	_ship.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS   # se mueve: cuenta al apretar, no al soltar
	_ship.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ship.pressed.connect(_rescue)
	add_child(_ship)
	_leave()
	Game.reborn.connect(func(_n: int) -> void: _leave())   # la unidad que llevaba ya no existe
	Game.sacrificed.connect(_leave)


func abduct() -> void:
	if _age >= 0.0:
		return
	_unit = Game.pick_abducted()
	if _unit.is_empty():
		return
	_age = 0.0
	_cargo.texture = load(Data.gen(_unit.gen).icon)
	_cargo.material = Fx.outline_for(_unit.mod, _unit.get("metal", 0))
	_ship.visible = true
	_cargo.visible = true


func _process(delta: float) -> void:
	if paused:
		return
	if _age < 0.0:
		if Game.count_of("ovni") > 0:
			_wait -= delta
			if _wait <= 0.0:
				_wait = randf_range(Data.UFO_EVERY.x, Data.UFO_EVERY.y)
				abduct()
		return
	_age += delta
	var f := _age / Data.UFO_LIFE
	if f >= 1.0:
		_leave()
		return
	# cruza de izquierda a derecha haciendo eses, con frenadas
	var x := lerpf(-SIZE, size.x, f + 0.06 * sin(f * TAU * 2.0))
	var y := size.y * 0.35 + sin(_age * 2.1) * size.y * 0.2 + sin(_age * 5.0) * 14.0
	_ship.position = Vector2(x, y).round()
	_ship.rotation = sin(_age * 3.0) * 0.15
	_cargo.position = _ship.position + Vector2((SIZE - CARGO) / 2.0, SIZE + 18.0 + roundf(sin(_age * 4.0) * 6.0))
	_cargo.rotation = _age * 1.5
	queue_redraw()


func _draw() -> void:
	if _age < 0.0:
		return
	var top := _ship.position + Vector2(SIZE / 2.0, SIZE * 0.7)
	draw_colored_polygon(PackedVector2Array([top + Vector2(-14, 0), top + Vector2(14, 0), top + Vector2(48, 110), top + Vector2(-48, 110)]),
			Color(0.54, 0.95, 0.63, 0.35 + 0.1 * sin(_age * 12.0)))


func _rescue() -> void:
	var unit := _unit
	_leave()
	Game.upgrade_unit(unit)
	Sfx.play("quality")


func _leave() -> void:
	_age = -1.0
	_ship.visible = false
	_cargo.visible = false
	queue_redraw()
