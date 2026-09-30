shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
// Compatibility depth reconstruction follows Godot's advanced post-processing guide.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 fog_color : source_color = vec3(0.20,0.26,0.35);
uniform float density = 0.043;
uniform float fog_clock = 0.0;
float hash3(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
float cloud(vec3 p) {
	vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV,depth)*2.0-1.0;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc,1.0);
	view.xyz /= view.w;
	vec3 ray = normalize((INV_VIEW_MATRIX * vec4(view.xyz,0.0)).xyz);
	float length_to_surface = min(length(view.xyz), 240.0);
	float span = max(0.0,length_to_surface-2.0);
	float optical_depth = 0.0;
	vec3 scatter=vec3(0.0);
	// Quadratic spacing resolves nearby world-space wisps without screen grain.
	for (int i=0;i<16;i++) {
		float a=float(i)/16.0, b=float(i+1)/16.0;
		float step_length=(b*b-a*a)*span;
		float along = 2.0 + span*(a*a+b*b)*0.5;
		vec3 p = CAMERA_POSITION_WORLD + ray*along;
		vec3 drift=vec3(fog_clock*0.65,0.0,fog_clock*0.27);
		float bank=cloud((p-drift)*vec3(0.044,0.07,0.044));
		float detail=cloud((p+drift*0.35)*0.17);
		float mass=smoothstep(0.20,0.77,bank*0.82+detail*0.18);
		float coast=smoothstep(-18.0,-3.0,p.y)*exp(-max(p.y-8.0,0.0)*0.075);
		float shaft=(1.0-smoothstep(-30.0,-5.0,p.y))*0.035;
		// Looking up through the excavation should reveal the approaching crown.
		// A full coastal bank was reading as an opaque white ceiling from below.
		float from_shaft=(1.0-smoothstep(-80.0,-20.0,CAMERA_POSITION_WORLD.y))
			*(1.0-smoothstep(108.0,120.0,length(CAMERA_POSITION_WORLD.xz-vec2(0.0,196.0))));
		float upward_clearance=mix(1.0,0.55,smoothstep(0.20,0.80,ray.y));
		upward_clearance*=mix(1.0,0.28,smoothstep(400.0,900.0,length(view.xyz))*smoothstep(0.025,0.30,ray.y));
		float extinction=upward_clearance*(coast*(0.20+mass*2.4)+shaft)*density*step_length*mix(1.0,0.22,from_shaft);
		scatter+=fog_color*mix(0.80,1.12,bank)*exp(-optical_depth)*(1.0-exp(-extinction));
		optical_depth += extinction;
	}
	ALBEDO = scatter/max(1.0-exp(-optical_depth),0.00001);
	ALPHA = 1.0-exp(-optical_depth);
}
