shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 deep_color : source_color = vec3(0.006,0.026,0.046);
uniform vec3 mid_color : source_color = vec3(0.028,0.102,0.142);
uniform vec3 foam_tint : source_color = vec3(0.46,0.57,0.59);
uniform sampler2D foam_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform float wind_strength = 0.45;
uniform float storm_factor = 0.45;
uniform float sea_clock = 0.0;
uniform float lure_active = 1.0;
uniform vec4 waves[4];
uniform vec2 wind_direction = vec2(-0.7,0.2);
varying vec3 world_position;
varying float crest;
varying float beach;
float road(float z) { return sin(z*0.031)*4.3+sin(z*0.078+0.6)*1.15; }
float hash_water(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise_water(vec2 p) {
	vec2 cell=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash_water(cell),hash_water(cell+vec2(1,0)),f.x),mix(hash_water(cell+vec2(0,1)),hash_water(cell+vec2(1,1)),f.x),f.y);
}
void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	float offset = p.x-road(p.z);
	beach = smoothstep(-40.0,-12.0,offset);
	float gain = (0.65+wind_strength*0.65)*(1.0-beach*0.58);
	float wave = 0.0;
	vec2 slope = vec2(0.0);
	for(int i=0;i<4;i++) {
		vec4 w=waves[i];
		float phase=dot(p.xz,w.xy)-sea_clock*sqrt(9.81*length(w.xy))+w.w;
		wave+=sin(phase)*w.z*gain;
		slope+=cos(phase)*w.z*gain*w.xy;
	}
	VERTEX.y+=wave;
	NORMAL=normalize(vec3(-slope.x,1.0,-slope.y));
	crest=wave;
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec3 p = world_position;
	float fracture = 142.0 + smoothstep(9.0,50.0,abs(p.x)) * (sin(p.x*0.043)*11.0+sin(p.x*0.117)*3.0);
	// Ocean continues around the headland; the excavated shaft remains dry.
	if (distance(p.xz,vec2(0.0,196.0)) < 60.0) { discard; }
	float near_detail = 1.0-smoothstep(60.0,320.0,distance(CAMERA_POSITION_WORLD,p));
	// Thin, broken wash and sparse crest flecks; no repeating cellular foam sheet.
	vec2 drift=p.xz+wind_direction*sea_clock*0.22;
	float lace=noise_water(drift*1.7+vec2(noise_water(drift*0.21)*2.0));
	float fine_foam=noise_water(drift*6.3);
	float wash=smoothstep(-31.0,-17.0,p.x-road(p.z));
	float foam=smoothstep(0.62,0.83,lace)*smoothstep(0.38,0.72,fine_foam)*wash*0.22;
	foam+=smoothstep(0.31,0.52,crest)*smoothstep(0.57,0.79,lace)*storm_factor*0.23;
	foam*=near_detail;
	vec3 body = mix(deep_color,mid_color,0.27+beach*0.36+crest*0.12);
	float ripple = sin(p.x*3.1+p.z*1.7+TIME*4.0)*sin(p.z*2.6-p.x*1.4-TIME*3.1)*near_detail*storm_factor;
	NORMAL = normalize(NORMAL+vec3(ripple*0.018,0.0,ripple*0.012));
	float wave_shade = 0.7 + crest * 0.18 + ripple * 0.035;
	ALBEDO = mix(body * wave_shade,foam_tint * 0.38,clamp(foam,0.0,0.75));
	ROUGHNESS = mix(0.32,0.78,foam);
	SPECULAR = 0.46;
	vec3 moon_direction = normalize(vec3(-9000.0,4000.0,-3500.0));
	vec2 horizontal = p.xz-CAMERA_POSITION_WORLD.xz;
	float moon_alignment = max(0.0,dot(normalize(horizontal+vec2(0.001)),normalize(moon_direction.xz)));
	vec2 along_moon=normalize(moon_direction.xz);
	vec2 across_moon=vec2(-along_moon.y,along_moon.x);
	vec2 glint_uv=vec2(dot(p.xz,across_moon)*2.5,dot(p.xz,along_moon)*12.0+sea_clock*0.8);
	glint_uv.x+=noise_water(glint_uv*0.18+vec2(TIME*0.06))*2.3;
	float glints=noise_water(glint_uv);
	float glint_filter=clamp(length(fwidth(glint_uv))*0.16,0.0,1.0);
	float broken_reflection = mix(smoothstep(0.46,0.76,glints),0.24,glint_filter);
	float spread = 24.0 + 55.0*smoothstep(0.0,100.0,length(horizontal));
	float silver = pow(moon_alignment,spread) * broken_reflection * smoothstep(1.0,8.0,length(horizontal));
	float lure = exp(-dot(p.xz-vec2(-26.0,28.0),p.xz-vec2(-26.0,28.0))/12.0);
	ALBEDO += vec3(0.26,0.36,0.46) * silver + vec3(0.045,0.24,0.15) * lure_active * lure * (0.7+0.3*sin(TIME*1.1));
}
