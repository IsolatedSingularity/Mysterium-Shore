shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float impact_clock = 0.0;
uniform vec3 fall_direction = vec3(-0.2,-1.0,0.0);
uniform float fall_speed = 27.0;
#include "res://shaders/effects/rain_water.gdshaderinc"
varying float age;
varying float fall_time;
void vertex() {
	age = impact_clock-INSTANCE_CUSTOM.r;
	fall_time = INSTANCE_CUSTOM.g;
	vec3 direction = INSTANCE_CUSTOM.b<0.0 ? vec3(0.0,-1.0,0.0) : normalize(fall_direction);
	float speed = INSTANCE_CUSTOM.b<0.0 ? 27.0 : fall_speed;
	vec3 center = rain_contact(MODEL_MATRIX[3].xyz,INSTANCE_CUSTOM.a)-direction*max(0.0,fall_time-age)*speed;
	vec3 axis = normalize(mat3(VIEW_MATRIX)*direction);
	vec3 across = normalize(cross(axis,vec3(0.0,0.0,1.0)));
	vec3 p = (VIEW_MATRIX*vec4(center,1.0)).xyz+across*VERTEX.x+axis*VERTEX.y;
	POSITION = PROJECTION_MATRIX*vec4(p,1.0);
}
void fragment() {
	if(age<0.0 || age>=fall_time) discard;
	float edge = 1.0-smoothstep(0.05,0.5,abs(UV.x-0.5));
	ALBEDO = vec3(0.58,0.69,0.75);
	ALPHA = edge*smoothstep(0.0,0.16,UV.y)*(1.0-UV.y)*0.40;
}
