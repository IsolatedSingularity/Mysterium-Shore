shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never;
uniform float weather_film = 0.35;
uniform float weather_saturation = 0.65;
uniform float weather_clock = 0.0;
uniform float water_level = -1.08;
uniform vec2 pool_center;
uniform float rain_strength = 0.12;
uniform float outflow = 0.0;
uniform bool runoff = false;
#include "res://shaders/environment/wet_sky.gdshaderinc"
varying vec3 world_position;
varying float bed_height;
varying vec3 bed_normal;
void vertex() {
	bed_height=UV2.x;
	bed_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	if (!runoff) VERTEX.y=water_level;
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec2 p=world_position.xz-pool_center;
	float edge=1.0;
	float wet=rain_strength;
	if (!runoff) {
		if (bed_height>=water_level) discard;
		edge=smoothstep(0.0,0.018,water_level-bed_height);
	} else {
		float channel=p.y-0.19*sin(p.x*1.8)-0.07*sin(p.x*4.1);
		float width=0.07+0.035*(0.5+0.5*sin(p.x*3.2));
		edge=1.0-smoothstep(width*0.3,width,abs(channel));
		wet=p.x<0.0 ? outflow : rain_strength;
	}
	// Sparse expanding rain waves perturb reflection, rather than painting rings.
	vec2 cell=floor(p*3.0);
	vec2 local=fract(p*3.0)-0.5;
	float phase=fract(sin(dot(cell,vec2(127.1,311.7)))*43758.5453);
	float age=fract(weather_clock*1.4+phase);
	float r=length(local);
	float ripple=sin((r-age*0.75)*38.0)*exp(-abs(r-age*0.75)*12.0)*(1.0-age)*rain_strength;
	vec2 slope=local/max(r,0.02)*ripple*0.055;
	if(runoff) slope+=vec2(0.012*sin(p.x*24.0+weather_clock*6.0),0.008*cos(p.x*19.0+weather_clock*7.0))*wet;
	vec3 n=normalize(bed_normal+vec3(slope.x,0,slope.y));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	ROUGHNESS=runoff ? 0.26 : 0.12;
	float fresnel=0.02+0.98*pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),5.0);
	vec3 to_eye=normalize(CAMERA_POSITION_WORLD-world_position);
	// This shallow film transmits the actual rendered bed instead of covering it
	// with nearly opaque dark albedo. Reflection replaces only its Fresnel share.
	float absorption=runoff ? 0.025 : 1.0-exp(-max(0.0,water_level-bed_height)*1.2);
	float coverage=clamp(fresnel+absorption*(1.0-fresnel),0.0,0.95);
	float film_edge=edge*(runoff ? wet : 1.0);
	// Premultiply in radiance space before Compatibility output encoding. A
	// second alpha multiply of the encoded reflection makes shallow water vanish.
	ALBEDO=reflected_wet_sky(reflect(-to_eye,n),ROUGHNESS,fresnel*film_edge);
	ALPHA=film_edge*coverage;
}
