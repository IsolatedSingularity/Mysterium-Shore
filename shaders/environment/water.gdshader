shader_type spatial;
render_mode depth_draw_never, cull_disabled, fog_disabled;
uniform vec3 deep_color : source_color = vec3(0.006,0.026,0.046);
uniform vec3 mid_color : source_color = vec3(0.028,0.102,0.142);
uniform vec3 foam_tint : source_color = vec3(0.46,0.57,0.59);
uniform sampler2D foam_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float wind_strength = 0.45;
uniform float storm_factor = 0.45;
uniform float sea_clock = 0.0;
uniform float lure_active = 1.0;
uniform vec4 waves[6];
uniform vec2 wind_direction = vec2(-0.7,0.2);
#include "res://shaders/environment/water_optics.gdshaderinc"
#include "res://shaders/effects/air_fog.gdshaderinc"
#include "res://shaders/environment/coastal_surf.gdshaderinc"
varying vec3 world_position;
varying float crest;
varying float beach;
varying vec2 water_slope;
varying vec4 water_air;
varying vec4 water_exit_air;
float road(float z) { return sin(z*0.031)*4.3+sin(z*0.078+0.6)*1.15; }
float hash_water(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise_water(vec2 p) {
	vec2 cell=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash_water(cell),hash_water(cell+vec2(1,0)),f.x),mix(hash_water(cell+vec2(0,1)),hash_water(cell+vec2(1,1)),f.x),f.y);
}
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float offset = p.x-road(p.z);
	beach = smoothstep(-40.0,-12.0,offset);
	float gain = (0.65+wind_strength*0.65)*(1.0-beach*0.58);
	float wave = 0.0;
	vec2 slope = vec2(0.0);
	for(int i=0;i<6;i++) {
		vec4 w=waves[i];
		float phase=dot(p.xz,w.xy)-sea_clock*sqrt(9.81*length(w.xy))+w.w;
		float group_phase=dot(p.xz,w.xy)*0.23-sea_clock*sqrt(9.81*length(w.xy))*0.115+w.w;
		float envelope=0.9+0.22*cos(group_phase);
		float amplitude=w.z*gain*(w.z>=0.3?1.35:1.0);
		float shape=sin(phase)-0.22*cos(2.0*phase);
		wave+=shape*amplitude*envelope;
		slope+=((cos(phase)+0.44*sin(2.0*phase))*envelope-shape*0.0506*sin(group_phase))*amplitude*w.xy;
	}
	float surf=surf_height(p.xz,sea_clock,wind_strength);
	slope+=vec2(surf_height(p.xz+vec2(0.08,0),sea_clock,wind_strength)-surf,surf_height(p.xz+vec2(0,0.08),sea_clock,wind_strength)-surf)/0.08;
	wave+=surf;
	VERTEX.y+=wave;
	NORMAL=normalize(vec3(-slope.x,1.0,-slope.y));
	water_slope=slope;
	crest=wave;
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	water_air=integrate_air_fog(CAMERA_POSITION_WORLD,normalize(world_position-CAMERA_POSITION_WORLD),distance(world_position,CAMERA_POSITION_WORLD));
	water_exit_air=vec4(0.0);
	if(camera_submerged>0.5) water_exit_air=integrate_air_fog(world_position,normalize(world_position-CAMERA_POSITION_WORLD),240.0);
	// Preserve projected surface coverage inside the eye near plane without changing the camera.
	vec4 projected=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.0);
	projected.z=max(projected.z,-projected.w+0.00001);
	POSITION=projected;
}
void fragment() {
	vec3 p = world_position;
	float fracture = 142.0 + smoothstep(9.0,50.0,abs(p.x)) * (sin(p.x*0.043)*11.0+sin(p.x*0.117)*3.0);
	// Ocean continues around the headland; the excavated shaft remains dry.
	if (distance(p.xz,vec2(0.0,196.0)) < 60.0) { discard; }
	float near_detail = 1.0-smoothstep(60.0,320.0,distance(CAMERA_POSITION_WORLD,p));
	// Thin, broken wash and sparse crest flecks; no repeating cellular foam sheet.
	vec2 drift=p.xz+wind_direction*sea_clock*0.22;
	float lace=noise_water(drift*1.1+vec2(noise_water(drift*0.19)*1.6));
	float fine_foam=noise_water(drift*3.7);
	// Contact foam uses the real opaque scene, including rock intersections.
	vec3 behind_view=opaque_view_position(SCREEN_UV,INV_PROJECTION_MATRIX);
	vec3 behind_world=(INV_VIEW_MATRIX*vec4(behind_view,1.0)).xyz;
	float depth=max(0.0,p.y-behind_world.y);
	float contact=1.0-smoothstep(0.08,0.65,depth);
	float lip_offset=(depth-0.16-lace*0.18)/0.20;
	float lip=exp(-lip_offset*lip_offset);
	float shoal=1.0-smoothstep(0.5,2.2,depth);
	float breaker=smoothstep(0.10,0.42,surf_height(p.xz,sea_clock,wind_strength));
	float foam=(lip*0.72+contact*smoothstep(0.33,0.7,lace)*0.3+breaker*shoal*(0.25+0.55*lace))*near_detail;
	foam+=smoothstep(0.4,0.8,crest)*smoothstep(0.65,0.85,lace)*storm_factor*0.16*near_detail;
	vec3 body = mix(deep_color,mid_color,0.27+beach*0.36+crest*0.12);
	// Irregular broad slopes survive the rim/high view; fine detail fades under minification.
	vec2 q=p.xz*0.22+wind_direction*sea_clock*0.13;
	vec2 warp=vec2(noise_water(q*0.37),noise_water(q*0.41+vec2(8.1,3.7)));
	q+=warp*1.7;
	float broad=noise_water(q);
	vec2 detail=vec2(noise_water(q+vec2(0.14,0))-broad,noise_water(q+vec2(0,0.14))-broad)*1.45;
	float fine=noise_water(drift*1.4);
	vec2 capillary=vec2(noise_water(drift*1.4+vec2(0.15,0))-fine,noise_water(drift*1.4+vec2(0,0.15))-fine)*0.55*near_detail;
	float ripple=(fine-0.5)*near_detail;
	vec3 water_normal=normalize(vec3(-water_slope.x+detail.x+capillary.x,1.0,-water_slope.y+detail.y+capillary.y));
	NORMAL=normalize((VIEW_MATRIX*vec4(water_normal*(FRONT_FACING?1.0:-1.0),0.0)).xyz);
	float wave_shade = 0.72 + crest * 0.24 + ripple * 0.08;
	ALBEDO = mix(body * wave_shade,foam_tint * 0.82,clamp(foam,0.0,0.75));
	ROUGHNESS = mix(0.18+0.08*broad,0.82,clamp(foam,0.0,1.0));
	SPECULAR = 0.5;
	vec3 moon_direction = normalize(vec3(-9000.0,4000.0,-3500.0));
	vec3 eye=normalize(CAMERA_POSITION_WORLD-p);
	vec3 half_vector=normalize(moon_direction+eye);
	float fresnel=0.03+0.97*pow(1.0-max(dot(water_normal,eye),0.0),5.0);
	float silver=pow(max(dot(water_normal,half_vector),0.0),72.0)*fresnel*(1.0-foam);
	float lure = exp(-dot(p.xz-vec2(-26.0,28.0),p.xz-vec2(-26.0,28.0))/12.0);
	EMISSION = vec3(0.14,0.19,0.24)*silver+body*0.12+vec3(0.025,0.12,0.065)*lure_active*lure*(0.7+0.3*sin(TIME*1.1));
	if (FRONT_FACING) {
 vec3 through=water_transmission(SCREEN_UV,VERTEX,NORMAL,INV_PROJECTION_MATRIX,vec3(0.22,0.075,0.048),vec3(0.012,0.052,0.068));
 float optical_fresnel=0.02+0.98*pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),5.0);
 vec4 air=water_air;
 float surface_foam=clamp(foam,0.0,0.85);
 // Low-cost reflected coastal haze supplements the engine sky radiance.
 // This is a homogeneous distant-air approximation, not local SSR.
 vec3 reflected=reflect(-eye,water_normal);
 float reflection_path=min(120.0,8.0/max(abs(reflected.y),0.05));
 vec3 reflected_haze=fog_color*(1.0-exp(-density*reflection_path))*0.48;
 EMISSION=(through*(1.0-optical_fresnel)*(1.0-surface_foam)+reflected_haze*optical_fresnel*(1.0-surface_foam)+EMISSION+foam_tint*surface_foam*0.20)*(1.0-air.a)+air.rgb;
 ALBEDO*=surface_foam*(1.0-air.a);
 SPECULAR*=1.0-air.a;
 }
	{
	// Underside transmission reads the same opaque scene copy;
	// transparent beam/fog are composited later. No surface discard underwater.
	if (!FRONT_FACING) {
		float cosine=clamp(abs(dot(NORMAL,VIEW)),0.0,1.0);
		float sine=sqrt(max(0.0,1.0-cosine*cosine));
		float boundary=0.035+0.965*pow(1.0-cosine,5.0);
		boundary=mix(boundary,0.96,smoothstep(0.68,0.79,sine));
		vec2 offset=water_slope*0.0025*(1.0-boundary);
		vec2 uv=clamp(SCREEN_UV+offset,vec2(0.003),vec2(0.997));
		float d=texture(interface_depth,uv).r;
		vec4 behind=INV_PROJECTION_MATRIX*vec4(vec3(uv,d)*2.0-1.0,1.0);
		behind.xyz/=behind.w;
		// Reject refraction samples crossing a foreground opaque edge.
		if (length(behind.xyz)<length(VERTEX)) uv=SCREEN_UV;
		vec3 transmitted=texture(interface_scene,uv).rgb*vec3(0.69,0.86,0.90);
		transmitted=transmitted*(1.0-water_exit_air.a)+water_exit_air.rgb;
		EMISSION=mix(transmitted,ALBEDO*0.30+EMISSION*0.25,boundary);
		float eye_path=length(VERTEX);
		vec3 attenuation=exp(-vec3(0.10,0.035,0.025)*min(eye_path,48.0));
		EMISSION=EMISSION*attenuation+vec3(0.012,0.04,0.055)*(vec3(1.0)-attenuation);
		EMISSION=EMISSION*(1.0-water_air.a)+water_air.rgb;
		ALBEDO=vec3(0.0); SPECULAR=0.0;
	}
	}

}
