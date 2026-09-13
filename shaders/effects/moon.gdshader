shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float disc = 1.0 - smoothstep(0.68, 0.71, r);
	float crater = sin(p.x * 31.0 + sin(p.y * 18.0)) * sin(p.y * 23.0) * 0.06;
	ALBEDO = vec3(0.65, 0.76, 0.80) * (0.9 + crater);
	EMISSION = ALBEDO * 0.45;
	ALPHA = disc * 0.85 + (1.0 - disc) * exp(-r * r * 5.0) * 0.10;
}
