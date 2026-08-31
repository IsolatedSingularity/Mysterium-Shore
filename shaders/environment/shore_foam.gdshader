shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform sampler2D foam_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float opacity : hint_range(0.0, 1.0) = 0.65;
uniform float phase_offset = 0.0;
uniform float wind_strength : hint_range(0.0, 1.0) = 0.45;
uniform vec2 wind_direction = vec2(-0.7, 0.2);

varying float surge;

void vertex() {
	float cycle = sin(TIME * (0.72 + wind_strength * 0.22) + UV.x * 0.19 + phase_offset * 6.28318);
	surge = cycle * 0.5 + 0.5;
	VERTEX.y += cycle * 0.035;
	VERTEX.x += wind_direction.x * cycle * 0.025;
}

void fragment() {
	vec2 flow = vec2(TIME * (0.035 + wind_strength * 0.018), TIME * 0.012);
	float broad = texture(foam_texture, UV * vec2(0.42, 1.8) + flow).a;
	float lace = texture(foam_texture, UV * vec2(0.91, 2.7) - flow * 0.63).a;
	float cross_fade = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.74, UV.y);
	float broken_edge = smoothstep(0.32, 0.72, broad * 0.62 + lace * 0.58 + surge * 0.24);
	ALBEDO = vec3(0.64, 0.77, 0.80);
	EMISSION = vec3(0.10, 0.15, 0.16) * broken_edge;
	ALPHA = broken_edge * cross_fade * opacity * (0.58 + surge * 0.42);
}
