shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_opaque;
uniform sampler2D anatomy : source_color, filter_linear_mipmap;
uniform int tissue = 0; // front, cortex, dural sheath, posterior sclera
uniform float organ_clock = 0.0;
uniform bool censored = true;
uniform mat3 gaze_basis = mat3(1.0);
varying vec3 rest_at;
float hash3(vec3 p) {return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float noise3(vec3 p) {
 vec3 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() {
 // Authored UV2/COLOR.b preserve rest positions through blend shapes.
 rest_at=vec3(UV2.x,(COLOR.b-.5)*4.0,1.0-UV2.y);
 if(tissue==2) {
  float insertion=smoothstep(-.87,-.55,rest_at.z)*smoothstep(-.48,-.12,rest_at.y);
  VERTEX=mix(VERTEX,gaze_basis*VERTEX,insertion);
  NORMAL=normalize(mix(NORMAL,gaze_basis*NORMAL,insertion));
 }
}
void fragment() {
 float broad=noise3(rest_at*4.5);
 float grain=noise3(rest_at*47.0);
 float iris=0.0;
 vec3 base;
 float rough;
 if(tissue==0 || tissue==3) {
  base=tissue==0?texture(anatomy,UV).rgb:vec3(.78,.68,.55);
  iris=(1.0-smoothstep(.235,.30,length(rest_at.xy)))*step(.12,rest_at.z);
  float rear=smoothstep(.02,.48,-rest_at.z);
  base=mix(base,mix(vec3(.61,.49,.40),vec3(.86,.78,.65),broad),rear*.55);
  base=mix(base,vec3(.32,.075,.065),COLOR.r*rear*.78);
  base=mix(base,vec3(.63,.42,.32),COLOR.g*rear*.38);
  rough=mix(.30+grain*.16,.16,iris);
 } else if(tissue==2) {
  float fibre=.5+.5*sin(rest_at.x*290.0+rest_at.y*52.0+grain*1.3);
  base=mix(vec3(.45,.30,.23),vec3(.77,.65,.48),broad*.7+fibre*.3);
  rough=.33+grain*.17;
 } else {
  float ridge=smoothstep(.20,.70,COLOR.r);
  base=mix(vec3(.40,.22,.19),vec3(.78,.57,.45),ridge);
  base*=mix(.84,1.07,broad);
  base=mix(base,vec3(.46,.22,.20),smoothstep(.65,.86,broad)*.22);
  rough=mix(.23,.51,smoothstep(.25,.75,broad))+.07*(grain-.5);
 }
 float mask=0.0;
 if(censored) {
  // Fixed irregular coarse regions; only their material state changes slowly.
  float scale=mix(7.0,11.0,step(.52,hash3(floor(rest_at*2.2))));
  vec3 cell=floor(rest_at*scale+vec3(broad*.7));
  vec3 patch=cell/scale;
  float region=noise3(patch*3.6);
  float life=.065*sin(organ_clock*.43+hash3(floor(rest_at*2.2))*6.283);
  mask=smoothstep(.43,.53,region+life)*(1.0-iris*.94);
  float granular=noise3(patch*6.0+vec3(17,3,5));
  vec3 damaged=mix(vec3(.25,.105,.085),vec3(.57,.40,.29),smoothstep(.25,.75,granular));
  damaged*=mix(.85,1.12,grain);
  base=mix(base,damaged,mask*.79);
  rough=mix(rough,mix(.26,.67,smoothstep(.25,.75,granular)),mask*.7);
 }
 ALBEDO=base;
 ROUGHNESS=clamp(rough,.16,.72);
 SPECULAR=tissue==0?mix(.42,.60,iris):.45;
}
