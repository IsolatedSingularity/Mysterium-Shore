// Existing CC0 incident panorama at production daylight energy.
// Sky-only local reflection approximation, no extra scene capture or SSR.
uniform sampler2D wet_sky : source_color, filter_linear_mipmap, repeat_enable;
uniform float wet_sky_energy = 0.18;
vec3 reflected_wet_sky(vec3 direction,float roughness) {
	vec2 uv=vec2(atan(direction.x,direction.z)/TAU+0.5,acos(clamp(direction.y,-1.0,1.0))/PI);
	return textureLod(wet_sky,uv,roughness*6.0).rgb*wet_sky_energy;
}
