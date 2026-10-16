// Local shallow-water breaker, mirrored in ShoreSeaState.surf_height.
float surf_road(float z) {return sin(z*0.031)*4.3+sin(z*0.078+0.6)*1.15;}
float surf_bed(vec2 p) {
 float o=p.x-surf_road(p.y);
 float bed=-pow(max(0.0,-o-4.35),0.86)*0.28;
 bed+=sin(p.y*0.034+o*0.12)*smoothstep(6.0,20.0,-o)*0.45;
 bed+=pow(max(0.0,sin(o*0.38+p.y*0.10)),6.0)*0.65*smoothstep(8.0,15.0,-o)*smoothstep(6.0,12.0,abs(p.y-28.0));
 return bed;
}
float surf_height(vec2 p,float clock,float wind) {
 float depth=-3.72-surf_bed(p);
 float shoal_offset=(depth-0.45)/1.20;
 float shoal=exp(-shoal_offset*shoal_offset);
 float phase=(p.x-surf_road(p.y))*0.53-clock*1.35+sin(p.y*0.11)*0.65;
 float group=0.72+0.28*sin(p.y*0.047-clock*0.19);
 return (sin(phase)+0.38*sin(2.0*phase))*shoal*group*(0.24+0.26*wind);
}
float ocean_height(vec2 p,float clock,float wind,vec4 components[6]) {
 float beach=smoothstep(-40.0,-12.0,p.x-surf_road(p.y));
 float gain=(0.65+wind*0.65)*(1.0-beach*0.58);
 float value=-3.72;
 for(int i=0;i<6;i++) {
  vec4 w=components[i];
  float phase=dot(p,w.xy)-clock*sqrt(9.81*length(w.xy))+w.w;
  float envelope=0.9+0.22*cos(dot(p,w.xy)*0.23-clock*sqrt(9.81*length(w.xy))*0.115+w.w);
  value+=(sin(phase)-0.22*cos(2.0*phase))*w.z*gain*envelope*(w.z>=0.3?1.35:1.0);
 }
 return value+surf_height(p,clock,wind);
}
