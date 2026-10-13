shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec4 lamp_color : source_color = vec4(0.8,0.9,1.0,1.0);
uniform float reveal_height = 1000000000.0;
uniform float head_offset = 0.0;
varying float head_y;
void vertex() { head_y = VERTEX.y + head_offset; }
void fragment() {
	if (head_y > reveal_height) discard;
	ALBEDO = lamp_color.rgb;
}
