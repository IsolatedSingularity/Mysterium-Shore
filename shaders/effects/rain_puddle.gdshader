shader_type spatial;
render_mode depth_draw_never;
uniform float weather_film = 0.35;
uniform float weather_saturation = 0.65;
uniform float weather_clock = 0.0;
uniform float water_level = -1.08;
uniform vec2 pool_center;
uniform float rain_strength = 0.12;
uniform float outflow = 0.0;
uniform bool runoff = false;
varying vec3 world_position;
varying float bed_height;
void vertex() {
	bed_height=UV2.x;
	if (!runoff) VERTEX.y=water_level;
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec2 p=world_position.xz-pool_center;
	float edge=1.0;
	float wet=rain_strength;
	if (!runoff) {
		if (bed_height>=water_level || length(p/vec2(1.1,1.5))>1.0) discard;
		edge=smoothstep(0.0,0.018,water_level-bed_height);
	} else {
		float channel=p.y-0.10*sin(p.x*1.8);
		edge=1.0-smoothstep(0.035,0.13,abs(channel));
		wet=p.x<0.0 ? outflow : rain_strength;
	}
	float wave=sin(p.x*18.0+weather_clock*3.0)*sin(p.y*15.0-weather_clock*2.0);
	vec3 n=normalize(vec3(wave*0.025*rain_strength,1.0,cos(p.x*11.0+weather_clock*4.0)*0.022*rain_strength));
	NORMAL=normalize(mat3(VIEW_MATRIX)*n);
	ALBEDO=vec3(0.085,0.105,0.11);
	ROUGHNESS=0.19;
	SPECULAR=0.5;
	float fresnel=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),5.0);
	ALPHA=edge*(0.23+0.60*fresnel)*(runoff ? wet : 1.0);
}
