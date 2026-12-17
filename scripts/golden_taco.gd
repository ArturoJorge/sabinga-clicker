extends Control
## Tacos dorados: cada tanto aparece uno en un lugar al azar de la pantalla. Si lo
## clickeás antes de que se vaya, da un bono al azar (Game.collect_taco).
## Puede haber varios a la vez (el Taquero invoca más). Tiempos en data.gd.

const Data = preload("res://scripts/data.gd")
const Fx = preload("res://scripts/fx.gd")
const SIZE := 72.0
const MARGIN := 60.0

var _wait := 0.0
var _tacos: Array = []     # {node, age, base}


func _ready() -> void:
	add_to_group("golden_taco")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wait = Game.taco_wait()
	Game.taco_summoned.connect(spawn)


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = Game.taco_wait()
		spawn()
	for t in _tacos.duplicate():
		t.age += delta
		var node: TextureButton = t.node
		if t.age >= Data.TACO_LIFE:
			_remove(t)
			continue
		# flota en px enteros, se balancea y titila los últimos 3 s antes de irse
		node.position = (t.base + Vector2(0, roundf(sin(t.age * 3.0) * 4.0))).round()
		node.rotation = sin(t.age * 2.0) * 0.15
		var fade_in := minf(t.age / 0.3, 1.0)
		var blink := 0.35 if Data.TACO_LIFE - t.age < 3.0 and fmod(t.age, 0.3) < 0.15 else 1.0
		node.modulate.a = fade_in * blink


func spawn() -> void:
	var _taco := TextureButton.new()
	_taco.texture_normal = load(Data.gen("taco").icon)
	_taco.ignore_texture_size = true
	_taco.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_taco.size = Vector2.ONE * SIZE
	_taco.pivot_offset = _taco.size / 2.0
	_taco.material = Fx.gold()
	_taco.focus_mode = Control.FOCUS_NONE
	_taco.tooltip_text = "¡Taco dorado! Clickealo"
	add_child(_taco)
	var room := (size - Vector2.ONE * (SIZE + MARGIN * 2.0)).max(Vector2.ZERO)
	var t := {"node": _taco, "age": 0.0, "base": Vector2(MARGIN, MARGIN) + Vector2(randf() * room.x, randf() * room.y)}
	_taco.position = t.base
	_taco.pressed.connect(_on_pressed.bind(t))
	_tacos.append(t)


func _on_pressed(t: Dictionary) -> void:
	Game.collect_taco()
	Sfx.play("quality")
	_remove(t)


func _remove(t: Dictionary) -> void:
	t.node.queue_free()
	_tacos.erase(t)


func count() -> int:
	return _tacos.size()
