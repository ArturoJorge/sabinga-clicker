shader_type canvas_item;
// Niveles de la calavera (nodos "Calavera de ..." del árbol): 0 hueso, 1 bronce, 2 plata,
// 3 oro, 4 diamante, 5 cósmica. Todo se calcula en píxeles de arte.

uniform int level = 0;
const vec2 ART_POS = vec2(25.0, 37.0);    // igual que ART en skull.gd
const vec2 ART_SIZE = vec2(66.0, 74.0);

#include "res://scripts/metal.gdshaderinc"

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (level > 0 && c.a > 0.5) {
		vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
		vec2 q = (px - ART_POS) / ART_SIZE;
		float ink = smoothstep(0.08, 0.3, dot(c.rgb, vec3(0.299, 0.587, 0.114)));   // el contorno sigue negro
		vec3 g = metal(level, px, px, q, mix(0.6, 1.0, smoothstep(0.5, 0.85, c.r)));
		COLOR.rgb = mix(c.rgb, g, ink);
	}
}
