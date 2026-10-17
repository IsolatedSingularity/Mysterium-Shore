shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform vec3 base_color : source_color = vec3(0.18, 0.21, 0.23);
uniform vec3 accent_color : source_color = vec3(0.10, 0.13, 0.15);
uniform float texture_scale = 0.55;
uniform float roughness_value = 0.93;
uniform float wetness_value = 0.0;
uniform float vertex_snap = 0.02;
uniform float wind_sway = 0.0;
uniform float rift_transition_strength = 0.0;
uniform bool weather_metal = false;
uniform bool rain_gravel = false;
#include "res://shaders/environment/wet_sky.gdshaderinc"
uniform float weather_film = 0.35;
uniform float weather_saturation = 0.65;
uniform float weather_clock = 0.0;
varying vec3 world_position;
float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i), hash21(i+vec2(1,0)), f.x), mix(hash21(i+vec2(0,1)), hash21(i+vec2(1,1)), f.x), f.y);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 p = world_position;
	float broad = noise(p.xz * 0.09 + p.y * 0.035);
	float bedding = smoothstep(0.50, 0.70, sin(p.y * 1.1 + noise(p.xz * 0.08) * 4.0) * 0.5 + 0.5);
	float vertical = 1.0 - abs(dot(normalize(NORMAL), normalize((VIEW_MATRIX * vec4(0,1,0,0)).xyz)));
	float wear = broad * 0.32 + bedding * vertical * 0.12;
	vec3 color = mix(base_color, accent_color, wear);
	float seam = fract(p.y*0.85 + noise(p.xz*0.08)*1.8);
	float lip = smoothstep(0.07,0.10,seam)*(1.0-smoothstep(0.10,0.17,seam));
	float split = 1.0-smoothstep(0.025,0.07,seam);
	color = color*(1.0-split*vertical*0.12)+vec3(0.025,0.032,0.04)*lip*vertical;
	float near_detail = 1.0 - smoothstep(7.0, 32.0, distance(CAMERA_POSITION_WORLD, p));
	// World-space mineral and soil mottling on horizontal AND steep surfaces.
	vec2 rock_uv = mix(p.xz,vec2(p.x+p.z*0.37,p.y),vertical);
	float mineral = noise(rock_uv*1.8)*0.6+noise(rock_uv*6.5)*0.4;
	float grit = hash21(floor(rock_uv*18.0));
	color *= mix(1.0,0.72+mineral*0.45+grit*0.12,near_detail);
	float soil = smoothstep(0.52,0.76,noise(p.xz*0.32))*(1.0-vertical);
	color = mix(color,color*vec3(0.70,0.78,0.59),soil*0.28);
	float damp = wetness_value * (0.65 + broad * 0.35);
	ALBEDO = color * (1.0 - damp * 0.17);
	ROUGHNESS = mix(roughness_value, 0.48, damp);
	SPECULAR = 0.16 + damp * 0.20;
	if(rain_gravel) {
		float film=weather_film*(1.0-smoothstep(0.30,0.64,mineral))*0.32;
		ALBEDO*=1.0-weather_saturation*0.12;
		ROUGHNESS=mix(0.91,0.40,film);
		SPECULAR=0.5;
	}
	if (weather_metal) {
		// Gravity-aligned thin film; oxidized patches stay rough and nonmetallic.
		float oxide=smoothstep(0.60,0.82,mineral);
		float streak=0.6+0.4*noise(vec2((p.x+p.z)*9.0,p.y*0.5));
		float film=weather_film*streak*(1.0-oxide*0.75);
		ALBEDO=mix(color*1.30,vec3(0.12,0.07,0.035),oxide*0.25);
		// Retain the original weathered coating. Making its entire blue-grey
		// face bare metal removes diffuse response and crushes it under storm light.
		METALLIC=(1.0-oxide)*0.08;
		ROUGHNESS=mix(0.51,0.20,film);
		SPECULAR=0.5;
		vec3 world_normal=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
		vec3 to_eye=normalize(CAMERA_POSITION_WORLD-p);
		if(dot(world_normal,to_eye)<0.0) world_normal=-world_normal;
		// Existing flat strips cannot produce rolled edge highlights. Retain the
		// mesh and use its narrow band coordinate for a restrained film normal.
		float band=clamp(mod(p.y-0.65,0.28)/0.26,0.0,1.0);
		float edge=smoothstep(0.72,1.0,band);
		world_normal=normalize(world_normal+vec3(0.0,edge*1.15,0.0));
		NORMAL=normalize(mat3(VIEW_MATRIX)*world_normal);
		float fresnel=0.12+0.88*pow(1.0-max(dot(world_normal,to_eye),0.0),5.0);
		EMISSION=reflected_wet_sky(reflect(-to_eye,world_normal),ROUGHNESS,film*fresnel);
	}
}
