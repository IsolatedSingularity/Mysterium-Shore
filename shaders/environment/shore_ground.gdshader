shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 dry_stone : source_color = vec3(0.24, 0.29, 0.30);
uniform vec3 damp_stone : source_color = vec3(0.055, 0.105, 0.125);
uniform vec3 pale_pebble : source_color = vec3(0.42, 0.46, 0.44);
uniform vec3 rust_pebble : source_color = vec3(0.25, 0.16, 0.12);
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.13;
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

float pebble_field(vec2 p, float scale) {
	vec2 cell = floor(p * scale);
	vec2 local = fract(p * scale) - 0.5;
	vec2 center = vec2(hash21(cell), hash21(cell + 17.31)) - 0.5;
	center *= 0.48;
	float aspect = mix(0.65, 1.45, hash21(cell + 8.7));
	float distance_to_stone = length((local - center) * vec2(aspect, 1.0 / aspect));
	float radius = mix(0.10, 0.30, hash21(cell + 3.9));
	return 1.0 - smoothstep(radius - 0.025, radius + 0.035, distance_to_stone);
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
	vec2 p = world_position.xz;
	float rift_transition = smoothstep(136.0, 145.0, world_position.z);
	float macro = value_noise(p * 0.055);
	float wash_line = sin(p.y * 0.085 + value_noise(p * 0.11) * 4.0) * 0.5 + 0.5;
	float low_beach = 1.0 - smoothstep(-3.8, -0.25, world_position.y);
	float damp = clamp(low_beach * 0.82 + smoothstep(0.48, 0.78, wash_line) * 0.16, 0.0, 1.0);
	vec3 color = mix(dry_stone, damp_stone, damp);
	color *= mix(0.82, 1.10, macro);

	float large_stones = pebble_field(p, 1.35);
	float small_stones = pebble_field(p + vec2(9.1, -4.7), 3.8) * (1.0 - large_stones);
	float stone_choice = hash21(floor(p * 1.35) + 12.4);
	vec3 stone_color = mix(pale_pebble, rust_pebble, smoothstep(0.64, 0.88, stone_choice));
	stone_color *= 0.78 + hash21(floor(p * 4.1)) * 0.34;
	color = mix(color, stone_color, (large_stones * 0.54 + small_stones * 0.18) * (1.0 - rift_transition));

	float shell_fleck = step(0.982, hash21(floor(p * 6.4))) * (1.0 - damp * 0.55);
	color += vec3(0.18, 0.17, 0.14) * shell_fleck * (1.0 - rift_transition);

	float rift_strata = pow(1.0 - abs(sin(world_position.y * 0.22 + value_noise(p * 0.065) * 6.0)), 6.0);
	vec3 rift_rock = mix(vec3(0.045, 0.075, 0.085), vec3(0.012, 0.027, 0.035), 1.0 - smoothstep(-92.0, -8.0, world_position.y));
	rift_rock *= mix(0.68, 1.12, value_noise(p * 0.12));
	rift_rock = mix(rift_rock, rift_rock * vec3(0.48, 0.62, 0.68), rift_strata * 0.48);
	color = mix(color, rift_rock, rift_transition);
	ALBEDO = floor(color * 31.0 + 0.5) / 31.0;
	ROUGHNESS = mix(mix(0.92, 0.42, damp), 0.88, rift_transition);
	SPECULAR = mix(mix(0.12, 0.54, damp) + large_stones * 0.08, 0.12, rift_transition);
}
