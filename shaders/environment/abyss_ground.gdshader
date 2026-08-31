shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 rim_color : source_color = vec3(0.105, 0.165, 0.185);
uniform vec3 depth_color : source_color = vec3(0.008, 0.025, 0.035);
uniform vec3 mineral_color : source_color = vec3(0.035, 0.22, 0.26);
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.16;
uniform vec2 snap_resolution = vec2(480.0, 270.0);

varying vec3 world_position;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 37.19);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x), f.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float safe_w = sign(clip.w) * max(abs(clip.w), 0.0001);
	vec2 ndc = clip.xy / safe_w;
	vec2 snapped = floor(ndc * snap_resolution + 0.5) / snap_resolution;
	clip.xy = mix(ndc, snapped, vertex_snap) * clip.w;
	POSITION = clip;
}

void fragment() {
	vec3 p = world_position;
	float depth = 1.0 - smoothstep(-112.0, -4.0, p.y);
	float macro = value_noise(p.xz * 0.045 + p.y * 0.013);
	float facets = hash21(floor((p.xz + p.y * vec2(0.21, -0.13)) * 0.31));
	float strata_phase = p.y * 0.19 + value_noise(p.xz * 0.075) * 7.0 + sin(p.x * 0.08) * 1.8;
	float strata = pow(1.0 - abs(sin(strata_phase)), 7.0);
	float fracture_a = abs(sin(p.x * 0.21 + p.z * 0.13 + macro * 5.0));
	float fracture_b = abs(sin(p.x * -0.09 + p.z * 0.27 - macro * 4.0));
	float fracture = pow(1.0 - min(fracture_a, fracture_b), 12.0);

	vec3 color = mix(rim_color, depth_color, depth * 0.86);
	color *= mix(0.60, 1.24, macro * 0.65 + facets * 0.35);
	color = mix(color, color * vec3(0.42, 0.59, 0.66), strata * 0.58);
	float mineral = fracture * smoothstep(0.18, 0.92, depth) * (0.35 + facets * 0.65);
	color = mix(color, mineral_color, mineral * 0.46);

	ALBEDO = floor(color * 31.0 + 0.5) / 31.0;
	ROUGHNESS = mix(0.94, 0.68, strata) - mineral * 0.18;
	SPECULAR = 0.10 + mineral * 0.42;
	EMISSION = mineral_color * mineral * 0.10;
}
