shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 base_color : source_color = vec3(0.18, 0.21, 0.23);
uniform vec3 accent_color : source_color = vec3(0.10, 0.13, 0.15);
uniform float texture_scale = 0.55;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.93;
uniform float wetness_value : hint_range(0.0, 1.0) = 0.0;
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.22;
uniform float wind_sway : hint_range(0.0, 1.0) = 0.0;
uniform float rift_transition_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 snap_resolution = vec2(480.0, 270.0);

varying vec3 world_position;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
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
	
	// Lightweight vertex wind sway for vegetation & branches
	if (wind_sway > 0.0) {
		float sway = sin(TIME * 1.65 + world_position.x * 0.35 + world_position.z * 0.25) * max(VERTEX.y, 0.0) * 0.024 * wind_sway;
		float sway_cross = cos(TIME * 2.1 - world_position.z * 0.3) * max(VERTEX.y, 0.0) * 0.012 * wind_sway;
		VERTEX.x += sway;
		VERTEX.z += sway_cross;
	}
	
	// Retro affine vertex snapping for authentic PS1 look
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float safe_w = sign(clip.w) * max(abs(clip.w), 0.0001);
	vec2 ndc = clip.xy / safe_w;
	vec2 snapped = floor(ndc * snap_resolution + 0.5) / snap_resolution;
	clip.xy = mix(ndc, snapped, vertex_snap) * clip.w;
	POSITION = clip;
}

void fragment() {
	vec2 world_xz = world_position.xz;
	float grain = value_noise(world_xz * max(texture_scale, 0.05));
	float fine_grain = value_noise(world_xz * max(texture_scale * 2.2, 0.10));
	float broad = value_noise(world_xz * max(texture_scale * 0.16, 0.025));
	float strata = 0.5 + 0.5 * sin(world_position.y * 0.42 + broad * 5.0);
	float wear = grain * 0.22 + fine_grain * 0.045 + strata * 0.065;
	vec3 color = mix(base_color, accent_color, wear);
	color *= 0.96 + broad * 0.08;
	color += (fine_grain - 0.5) * 0.004;
	float dampened = 1.0 - wetness_value * 0.22;
	color *= dampened;
	float rift = smoothstep(136.0, 145.0, world_position.z) * rift_transition_strength;
	float rift_depth = 1.0 - smoothstep(-96.0, -6.0, world_position.y);
	float rift_layers = pow(1.0 - abs(sin(world_position.y * 0.21 + broad * 6.0)), 7.0);
	vec3 rift_color = mix(vec3(0.052, 0.082, 0.092), vec3(0.010, 0.024, 0.032), rift_depth);
	rift_color *= mix(0.66, 1.14, grain);
	rift_color = mix(rift_color, rift_color * vec3(0.42, 0.58, 0.64), rift_layers * 0.52);
	color = mix(color, rift_color, rift);
	ALBEDO = floor(color * 31.0 + 0.5) / 31.0;
	ROUGHNESS = mix(mix(roughness_value, 0.34, wetness_value), 0.90, rift);
	SPECULAR = mix(0.18 + wetness_value * 0.36, 0.12, rift);
}
