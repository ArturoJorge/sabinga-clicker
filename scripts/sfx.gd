extends Node
## Sonidos y música (autoload "Sfx"). Todos los botones del juego suenan solos al
## apretarlos: se conectan cuando entran al árbol de nodos.

const SOUNDS := {
	"click": preload("res://assets/sounds/click.mp3"),
	"hit": preload("res://assets/sounds/hitskull.wav"),
	"quality": preload("res://assets/sounds/newquality.wav"),
}
const MUSIC := preload("res://assets/sounds/music.mp3")
const MUSIC_DB := -12.0
const SETTINGS_PATH := "user://settings.cfg"
## Buses de volumen que se pueden regular desde Opciones (0 = mudo, 1 = normal).
const BUSES := ["Music", "SFX"]

var _players := {}


func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)   # si no existe, quedan los valores por defecto
	for bus in BUSES:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
		set_volume(bus, cfg.get_value("volume", bus, 1.0), false)
	for id in SOUNDS:
		var p := AudioStreamPlayer.new()
		p.stream = SOUNDS[id]
		p.bus = "SFX"
		p.max_polyphony = 8          # clicks rápidos se superponen en vez de cortarse
		add_child(p)
		_players[id] = p
	var music := AudioStreamPlayer.new()
	var stream: AudioStreamMP3 = MUSIC.duplicate()
	stream.loop = true
	music.stream = stream
	music.volume_db = MUSIC_DB
	music.bus = "Music"
	add_child(music)
	music.play()
	get_tree().node_added.connect(_on_node_added)


func volume(bus: String) -> float:
	var i := AudioServer.get_bus_index(bus)
	return 0.0 if AudioServer.is_bus_mute(i) else db_to_linear(AudioServer.get_bus_volume_db(i))


func set_volume(bus: String, linear: float, save := true) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(i, linear <= 0.0)
	if save:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("volume", bus, linear)
		cfg.save(SETTINGS_PATH)


func play(id: String, pitch_jitter := 0.0, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _players[id]
	p.pitch_scale = pitch + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		n.pressed.connect(play.bind("click"))
