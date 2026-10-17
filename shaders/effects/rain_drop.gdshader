shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float opacity = 0.24;
uniform vec3 fall_direction = vec3(-0.2,-1.0,0.0);
uniform sampler2D cover_height : filter_nearest,repeat_disable;
uniform vec2 cover_origin = vec2(0.0);
#include "res://shaders/effects/rain_water.gdshaderinc"
varying vec3 world_position;
float road(float z) { return sin(z*0.031)*4.3+sin(z*0.078+0.6)*1.15; }
float surface(float x,float z) {
	float offset=x-road(z);
	if(abs(offset)<=4.35) { return 0.025; }
	if(offset<0.0) { return max(-3.72,-pow(max(0.0,-offset-4.35),0.86)*0.28+sin(z*0.034+offset*0.12)*smoothstep(6.0,20.0,-offset)*0.45); }
	float inland=offset-4.35;
	float rise=smoothstep(0.0,36.0,inland)*30.0+smoothstep(24.0,85.0,inland)*24.0;
	float head=exp(-pow((z-38.0)/35.0,2.0))*13.0;
	float ravine=exp(-pow((z-88.0-inland*0.34)/11.0,2.0))*12.0;
	float shelf=sin(inland*0.19+z*0.083)*1.15+sin(inland*0.43-z*0.127)*0.48+sin(z*0.072)*2.0;
	return rise+(head-ravine+shelf)*smoothstep(1.0,20.0,inland);
}
void vertex() {
	// ALIGN_Y follows each particle's actual velocity, including airborne gusts.
	vec3 axis=normalize(mat3(VIEW_MATRIX)*normalize(MODEL_MATRIX[1].xyz));
	vec3 across=normalize(cross(axis,vec3(0.0,0.0,1.0)));
	float sx=length(MODEL_MATRIX[0].xyz);
	float sy=length(MODEL_MATRIX[1].xyz);
	vec4 center=VIEW_MATRIX*MODEL_MATRIX[3];
	vec3 vertex_view=center.xyz+across*VERTEX.x*sx+axis*VERTEX.y*sy;
	world_position=(INV_VIEW_MATRIX*vec4(vertex_view,1.0)).xyz;
	POSITION=PROJECTION_MATRIX*vec4(vertex_view,1.0);
}
void fragment() {
	vec2 grid=(world_position.xz-cover_origin)/3.0;
	if(any(lessThan(grid,vec2(0.0))) || any(greaterThan(grid,vec2(16.0)))) discard;
	ivec2 cell=ivec2(clamp(floor(grid),vec2(0.0),vec2(15.0)));
	float roof=max(max(texelFetch(cover_height,cell,0).r,texelFetch(cover_height,cell+ivec2(1,0),0).r),
		max(texelFetch(cover_height,cell+ivec2(0,1),0).r,texelFetch(cover_height,cell+ivec2(1,1),0).r));
	if(world_position.y<roof+0.12) discard;
	if(world_position.x<-10.0 && length(world_position.xz-vec2(0.0,196.0))>112.0
		&& world_position.y<ocean_height(world_position.xz,rain_sea_clock,rain_sea_wind,rain_waves)) discard;
	float edge=142.0+smoothstep(9.0,50.0,abs(world_position.x))*(sin(world_position.x*0.043)*11.0+sin(world_position.x*0.117)*3.0);
	if(world_position.z<edge && world_position.y<surface(world_position.x,world_position.z)) { discard; }
	float line=1.0-smoothstep(0.12,0.5,abs(UV.x-0.5));
	float taper=smoothstep(0.0,0.15,UV.y)*(1.0-smoothstep(0.45,1.0,UV.y));
	ALBEDO=vec3(0.49,0.61,0.65);
	float distance_fade=1.0-smoothstep(12.0,28.0,distance(CAMERA_POSITION_WORLD,world_position));
	float near_fade=smoothstep(0.6,1.8,distance(CAMERA_POSITION_WORLD,world_position));
	ALPHA=line*taper*opacity*distance_fade*near_fade;
}
