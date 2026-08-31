shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec3 fog_color : source_color = vec3(0.25, 0.34, 0.41);
uniform float density : hint_range(0.0, 1.0) = 0.30;
uniform float wind_strength : hint_range(0.0, 1.0) = 0.45;
uniform vec2 wind_direction = vec2(-0.7, 0.2);
uniform float abyss_pull : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x),
		f.y
	);
}

void fragment() {
	vec2 safe_wind = length(wind_direction) > 0.001 ? normalize(wind_direction) : vec2(-0.7, 0.2);
	vec2 drift = safe_wind * TIME * (0.010 + wind_strength * 0.024);
	drift.y += TIME * 0.003 + abyss_pull * sin(TIME * 0.13 + UV.x * 4.0) * 0.08;
	vec2 p = UV * vec2(4.0, 2.0 + abyss_pull * 0.7) + drift;
	float cloud = value_noise(p) * 0.65 + value_noise(p * 2.1 - drift * 0.7) * 0.35;
	cloud = smoothstep(0.24, 0.82, cloud);
	
	// Smooth fading on all four boundaries prevents sharp clipping against sky/geometry
	float edge_y = smoothstep(0.0, 0.28, UV.y) * smoothstep(1.0, 0.62, UV.y);
	float edge_x = smoothstep(0.0, 0.14, UV.x) * smoothstep(1.0, 0.86, UV.x);
	
	ALBEDO = fog_color;
	float descending = mix(1.0, smoothstep(0.95, 0.18, UV.y), abyss_pull * 0.36);
	ALPHA = cloud * edge_y * edge_x * density * descending;
}
