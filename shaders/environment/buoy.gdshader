shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex() { p=VERTEX; }
void fragment() {
	float grain=fract(sin(dot(floor(p*100.0),vec3(17.1,31.7,71.3)))*43758.54);
	float corrosion=pow(0.5+0.5*sin(p.x*27.0+sin(p.y*31.0)+p.z*19.0),4.0);
	vec3 paint=mix(vec3(0.09,0.12,0.10),vec3(0.49,0.30,0.08),step(0.45,fract(p.y*0.7)));
	ALBEDO=mix(paint,vec3(0.20,0.065,0.023),corrosion*0.8)*(0.8+grain*0.2);
	ROUGHNESS=0.64+corrosion*0.3;
	METALLIC=0.35;
}
