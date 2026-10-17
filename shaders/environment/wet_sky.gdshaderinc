// Existing CC0 incident panorama at production daylight energy.
// Sky-only local reflection approximation, no extra scene capture or SSR.
uniform sampler2D wet_sky : source_color, filter_linear_mipmap, repeat_enable;
uniform float wet_sky_energy = 0.18;
vec3 reflected_wet_sky(vec3 direction,float roughness,float reflectance) {
	vec2 uv=vec2(atan(direction.x,direction.z)/TAU+0.5,acos(clamp(direction.y,-1.0,1.0))/PI);
	vec3 radiance=textureLod(wet_sky,uv,roughness*6.0).rgb*wet_sky_energy*reflectance;
	// HDR panorama values are linear. Compatibility's spatial output is sRGB;
	// apply attenuation before encoding, not to already encoded display values.
	return OUTPUT_IS_SRGB ? mix(radiance*12.92,1.055*pow(max(radiance,vec3(0.0)),vec3(1.0/2.4))-0.055,step(vec3(0.0031308),radiance)) : radiance;
}
