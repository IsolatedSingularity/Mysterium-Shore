shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture,filter_nearest;
uniform float abyss_influence = 0.0;
uniform float underwater_depth = 0.0;
uniform float red_water = 0.0;
uniform float camera_immersion = 0.0;
uniform float red_depth_absorption : hint_range(0.0, 0.3) = 0.018; // inverse metres; readable 8 m bed
uniform float attention_pulse = 0.0;
// Stationary ordered dither: coast is explicitly approved at 0.96, depth preview peaks at 1.08.
uniform float chasm_depth : hint_range(0.0, 1.0) = 0.0;
uniform float deep_dither_amplitude : hint_range(0.8, 1.1) = 1.08;
uniform vec4 drops[16];
uniform float drop_slant = 0.0;
void fragment() {
	vec2 uv=SCREEN_UV;
	vec2 displacement=vec2(0.0);
	float glint=0.0;
	// Independently spawned lens droplets, each with its own position and life.
	for(int i=0;i<16;i++){
		vec4 drop=drops[i];
		vec2 q=(uv-drop.xy)*vec2(1.77778,1.0);
		q.x-=q.y*drop_slant;
		float radius=max(drop.z,0.0001);
		vec2 bead=q/vec2(radius,radius*1.3);
		float d=length(bead);
		float body=(1.0-smoothstep(0.65,1.0,d))*drop.w;
		float tail=(1.0-smoothstep(radius*0.12,radius*0.40,abs(q.x)))
			*smoothstep(-radius*7.0,-radius*1.0,q.y)*(1.0-smoothstep(-radius,0.0,q.y))*drop.w;
		displacement+=bead*body*0.0017+vec2(0.0007,0.0)*tail;
		glint+=(1.0-smoothstep(0.035,0.15,abs(d-0.82)))*max(0.0,-bead.y)*drop.w*0.018;
	}
	float submerged=mix(smoothstep(0.0,0.3,underwater_depth),camera_immersion,red_water);
	displacement+=vec2(sin(uv.y*19.0+TIME*1.7),cos(uv.x*17.0-TIME*1.3))*0.0025*submerged;
	vec2 sample_uv=clamp(uv+displacement,vec2(0.004),vec2(0.996));
	vec3 color=texture(screen_texture,sample_uv).rgb;
	vec3 blur=(texture(screen_texture,sample_uv+vec2(0.002,0.0)).rgb+texture(screen_texture,sample_uv-vec2(0.002,0.0)).rgb)*0.5;
	color=mix(color,blur,submerged*0.32);
	// Spatial murk lives in coastal_fog; this pass models light lost with eye
	// depth. Avoid the old double absorption crushing nearby route silhouettes.
	vec3 ocean_tint=vec3(0.48,0.79,0.83)*max(0.30,exp(-underwater_depth*0.10));
	vec3 red_tint=vec3(0.92,0.52,0.45)*exp(-red_depth_absorption*vec3(1.0,3.6,4.3)*min(underwater_depth,12.0));
	color*=mix(vec3(1.0),mix(ocean_tint,red_tint,red_water),submerged);
	color*=1.0-attention_pulse*0.20;
	color+=vec3(0.65,0.8,1.0)*glint;
	// Stable tonal steps. Spatial pixels come from the real 480x270 viewport.
	// 20% wider tonal steps; unchanged pixel size, stationary ordered dither.
	ivec2 cell=ivec2(mod(FRAGCOORD.xy,4.0));
	float bayer[16]=float[16](0.0,8.0,2.0,10.0,12.0,4.0,14.0,6.0,3.0,11.0,1.0,9.0,15.0,7.0,13.0,5.0);
	float threshold=(bayer[cell.y*4+cell.x]+0.5)/16.0-0.5;
	float steps=47.0/1.2;
	color=floor(color*steps+0.5+threshold*mix(0.96,deep_dither_amplitude,chasm_depth))/steps;
	vec2 p=uv*2.0-1.0;
	float vignette=1.0-smoothstep(0.35,1.6,dot(p,p))*0.18;
	COLOR=vec4(color*vignette,1.0);
}
