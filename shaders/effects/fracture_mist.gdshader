shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;
uniform float layer_phase = 0.0;
varying vec3 world_position;
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment() {
	vec2 p = world_position.xz;
	float drift = sin(p.x*0.006+p.y*0.017+TIME*0.09+layer_phase)*0.5+0.5;
	float wisps = sin(p.x*0.018-p.y*0.021+TIME*0.04+layer_phase)*0.5+0.5;
	float edges = smoothstep(0.0,0.16,UV.x)*smoothstep(1.0,0.84,UV.x)*smoothstep(0.0,0.22,UV.y)*smoothstep(1.0,0.75,UV.y);
	ALBEDO = vec3(0.20,0.28,0.32);
	ALPHA = edges * (0.12 + drift*0.14 + wisps*0.07);
}
