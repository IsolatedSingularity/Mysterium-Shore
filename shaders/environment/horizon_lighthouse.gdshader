shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float height=500.0;
uniform float phase=0.0;
uniform float distance_veil=0.0;
uniform float reveal=0.0;
uniform float blackening=0.0;
uniform int head_mode=3;
uniform float head_clock=0.0;
uniform float section_origin=0.0;
varying vec3 local;
void vertex() { local=VERTEX+vec3(0.0,section_origin,0.0); }
void fragment() {
	float grain=fract(sin(dot(floor(local.xz/height*1800.0)+floor(local.yy/height*1800.0)+vec2(phase*17.0),vec2(12.9898,78.233)))*43758.5453);
	if(grain>reveal) discard;
	float band=step(0.5,fract(local.y/height*4.0));
	vec3 color=mix(vec3(0.43,0.50,0.56),vec3(0.028,0.095,0.25),band);
	float facet=0.5+0.5*dot(normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.0)).xyz),normalize(vec3(-0.5,0.6,-0.4)));
	color*=0.55+facet*0.45;
	color=mix(color,vec3(0.026,0.029,0.028)*(0.7+facet*0.3),blackening);
	float lantern=step(height*0.89,local.y)*(1.0-step(height*0.97,local.y));
	float pulse=head_mode==2 ? 0.015 : (head_mode==0 ? 0.25+0.75*grain : 0.72);
	if(head_mode==0) pulse*=0.8+0.2*sin(head_clock*17.0);
	ALBEDO=mix(mix(color,vec3(0.38,0.66,1.0)*pulse,lantern),vec3(0.13,0.18,0.20),distance_veil);
}
