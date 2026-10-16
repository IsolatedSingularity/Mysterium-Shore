// Compatibility OpenGL reconstruction. The opaque scene copy contains real geometry.
uniform sampler2D interface_scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D interface_depth : hint_depth_texture, repeat_disable, filter_nearest;
vec3 opaque_view_position(vec2 uv, mat4 inverse_projection) {
 vec4 q=inverse_projection*vec4(vec3(uv,texture(interface_depth,uv).r)*2.0-1.0,1.0);
 return q.xyz/q.w;
}
vec3 water_transmission(vec2 uv,vec3 surface_view,vec3 normal_view,mat4 inverse_projection,vec3 extinction,vec3 scatter) {
 vec2 shifted=clamp(uv+normal_view.xy*0.003,vec2(0.002),vec2(0.998));
 vec3 behind=opaque_view_position(shifted,inverse_projection);
 // A foreground rock/rail must never be pulled into the submerged image.
 if(-behind.z < -surface_view.z+0.03) { shifted=uv; behind=opaque_view_position(uv,inverse_projection); }
 // Intersect the shifted eye ray with the local surface tangent, rather than
 // subtracting distances on two different rays at grazing angles.
 vec3 ray=normalize(behind);
 vec3 tangent=normalize(cross(dFdx(surface_view),dFdy(surface_view)));
 float denominator=dot(ray,tangent);
 float interface_distance=length(surface_view);
 if(abs(denominator)>0.02) interface_distance=dot(surface_view,tangent)/denominator;
 if(interface_distance<0.0 || interface_distance>length(behind)) {
  shifted=uv; behind=opaque_view_position(uv,inverse_projection); interface_distance=length(surface_view);
 }
 float water_path=clamp(length(behind)-interface_distance,0.0,160.0);
 vec3 transmission=exp(-extinction*water_path);
 return texture(interface_scene,shifted).rgb*transmission+scatter*(vec3(1.0)-transmission);
}
