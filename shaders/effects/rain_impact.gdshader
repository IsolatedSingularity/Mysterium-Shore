shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float impact_clock = 0.0;
#include "res://shaders/effects/rain_water.gdshaderinc"
varying float age;
varying vec2 response;
varying float upright;
void vertex() {
	age=impact_clock-INSTANCE_CUSTOM.r-INSTANCE_CUSTOM.g;
	response=INSTANCE_CUSTOM.ba;
	upright=UV2.x;
	vec3 center=rain_contact(MODEL_MATRIX[3].xyz,INSTANCE_CUSTOM.a);
	vec3 at=rain_contact((MODEL_MATRIX*vec4(VERTEX,1.0)).xyz,INSTANCE_CUSTOM.a);
	if(upright>0.5) {
		vec3 normal=normalize(MODEL_NORMAL_MATRIX*vec3(0,1,0));
		vec3 side=cross(normal,CAMERA_POSITION_WORLD-center);
		vec3 across=length(side)>0.0001 ? normalize(side) : vec3(1,0,0);
		float size=mix(0.38,1.0,clamp(response.x,0.0,1.0));
		at=center+across*(UV.x-0.5)*0.30*size+normal*(1.0-UV.y)*0.20*size;
	}
	// POSITION is used on both paths; leaving one unset discards the ground sheet.
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(at,1.0);
}
void fragment() {
	if(age<0.0 || age>0.48) discard;
	float t=age/0.48;
	float opacity=0.0;
	if(upright>0.5) {
		// Short ballistic lobes: low porous splashes, higher hard-surface drops.
		vec2 q=vec2(UV.x*2.0-1.0,1.0-UV.y);
		float travel=t*1.8;
		float height=max(0.0,2.5*t-4.8*t*t);
		for(int i=-1;i<=1;i++) {
			vec2 point=vec2(float(i)*travel*0.65,height*(i==0 ? 1.0 : 0.7));
			float d=length((q-point)*vec2(1.0,1.3));
			opacity=max(opacity,1.0-smoothstep(0.04,0.15,d));
		}
		opacity*=smoothstep(0.0,0.025,age)*(1.0-smoothstep(0.18,0.33,age))*response.x*0.72;
	} else {
		float r=length(UV-vec2(0.5))*2.0;
		float ring=1.0-smoothstep(0.035,0.12,abs(r-t*0.95));
		float burst=(1.0-smoothstep(0.04,0.30,r))*(1.0-smoothstep(0.0,0.12,age));
		opacity=(ring*min(response.y,1.0)*0.55+burst*response.x*0.35)*(1.0-t);
	}
	ALBEDO=vec3(0.42,0.51,0.55);
	ALPHA=opacity;
}
