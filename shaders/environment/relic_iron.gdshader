shader_type spatial;
render_mode cull_disabled;
varying vec3 local_at;
float h(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
void vertex() { local_at=VERTEX; }
void fragment() {
	float pit=h(floor(local_at*150.0));
	float rust=smoothstep(0.25,0.7,sin(local_at.y*41.0+sin(local_at.x*61.0))*0.3+pit*0.55);
	ALBEDO=mix(vec3(0.055,0.08,0.075),vec3(0.30,0.12,0.042),rust);
	ROUGHNESS=0.48+rust*0.45;
	METALLIC=(1.0-rust)*0.75;
	EMISSION=ALBEDO*0.14;
}
