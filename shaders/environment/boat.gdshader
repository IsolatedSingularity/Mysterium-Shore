shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wear_texture : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 paint_color : source_color = vec3(0.57,0.62,0.59);
uniform bool hull_stripe = false;
varying vec3 local_position;
void vertex() { local_position=VERTEX; }
void fragment() {
	vec3 p=local_position;
	vec2 uv=vec2(p.z*0.4+p.x*0.19,p.y*1.2);
	vec3 wear=texture(wear_texture,uv).rgb;
	vec3 paint=paint_color;
	if(hull_stripe) paint=mix(paint,vec3(0.43,0.15,0.055),smoothstep(0.08,0.11,p.y)*(1.0-smoothstep(0.28,0.31,p.y)));
	ALBEDO=paint*mix(vec3(0.38,0.44,0.42),vec3(1.0),wear.r);
	ROUGHNESS=mix(0.48,0.92,wear.g);
	SPECULAR=0.25;
}
