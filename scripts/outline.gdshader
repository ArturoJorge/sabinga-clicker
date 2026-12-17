shader_type canvas_item;
// Contorno brillante del color de la calidad (modificador), que late.
// width es una fracción del ancho del ícono (igual en íconos de 128 px y de 16 px).

uniform vec4 outline_color : source_color = vec4(1.0);
uniform float width = 0.078;   // 10 texels en un ícono de 128
uniform int metal_level = 0;   // además hace el dibujo de metal (metal.gdshaderinc)
uniform bool gold = false;     // además pinta el dibujo de oro (taco dorado)

#include "res://scripts/metal.gdshaderinc"

// Fuera de la textura cuenta como transparente (si no, el borde se estira y arma un cuadrado).
float alpha_at(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(tex, uv).a;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		vec2 d = vec2(width);
		float a = 0.0;
		a = max(a, alpha_at(TEXTURE, UV + vec2(d.x, 0.0)));
		a = max(a, alpha_at(TEXTURE, UV - vec2(d.x, 0.0)));
		a = max(a, alpha_at(TEXTURE, UV + vec2(0.0, d.y)));
		a = max(a, alpha_at(TEXTURE, UV - vec2(0.0, d.y)));
		a = max(a, alpha_at(TEXTURE, UV + d));
		a = max(a, alpha_at(TEXTURE, UV - d));
		a = max(a, alpha_at(TEXTURE, UV + vec2(d.x, -d.y)));
		a = max(a, alpha_at(TEXTURE, UV + vec2(-d.x, d.y)));
		float pulse = 0.7 + 0.3 * sin(TIME * 4.0);
		COLOR = vec4(mix(outline_color.rgb, vec3(1.0), 0.25 * pulse), step(0.5, a) * pulse * outline_color.a);
	}
	else if (metal_level > 0) {
		// los íconos son de 16x16 píxeles de arte, aunque el png sea más grande
		vec2 px = floor(UV * 16.0);
		float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		vec3 g = metal(metal_level, px, px * 4.0, px / 16.0, mix(0.35, 1.1, smoothstep(0.05, 0.75, l)));
		COLOR.rgb = mix(c.rgb, g, smoothstep(0.02, 0.12, l));
	}
	else if (gold) {
		// oro: el brillo del dibujo elige el tono, y un reflejo en diagonal lo recorre en píxeles de arte
		float l = smoothstep(0.1, 0.9, dot(c.rgb, vec3(0.299, 0.587, 0.114)));
		vec3 g = mix(vec3(0.36, 0.17, 0.02), vec3(0.93, 0.62, 0.08), smoothstep(0.0, 0.5, l));
		g = mix(g, vec3(1.0, 0.93, 0.55), smoothstep(0.5, 1.0, l));
		vec2 px = floor(UV * 16.0) / 16.0;
		float shine = 1.0 - smoothstep(0.0, 0.16, abs(px.x + px.y * 0.6 - fract(TIME * 0.5) * 2.6 + 0.4));
		COLOR.rgb = mix(g, vec3(1.0, 0.98, 0.85), shine * 0.8);
	}
	// si no, COLOR ya trae la textura (Godot 4 la multiplica antes de fragment)
}
