shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 void_color : source_color = vec3(0.001, 0.008, 0.014);
uniform vec3 cold_color : source_color = vec3(0.012, 0.075, 0.092);
uniform vec3 sheen_color : source_color = vec3(0.06, 0.24, 0.27);

varying vec3 world_position;
varying float disturbance;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0)), f.x), f.y);
}

void vertex() {
	vec3 origin = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float slow = sin(origin.x * 0.071 + origin.z * 0.043 - TIME * 0.19);
	float cross = sin(origin.x * -0.037 + origin.z * 0.094 + TIME * 0.13);
	float fine = sin(origin.x * 0.23 + origin.z * 0.18 - TIME * 0.31);
	disturbance = slow * 0.48 + cross * 0.37 + fine * 0.15;
	VERTEX.y += disturbance * 0.16;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_position.xz;
	float drift_a = value_noise(p * 0.038 + vec2(TIME * 0.012, -TIME * 0.007));
	float drift_b = value_noise(p * 0.092 + vec2(-TIME * 0.009, TIME * 0.014));
	float interference = sin(p.x * 0.19 + drift_a * 7.0) * sin(p.y * 0.16 - drift_b * 6.0);
	float vein = pow(max(interference * 0.5 + 0.5, 0.0), 7.0);
	float body_mix = clamp(0.20 + drift_a * 0.34 + drift_b * 0.18 + disturbance * 0.10, 0.0, 0.72);
	vec3 color = mix(void_color, cold_color, body_mix);
	color = mix(color, sheen_color, vein * 0.20);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.2);
	color += sheen_color * fresnel * (0.10 + drift_b * 0.11);
	ALBEDO = floor(color * 31.0 + 0.5) / 31.0;
	ROUGHNESS = mix(0.28, 0.62, drift_a);
	SPECULAR = 0.72 + fresnel * 0.20;
}
