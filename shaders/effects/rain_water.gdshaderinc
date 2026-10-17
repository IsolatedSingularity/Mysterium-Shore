// Read the production ocean's clock and coefficients. No independent wave timer.
uniform float rain_sea_clock = 0.0;
uniform float rain_sea_wind = 0.65;
uniform vec4 rain_waves[6];
#include "res://shaders/environment/coastal_surf.gdshaderinc"
vec3 rain_contact(vec3 point, float kind) {
	if(kind>1.5) point.y=ocean_height(point.xz,rain_sea_clock,rain_sea_wind,rain_waves)+0.018;
	return point;
}
