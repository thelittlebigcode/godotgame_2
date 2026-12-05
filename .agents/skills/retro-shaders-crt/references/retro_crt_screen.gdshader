shader_type canvas_item;

// Shader de monitor CRT retro de los 80 para Godot 4
// Incluye curvatura de tubo, scanlines, aberración cromática, viñeta y micro-parpadeo.

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

group_uniforms Curvatura_Tubo;
uniform float curvature : hint_range(0.0, 0.15) = 0.03;
uniform float vignette_opacity : hint_range(0.0, 1.0) = 0.35;

group_uniforms Scanlines_Lineas;
uniform float scanline_count : hint_range(50.0, 480.0) = 224.0;
uniform float scanline_intensity : hint_range(0.0, 1.0) = 0.22;

group_uniforms Aberracion_Cromatica;
uniform float chromatic_aberration : hint_range(0.0, 0.01) = 0.002;

group_uniforms Parpadeo_60Hz;
uniform float flicker_strength : hint_range(0.0, 0.05) = 0.015;

vec2 curve_uv(vec2 uv) {
    uv = uv * 2.0 - 1.0;
    vec2 offset = abs(uv.yx) / vec2(6.0, 4.0);
    uv = uv + uv * offset * offset * (curvature * 10.0);
    uv = uv * 0.5 + 0.5;
    return uv;
}

void fragment() {
    vec2 uv = curve_uv(SCREEN_UV);

    // Bordes negros fuera del tubo curvo
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
        COLOR = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    // 1. Aberración cromática (desplazamiento RGB en bordes)
    vec2 ca_offset = vec2(chromatic_aberration * (uv.x - 0.5), 0.0);
    float r = texture(screen_texture, uv + ca_offset).r;
    float g = texture(screen_texture, uv).g;
    float b = texture(screen_texture, uv - ca_offset).b;
    vec3 col = vec3(r, g, b);

    // 2. Scanlines horizontales
    float scanline = sin(uv.y * scanline_count * 3.14159265 * 2.0);
    scanline = (scanline + 1.0) * 0.5;
    col -= col * (scanline * scanline_intensity);

    // 3. Micro-parpadeo de 60Hz
    float flicker = sin(TIME * 60.0) * flicker_strength;
    col += flicker;

    // 4. Viñeta en las esquinas
    float vig = uv.x * (1.0 - uv.x) * uv.y * (1.0 - uv.y) * 16.0;
    vig = clamp(pow(vig, 0.25), 0.0, 1.0);
    col = mix(col * vig, col, 1.0 - vignette_opacity);

    COLOR = vec4(col, 1.0);
}
