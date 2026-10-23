shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D anatomy : source_color, filter_linear_mipmap;
uniform int tissue = 0; // 0 eye, 1 brain, 2 optic attachment
uniform float organ_clock = 0.0;
uniform bool censored = true;
varying vec3 rest_at;
float hash3(vec3 p) {return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float noise3(vec3 p) {
 vec3 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(hash3(i),hash3(i+vec3(1,0,0)),f.x),mix(hash3(i+vec3(0,1,0)),hash3(i+vec3(1,1,0)),f.x),f.y),mix(mix(hash3(i+vec3(0,0,1)),hash3(i+vec3(1,0,1)),f.x),mix(hash3(i+vec3(0,1,1)),hash3(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() {
 rest_at=VERTEX;
 // Separate local tissue regions contract with different timing. No global scale.
 if(tissue==1) {
  float region=smoothstep(-.25,.25,rest_at.x);
  float beat=mix(pow(max(0.0,sin(organ_clock*1.73+rest_at.z*.7)),6.0),pow(max(0.0,sin(organ_clock*1.41+1.9+rest_at.y*.8)),8.0),region);
  VERTEX+=NORMAL*beat*.018*smoothstep(-1.2,-.3,rest_at.y);
 } else if(tissue==2) {
  VERTEX.x+=.007*sin(organ_clock*2.1+rest_at.y*8.0)*(1.0-smoothstep(-.8,-.4,rest_at.z));
 }
}
void fragment() {
 vec3 base;
 if(tissue==0) base=texture(anatomy,UV).rgb;
 else {
  float stain=noise3(rest_at*4.5);
  base=mix(vec3(.28,.12,.115),vec3(.58,.36,.31),smoothstep(.2,.8,stain));
  if(tissue==2) base*=vec3(.65,.44,.41);
 }
 float mask=0.0;
 if(censored) {
  // Coarse object-space cells retain their identity as the globe rotates or
  // tissue deforms. Slow patch boundaries avoid frame-random flashing.
  vec3 cell=floor(rest_at*18.0);
  float patch=noise3(rest_at*3.4+vec3(organ_clock*.075,0,-organ_clock*.055));
  float threshold=.66+.12*sin(organ_clock*.63+hash3(floor(cell/4.0))*6.28);
  mask=smoothstep(threshold-.09,threshold+.09,patch*.58+hash3(cell)*.42);
  mask=1.0-mask;
  vec3 quantized=floor(base*5.0)/5.0;
  base=mix(base,quantized*.10+vec3(.007,.006,.008),mask*.92);
 }
 ALBEDO=base;
 ROUGHNESS=mix(tissue==0?.22:.39,.78,mask);
 SPECULAR=mix(.62,.15,mask);
}
