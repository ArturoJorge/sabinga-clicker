extends Control
## Anillo de dedos esqueleto alrededor de la calavera: uno por cada "dedo"
## comprado (hasta MAX). Cada uno la "clickea" cada tanto. Es solo visual:
## la mecánica del dedo (+click) vive en Game. Cada dedo lleva el contorno
## del color de su calidad.

const Data = preload("res://scripts/data.gd")
const Fx = preload("res://scripts/fx.gd")
const PER_RING := 30
const MAX := 60
const FINGER_PX := 32.0
const GAP := 26.0
const PUSH := 6.0
const POKE_EVERY := 0.1    # la calavera se sacude como mucho cada 0.1 s

var skull: Control
var _tex: Texture2D = load(Data.gen("dedo").icon)
var _t := 0.0
var _fingers: Array[TextureRect] = []
var _last_beat := PackedInt32Array()
var _last_poke := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.units_bought.connect(func(_b: Array) -> void: rebuild())
	Game.unit_upgraded.connect(func(_u: Dictionary) -> void: rebuild())
	Game.reborn.connect(func(_n: int) -> void: rebuild())
	rebuild()


## Un TextureRect por dedo, en orden de compra, con el contorno de su calidad.
func rebuild() -> void:
	for r in _fingers:
		r.queue_free()
	_fingers.clear()
	for u in Game.units:
		if u.gen != "dedo":
			continue
		if _fingers.size() >= MAX:
			break
		var r := TextureRect.new()
		r.texture = _tex
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.size = Vector2.ONE * FINGER_PX
		r.pivot_offset = r.size / 2.0
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.material = Fx.outline_for(u.mod, u.get("metal", 0))
		r.set_meta("unit", u)
		add_child(r)
		_fingers.append(r)
	_last_beat.resize(_fingers.size())


func _process(delta: float) -> void:
	_t += delta
	if skull == null:
		return
	var n := _fingers.size()
	var center: Vector2 = skull.rest_pos + skull.size / 2.0
	var base: float = skull.skull_radius() + 18.0
	for i in n:
		var beat := int(floor(_t + _phase(i)))
		if beat != _last_beat[i]:
			_last_beat[i] = beat
			if _t - _last_poke >= POKE_EVERY:
				_last_poke = _t
				skull.poke(0.3)
		var ring := floori(float(i) / PER_RING)
		var in_ring := mini(n - ring * PER_RING, PER_RING)
		var dir := Vector2.from_angle(TAU * (i % PER_RING) / in_ring + ring * 0.1 - PI / 2.0)
		# empujón en un paso entero (sin sub-px): el primer 12 % de cada ciclo
		var push := PUSH if fposmod(_t + _phase(i), 1.0) < 0.12 else 0.0
		var r := _fingers[i]
		r.position = (center + dir * (base + ring * GAP - push) - r.size / 2.0).round()
		r.rotation = (-dir).angle() + PI / 2.0


func fingers() -> Array:
	return _fingers


## Fase propia de cada dedo, para que no empujen todos a la vez.
func _phase(i: int) -> float:
	return fposmod(i * 0.37, 1.0)
