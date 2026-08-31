shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, depth_prepass_alpha;

uniform sampler2D albedo_texture : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool use_albedo_texture = false;
uniform vec4 source_tint : source_color = vec4(1.0);
uniform float style_strength : hint_range(0.0, 1.0) = 0.58;
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.18;
uniform float abyss_influence : hint_range(0.0, 1.0) = 0.0;
uniform vec2 snap_resolution = vec2(480.0, 270.0);

varying vec3 world_position;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.19);
	return fract(p.x * p.y);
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
	vec4 texel = use_albedo_texture ? texture(albedo_texture, UV) : vec4(1.0);
	vec3 authored = texel.rgb * source_tint.rgb;
	float luma = dot(authored, vec3(0.299, 0.587, 0.114));
	vec3 iron_palette = mix(vec3(0.018, 0.035, 0.041), vec3(0.29, 0.39, 0.40), smoothstep(0.04, 0.92, luma));
	float rust_signal = clamp(authored.r - max(authored.g, authored.b) * 0.82, 0.0, 1.0);
	iron_palette = mix(iron_palette, vec3(0.34, 0.12, 0.065) * (0.55 + luma * 0.55), rust_signal * 0.68);
	vec3 color = mix(authored, iron_palette, style_strength);

	float route_claim = abyss_influence * smoothstep(82.0, 142.0, world_position.z);
	float scar = pow(max(0.0, sin(world_position.y * 4.7 + world_position.z * 0.31 + hash21(floor(world_position.xz * 0.8)) * 9.0)), 24.0);
	color = mix(color, color * vec3(0.48, 0.67, 0.71), route_claim * 0.42);
	color += vec3(0.015, 0.19, 0.23) * scar * route_claim * 0.72;
	color = floor(color * 31.0 + 0.5) / 31.0;
	ALBEDO = color;
	ROUGHNESS = 0.91;
	SPECULAR = 0.12;
	ALPHA = texel.a * source_tint.a;
	ALPHA_SCISSOR_THRESHOLD = 0.32;
}
