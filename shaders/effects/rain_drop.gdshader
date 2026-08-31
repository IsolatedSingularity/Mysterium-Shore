shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float opacity : hint_range(0.0, 1.0) = 0.20;
uniform float gust : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV - vec2(0.5);
	float curve = sin((UV.y * 2.35 + UV.x * 0.4) * 3.14159) * (0.17 + gust * 0.15);
	curve += (UV.y - 0.5) * (0.12 + gust * 0.18);
	float body = 1.0 - smoothstep(0.045, 0.13, abs(p.x - curve));
	float tapered = smoothstep(0.02, 0.24, UV.y) * (1.0 - smoothstep(0.70, 0.98, UV.y));
	float fractured = 0.48 + 0.52 * smoothstep(-0.25, 0.42, sin(UV.y * 39.0 + UV.x * 11.0));
	float bead = 1.0 - smoothstep(0.13, 0.32, length(vec2(p.x - curve, (UV.y - 0.17) * 0.62)));
	float alpha = max(body * tapered * fractured, bead * 0.72) * opacity;
	ALBEDO = mix(vec3(0.34, 0.47, 0.53), vec3(0.72, 0.82, 0.84), UV.y);
	ALPHA = alpha;
}
