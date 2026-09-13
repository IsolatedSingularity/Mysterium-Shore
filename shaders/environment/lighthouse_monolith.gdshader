shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 base_color : source_color = vec3(0.09, 0.13, 0.15);
uniform float emission_strength = 0.0;
uniform vec3 tower_base = vec3(-4500.0, -90.0, 2400.0);
uniform float tower_height = 28000.0;
uniform vec3 watcher = vec3(0.0);
uniform float watch = 0.0;
uniform float max_bend = 1.3962634;
uniform bool paint_bands = false;
varying vec3 world_position;
varying vec3 curved_normal;
varying vec3 masonry_position;

void vertex() {
	masonry_position = VERTEX;
	float axial = max(0.0,VERTEX.y-tower_height*0.87);
	float t = min(VERTEX.y / tower_height,0.87);
	float bend = watch * max_bend;
	float arc_t = clamp(t - 0.38, 0.0, 0.49);
	float angle = bend * arc_t / 0.49;
	vec3 toward = normalize(vec3(watcher.x-tower_base.x, 0.0, watcher.z-tower_base.z));
	toward=vec3(toward.x*cos(0.42)+toward.z*sin(0.42),0.0,-toward.x*sin(0.42)+toward.z*cos(0.42));
	vec3 center = tower_base + vec3(0.0, t*tower_height, 0.0);
	if (bend > 0.0001) {
		float radius = tower_height * 0.49 / bend;
		center = tower_base + vec3(0.0, min(t,0.38)*tower_height + radius*sin(angle), 0.0);
		center += toward * radius * (1.0-cos(angle));
	}
	vec3 tangent = vec3(0.0,cos(angle),0.0) + toward*sin(angle);
	vec3 across = normalize(cross(tangent, vec3(0.0, 0.0, 1.0)));
	vec3 side = normalize(cross(across, tangent));
	world_position = center + tangent*axial + across * VERTEX.x + side * VERTEX.z;
	curved_normal = across * NORMAL.x + tangent * NORMAL.y + side * NORMAL.z;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world_position, 1.0);
}

void fragment() {
	float facet = dot(normalize(curved_normal), normalize(vec3(-0.6, 0.3, -0.8))) * 0.5 + 0.5;
	vec3 paint = base_color;
	if (paint_bands) {
		float band = step(0.5, fract(masonry_position.y / tower_height * 4.0 + 0.15));
		paint = mix(base_color, vec3(0.23,0.075,0.06), band);
	}
	if (emission_strength > 0.1) paint = mix(base_color,vec3(0.72,0.08,0.04),smoothstep(0.25,0.9,watch));
	vec3 stone = paint * mix(0.36, 1.0, facet);
	float mortar = smoothstep(0.94,0.995,sin(masonry_position.y*0.0012+sin(masonry_position.x*0.0012)));
	float runoff = pow(0.5+0.5*sin(masonry_position.x*0.0017+sin(masonry_position.z*0.0007)),12.0);
	stone *= 1.0 - (mortar*0.16 + runoff*0.22) * (1.0-step(0.1,emission_strength));
	float veil = pow(0.5 + 0.5 * sin(world_position.y * 0.004 + world_position.x * 0.0008 + TIME * 0.021), 12.0);
	float distance_mist = smoothstep(500.0, 16000.0, distance(CAMERA_POSITION_WORLD, world_position));
	stone = mix(stone, vec3(0.13, 0.18, 0.20), distance_mist * 0.32 + veil * 0.18);
	float foundation_mist = 1.0 - smoothstep(-100.0, 650.0, world_position.y);
	stone = mix(stone, vec3(0.14, 0.19, 0.21), foundation_mist * 0.60);
	ALBEDO = stone + paint * emission_strength * (0.85 + 0.15 * sin(TIME * 0.22));
}
