shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float grain_strength : hint_range(0.0, 0.15) = 0.014;
uniform float color_steps = 31.0;
uniform vec3 predawn_tint : source_color = vec3(0.94, 0.99, 1.05);
uniform float abyss_influence : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv * 2.0 - 1.0;
	float edge_pressure = smoothstep(0.18, 1.38, dot(centered, centered));
	uv.x += sin(uv.y * 16.0 + TIME * 0.31) * 0.00075 * abyss_influence * edge_pressure;
	vec3 color = texture(screen_texture, uv).rgb;
	float noise = hash21(FRAGCOORD.xy + vec2(TIME * 37.0, TIME * 19.0)) - 0.5;
	float scanline = sin(FRAGCOORD.y * 3.14159) * 0.006;
	color = floor(color * color_steps + 0.5) / color_steps;
	color = color * predawn_tint + noise * grain_strength - scanline;
	float vignette = smoothstep(1.35, 0.28, dot(centered, centered));
	float pressure_pulse = 0.5 + 0.5 * sin(TIME * 0.43);
	color *= mix(0.76 - abyss_influence * (0.08 + pressure_pulse * 0.025), 1.0, vignette);
	color *= mix(vec3(1.0), vec3(0.82, 0.96, 1.04), abyss_influence * 0.34);
	COLOR = vec4(color, 1.0);
}
