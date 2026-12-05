shader_type canvas_item;

// Shader de monitor CRT retro de los 80 para Godot 4
// Incluye curvatura de tubo, scanlines, aberración cromática, viñeta, micro-parpadeo
// y un parámetro maestro `crt_intensity` (0.0 = Pixel Art Puro, 1.0 = Tubo CRT completo).

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

group_uniforms Control_Maestro;
uniform float crt_intensity : hint_range(0.0, 1.0) = 0.85;

group_uniforms Curvatura_Tubo;
uniform float curvature : hint_range(0.0, 0.15) = 0.025;
uniform float vignette_opacity : hint_range(0.0, 1.0) = 0.32;

group_uniforms Scanlines_Lineas;
uniform float scanline_count : hint_range(50.0, 480.0) = 213.0;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.22;

group_uniforms Aberracion_Cromatica;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.0025;

group_uniforms Parpadeo_60Hz;
uniform float flicker_strength : hint_range(0.0, 0.05) = 0.01;

vec2 curve_uv(vec2 uv, float cur_amount) {
	uv = uv * 2.0 - 1.0;
	vec2 offset = abs(uv.yx) / vec2(6.0, 4.0);
	uv = uv + uv * offset * offset * (cur_amount * 10.0);
	uv = uv * 0.5 + 0.5;
	return uv;
}

void fragment() {
	if (crt_intensity <= 0.001) {
		COLOR = texture(screen_texture, SCREEN_UV);
	} else {
		float eff_curvature = curvature * crt_intensity;
		vec2 uv = curve_uv(SCREEN_UV, eff_curvature);

		// Bordes negros fuera del tubo curvo
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
			COLOR = vec4(0.02, 0.02, 0.03, 1.0);
		} else {
			// 1. Aberración cromática (desplazamiento RGB en bordes)
			float eff_ca = chromatic_aberration * crt_intensity;
			vec2 ca_offset = vec2(eff_ca * (uv.x - 0.5), 0.0);
			float r = texture(screen_texture, uv + ca_offset).r;
			float g = texture(screen_texture, uv).g;
			float b = texture(screen_texture, uv - ca_offset).b;
			vec3 col = vec3(r, g, b);

			// 2. Scanlines horizontales
			float scanline = sin(uv.y * scanline_count * 3.14159265 * 2.0);
			scanline = (scanline + 1.0) * 0.5;
			col -= col * (scanline * scanline_intensity * crt_intensity);

			// 3. Micro-parpadeo de 60Hz
			float flicker = sin(TIME * 60.0) * (flicker_strength * crt_intensity);
			col += flicker;

			// 4. Viñeta en las esquinas
			float vig = uv.x * (1.0 - uv.x) * uv.y * (1.0 - uv.y) * 16.0;
			vig = clamp(pow(vig, 0.25), 0.0, 1.0);
			col = mix(col * vig, col, 1.0 - (vignette_opacity * crt_intensity));

			COLOR = vec4(col, 1.0);
		}
	}
}
