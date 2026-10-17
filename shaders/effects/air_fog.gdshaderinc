// Shared by dry fog and water tops: premultiplied air scatter and opacity.
uniform vec3 fog_color : source_color = vec3(0.20,0.26,0.35);
uniform float density = 0.043;
uniform float fog_clock = 0.0;
uniform float camera_submerged = 0.0;
uniform float camera_waterline = -3.72;
uniform vec2 fog_offset = vec2(0.0);
uniform float fog_shelter = 0.0;
uniform float bank_strength = 1.0;
float hash3(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
float cloud(vec3 p) {
	vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
vec4 integrate_air_fog(vec3 camera_position,vec3 ray,float scene_distance) {
	float length_to_surface = min(scene_distance, 240.0);
	float span = max(0.0,length_to_surface-2.0);
	float optical_depth = 0.0;
	vec3 scatter=vec3(0.0);
	// Quadratic spacing resolves nearby world-space wisps without screen grain.
	for (int i=0;i<16;i++) {
		float a=float(i)/16.0, b=float(i+1)/16.0;
		float step_length=(b*b-a*a)*span;
		float along = 2.0 + span*(a*a+b*b)*0.5;
		vec3 p = camera_position + ray*along;
		vec3 drift=vec3(fog_offset.x,0.0,fog_offset.y);
		float bank=cloud((p-drift)*vec3(0.024,0.09,0.040));
		float detail=cloud((p+drift*0.35)*0.17);
		float mass=smoothstep(0.32,0.76,bank*0.82+detail*0.18);
		float coast=smoothstep(-18.0,-3.0,p.y)*exp(-max(p.y-8.0,0.0)*0.075);
		// Inland cloud follows the forest/ridge band, feathering out before the rim.
		float hill=exp(-pow((p.y-32.0)/24.0,2.0))*smoothstep(8.0,30.0,p.x)
			*(1.0-smoothstep(112.0,138.0,p.z))*1.15;
		// Persistent inland wisps remain between passing banks. Coastal/rim air is unchanged.
		float shaft=(1.0-smoothstep(-30.0,-5.0,p.y))*0.035;
		// Looking up through the excavation should reveal the approaching crown.
		// A full coastal bank was reading as an opaque white ceiling from below.
		float from_shaft=(1.0-smoothstep(-80.0,-20.0,camera_position.y))
			*(1.0-smoothstep(108.0,120.0,length(camera_position.xz-vec2(0.0,196.0))));
		float upward_clearance=mix(1.0,0.55,smoothstep(0.20,0.80,ray.y));
		upward_clearance*=mix(1.0,0.28,smoothstep(400.0,900.0,scene_distance)*smoothstep(0.025,0.30,ray.y));
		// Low banks have gaps, not a globally thicker fog curtain. Near sheltered
		// air clears without clearing the exterior landscape seen through openings.
		float sheltered=mix(1.0,0.25,fog_shelter*(1.0-smoothstep(4.0,20.0,along)));
		float extinction=upward_clearance*(coast*(0.16+mass*2.4*bank_strength)+hill*(0.55+mass*1.8*bank_strength)*smoothstep(3.0,10.0,along)+shaft)*density*step_length*mix(1.0,0.22,from_shaft)*sheltered;
		// The local tangent waterline bounds air while submerged; water extinction is separate.
		extinction*=mix(1.0,step(camera_waterline,p.y),camera_submerged);
		scatter+=fog_color*mix(0.80,1.12,bank)*exp(-optical_depth)*(1.0-exp(-extinction));
		optical_depth += extinction;
	}
	return vec4(scatter,1.0-exp(-optical_depth));
}
