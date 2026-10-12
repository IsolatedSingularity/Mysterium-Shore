// Texture contains the actual ExcavatedThroat vertices, including its TAU seam.
uniform sampler2D wall_vertices : filter_nearest, repeat_disable;
uniform int wall_columns = 160;
uniform float wall_row_height = 5.0;
uniform float water_inner_radius = 80.0;
uniform float water_seal = 0.09;
uniform float water_base_level = -114.5;
uniform float red_wave_gain = 1.02;
uniform float red_phase_speed = 1.05;
uniform float red_crest_sharpness = 0.18;

float red_phase_clock() {
	float age=max(disturbance_age,0.0);
	float ramp=min(age,2.0);
	return sea_clock*0.67+(red_phase_speed-0.67)*(ramp*ramp*ramp/4.0+max(age-2.0,0.0)-ramp*ramp*ramp*ramp/16.0);
}

float cross2(vec2 a, vec2 b) { return a.x*b.y-a.y*b.x; }
float wall_radius(vec2 direction, float height) {
	float angle=mod(atan(direction.x,-direction.y)+TAU,TAU);
	int col=min(int(angle*float(wall_columns)/TAU),wall_columns-1);
	int row=clamp(int(floor(-height/wall_row_height)),0,textureSize(wall_vertices,0).y-2);
	float t=clamp((-height-float(row)*wall_row_height)/wall_row_height,0.0,1.0);
	vec3 a=texelFetch(wall_vertices,ivec2(col,row),0).xyz;
	vec3 b=texelFetch(wall_vertices,ivec2(col+1,row),0).xyz;
	vec3 c=texelFetch(wall_vertices,ivec2(col,row+1),0).xyz;
	vec3 d=texelFetch(wall_vertices,ivec2(col+1,row+1),0).xyz;
	bool first=cross2(direction,mix(b,c,t).xz)>=0.0;
	vec3 origin=first?a:b;
	vec3 normal=first?cross(b-a,c-a):cross(d-b,c-b);
	return (dot(normal,origin)-normal.y*height)/dot(normal.xz,direction);
}

float boundary_wave_height(vec2 p) {
	float value=water_base_level+rise;
	for(int i=0;i<6;i++) {
		vec4 w=waves[i];
		float phase=dot(p,w.xy)-red_phase_clock()*sqrt(9.81*length(w.xy))+w.w;
		value+=(sin(phase)+red_crest_sharpness*agitation*sin(2.0*phase))*w.z*red_wave_gain*(1.0+agitation*1.3);
	}
	float radius=length(p-vec2(0.0,196.0));
	value+=sin(radius*0.24-sea_clock*1.8)*0.35*agitation;
	float ripple_distance=(radius-disturbance_age*15.0)/4.0;
	value+=0.3*exp(-ripple_distance*ripple_distance)*sin(radius*0.65-disturbance_age*5.0)*step(0.0,disturbance_age);
	return value;
}

vec2 sealed_boundary(vec2 direction) {
	float radius=wall_radius(direction,water_base_level+rise)+water_seal;
	for(int iteration=0;iteration<4;iteration++) {
		float height=boundary_wave_height(vec2(0.0,196.0)+direction*radius);
		radius=wall_radius(direction,height)+water_seal;
	}
	return direction*radius;
}
