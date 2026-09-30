shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
uniform sampler2D albedo_texture : source_color,filter_linear_mipmap,repeat_enable;
uniform vec4 tint : source_color = vec4(0.44,0.55,0.60,1.0);
uniform float wind_strength = 0.42;
uniform vec2 wind_direction = vec2(-0.7,0.2);
uniform float sway_scale = 1.0;
varying vec3 world_position;
void vertex() {
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float height=clamp(VERTEX.y*0.12,0.0,1.0);
	VERTEX.xz += wind_direction*sin(TIME*1.3+world_position.x*0.19+world_position.z*0.13)*height*height*wind_strength*0.065*sway_scale;
}
void fragment() {
	vec4 tex=texture(albedo_texture,UV);
	float value=dot(tex.rgb,vec3(0.299,0.587,0.114));
	float band=floor(clamp(value,0.0,0.999)*5.0)/4.0;
	vec3 dark=vec3(0.045,0.09,0.105);
	vec3 light=vec3(0.26,0.36,0.34);
	ALBEDO=mix(dark,light,band);
	ROUGHNESS=0.85;
	SPECULAR=0.14;
	ALPHA_SCISSOR_THRESHOLD=0.4;
	ALPHA_ANTIALIASING_EDGE=0.3;
	ALPHA=tex.a;
}
