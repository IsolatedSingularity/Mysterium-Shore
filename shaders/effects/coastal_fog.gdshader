shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
// Compatibility depth reconstruction follows Godot's advanced post-processing guide.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
// Red-water presentation only. Geometry depth is available here in Compatibility,
// unlike the canvas pass. No screen-color copy, so transparent water is retained.
uniform float red_immersion = 0.0;
uniform float red_waterline = -114.5;
uniform float red_murk_density : hint_range(0.0, 0.5) = 0.06; // inverse metres; distance separation at actual bed depth
uniform vec3 red_scatter_color = vec3(0.20,0.032,0.038);
#include "res://shaders/effects/air_fog.gdshaderinc"
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV,depth)*2.0-1.0;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc,1.0);
	view.xyz /= view.w;
	vec3 ray = normalize((INV_VIEW_MATRIX * vec4(view.xyz,0.0)).xyz);
	float length_to_surface=min(length(view.xyz),240.0);
	vec4 air=integrate_air_fog(CAMERA_POSITION_WORLD,ray,length(view.xyz));
	ALPHA=air.a; ALBEDO=air.rgb/max(air.a,0.00001);
	if (red_immersion > 0.0) {
		// Beer-Lambert extinction over the eye-to-opaque-surface water path.
		// Looking upward stops at the local physical surface, not the far sky.
		// The local tangent plane is an optical approximation, never a new height owner.
		float water_path = min(length_to_surface,48.0);
		if (ray.y > 0.001) {
			water_path = min(water_path,max(0.0,red_waterline-CAMERA_POSITION_WORLD.y)/ray.y);
		}
		vec3 drift = vec3(fog_clock*0.08,-fog_clock*0.035,fog_clock*0.05);
		float sediment = cloud((CAMERA_POSITION_WORLD+ray*water_path*0.35+drift)*0.42);
		float extinction = red_murk_density*max(0.0,water_path-0.35)*mix(0.85,1.15,sediment);
		float opacity = (1.0-exp(-extinction))*red_immersion;
		vec3 water_scatter = red_scatter_color*mix(0.85,1.08,sediment);
		// Compose two participating media without changing the dry fog path.
		float combined = opacity+ALPHA*(1.0-opacity);
		ALBEDO = (water_scatter*opacity+ALBEDO*ALPHA*(1.0-opacity))/max(combined,0.00001);
		ALPHA = combined;
	}
}
