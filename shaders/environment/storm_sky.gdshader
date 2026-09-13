shader_type sky;
uniform sampler2D panorama : source_color,filter_linear;
uniform float energy = 0.2;
uniform float attention = 0.0;
float h(vec2 p) {return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p) {
	vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);
}
void sky() {
	vec3 original=texture(panorama,SKY_COORDS).rgb*energy;
	vec2 p=EYEDIR.xz/max(0.16,EYEDIR.y+0.24)*1.4;
	p+=vec2(TIME*0.009,TIME*0.014);
	float banks=n(p)*0.56+n(p*2.1+3.2)*0.28+n(p*4.3)*0.16;
	float cloud=smoothstep(0.20,0.75,banks);
	vec3 storm=mix(vec3(0.025,0.033,0.044),vec3(0.13,0.15,0.17),cloud);
	COLOR=mix(original,storm,attention*0.86)*mix(1.0,0.72,attention);
}
