extends Control
## Fondo de la columna de la calavera: una cripta de ladrillos muy oscura (para que
## el texto se lea), con un resplandor rosa detrás de la calavera y brasas que suben.

const PX := 4               # tamaño de un píxel de arte
const BRICK := Vector2i(16, 8)
const DARK := Color("0b0713")
const LIGHT := Color("1f1430")
const GLOW := Color("ff6ad5")
const EMBERS := 18

var skull: Control          # el resplandor la sigue
var _wall: ImageTexture
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	resized.connect(_paint_wall)
	_paint_wall()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## La pared se pinta una sola vez por tamaño, en chico, y se estira x4.
func _paint_wall() -> void:
	var w := ceili(size.x / PX)
	var h := ceili(size.y / PX)
	if w < 1 or h < 1:
		return
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	for y in h:
		var row := floori(float(y) / BRICK.y)
		for x in w:
			var bx := x + (row % 2) * floori(BRICK.x / 2.0)
			var tone := 0.45 + 0.3 * (hash(Vector2i(floori(float(bx) / BRICK.x), row)) % 5) / 4.0   # cada ladrillo, su tono
			if y % BRICK.y == 0 or bx % BRICK.x == 0:
				tone = 0.1                       # junta
			elif y % BRICK.y == 1:
				tone += 0.2                      # canto iluminado
			# se apaga hacia arriba y abajo, donde va el texto
			tone *= 1.0 - 0.6 * absf(y / float(h) - 0.55) * 2.0
			img.set_pixel(x, y, DARK.lerp(LIGHT, clampf(tone, 0.0, 1.0)))
	_wall = ImageTexture.create_from_image(img)


func _draw() -> void:
	if _wall == null:
		return
	draw_texture_rect(_wall, Rect2(Vector2.ZERO, _wall.get_size() * PX), false)
	var c := skull.get_global_rect().get_center() - global_position
	var pulse := roundf(sin(_t * 1.5) * 2.0) * PX
	for i in 5:
		draw_circle(c, 90.0 + i * 32.0 + pulse, Color(GLOW, 0.022))
	for i in EMBERS:
		var f := fposmod(i * 0.618 + _t * (0.02 + 0.01 * (i % 4)), 1.0)      # 0 abajo, 1 arriba
		var p := Vector2(fposmod(i * 0.377, 1.0) * size.x + sin(_t + i) * 10.0, (1.0 - f) * size.y)
		draw_rect(Rect2((p / PX).floor() * PX, Vector2.ONE * PX), Color(GLOW, 0.35 * sin(f * PI)))
