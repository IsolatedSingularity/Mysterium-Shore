shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
uniform sampler2D albedo_map : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D normal_map : hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D roughness_map : filter_linear_mipmap,repeat_enable;
uniform bool has_roughness = true;
uniform float tile_metres = 3.0;
uniform vec3 tint : source_color = vec3(0.48,0.55,0.59);
uniform float porosity = 0.7;
uniform float film_capacity = 0.3;
uniform float weather_saturation = 0.65;
uniform float weather_film = 0.35;
uniform float weather_clock = 0.0;
uniform float material_exposure = 1.0;
uniform bool timber = false;
#include "res://shaders/environment/wet_sky.gdshaderinc"
varying vec3 world_position;
varying vec3 world_normal;
void vertex() {
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment() {
	vec3 n=normalize(world_normal);
	vec3 weights=pow(abs(n),vec3(6.0)); weights/=max(dot(weights,vec3(1.0)),0.001);
	vec3 p=world_position/tile_metres;
	vec2 ux=p.zy, uy=p.xz, uz=p.xy;
	if(timber) {
		// Sample within one photographed board, avoiding false cross-board seams.
		ux=vec2(0.04+UV.x*0.13,UV.y*1.8);
		uy=ux; uz=ux;
	}
	vec3 base=texture(albedo_map,ux).rgb*weights.x+texture(albedo_map,uy).rgb*weights.y+texture(albedo_map,uz).rgb*weights.z;
	float rough=0.86;
	if(has_roughness) rough=texture(roughness_map,ux).r*weights.x+texture(roughness_map,uy).r*weights.y+texture(roughness_map,uz).r*weights.z;
	vec3 nx=texture(normal_map,ux).rgb*2.0-1.0;
	vec3 ny=texture(normal_map,uy).rgb*2.0-1.0;
	vec3 nz=texture(normal_map,uz).rgb*2.0-1.0;
	vec3 mapped=normalize(vec3(nx.z*sign(n.x),nx.y,nx.x)*weights.x+vec3(ny.x,ny.z*sign(n.y),ny.y)*weights.y+vec3(nz.x,nz.y,nz.z*sign(n.z))*weights.z);
	float detail=1.0-smoothstep(5.0,25.0,distance(CAMERA_POSITION_WORLD,world_position));
	float upward=max(0.0,n.y);
	float exposure=material_exposure*mix(0.22,1.0,upward);
	float absorption=weather_saturation*porosity*exposure;
	// Surface films drain off steep faces; rough pores remain matte when saturated.
	float film=weather_film*film_capacity*exposure*mix(0.15,1.0,upward*upward);
	// Authored roughness identifies smoother pores first; it must not suppress
	// nearly all rain film on a rough asphalt scan.
	film*=mix(0.45,1.0,smoothstep(0.20,0.75,1.0-rough));
	film=clamp(film*1.65,0.0,0.8);
	vec3 wet_normal=normalize(mix(n,mapped,detail*mix(0.25,0.10,film)));
	NORMAL=normalize(mat3(VIEW_MATRIX)*wet_normal);
	ALBEDO=base*tint*(1.0-absorption*0.20);
	ROUGHNESS=clamp(mix(max(rough,0.52),0.20,film),0.20,0.98);
	SPECULAR=0.5;
	vec3 to_eye=normalize(CAMERA_POSITION_WORLD-world_position);
	float fresnel=0.02+0.98*pow(1.0-max(dot(wet_normal,to_eye),0.0),5.0);
	EMISSION=reflected_wet_sky(reflect(-to_eye,wet_normal),ROUGHNESS,fresnel*film);
}
