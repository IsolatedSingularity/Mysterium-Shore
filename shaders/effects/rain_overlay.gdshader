shader_type canvas_item;
render_mode unshaded, blend_add;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec2 wind_direction = vec2(-0.8, 0.2);
uniform float turbulence : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 safe_wind = length(wind_direction) > 0.001 ? normalize(wind_direction) : vec2(-0.8, 0.2);
	float slant = safe_wind.x * (0.32 + turbulence * 0.26);
	vec2 moving_uv = UV;
	moving_uv.x -= moving_uv.y * slant;
	moving_uv.y += TIME * (0.42 + intensity * 0.38);
	vec2 grid_size = vec2(27.0, 9.0);
	vec2 cell_id = floor(moving_uv * grid_size);
	vec2 local = fract(moving_uv * grid_size);
	float seed = hash12(cell_id);
	local.x = fract(local.x + seed * 0.83);
	local.y = fract(local.y + hash12(cell_id + 17.3) * 0.76);
	float curve = sin(local.y * 5.2 + seed * 6.283) * (0.13 + turbulence * 0.15);
	curve += (local.y - 0.5) * (0.10 + turbulence * 0.12);
	float thin = 1.0 - smoothstep(0.022, 0.074, abs(local.x - 0.5 - curve));
	float taper = smoothstep(0.02, 0.22, local.y) * (1.0 - smoothstep(0.47, 0.88, local.y));
	float active = step(0.78 - intensity * 0.18, seed);
	float breakup = smoothstep(-0.28, 0.35, sin(local.y * 28.0 + seed * 9.0));
	float edge_fade = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.82, UV.y);
	float gust_mask = smoothstep(0.38, 0.92, sin(UV.x * 8.0 + TIME * 0.37) * 0.5 + 0.5 + turbulence * 0.18);
	float bead = 1.0 - smoothstep(0.10, 0.25, length(vec2(local.x - 0.5 - curve, (local.y - 0.16) * 0.65)));
	float alpha = max(thin * taper * breakup, bead * 0.55) * active * edge_fade * intensity * 0.13;
	alpha *= mix(1.0, 0.62 + gust_mask * 0.72, turbulence);
	COLOR = vec4(vec3(0.55, 0.69, 0.76), alpha);
}
