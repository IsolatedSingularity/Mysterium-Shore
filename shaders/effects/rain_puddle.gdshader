shader_type spatial;
render_mode depth_draw_never;
uniform float weather_film = 0.35;
uniform float weather_saturation = 0.65;
uniform float weather_clock = 0.0;
void fragment() {
	ALBEDO=vec3(0.08,0.11,0.12);
	ROUGHNESS=0.24;
	SPECULAR=0.5;
	ALPHA=0.16+weather_saturation*0.20;
}
