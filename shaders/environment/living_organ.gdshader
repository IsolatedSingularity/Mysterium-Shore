shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back, depth_draw_opaque;
uniform sampler2D anatomy : source_color, filter_linear_mipmap;
uniform int tissue = 0; // eye front, cortex, nerve, posterior sclera
uniform float organ_clock = 0.0;
uniform bool censored = true;
uniform int treatment = 1; // 2 is the sparse-quantization review control.
uniform mat3 gaze_basis = mat3(1.0);
varying vec3 rest_at;
float hash3(vec3 p) {return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float noise3(vec3 p) {
 vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() {
 rest_at=VERTEX;
 if(tissue==2) {
  float insertion=smoothstep(-1.02,-.72,VERTEX.z)*smoothstep(-.48,-.14,VERTEX.y);
  VERTEX=mix(VERTEX,gaze_basis*VERTEX,insertion);
  NORMAL=normalize(mix(NORMAL,gaze_basis*NORMAL,insertion));
 }
}
void fragment() {
 float broad=noise3(rest_at*5.0);
 float fine=noise3(rest_at*34.0);
 float iris=0.0;
 vec3 base;
 float rough;
 if(tissue==0) {
  base=texture(anatomy,UV).rgb;
  base=mix(vec3(.83,.79,.69),base,smoothstep(-.38,-.12,rest_at.z));
  iris=(1.0-smoothstep(.235,.30,length(rest_at.xy)))*step(.12,rest_at.z);
  rough=mix(.34,.19,iris);
 } else if(tissue==3) {
  base=mix(vec3(.83,.79,.69),mix(vec3(.71,.62,.55),vec3(.84,.78,.68),broad),smoothstep(.38,.82,-rest_at.z));
  float insertion=exp(-dot(rest_at.xy-vec2(.035,-.04),rest_at.xy-vec2(.035,-.04))*38.0);
  base=mix(base,vec3(.50,.25,.21),insertion*.48*smoothstep(.55,.82,-rest_at.z));
  rough=.40+fine*.12;
 } else if(tissue==2) {
  base=mix(vec3(.26,.095,.075),vec3(.53,.31,.23),broad);
  rough=.38+fine*.14;
 } else {
  float cavity=clamp(COLOR.r,0.0,1.0);
  base=mix(vec3(.25,.105,.105),vec3(.55,.37,.31),smoothstep(.2,.74,broad));
  base*=mix(.65,1.08,smoothstep(.22,.72,cavity));
  rough=mix(.28,.57,smoothstep(.22,.75,broad))+.06*(fine-.5);
 }
 float mask=0.0;
 if(censored) {
  vec3 cell=floor(rest_at*(tissue==1?23.0:29.0));
  float regional=noise3(rest_at*7.0+vec3(.035*organ_clock,0,0));
  float pulse=.5+.5*sin(organ_clock*.65+hash3(floor(cell/5.0))*6.283);
  float allowed=1.0-iris;
  if(tissue==1) allowed*=.65;
  if(treatment==1) {
   // Congested tissue patches, never a black cover.
   mask=smoothstep(.57,.73,regional+.055*pulse)*allowed;
   vec3 congested=mix(vec3(.26,.105,.12),vec3(.40,.27,.22),broad);
   base=mix(base,congested,mask*.72);
  } else {
   mask=step(.76,hash3(cell))*smoothstep(.44,.66,regional)*allowed;
   vec3 quantized=floor(base*7.0+.5)/7.0;
   base=mix(base,quantized*vec3(.68,.79,.72),mask*.85);
  }
 }
 ALBEDO=base;
 ROUGHNESS=clamp(rough+mask*.08,.15,.72);
 SPECULAR=tissue==0?mix(.38,.60,iris):.40;
}
