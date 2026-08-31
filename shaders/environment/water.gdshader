shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 deep_color : source_color = vec3(0.006, 0.026, 0.046);
uniform vec3 mid_color : source_color = vec3(0.028, 0.102, 0.142);
uniform vec3 foam_tint : source_color = vec3(0.72, 0.84, 0.87);
uniform sampler2D foam_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float wave_amplitude = 0.34;
uniform float shore_foam_strength : hint_range(0.0, 1.0) = 1.0;
uniform float foam_strength : hint_range(0.0, 1.0) = 1.0;
uniform float wind_strength : hint_range(0.0, 1.0) = 0.45;
uniform float storm_factor : hint_range(0.0, 1.0) = 0.45;
uniform vec2 wind_direction = vec2(-0.7, 0.2);

varying vec3 world_position;
varying float wave_crest;
varying float shore_factor;

void vertex() {
	vec3 world_orig = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 safe_wind = length(wind_direction) > 0.001 ? normalize(wind_direction) : vec2(-0.7, 0.2);
	float main_phase = world_orig.z * 0.105 + world_orig.x * 0.052 - TIME * 0.54;
	float cross_phase = world_orig.x * 0.23 - world_orig.z * 0.15 - TIME * 0.73;
	float wind_phase = dot(world_orig.xz, safe_wind) * 0.19 - TIME * (0.42 + wind_strength * 0.38);
	float chop_phase = world_orig.x * 0.47 + world_orig.z * 0.31 - TIME * 1.08;
	float swell = sin(main_phase) * 0.34;
	swell += sin(cross_phase) * 0.17;
	swell += sin(wind_phase) * 0.16 * wind_strength;
	swell += sin(chop_phase) * 0.055 * storm_factor;
	shore_factor = smoothstep(-38.0, -9.0, world_orig.x) * shore_foam_strength;
	float shore_roll = sin(world_orig.x * 0.39 + world_orig.z * 0.045 + TIME * 1.18) * 0.18 * shore_factor;
	float displacement = (swell + shore_roll) * wave_amplitude;
	VERTEX.y += displacement;

	float dx = cos(main_phase) * 0.34 * 0.052 + cos(cross_phase) * 0.17 * 0.23;
	dx += cos(wind_phase) * 0.16 * wind_strength * safe_wind.x * 0.19;
	dx += cos(chop_phase) * 0.055 * storm_factor * 0.47;
	float dz = cos(main_phase) * 0.34 * 0.105 - cos(cross_phase) * 0.17 * 0.15;
	dz += cos(wind_phase) * 0.16 * wind_strength * safe_wind.y * 0.19;
	dz += cos(chop_phase) * 0.055 * storm_factor * 0.31;
	NORMAL = normalize(vec3(-dx * wave_amplitude, 1.0, -dz * wave_amplitude));
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wave_crest = clamp(displacement / max(wave_amplitude, 0.001), -1.0, 1.0);
}

void fragment() {
	vec2 flow_a = vec2(TIME * 0.027, TIME * 0.014);
	vec2 flow_b = vec2(-TIME * 0.019, TIME * 0.033);
	float foam_a = texture(foam_texture, world_position.xz * 0.105 + flow_a).a;
	float foam_b = texture(foam_texture, world_position.xz * 0.177 + flow_b).a;
	float foam_pattern = foam_a * 0.58 + foam_b * 0.42;
	float crest_threshold = mix(0.72, 0.47, wind_strength * 0.7 + storm_factor * 0.3);
	float crest_foam = smoothstep(crest_threshold, 0.94, wave_crest) * smoothstep(0.34, 0.76, foam_pattern);
	float wash_phase = sin(world_position.x * 0.47 + world_position.z * 0.06 + TIME * 1.22) * 0.5 + 0.5;
	float wash = smoothstep(0.64, 0.91, wash_phase + foam_pattern * 0.22) * shore_factor;
	float total_foam = clamp(crest_foam + wash * 0.72, 0.0, 1.0) * foam_strength;

	float depth_mix = clamp(wave_crest * 0.34 + shore_factor * 0.32 + 0.42, 0.0, 1.0);
	vec3 water_body = mix(deep_color, mid_color, depth_mix);
	vec3 final_color = mix(water_body, foam_tint, total_foam);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.4);
	float broken_glint = 0.45 + 0.55 * sin(world_position.z * 0.48 + world_position.x * 0.16 - TIME * 1.1);
	final_color += vec3(0.055, 0.13, 0.16) * fresnel * broken_glint * (0.34 + storm_factor * 0.24);
	ALBEDO = floor(final_color * 31.0 + 0.5) / 31.0;
	ROUGHNESS = mix(0.18, 0.67, total_foam);
	METALLIC = 0.12;
	SPECULAR = mix(0.74, 0.16, total_foam) + fresnel * 0.26;
}
