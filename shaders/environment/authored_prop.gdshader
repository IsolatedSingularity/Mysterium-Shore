shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, depth_prepass_alpha;

uniform sampler2D albedo_texture : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool use_albedo_texture = false;
uniform vec4 source_tint : source_color = vec4(1.0);
uniform float style_strength : hint_range(0.0, 1.0) = 0.58;
uniform float vertex_snap : hint_range(0.0, 1.0) = 0.18;
uniform float abyss_influence : hint_range(0.0, 1.0) = 0.0;
uniform bool weather_vehicle = false;
uniform float weather_film = 0.35;
uniform float weather_saturation = 0.65;
uniform float weather_clock = 0.0;
#include "res://shaders/environment/wet_sky.gdshaderinc"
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
}

void fragment() {
	vec4 texel = use_albedo_texture ? texture(albedo_texture, UV) : vec4(1.0);
	vec3 authored = texel.rgb * source_tint.rgb;
	float luma = dot(authored, vec3(0.299, 0.587, 0.114));
	vec3 iron_palette = mix(vec3(0.035, 0.045, 0.065), vec3(0.40, 0.48, 0.52), smoothstep(0.025, 0.48, luma));
	float rust_signal = clamp(authored.r - max(authored.g, authored.b) * 0.82, 0.0, 1.0);
	iron_palette = mix(iron_palette, vec3(0.34, 0.12, 0.065) * (0.55 + luma * 0.55), rust_signal * 0.68);
	vec3 color = mix(authored, iron_palette, style_strength);

	float route_claim = abyss_influence * smoothstep(82.0, 142.0, world_position.z);
	float scar = pow(max(0.0, sin(world_position.y * 4.7 + world_position.z * 0.31 + hash21(floor(world_position.xz * 0.8)) * 9.0)), 24.0);
	color = mix(color, color * vec3(0.48, 0.67, 0.71), route_claim * 0.42);
	color = floor(color * 31.0 + 0.5) / 31.0;
	ALBEDO = color;
	EMISSION = color*0.06;
	ROUGHNESS = 0.91;
	SPECULAR = 0.12;
	if(weather_vehicle) {
		vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
		vec3 v=normalize(CAMERA_POSITION_WORLD-world_position);
		if(dot(n,v)<0.0) n=-n;
		float film=weather_film*mix(0.18,0.85,max(n.y,0.0))*(1.0-rust_signal*0.7);
		ROUGHNESS=mix(0.72,0.22,film);
		SPECULAR=0.5;
		float fresnel=0.04+0.96*pow(1.0-max(dot(n,v),0.0),5.0);
		EMISSION+=reflected_wet_sky(reflect(-v,n),ROUGHNESS,film*fresnel);
	}
	ALPHA = texel.a * source_tint.a;
	ALPHA_SCISSOR_THRESHOLD = 0.32;
}
