shader_type spatial;
render_mode cull_disabled, fog_disabled;
uniform float influence = 0.0;
uniform float daylight = 0.5;
uniform float industrial = 0.0;
varying vec3 world_position;
varying vec3 world_normal;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex() { world_position = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment() {
	vec3 p=world_position;
	float angle=atan(p.x,p.z-196.0);
	vec2 wall=mix(vec2(angle*54.0,p.y),p.xz,smoothstep(0.65,0.95,abs(world_normal.y)));
	float strata=fract((mix(p.y,p.z,step(0.8,abs(world_normal.y)))+noise(wall*0.035)*2.8)*0.23);
	float fissure=1.0-smoothstep(0.025,0.085,strata);
	float edge=smoothstep(0.075,0.10,strata)*(1.0-smoothstep(0.10,0.15,strata));
	float damp=noise(wall*vec2(0.28,0.013));
	float grit=hash(floor(wall*12.0))*(1.0-smoothstep(5.0,24.0,distance(CAMERA_POSITION_WORLD,p)));
	vec3 rock=mix(vec3(0.18,0.215,0.26),vec3(0.31,0.35,0.39),floor(noise(wall*0.6)*4.0)/4.0);
	rock*=1.0-fissure*0.62;
	rock+=vec3(0.06,0.08,0.10)*edge;
	vec3 floor_rock=mix(vec3(0.095,0.12,0.14),vec3(0.19,0.22,0.24),noise(p.xz*0.24)*0.6+noise(p.xz*0.81)*0.4);
	rock=mix(rock,floor_rock,smoothstep(0.7,0.95,abs(world_normal.y)));
	float joint=step(0.975,fract(wall.x/3.2))+step(0.96,fract(wall.y/1.8));
	// Oxide blooms collect at plate seams and run down below bolts. Mineral rock
	// remains between industrial collars instead of coating the entire cavern.
	float pits=noise(wall*7.0)*0.25+noise(wall*1.7)*0.35+noise(wall*0.24)*0.4;
	float runoff=pow(noise(wall*vec2(1.6,0.028)),3.0);
	float oxide=smoothstep(0.32,0.62,pits+runoff*0.5+min(joint,1.0)*0.15);
	vec3 rust=mix(vec3(0.14,0.055,0.023),vec3(0.47,0.22,0.07),noise(wall*3.0));
	vec3 concrete=mix(vec3(0.25,0.29,0.28),rust,oxide);
	concrete*=1.0-min(1.0,joint)*0.6;
	vec2 bolt=abs(fract(wall/vec2(3.2,1.8))-vec2(0.06,0.08));
	float rivet=1.0-smoothstep(0.012,0.025,length(bolt));
	concrete=mix(concrete,vec3(0.42,0.35,0.22),rivet);
	vec3 color=mix(rock,concrete,industrial);
	color*=mix(0.55,1.0,smoothstep(0.2,0.75,damp));
	color+=vec3(0.026,0.019,0.012)*grit;
	ALBEDO=color;
	ROUGHNESS=mix(mix(0.43,0.88,damp),mix(0.38,0.96,oxide),industrial);
	METALLIC=industrial*(1.0-oxide)*0.72;
	SPECULAR=0.38;
	// Dim cool bounce keeps nearby ledges readable below the moonlit mouth.
	EMISSION=color*0.23;
}
