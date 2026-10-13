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
uniform bool aftermath_active = false;
uniform int lantern_state = 0; // STATIC, RED, BLACK, WHITE; lantern contents only.
uniform float signal_tick = 0.0;
uniform float static_amount = 0.0;
uniform float light_level = 0.65;
uniform float reveal_height = 1000000000.0;
uniform vec3 render_eye = vec3(0.0);
uniform float render_scale = 0.015;
varying vec3 world_position;
varying vec3 curved_normal;
varying vec3 masonry_position;

void vertex() {
	// Node hierarchy owns the complete rigid pose and camera-relative scale.
	// Default MODELVIEW projection and the engine's CPU bounds use this same mesh.
	masonry_position = VERTEX;
	vec3 rendered = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_position = render_eye + (rendered - render_eye) / render_scale;
	curved_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	if (masonry_position.y > reveal_height) discard;
	float facet = dot(normalize(curved_normal), normalize(vec3(-0.6, 0.3, -0.8))) * 0.5 + 0.5;
	vec3 paint = base_color;
	if (paint_bands) {
		float band = step(0.5, fract(UV.y / tower_height * 4.0 + 0.15));
		paint = mix(base_color, vec3(0.23,0.075,0.06), band);
		if (aftermath_active) paint=mix(vec3(0.53,0.57,0.58),vec3(0.035,0.13,0.32),band);
	}
	if (emission_strength > 0.1) paint = mix(base_color,attention_color,red_attention);
	vec3 stone = paint * mix(0.36, 1.0, facet);
	// Plain painted masonry: no organic noise or moving world-space sine veil.
	// At colossal magnification those patterns read as veins, not weathering.
	float distance_mist = smoothstep(500.0, 16000.0, distance(CAMERA_POSITION_WORLD, world_position));
	stone = mix(stone, vec3(0.13, 0.18, 0.20), distance_mist * 0.10);
	float foundation_mist = 1.0 - smoothstep(-100.0, 650.0, world_position.y);
	stone = mix(stone, vec3(0.14, 0.19, 0.21), foundation_mist * 0.60);
	if (reef) {
		float wash=exp(-pow((world_position.y-50.0)/380.0,2.0));
		float breakup=0.5+0.5*sin(masonry_position.x*0.00013+sin(masonry_position.z*0.00021)+TIME*0.3);
		stone=mix(stone,vec3(0.26,0.34,0.35),wash*breakup*0.55);
	}
	ALBEDO = stone + paint * emission_strength * (1.0+finale_pressure*0.8) * (0.85 + 0.15 * sin(TIME * 0.22));
	if (aftermath_active && emission_strength>0.1) {
		vec2 cell=floor(vec2(UV.x,UV.y)/1500.0);
		float signal=fract(sin(dot(cell,vec2(127.1,311.7))+signal_tick*74.7)*43758.5453);
		vec3 pixels=mix(vec3(0.018,0.03,0.05),vec3(0.85,0.94,1.0),step(0.48,signal));
		ALBEDO=mix(vec3(0.72,0.80,0.86),pixels,static_amount)*light_level;
		if (lantern_state==1) ALBEDO=vec3(1.0,0.012,0.003)*light_level;
		if (lantern_state==2) ALBEDO=vec3(0.0);
		if (lantern_state==3) ALBEDO=vec3(0.84,0.93,1.0)*light_level;
	}
}
