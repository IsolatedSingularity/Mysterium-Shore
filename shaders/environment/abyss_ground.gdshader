shader_type spatial;
render_mode cull_disabled, fog_disabled;
uniform float influence = 0.0;
uniform float daylight = 0.5;
uniform float industrial = 0.0;
uniform sampler2D rock_color : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 world_position;
varying vec3 world_normal;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex() { world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment() {
	vec3 p=world_position;
	vec3 normal=normalize(world_normal);
	vec3 weight=pow(abs(normal),vec3(4.0)); weight/=max(0.001,weight.x+weight.y+weight.z);
	// Continuous world-space projection avoids the old cylindrical UV seam and tiles.
	vec3 uv=p/19.0;
	vec3 rock=texture(rock_color,uv.zy).rgb*weight.x+texture(rock_color,uv.xz).rgb*weight.y+texture(rock_color,uv.xy).rgb*weight.z;
	float mineral=noise(p.xz*0.019+vec2(p.y*0.013));
	rock=mix(vec3(dot(rock,vec3(0.333))),rock,0.35)*vec3(0.72,0.81,0.87);
	float strata=sin(p.y*0.42+p.x*0.055+p.z*0.037+noise(p.xz*0.03)*2.2);
	float seam=pow(1.0-abs(strata),16.0);
	rock*=(0.72+mineral*0.36)*(1.0-seam*0.30);
	vec3 nx=texture(rock_normal,uv.zy).rgb*2.0-1.0;
	vec3 ny=texture(rock_normal,uv.xz).rgb*2.0-1.0;
	vec3 nz=texture(rock_normal,uv.xy).rgb*2.0-1.0;
	vec3 detail=vec3(nx.z*sign(normal.x),nx.y,nx.x)*weight.x+vec3(ny.x,ny.z*sign(normal.y),ny.y)*weight.y+vec3(nz.x,nz.y,nz.z*sign(normal.z))*weight.z;
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(mix(normal,detail,0.4*(1.0-industrial))),0.0)).xyz);
	float damp=noise(vec2(p.x+p.z,p.y)*vec2(0.18,0.014));
	float grain=noise(p.xy*3.0)+noise(p.zy*5.0);
	vec3 concrete=vec3(0.26,0.29,0.28)*(0.75+grain*0.15);
	concrete*=0.7+damp*0.3;
	vec3 color=mix(rock,concrete,industrial);
	// Local rock shading preserves the outdoor rim when the viewer descends.
	float depth_shade=mix(1.0,0.42,smoothstep(8.0,85.0,-p.y));
	ALBEDO=color*depth_shade;
	ROUGHNESS=mix(0.86,0.34,damp*smoothstep(8.0,100.0,-p.y));
	METALLIC=0.0;
	// Bounded red bounce comes from the sea, not uniform self-illumination.
	float red_bounce=exp(-abs(p.y+114.5)*0.055);
	float ripple=0.85+0.15*sin(p.x*0.14+p.z*0.21+TIME*1.1);
	EMISSION=color*0.035+color*vec3(1.1,0.035,0.015)*red_bounce*ripple;
}
