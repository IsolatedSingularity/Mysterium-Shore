shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque, fog_disabled;
uniform float strain = 0.0;
uniform float red_amount = 0.0;
uniform float reveal_height = 1000000000.0;
varying float head_y;
void vertex() { head_y = VERTEX.y; }
void fragment() {
	if (head_y > reveal_height) discard;
	// Real cylindrical glazing, grazing reflection over interior geometry.
	float grazing = pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),3.0);
	ALBEDO = mix(vec3(0.07,0.16,0.23),vec3(0.30,0.015,0.008),red_amount);
	ALPHA = 0.12+grazing*0.38+strain*0.06;
}
