shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float impact_clock = 0.0;
varying float age;
varying vec2 response;
void vertex() { age=(impact_clock-INSTANCE_CUSTOM.r-INSTANCE_CUSTOM.g)/0.42; response=INSTANCE_CUSTOM.ba; }
void fragment() {
	if(age<0.0 || age>1.0) discard;
	float r=length(UV-vec2(0.5))*2.0;
	float ring=1.0-smoothstep(0.025,0.11,abs(r-age*0.85));
	float burst=(1.0-smoothstep(0.05,0.28,r))*(1.0-smoothstep(0.0,0.2,age));
	ALBEDO=vec3(0.48,0.60,0.66);
	// Water supports expanding rings; porous ground absorbs rather than bouncing identically.
	ALPHA=max(ring*response.y,burst*response.x+ring*response.x*0.22)*(1.0-age)*0.62;
}
