shader_type spatial;
render_mode depth_draw_never, cull_disabled, fog_disabled;
#include "res://shaders/environment/water_optics.gdshaderinc"
#include "res://shaders/effects/air_fog.gdshaderinc"
varying vec3 at;
uniform vec4 waves[6];
uniform float sea_clock = 0.0;
uniform float disturbance_age = -1.0;
uniform float rise = 0.0;
uniform float agitation = 0.0;
varying float crest;
varying vec2 water_slope;
varying vec4 water_air;
varying vec4 water_exit_air;
#include "res://shaders/environment/chasm_water_boundary.gdshaderinc"
float h(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p) {
	vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);
}
void vertex() {
	if (UV.x>0.0) {
		vec2 direction=normalize(VERTEX.xz);
		VERTEX.xz=mix(direction*water_inner_radius,sealed_boundary(direction),UV.x);
	}
	at=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec2 slope=vec2(0.0);
	crest=0.0;
	VERTEX.y+=rise;
	for(int i=0;i<6;i++) {
		vec4 w=waves[i];
		float phase=dot(at.xz,w.xy)-red_phase_clock()*sqrt(9.81*length(w.xy))+w.w;
		float height=(sin(phase)+red_crest_sharpness*agitation*sin(2.0*phase))*w.z*red_wave_gain*(1.0+agitation*1.3);
		VERTEX.y+=height;
		crest+=height;
		slope+=(cos(phase)+2.0*red_crest_sharpness*agitation*cos(2.0*phase))*w.z*red_wave_gain*(1.0+agitation*1.3)*w.xy;
	}
	float radius=length(at.xz-vec2(0.0,196.0));
	VERTEX.y+=sin(radius*0.24-sea_clock*1.8)*0.35*agitation;
	slope+=normalize(at.xz-vec2(0.0,196.0)+vec2(0.001))*cos(radius*0.24-sea_clock*1.8)*0.084*agitation;
	float ripple_distance=(radius-disturbance_age*15.0)/4.0;
	VERTEX.y+=0.3*exp(-ripple_distance*ripple_distance)*sin(radius*0.65-disturbance_age*5.0)*step(0.0,disturbance_age);
	NORMAL=normalize(vec3(-slope.x,1.0,-slope.y));
	water_slope=slope;
	at=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	water_air=integrate_air_fog(CAMERA_POSITION_WORLD,normalize(at-CAMERA_POSITION_WORLD),distance(at,CAMERA_POSITION_WORLD));
	water_exit_air=vec4(0.0);
	if(camera_submerged>0.5) water_exit_air=integrate_air_fog(at,normalize(at-CAMERA_POSITION_WORLD),240.0);
	// Preserve projected surface coverage inside the eye near plane without changing the camera.
	vec4 projected=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.0);
	projected.z=max(projected.z,-projected.w+0.00001);
	POSITION=projected;
}
void fragment() {
	vec2 p=at.xz-vec2(0.0,196.0);
	vec2 flow=p-normalize(waves[0].xy)*sea_clock*1.4;
	vec2 warp=vec2(n(flow*0.19),n(flow*0.17+vec2(5.2,1.3)));
	float sediment=n(flow*0.23+warp*2.6);
	float veins=pow(1.0-abs(n(flow*0.7+warp*3.2)-0.5)*2.0,12.0);
	vec3 liquid=mix(vec3(0.025,0.003,0.007),vec3(0.17,0.014,0.012),sediment);
	liquid=mix(liquid,vec3(0.39,0.12,0.052),veins*0.16);
	vec2 q=p*0.16+warp*2.1+vec2(sea_clock*0.035,-sea_clock*0.021);
	float broad=n(q);
	vec2 slopes=vec2(n(q+vec2(0.16,0))-broad,n(q+vec2(0,0.16))-broad)*1.3;
	slopes+=vec2(n(flow*0.75+vec2(0.13,0))-n(flow*0.75),n(flow*0.75+vec2(0,0.13))-n(flow*0.75))*0.45;
	vec3 surface_normal=normalize(vec3(-water_slope.x+slopes.x,1.0,-water_slope.y+slopes.y));
	NORMAL=normalize((VIEW_MATRIX*vec4(surface_normal*(FRONT_FACING?1.0:-1.0),0.0)).xyz);
	float reflection=smoothstep(0.66,0.9,broad)*exp(-abs(p.x-2.0)*0.22);
	float ripple=n(flow*2.4+warp*4.0);
	float sheen=pow(clamp(crest*0.8+ripple*0.7,0.0,1.1),5.0);
	float crest_band=smoothstep(0.22,0.75,crest/(1.0+agitation*1.3))*(0.45+0.55*ripple);
	float wall_froth=0.0;
	if(length(p)>water_inner_radius) {
		float wall_distance=wall_radius(normalize(p),at.y)-length(p);
		wall_froth=(1.0-smoothstep(0.0,0.85,abs(wall_distance)))*smoothstep(0.3,0.75,ripple)*agitation;
	}
	float ripple_distance=(length(p)-disturbance_age*15.0)/4.0;
	float front=exp(-ripple_distance*ripple_distance)*step(0.0,disturbance_age);
	liquid+=vec3(0.20,0.035,0.022)*(sheen+front*0.8);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-at);
	float fresnel=0.025+0.975*pow(1.0-abs(dot(surface_normal,eye)),5.0);
	float gleam=pow(max(dot(surface_normal,normalize(eye+normalize(vec3(-0.3,0.8,0.2)))),0.0),64.0);
	liquid+=vec3(0.22,0.075,0.042)*gleam*fresnel;
	ALBEDO=liquid;
	float rings=pow(0.5+0.5*sin(length(p-vec2(2.0,1.0))*2.7-sea_clock*0.8),16.0)*exp(-length(p-vec2(2.0,1.0))*0.16);
	EMISSION=liquid*(0.12+agitation*0.26)+vec3(0.21,0.035,0.019)*(reflection*0.13+rings*0.3);
	EMISSION+=vec3(0.32,0.065,0.038)*(crest_band*(0.35+agitation*0.65)+wall_froth*0.65);
	ROUGHNESS=0.18+sediment*0.14;
	SPECULAR=0.65;
	METALLIC=0.0;
	if (FRONT_FACING) {
 vec3 through=water_transmission(SCREEN_UV,VERTEX,NORMAL,INV_PROJECTION_MATRIX,vec3(0.10,0.28,0.38),vec3(0.048,0.005,0.008));
 float optical_fresnel=0.02+0.98*pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),5.0);
 vec4 air=water_air;
 float surface_foam=clamp(wall_froth*0.5+crest_band*0.12,0.0,0.55);
 EMISSION=(through*(1.0-optical_fresnel)*(1.0-surface_foam)+EMISSION)*(1.0-air.a)+air.rgb;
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
		vec3 transmitted=texture(interface_scene,uv).rgb*vec3(0.94,0.70,0.62);
		transmitted=transmitted*(1.0-water_exit_air.a)+water_exit_air.rgb;
		EMISSION=mix(transmitted,ALBEDO*0.30+EMISSION*0.25,boundary);
		float eye_path=length(VERTEX);
		vec3 attenuation=exp(-vec3(0.12,0.32,0.38)*min(eye_path,48.0));
		EMISSION=EMISSION*attenuation+vec3(0.055,0.006,0.009)*(vec3(1.0)-attenuation);
		EMISSION=EMISSION*(1.0-water_air.a)+water_air.rgb;
		ALBEDO=vec3(0.0); SPECULAR=0.0;
	}
	}

}

// The shaft aperture admits a small moon contribution; the surrounding roof
// blocks the rest. Local basin lamps retain their actual color and attenuation.
void light() {
    float aperture=LIGHT_IS_DIRECTIONAL?0.12*exp(-dot(at.xz-vec2(0.0,196.0),at.xz-vec2(0.0,196.0))/2025.0):1.0;
    DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*LIGHT_COLOR*aperture/PI;
    vec3 half_vector=normalize(LIGHT+VIEW);
    float sheen=pow(max(dot(NORMAL,half_vector),0.0),mix(96.0,24.0,ROUGHNESS));
    SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION*sheen*0.12*aperture;
}
