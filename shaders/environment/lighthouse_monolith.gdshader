shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 base_color : source_color = vec3(0.09, 0.13, 0.15);
uniform float emission_strength = 0.0;
uniform vec3 tower_base = vec3(-4500.0, -90.0, 2400.0);
uniform float tower_height = 28000.0;
uniform vec3 watcher = vec3(0.0);
uniform float watch = 0.0;
uniform float max_bend = 1.3962634;
uniform float bend_start = 0.16;
uniform float crown_root = 0.87;
uniform float crown_stretch = 1.5;
uniform bool reef = false;
uniform bool paint_bands = false;
uniform float red_attention = 0.0;
uniform vec3 crown_shift = vec3(0.0);
uniform bool roof_optic = false;
uniform float finale_pressure = 0.0;
varying vec3 world_position;
varying vec3 curved_normal;
varying vec3 masonry_position;

void vertex() {
	masonry_position = VERTEX;
	float axial = max(0.0,VERTEX.y-tower_height*crown_root);
	float t = min(VERTEX.y / tower_height,crown_root);
	float bend = watch * max_bend;
	float arc_length = crown_root-bend_start;
	float arc_t = clamp(t - bend_start, 0.0, arc_length);
	float angle = bend * arc_t / arc_length;
	vec3 toward = normalize(vec3(watcher.x-tower_base.x, 0.0, watcher.z-tower_base.z));
	vec3 center = tower_base + vec3(0.0, t*tower_height, 0.0);
	if (bend > 0.0001) {
		float radius = tower_height * arc_length / bend;
		center = tower_base + vec3(0.0, min(t,bend_start)*tower_height + radius*sin(angle), 0.0);
		center += toward * radius * (1.0-cos(angle));
	}
	vec3 tangent = vec3(0.0,cos(angle),0.0) + toward*sin(angle);
	// Rotate the original cross-section around a fixed bend-plane axis.
	// Unlike a world-Z cross product this frame cannot twist at a deep bow.
	vec3 axis = cross(vec3(0.0,1.0,0.0),toward);
	vec3 x = vec3(1.0,0.0,0.0), z = vec3(0.0,0.0,1.0);
	vec3 across = x*cos(angle)+cross(axis,x)*sin(angle)+axis*dot(axis,x)*(1.0-cos(angle));
	vec3 side = z*cos(angle)+cross(axis,z)*sin(angle)+axis*dot(axis,z)*(1.0-cos(angle));
	world_position = center + tangent*axial*crown_stretch + across * VERTEX.x + side * VERTEX.z;
	world_position += crown_shift*smoothstep(bend_start,crown_root,t);
	curved_normal = across * NORMAL.x + tangent * NORMAL.y + side * NORMAL.z;
	// Camera-relative distance compression preserves every projected dimension
	// while keeping this unreachable landmark out of the imprecise far depth range.
	vec3 render_position=CAMERA_POSITION_WORLD+(world_position-CAMERA_POSITION_WORLD)*0.015;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(render_position, 1.0);
}

void fragment() {
	float facet = dot(normalize(curved_normal), normalize(vec3(-0.6, 0.3, -0.8))) * 0.5 + 0.5;
	vec3 paint = base_color;
	if (paint_bands) {
		float band = step(0.5, fract(masonry_position.y / tower_height * 4.0 + 0.15));
		paint = mix(base_color, vec3(0.23,0.075,0.06), band);
	}
	if (emission_strength > 0.1) paint = mix(base_color,vec3(0.72,0.08,0.04),red_attention);
	vec3 stone = paint * mix(0.36, 1.0, facet);
	float mortar = smoothstep(0.94,0.995,sin(masonry_position.y*0.0012+sin(masonry_position.x*0.0012)));
	float runoff = pow(0.5+0.5*sin(masonry_position.x*0.0017+sin(masonry_position.z*0.0007)),12.0);
	stone *= 1.0 - (mortar*0.16 + runoff*0.22) * (1.0-step(0.1,emission_strength));
	float veil = pow(0.5 + 0.5 * sin(world_position.y * 0.004 + world_position.x * 0.0008 + TIME * 0.021), 12.0);
	float distance_mist = smoothstep(500.0, 16000.0, distance(CAMERA_POSITION_WORLD, world_position));
	stone = mix(stone, vec3(0.13, 0.18, 0.20), distance_mist * 0.10 + veil * 0.035);
	float foundation_mist = 1.0 - smoothstep(-100.0, 650.0, world_position.y);
	stone = mix(stone, vec3(0.14, 0.19, 0.21), foundation_mist * 0.60);
	if (reef) {
		float wash=exp(-pow((world_position.y-50.0)/380.0,2.0));
		float breakup=0.5+0.5*sin(masonry_position.x*0.00013+sin(masonry_position.z*0.00021)+TIME*0.3);
		stone=mix(stone,vec3(0.26,0.34,0.35),wash*breakup*0.55);
	}
	ALBEDO = stone + paint * emission_strength * (0.85 + 0.15 * sin(TIME * 0.22));
	if (roof_optic) {
		// An opening optical shutter reveals concentric glass inside the roof.
		// This keeps a visible face when its outer cap points down into the shaft.
		float radial=length(masonry_position.xz);
		float opening=smoothstep(0.20,0.95,finale_pressure);
		float aperture=(1.0-smoothstep(16000.0,18500.0,radial))*opening;
		float rings=0.80+0.20*cos(radial*0.0018);
		ALBEDO=mix(ALBEDO,vec3(0.82,0.025,0.012)*rings,aperture);
	}
}
