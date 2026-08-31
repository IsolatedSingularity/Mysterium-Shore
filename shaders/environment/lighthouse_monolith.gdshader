shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 base_color : source_color = vec3(0.24, 0.27, 0.28);
uniform vec3 accent_color : source_color = vec3(0.08, 0.12, 0.14);
uniform vec3 emission_color : source_color = vec3(0.0);
uniform float emission_strength : hint_range(0.0, 4.0) = 0.0;
uniform vec3 tower_base_world = vec3(0.0);
uniform float tower_height = 470880.0;
uniform vec3 watcher_position = vec3(0.0);
uniform float watch_influence : hint_range(0.0, 1.0) = 0.0;
uniform float max_bend_radians : hint_range(0.0, 1.7) = 1.570796;
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.10;
uniform vec2 snap_resolution = vec2(480.0, 270.0);

varying vec3 world_position;
varying float tower_claim;

void vertex() {
	vec3 original_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float normalized_height = clamp((original_world.y - tower_base_world.y) / max(tower_height, 0.001), 0.0, 1.0);
	vec2 toward_watcher = watcher_position.xz - tower_base_world.xz;
	vec2 bend_direction = length(toward_watcher) > 0.001 ? normalize(toward_watcher) : vec2(1.0, 0.0);
	float total_angle = max_bend_radians * watch_influence;
	float arc_radius = tower_height / max(total_angle, 0.0001);
	float local_angle = total_angle * normalized_height;
	float curve_offset = arc_radius * (1.0 - cos(local_angle));
	float curved_height = total_angle > 0.0001 ? arc_radius * sin(local_angle) : normalized_height * tower_height;
	vec2 side_direction = vec2(-bend_direction.y, bend_direction.x);
	float head_tilt = tower_height * 0.14 * watch_influence * pow(normalized_height, 3.0);
	vec3 deformed_world = original_world;
	deformed_world.xz += bend_direction * curve_offset + side_direction * head_tilt;
	deformed_world.y = tower_base_world.y + curved_height;
	world_position = deformed_world;
	tower_claim = normalized_height * watch_influence;

	vec4 clip = PROJECTION_MATRIX * VIEW_MATRIX * vec4(deformed_world, 1.0);
	float safe_w = sign(clip.w) * max(abs(clip.w), 0.0001);
	vec2 ndc = clip.xy / safe_w;
	vec2 snapped = floor(ndc * snap_resolution + 0.5) / snap_resolution;
	clip.xy = mix(ndc, snapped, vertex_snap) * clip.w;
	POSITION = clip;
}

void fragment() {
	float height_fade = smoothstep(0.0, 1.0, clamp((world_position.y - tower_base_world.y) / tower_height, 0.0, 1.0));
	vec3 color = mix(base_color, accent_color, height_fade * 0.22);
	color = mix(color, color * vec3(0.45, 0.66, 0.70), tower_claim * 0.46);

	float view_distance = distance(CAMERA_POSITION_WORLD, world_position);
	float custom_mist = smoothstep(120000.0, 700000.0, view_distance);
	color = mix(color, vec3(0.11, 0.16, 0.18), custom_mist * 0.31);
	ALBEDO = color;
	EMISSION = emission_color * emission_strength * (0.72 + tower_claim * 0.28);
}
