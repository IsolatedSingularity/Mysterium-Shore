shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 beam_color : source_color = vec3(0.93, 0.88, 0.71);
uniform float beam_opacity : hint_range(0.0, 1.0) = 0.14;
uniform float beam_softness : hint_range(0.1, 1.0) = 0.78;
uniform float beam_length = 720.0;
uniform float beam_radius = 26.0;
uniform float beam_source_radius = 0.9;

varying vec3 local_position;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

void vertex() {
	local_position = VERTEX;
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 rendered=CAMERA_POSITION_WORLD+(world-CAMERA_POSITION_WORLD)*0.015;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(rendered,1.0);
}

void fragment() {
	float half_length = beam_length * 0.5;
	float along = clamp((local_position.y + half_length) / max(beam_length, 0.001), 0.0, 1.0);
	float end_fade = smoothstep(0.0, 0.025, along) * (1.0 - smoothstep(0.45, 1.0, along));
	float radius = max(length(local_position.xz), 0.001);
	float radius_limit = mix(beam_source_radius, beam_radius, along);
	// A cone's shell sits AT radius_limit. Density must come from the view
	// through the volume, not radial falloff evaluated on that shell.
	float edge = pow(clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 0.7);
	float mist_a = sin(along * 47.0 - TIME * 0.72) * 0.5 + 0.5;
	float mist_b = sin(along * 113.0 + TIME * 0.39 + hash21(vec2(floor(along * 17.0), 4.2)) * 5.0) * 0.5 + 0.5;
	float mist = 0.68 + mist_a * 0.18 + mist_b * 0.14;
	float slow_breath = 0.93 + sin(TIME * 0.22 + along * 7.0) * 0.07;
	float density = exp(-along*2.2) * end_fade * pow(max(edge, 0.0), 1.35) * mist * slow_breath;
	ALBEDO = beam_color;
	EMISSION = beam_color * density;
	ALPHA = density * beam_opacity;
}
