shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, depth_prepass_alpha;

uniform sampler2D albedo_texture : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.44, 0.55, 0.60, 1.0);
uniform float wind_strength : hint_range(0.0, 1.0) = 0.42;
uniform vec2 wind_direction = vec2(-0.7, 0.2);
uniform float sway_scale = 1.0;
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.12;
uniform vec3 watcher_position = vec3(0.0);
uniform float watch_influence : hint_range(0.0, 1.0) = 0.0;
uniform float watch_scale : hint_range(0.0, 1.0) = 1.0;
uniform float max_watch_radians : hint_range(0.0, 1.4) = 1.012291;
uniform float gothic_stretch : hint_range(1.0, 3.0) = 1.0;
uniform vec2 snap_resolution = vec2(480.0, 270.0);

varying float height_factor;
varying vec3 world_position;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.19);
	return fract(p.x * p.y);
}

void vertex() {
	height_factor = clamp(max(VERTEX.y, 0.0) * 0.16, 0.0, 1.0);
	vec2 safe_wind = length(wind_direction) > 0.001 ? normalize(wind_direction) : vec2(-0.7, 0.2);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float phase = TIME * (0.82 + wind_strength * 0.74) + world.x * 0.071 + world.z * 0.047;
	float sway = (sin(phase) * 0.72 + sin(phase * 1.91 + 1.3) * 0.28) * height_factor * sway_scale;
	VERTEX.x += safe_wind.x * sway * (0.035 + wind_strength * 0.115);
	VERTEX.z += safe_wind.y * sway * (0.035 + wind_strength * 0.115);

	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 instance_base = (MODEL_MATRIX * vec4(vec3(0.0), 1.0)).xyz;
	vec3 relative = world - instance_base;
	relative.y *= gothic_stretch;
	relative.xz *= mix(1.0, 0.68, smoothstep(1.0, 3.0, gothic_stretch));
	float instance_seed = fract(sin(dot(instance_base.xz, vec2(12.9898, 78.233))) * 43758.5453);
	vec2 toward_watcher = watcher_position.xz - instance_base.xz;
	vec2 flat_direction = length(toward_watcher) > 0.001 ? normalize(toward_watcher) : vec2(0.0, -1.0);
	vec3 bend_direction = vec3(flat_direction.x, 0.0, flat_direction.y);
	vec3 bend_axis = normalize(cross(vec3(0.0, 1.0, 0.0), bend_direction));
	float crooked_stage = smoothstep(0.05, 0.54, height_factor) * 0.62 + smoothstep(0.50, 1.0, height_factor) * 0.38;
	float bend_angle = max_watch_radians * watch_influence * watch_scale * crooked_stage;
	vec3 bent_relative = relative * cos(bend_angle) + cross(bend_axis, relative) * sin(bend_angle) + bend_axis * dot(bend_axis, relative) * (1.0 - cos(bend_angle));
	vec3 crooked_side = vec3(-flat_direction.y, 0.0, flat_direction.x);
	float crooked_wave = sin(height_factor * 8.2 + instance_seed * 10.0) * 0.42 + sin(height_factor * 17.0 + instance_seed * 4.0) * 0.16;
	bent_relative += crooked_side * crooked_wave * length(relative) * 0.07 * watch_influence * watch_scale * height_factor;
	bent_relative += bend_direction * pow(height_factor, 3.2) * length(relative) * 0.10 * watch_influence * watch_scale;
	vec3 deformed_world = instance_base + bent_relative;
	world_position = deformed_world;
	vec4 clip = PROJECTION_MATRIX * VIEW_MATRIX * vec4(deformed_world, 1.0);
	float safe_w = sign(clip.w) * max(abs(clip.w), 0.0001);
	vec2 ndc = clip.xy / safe_w;
	vec2 snapped = floor(ndc * snap_resolution + 0.5) / snap_resolution;
	clip.xy = mix(ndc, snapped, vertex_snap) * clip.w;
	POSITION = clip;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	float leaf_luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	float bark_noise = hash21(floor(world_position.xz * 0.42) + floor(world_position.y * 0.18));
	vec3 source_shaded = tex.rgb * tint.rgb;
	vec3 gothic_palette = mix(vec3(0.018, 0.045, 0.043), vec3(0.16, 0.255, 0.235), smoothstep(0.06, 0.88, leaf_luma));
	gothic_palette *= 0.84 + bark_noise * 0.22;
	vec3 shaded = mix(source_shaded, gothic_palette, 0.76);
	float damp = 0.88 + height_factor * 0.12;
	float claimed = watch_influence * watch_scale;
	shaded = mix(shaded, shaded * vec3(0.42, 0.68, 0.72), claimed * height_factor * 0.48);
	float vein = pow(max(0.0, sin(world_position.x * 0.37 + world_position.y * 1.9 + world_position.z * 0.23)), 20.0);
	shaded += vec3(0.01, 0.16, 0.19) * vein * claimed * height_factor;
	ALBEDO = floor(shaded * damp * 31.0 + 0.5) / 31.0;
	ROUGHNESS = 0.91;
	SPECULAR = 0.12;
	ALPHA = tex.a * tint.a;
	ALPHA_SCISSOR_THRESHOLD = 0.34;
}
