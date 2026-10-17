shader_type spatial;
render_mode cull_disabled, alpha_to_coverage;
uniform sampler2D albedo_texture : source_color,filter_linear_mipmap,repeat_enable;
uniform vec4 tint : source_color = vec4(0.44,0.55,0.60,1.0);
uniform float wind_strength = 0.42;
uniform vec2 wind_direction = vec2(-0.7,0.2);
uniform float sway_scale = 1.0;
uniform float weather_clock = 0.0;
uniform float gust = 0.0;
uniform float plant_height = 8.0;
varying vec3 world_position;
void vertex() {
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	float height=clamp(VERTEX.y/max(plant_height,0.1),0.0,1.0);
	float phase=dot(MODEL_MATRIX[3].xz,vec2(0.19,0.13));
	float crown=sin(weather_clock*0.67+phase)*0.10+gust*0.22;
	float branch=sin(weather_clock*2.2+phase*1.7+VERTEX.y*0.8)*0.035;
	vec2 local_wind=(inverse(mat3(MODEL_MATRIX))*vec3(wind_direction.x,0.0,wind_direction.y)).xz;
	vec3 root_position=MODEL_MATRIX[3].xyz;
	float road_x=sin(root_position.z*0.031)*4.3+sin(root_position.z*0.078+0.6)*1.15;
	float interior=smoothstep(10.0,30.0,root_position.x-road_x);
	float ridge=smoothstep(30.0,44.0,root_position.y);
	float local_exposure=mix(1.0,0.38,interior*(1.0-ridge));
	local_exposure=mix(local_exposure,1.0,height*height*0.45);
	// World wind transformed to each differently rotated authored instance.
	VERTEX.xz += local_wind*(crown*height*height+branch*height*height*height)*wind_strength*sway_scale*local_exposure;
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
