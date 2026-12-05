shader_type canvas_item;

// Shader de estática de TV de tubo / "SIN SEÑAL" para transiciones de cambio de canal.

uniform float pixel_size : hint_range(1.0, 8.0) = 2.0;
uniform float intensity : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	// Cuantizar UV para grano pixelado retro
	vec2 grid_uv = floor(UV * vec2(160.0, 100.0) / pixel_size);
	float time_step = floor(TIME * 30.0);

	// Ruido blanco de nieve CRT
	float snow = hash(grid_uv + vec2(time_step * 17.3, time_step * 9.1));

	// Banda horizontal de pérdida de sincronía (rolling bar)
	float bar_pos = fract(TIME * 2.4);
	float bar = smoothstep(0.08, 0.0, abs(UV.y - bar_pos));
	float tear = sin(UV.y * 80.0 + TIME * 40.0) * 0.15;

	float lum = clamp(snow * 0.85 + bar * 0.45 + tear, 0.05, 1.0);
	vec3 col = vec3(lum * 0.92, lum * 0.96, lum); // Ligero tinte azulado/fósforo CRT

	COLOR = vec4(col, intensity);
}
