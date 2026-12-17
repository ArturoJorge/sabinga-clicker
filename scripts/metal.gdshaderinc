// Los metales del juego: 1 bronce, 2 plata, 3 oro, 4 diamante, 5 cósmico. Los usan la calavera
// (skull.gdshader) y los íconos de productores y mejoras globales (outline.gdshader).

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Destellos en cruz: uno por celda, cada uno aparece a su tiempo.
float sparkle(vec2 px, float cell, float rarity) {
	vec2 id = floor(px / cell);
	float h = hash(id);
	if (h > rarity) {
		return 0.0;
	}
	vec2 center = floor(vec2(hash(id + 3.0), hash(id + 7.0)) * (cell - 4.0)) + 2.0;
	vec2 d = abs(px - id * cell - center);
	float beat = sin(TIME * 2.5 + h * 300.0);
	float arm = beat > 0.85 ? 2.0 : (beat > 0.5 ? 1.0 : (beat > 0.2 ? 0.0 : -1.0));
	return (min(d.x, d.y) < 0.5 && max(d.x, d.y) <= arm) ? 1.0 : 0.0;
}

// Reflejo en diagonal que cruza cada tanto.
float shine(vec2 q, float speed, float band, float delay) {
	return 1.0 - step(band, abs(q.x + q.y * 0.6 - fract(TIME * speed + delay) * 3.4 + 0.5));
}

// px = píxel de arte; big = lo mismo en la escala de la calavera (para el dibujo de las facetas y la
// nebulosa); q = lugar en el dibujo (0 a 1); shade = luz propia del dibujo original (0 a 1).
vec3 metal(int kind, vec2 px, vec2 big, vec2 q, float shade) {
	// volumen: luz desde arriba a la izquierda, en escalones con tramado
	float dither = mod(px.x + px.y, 2.0) * 0.5 - 0.25;
	float lit = 1.05 - distance(q, vec2(0.33, 0.22)) * 0.95;
	lit = clamp(floor(lit * 6.0 + 0.5 + dither) / 6.0, 0.0, 1.0);
	lit *= shade;

	vec3 dark = vec3(0.30, 0.12, 0.06);      // bronce
	vec3 mid = vec3(0.72, 0.40, 0.20);
	vec3 light = vec3(1.0, 0.76, 0.50);
	if (kind == 2) {
		dark = vec3(0.24, 0.29, 0.40); mid = vec3(0.60, 0.68, 0.80); light = vec3(0.97, 0.99, 1.0);
	} else if (kind == 3) {
		dark = vec3(0.48, 0.22, 0.02); mid = vec3(0.96, 0.66, 0.10); light = vec3(1.0, 0.95, 0.58);
	} else if (kind == 4) {
		// facetas: rombos con distinto brillo
		float facet = hash(floor(vec2(big.x + big.y, big.x - big.y) / 13.0));
		lit = clamp(lit + (facet - 0.5) * 0.5, 0.0, 1.0);
		dark = vec3(0.08, 0.38, 0.62); mid = vec3(0.36, 0.82, 0.95); light = vec3(0.92, 1.0, 1.0);
	} else if (kind == 5) {
		// nebulosa que se mueve por dentro
		float n = sin(big.x * 0.13 + TIME * 0.6) + sin(big.y * 0.16 - TIME * 0.45) + sin((big.x + big.y) * 0.09 + TIME * 0.3);
		n = floor(n * 1.5 + dither * 2.0 + 0.5) / 4.5;
		dark = vec3(0.13, 0.05, 0.32);
		mid = mix(vec3(0.30, 0.22, 0.85), vec3(0.85, 0.25, 0.80), clamp(n + 0.5, 0.0, 1.0));
		light = mix(vec3(0.45, 0.85, 1.0), vec3(1.0, 0.70, 0.95), clamp(n + 0.5, 0.0, 1.0));
	}
	vec3 g = lit < 0.5 ? mix(dark, mid, lit * 2.0) : mix(mid, light, lit * 2.0 - 1.0);
	if (kind >= 2) {
		g = mix(g, vec3(1.0), 0.55 * shine(q, 0.16, 0.07, 0.0));
	}
	if (kind == 4) {
		g = mix(g, vec3(1.0), 0.45 * shine(q, 0.16, 0.025, 0.95));
	}
	if (kind >= 3) {
		g = mix(g, vec3(1.0), sparkle(px, kind == 5 ? 9.0 : 13.0, kind == 5 ? 0.8 : 0.55));
	}
	return g;
}
