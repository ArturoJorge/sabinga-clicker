extends Control
## Fondo de espacio para el árbol de renacer: degradé oscuro, nebulosas y
## estrellas en px enteros que titilan en pasos y se corren despacio.

const STARS := 260
const DRIFT := 3.0          # px por segundo hacia la izquierda
const TOP := Color("05030d")
const BOTTOM := Color("140a2e")
const NEBULAS := [         # (x, y, radio) en fracciones de la pantalla, color
	[Vector3(0.18, 0.30, 0.30), Color("6a2a8a")],
	[Vector3(0.80, 0.65, 0.34), Color("1e3a8a")],
	[Vector3(0.55, 0.15, 0.20), Color("8a2a6a")],
]

var _stars: Array = []      # [fx, fy, tamaño px, fase, brillo base]
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in STARS:
		var big := rng.randf() < 0.06
		_stars.append([rng.randf(), rng.randf(), 2 if big else 1, rng.randf() * TAU, rng.randf_range(0.35, 1.0)])


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		queue_redraw()


func _draw() -> void:
	var s := size
	const BANDS := 24         # degradé en franjas (pixel art, sin interpolar)
	for i in BANDS:
		draw_rect(Rect2(0, s.y * i / BANDS, s.x, s.y / BANDS + 1), TOP.lerp(BOTTOM, float(i) / (BANDS - 1)))
	for n in NEBULAS:
		var c := Vector2(n[0].x, n[0].y) * s
		var r: float = n[0].z * minf(s.x, s.y)
		for k in 14:   # muchos anillos tenues: una nube suave en escalones finos
			draw_circle(c, r * (1.0 - k * 0.065), Color(n[1], 0.025))
	var shift := floorf(_t * DRIFT)
	for st in _stars:
		var px: int = st[2]
		var p := Vector2(fposmod(st[0] * s.x - shift * px, s.x), st[1] * s.y).floor()   # las grandes (cerca) se mueven más
		var tw: float = 1.0 if sin(_t * 1.5 + st[3]) > 0.6 else st[4]                        # titila en dos pasos
		var col := Color(1, 1, 1, tw)
		draw_rect(Rect2(p, Vector2(px, px)), col)
		if px == 2 and tw == 1.0:   # destello en cruz en las grandes cuando brillan
			draw_rect(Rect2(p + Vector2(-2, 0.5), Vector2(6, 1)), Color(col, 0.6))
			draw_rect(Rect2(p + Vector2(0.5, -2), Vector2(1, 6)), Color(col, 0.6))
