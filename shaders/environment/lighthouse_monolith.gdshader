shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 base_color : source_color = vec3(0.09, 0.13, 0.15);
uniform float emission_strength = 0.0;
uniform float tower_height = 286000.0;
uniform bool reef = false;
uniform bool paint_bands = false;
uniform float red_attention = 0.0;
uniform vec3 attention_color : source_color = vec3(0.93,0.2,0.1);
uniform float finale_pressure = 0.0;
uniform vec3 render_eye = vec3(0.0);
uniform float render_scale = 0.015;
varying vec3 world_position;
varying vec3 curved_normal;
varying vec3 masonry_position;

float weather_hash(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float weather_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(mix(weather_hash(i), weather_hash(i+vec3(1,0,0)), f.x),
		mix(weather_hash(i+vec3(0,1,0)), weather_hash(i+vec3(1,1,0)), f.x), f.y),
		mix(mix(weather_hash(i+vec3(0,0,1)), weather_hash(i+vec3(1,0,1)), f.x),
		mix(weather_hash(i+vec3(0,1,1)), weather_hash(i+vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	// Node hierarchy owns the complete rigid pose and camera-relative scale.
	// Default MODELVIEW projection and the engine's CPU bounds use this same mesh.
	masonry_position = VERTEX;
	vec3 rendered = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_position = render_eye + (rendered - render_eye) / render_scale;
	curved_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float facet = dot(normalize(curved_normal), normalize(vec3(-0.6, 0.3, -0.8))) * 0.5 + 0.5;
	vec3 paint = base_color;
	if (paint_bands) {
		float band = step(0.5, fract(UV.y / tower_height * 4.0 + 0.15));
		paint = mix(base_color, vec3(0.23,0.075,0.06), band);
	}
	if (emission_strength > 0.1) paint = mix(base_color,attention_color,red_attention);
	vec3 stone = paint * mix(0.36, 1.0, facet);
	// Rest-height coordinates continue across recessed joints. Low contrast,
	// short-correlated cells replace the giant nested-sine veins. Filter fine
	// variation as it becomes smaller than a pixel, avoiding crawling detail.
	vec3 rest = vec3(masonry_position.x, paint_bands ? UV.y : masonry_position.y, masonry_position.z);
	vec3 detail = rest / 420.0;
	float resolved = 1.0-smoothstep(0.4,1.2,length(fwidth(detail)));
	float weathering = 0.055*weather_noise(rest/1800.0) + 0.035*mix(0.5,weather_noise(detail+vec3(13,7,29)),resolved);
	stone *= 1.0 - weathering * (1.0-step(0.1,emission_strength));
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
	ALBEDO = stone + paint * emission_strength * (1.0+finale_pressure*0.8) * (0.85 + 0.15 * sin(TIME * 0.22));
}
