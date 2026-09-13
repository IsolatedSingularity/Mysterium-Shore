shader_type spatial;
render_mode cull_disabled, fog_disabled;
varying vec3 at;
float h(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n(vec2 p) {
	vec2 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);
}
void vertex() {
	at=VERTEX;
	float r=length(VERTEX.xz-vec2(2.0,1.0));
	VERTEX.y+=sin(VERTEX.x*0.52+TIME*0.40)*0.08+sin(VERTEX.z*0.79-TIME*0.32)*0.05;
	VERTEX.y+=sin(r*1.7-TIME*1.1)*exp(-r*0.13)*0.055;
}
void fragment() {
	vec2 p=at.xz;
	vec2 warp=vec2(n(p*0.19+TIME*0.013),n(p*0.17-TIME*0.018));
	float sediment=n(p*0.23+warp*2.6);
	float veins=pow(1.0-abs(n(p*0.7+warp*3.2)-0.5)*2.0,12.0);
	vec3 liquid=mix(vec3(0.045,0.004,0.008),vec3(0.38,0.032,0.020),sediment);
	liquid=mix(liquid,vec3(0.39,0.12,0.052),veins*0.16);
	vec2 slopes=vec2(cos(p.x*0.52+TIME*0.4)*0.10,cos(p.y*0.79-TIME*0.32)*0.08);
	NORMAL=normalize(NORMAL+vec3(slopes.x,slopes.y,0.0));
	float reflection=pow(max(0.0,sin(p.y*0.38+warp.x*2.0)),18.0)*exp(-abs(p.x-2.0)*0.22);
	ALBEDO=liquid;
	float rings=pow(0.5+0.5*sin(length(p-vec2(2.0,1.0))*2.7-TIME*0.8),16.0)*exp(-length(p-vec2(2.0,1.0))*0.16);
	EMISSION=liquid*0.6+vec3(0.21,0.035,0.019)*(reflection*0.13+rings*0.3);
	ROUGHNESS=0.48+sediment*0.17;
	SPECULAR=0.18;
	METALLIC=0.0;
}
