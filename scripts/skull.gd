extends Control
## La "galleta": la calavera de assets/sabinga-skull.png, con ojos que brillan.

signal clicked(global_pos: Vector2)

const TEX := preload("res://assets/sabinga-skull.png")
## Parte de la imagen con dibujo (el resto es transparente)
const ART := Rect2(25, 37, 66, 74)
## Centro de cada cuenca en px de la imagen y radio de la pupila en px de arte
const EYES := [
	{"pos": Vector2(57.5, 68.5), "r": 1.5},
	{"pos": Vector2(76.0, 68.0), "r": 1.0},
]
const GLOW := Color("ff6ad5")

var level := 0: set = _set_level   # nivel de la calavera (Game.skull_level)
var _eyes := Control.new()         # aparte, para que el shader de la calavera no los pinte
var held := false      # la están manteniendo presionada con el mouse
var _t := 0.0
var _rest_scale := 1.0
var _tween: Tween
var _shake_tween: Tween
## Dónde está la calavera en reposo; la sacudida se suma a esto.
var rest_pos := Vector2.ZERO
var _shake_off := Vector2.ZERO
var _shake_rot := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(260, 260)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	resized.connect(_on_resized)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/skull.gdshader")
	material = mat
	_set_level(level)
	_eyes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eyes.draw.connect(_draw_eyes)
	add_child(_eyes)
	_on_resized()


func _process(delta: float) -> void:
	_t += delta
	position = rest_pos + _shake_off
	rotation = _shake_rot
	_eyes.queue_redraw()


func _set_level(n: int) -> void:
	level = n
	if material:
		material.set_shader_parameter("level", n)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		held = event.pressed
		if held:
			hit(get_global_mouse_position())


## Un golpe del jugador (click o espacio) en ese punto de la pantalla.
func hit(global_pos: Vector2) -> void:
	Sfx.play("hit", 0.08)   # un poco de variación de tono para que no canse
	clicked.emit(global_pos)
	_animate_scale(_rest_scale * 0.9, 0.05)
	_tween.tween_property(self, "scale", Vector2.ONE * _rest_scale, 0.12)
	poke(1.0)


## Sacudida: strength 1.0 = click, menos para los dedos del anillo.
func poke(strength: float) -> void:
	if _shake_tween:
		_shake_tween.kill()
	_shake_off = Vector2.from_angle(randf() * TAU) * 6.0 * strength
	_shake_rot = randf_range(-0.08, 0.08) * strength
	_shake_tween = create_tween().set_parallel().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_shake_tween.tween_property(self, "_shake_off", Vector2.ZERO, 0.25)
	_shake_tween.tween_property(self, "_shake_rot", 0.0, 0.25)


## Radio que cubre todo el dibujo, lo usa el anillo de dedos.
func skull_radius() -> float:
	return maxf(ART.size.x, ART.size.y) * _scale() / 2.0


func _on_hover(inside: bool) -> void:
	_rest_scale = 1.05 if inside else 1.0
	_animate_scale(_rest_scale, 0.1)


func _on_resized() -> void:
	pivot_offset = size / 2.0
	queue_redraw()


func _animate_scale(target: float, time: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE * target, time)


## Escala entera (píxeles de arte del mismo tamaño) que entra en el control.
func _scale() -> float:
	return maxf(1.0, floorf(minf(size.x / ART.size.x, size.y / ART.size.y)))


func _draw() -> void:
	var k := _scale()
	var origin := ((size - ART.size * k) / 2.0).round()
	draw_texture_rect_region(TEX, Rect2(origin, ART.size * k), ART)


## Ojos: un brillo rosa que late en pasos enteros de píxel de arte.
func _draw_eyes() -> void:
	var k := _scale()
	var origin := ((size - ART.size * k) / 2.0).round()
	var beat := int(_t * 3.0) % 4          # 0..3: crece y se achica
	var grow := 1.0 if beat == 1 or beat == 2 else 0.0
	for eye in EYES:
		var c: Vector2 = origin + (eye.pos - ART.position) * k
		var r: float = eye.r + grow
		_eyes.draw_rect(Rect2(c - Vector2.ONE * (r + 1.0) * k, Vector2.ONE * (2.0 * r + 2.0) * k), Color(GLOW, 0.3))
		_eyes.draw_rect(Rect2(c - Vector2.ONE * r * k, Vector2.ONE * 2.0 * r * k), GLOW.lerp(Color.WHITE, 0.2 * grow))
		_eyes.draw_rect(Rect2(c - Vector2(r, r) * k, Vector2.ONE * k), Color.WHITE)   # brillito
