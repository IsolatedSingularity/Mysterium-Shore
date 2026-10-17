shader_type spatial;
render_mode cull_disabled;
uniform vec3 dry_stone : source_color = vec3(0.22,0.27,0.28);
uniform vec3 damp_stone : source_color = vec3(0.045,0.09,0.115);
uniform vec3 pale_pebble : source_color = vec3(0.40,0.44,0.42);
uniform vec3 rust_pebble : source_color = vec3(0.24,0.145,0.105);
uniform float sea_clock=0.0;
uniform float wind_strength=0.65;
uniform vec4 waves[6];
uniform sampler2D sand_albedo : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D beach_albedo : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D beach_normal : hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D beach_rough : filter_linear_mipmap,repeat_enable;
uniform sampler2D shingle_albedo : source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D shingle_normal : hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D shingle_rough : filter_linear_mipmap,repeat_enable;
uniform float weather_saturation=0.65;
uniform float weather_film=0.35;
uniform float weather_clock=0.0;
uniform vec2 drainage_center=vec2(-12.30245,122.0);
#include "res://shaders/environment/coastal_surf.gdshaderinc"
varying vec3 world_position;
float hash21(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
void fragment() {
	vec2 p = world_position.xz;
	float damp = 1.0 - smoothstep(-4.0, -0.5, world_position.y);
	vec3 color = mix(dry_stone, damp_stone, damp);
	float near_detail = 1.0 - smoothstep(8.0, 30.0, distance(CAMERA_POSITION_WORLD,world_position));
	vec2 cell = floor(p * 6.0);
	vec2 local = fract(p * 6.0);
	float nearest = 10.0;
	float seed = 0.0;
	vec2 pebble_normal = vec2(0.0);
	for(int x=-1;x<=1;x++){
		for(int y=-1;y<=1;y++){
			vec2 offset=vec2(float(x),float(y));
			vec2 site=vec2(hash21(cell+offset),hash21(cell+offset+vec2(91.7,16.3)));
			vec2 delta=(local-offset-site)*vec2(0.85,1.25);
			float d=dot(delta,delta);
			if(d<nearest){nearest=d; seed=site.x; pebble_normal=delta;}
		}
	}
	float pebble = 1.0-smoothstep(0.10,0.22,sqrt(nearest));
	float rim = smoothstep(0.11,0.15,sqrt(nearest))*(1.0-smoothstep(0.15,0.2,sqrt(nearest)));
	vec3 grain = mix(pale_pebble,rust_pebble,step(0.88,seed));
	grain *= 0.58+clamp(-pebble_normal.x-pebble_normal.y,0.0,0.4);
	color = mix(color,grain,pebble*near_detail*0.65);
	color += vec3(0.075,0.08,0.10)*rim*near_detail*damp;
	color *= 0.92 + 0.08 * sin(p.y*0.08+p.x*0.22);
	// Finite recent high-water history: retreat leaves a draining wet film.
	float wet=0.0;
	float fresh=0.0;
	float current_water=-10.0;
	if(world_position.y>-5.5 && world_position.y<-2.0) {
	 current_water=ocean_height(p,sea_clock,wind_strength,waves);
	 for(int i=0;i<5;i++) {
	  float age=float(i)*1.2;
	  float reached=ocean_height(p,sea_clock-age,wind_strength,waves)-world_position.y;
	  wet=max(wet,smoothstep(-0.06,0.10,reached)*exp(-age*0.22));
	  fresh=max(fresh,smoothstep(-0.03,0.06,reached)*exp(-age*1.1));
	 }
	}
	color*=mix(1.0,0.66,wet);
	float residue=fresh*smoothstep(-0.04,0.10,world_position.y-current_water);
	float lace=hash21(floor(p*3.0));
	residue*=smoothstep(0.28,0.72,lace)*near_detail;
	color=mix(color,vec3(0.46,0.54,0.55),residue*0.70);
	EMISSION=vec3(0.08,0.10,0.11)*residue;
	float sand=exp(-pow((p.y-28.0)/9.0,2.0))*smoothstep(-3.0,-1.0,world_position.y);
	vec3 sand_color=texture(sand_albedo,p/2.0).rgb*vec3(0.68,0.73,0.76);
	color=mix(color,sand_color,sand*0.55);
	// One surveyed substrate patch. Mapped in metres, independent of mesh density.
	float site=smoothstep(18.0,22.0,p.y)*(1.0-smoothstep(36.0,41.0,p.y));
	site*=smoothstep(-18.0,-15.0,p.x)*(1.0-smoothstep(-7.0,-4.5,p.x));
	float deposition=(1.0-smoothstep(-2.2,-0.9,world_position.y));
	vec3 fine=texture(beach_albedo,p/2.14).rgb;
	vec3 coarse=texture(shingle_albedo,p/3.0).rgb;
	vec3 substrate=mix(coarse,fine,deposition)*vec3(0.83,0.88,0.90);
	substrate*=1.0-weather_saturation*0.16-wet*0.20;
	color=mix(color,substrate,site);
	vec3 mapped=mix(texture(shingle_normal,p/3.0).xyz,texture(beach_normal,p/2.14).xyz,deposition)*2.0-1.0;
	vec3 wn=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	if(wn.y<0.0) wn=-wn;
	vec3 tangent=normalize(vec3(1,0,0)-wn*wn.x);
	vec3 bitangent=normalize(cross(tangent,wn));
	vec3 detailed=normalize(tangent*mapped.x+bitangent*mapped.y+wn*max(mapped.z,0.2));
	NORMAL=normalize(mat3(VIEW_MATRIX)*normalize(mix(wn,detailed,site*near_detail*0.55)));
	ALBEDO = color*(1.0-weather_saturation*0.14*(1.0-wet));
	ROUGHNESS = mix(mix(0.96,0.60,damp),0.24,wet);
	ROUGHNESS=mix(ROUGHNESS,max(0.82,ROUGHNESS),sand*(1.0-wet));
	float scanned=mix(texture(shingle_rough,p/3.0).r,texture(beach_rough,p/2.14).r,deposition);
	ROUGHNESS=mix(ROUGHNESS,mix(max(scanned,0.72),0.34,wet),site);
	SPECULAR = mix(mix(0.10,0.26,damp),0.50,wet);
	// Rain response is restricted above the existing tidal optical band.
	float rain_zone=smoothstep(-2.0,-1.7,world_position.y);
	float pocket=1.0-smoothstep(0.9,1.8,length((p-drainage_center)/vec2(1.0,1.35)));
	ALBEDO*=1.0-pocket*weather_saturation*0.18;
	float film=weather_film*(0.12+pocket*0.28)*(1.0-pebble*0.75)*rain_zone;
	ROUGHNESS=mix(ROUGHNESS,0.28,film);
	SPECULAR=mix(SPECULAR,0.50,clamp(weather_film*rain_zone,0.0,1.0));
}
