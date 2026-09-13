shader_type spatial;
render_mode cull_disabled;
uniform vec3 dry_stone : source_color = vec3(0.22,0.27,0.28);
uniform vec3 damp_stone : source_color = vec3(0.045,0.09,0.115);
uniform vec3 pale_pebble : source_color = vec3(0.40,0.44,0.42);
uniform vec3 rust_pebble : source_color = vec3(0.24,0.145,0.105);
varying vec3 world_position;
float hash21(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment() {
	vec2 p = world_position.xz;
	float damp = 1.0 - smoothstep(-4.0, -0.5, world_position.y);
	vec3 color = mix(dry_stone, damp_stone, damp);
	float near_detail = 1.0 - smoothstep(8.0, 30.0, distance(CAMERA_POSITION_WORLD,world_position));
	vec2 cell = floor(p * 6.0);
	vec2 local = fract(p * 6.0);
	float nearest = 10.0;
	float seed = 0.0;
	vec2 pebble_normal = vec2(0.0);
	for(int x=-1;x<=1;x++){
		for(int y=-1;y<=1;y++){
			vec2 offset=vec2(float(x),float(y));
			vec2 site=vec2(hash21(cell+offset),hash21(cell+offset+vec2(91.7,16.3)));
			vec2 delta=(local-offset-site)*vec2(0.85,1.25);
			float d=dot(delta,delta);
			if(d<nearest){nearest=d; seed=site.x; pebble_normal=delta;}
		}
	}
	float pebble = 1.0-smoothstep(0.10,0.22,sqrt(nearest));
	float rim = smoothstep(0.11,0.15,sqrt(nearest))*(1.0-smoothstep(0.15,0.2,sqrt(nearest)));
	vec3 grain = mix(pale_pebble,rust_pebble,step(0.88,seed));
	grain *= 0.58+clamp(-pebble_normal.x-pebble_normal.y,0.0,0.4);
	color = mix(color,grain,pebble*near_detail*0.65);
	color += vec3(0.075,0.08,0.10)*rim*near_detail*damp;
	color *= 0.92 + 0.08 * sin(p.y*0.08+p.x*0.22);
	ALBEDO = color;
	ROUGHNESS = mix(0.96,0.60,damp);
	SPECULAR = mix(0.10,0.26,damp);
}
