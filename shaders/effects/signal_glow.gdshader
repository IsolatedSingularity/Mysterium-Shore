shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;
uniform vec3 glow_color : source_color = vec3(0.12,0.75,0.43);
uniform float distance_extinction = 0.055;
uniform float strength = 0.36;
void vertex() {
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment() {
	float r=length(UV-vec2(0.5))*2.0;
	float glow=exp(-r*r*7.0)*(1.0-smoothstep(0.6,1.0,r));
	float distance_fade=exp(-length(VERTEX)*distance_extinction);
	ALBEDO=glow_color;
	ALPHA=glow*distance_fade*strength;
}
