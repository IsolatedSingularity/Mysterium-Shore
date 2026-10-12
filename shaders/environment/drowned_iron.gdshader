shader_type spatial;
varying vec3 local_at;
float h(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
float noise(vec3 p) {
	vec3 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(h(i),h(i+vec3(1,0,0)),f.x),mix(h(i+vec3(0,1,0)),h(i+vec3(1,1,0)),f.x),f.y),mix(mix(h(i+vec3(0,0,1)),h(i+vec3(1,0,1)),f.x),mix(h(i+vec3(0,1,1)),h(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() { local_at=VERTEX; }
void fragment() {
	float scale=noise(local_at*2.4);
	float pit=noise(local_at*31.0);
	float rust=smoothstep(0.54,0.82,scale+pit*0.15);
	ALBEDO=mix(vec3(0.10,0.115,0.112),vec3(0.24,0.115,0.055),rust)*(0.72+pit*0.4);
	// Broken, non-linguistic incisions by the reachable binding.
	vec2 p=local_at.xy;
	float mark=0.0;
	for(int i=0;i<3;i++) {
		float y=6.3+float(i)*0.64;
		float chevron=abs(abs(p.x)*0.65-(p.y-y));
		mark=max(mark,(1.0-smoothstep(0.028,0.055,chevron))*(1.0-smoothstep(0.42,0.54,abs(p.x))));
	}
	ALBEDO*=1.0-mark*0.8;
	ROUGHNESS=mix(0.64,0.94,rust)+pit*0.04;
	METALLIC=(1.0-rust)*0.72;
}
