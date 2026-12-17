extends BaseButton
## Un nodo del árbol de renacer: una estrella que flota alrededor de su lugar, titila
## y crece cuando le pasás el cursor. El color lo pone el árbol según su estado.

const DRIFT := Vector2(4.0, 3.0)

var r := 26.0               # radio del centro; más grande en las estrellas del final de cada rama
var home := Vector2.ZERO    # centro en reposo, en px del tablero
var color := Color.WHITE: set = _set_color
var owned := false
var icon: Texture2D
var _t := 0.0
var _phase := 0.0
var _hover := 0.0           # 0 a 1
var _flash := 0.0


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	size = Vector2.ONE * r * 2.9   # los rayos se salen un poco
	pivot_offset = size / 2.0
	_phase = fposmod(home.x * 0.037 + home.y * 0.071, TAU)


func _set_color(c: Color) -> void:
	color = c
	queue_redraw()


func center() -> Vector2:
	return position + size / 2.0


## Destello al comprarlo.
func burst() -> void:
	_flash = 1.0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	_hover = move_toward(_hover, 1.0 if is_hovered() else 0.0, delta * 6.0)
	_flash = move_toward(_flash, 0.0, delta * 1.5)
	var ease_h := ease(_hover, 0.4)
	position = home - size / 2.0 + Vector2(sin(_t * 0.7 + _phase), cos(_t * 0.9 + _phase * 1.7)) * DRIFT
	scale = Vector2.ONE * (1.0 + 0.28 * ease_h + 0.5 * _flash)
	rotation = sin(_t * 7.0) * 0.12 * ease_h + _flash * TAU * 0.25
	z_index = 1 if _hover > 0.0 else 0
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var tw := 0.5 + 0.5 * sin(_t * 1.8 + _phase * 3.0)     # titileo propio de cada estrella
	var glow := 0.05 + 0.03 * tw + 0.06 * _hover + 0.2 * _flash + (0.03 if owned else 0.0)
	for i in 5:
		draw_circle(c, r + 4.0 + i * 5.0, Color(color, glow))
	# rayos: cuatro largos y cuatro cortos en diagonal
	for i in 8:
		var dir := Vector2.from_angle(TAU * i / 8.0)
		var reach := (r + 15.0 + 5.0 * tw + 6.0 * _hover) if i % 2 == 0 else r + 8.0 + 4.0 * _hover
		var side := dir.orthogonal() * (5.0 if i % 2 == 0 else 2.0)
		draw_colored_polygon(PackedVector2Array([c + dir * (r - 3.0) + side, c + dir * reach, c + dir * (r - 3.0) - side]), color.lightened(0.25))
	draw_circle(c, r, color.darkened(0.55 if owned else 0.8))
	draw_arc(c, r, 0.0, TAU, 40, color.lightened(0.15 + 0.4 * _hover), 3.0, true)
	# cada píxel de arte mide un número entero de px en pantalla, con cualquier zoom del tablero
	var zoom: float = get_parent().scale.x
	var art := icon.get_size() * maxf(roundf(2.0 * zoom + 0.15), 1.0) / zoom
	draw_texture_rect(icon, Rect2(c - art / 2.0, art), false, Color.WHITE if owned else Color(1, 1, 1, 0.8))
