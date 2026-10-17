shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D timber : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D roughness_map : filter_linear_mipmap, repeat_enable;
void fragment() {
	vec3 wood=texture(timber,UV).rgb;
	// End faces get a quiet annular cut pattern, side grain follows each member.
	float ring=sin(length((UV-vec2(0.1,0.0))*vec2(17.0,2.0))*26.0)*0.5+0.5;
	wood=mix(wood,vec3(0.27,0.24,0.19)*(0.8+ring*0.25),COLOR.r);
	ALBEDO=wood*mix(0.68,0.95,COLOR.g);
	ROUGHNESS=mix(0.50,0.85,texture(roughness_map,UV).r);
	SPECULAR=0.28;
}
