shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_front, fog_disabled;
// Bounded emission/absorption integral. Geometry supplies coverage, not brightness.
// Godot 4.7 Compatibility depth reconstruction; no vertex displacement/projection.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform vec3 beam_color : source_color = vec3(0.93,0.88,0.71);
uniform float beam_length = 500000.0;
uniform float beam_radius = 60000.0;
uniform float beam_source_radius = 2400.0;
uniform float volume_density = 12.0;
uniform float beam_energy = 1.1;
uniform float static_amount = 0.0;
varying vec3 local_position;
varying vec3 local_camera;
varying float world_per_local;

void vertex() {
    vec3 offset=vec3(0.0,0.0,-beam_length*0.5);
    local_position=VERTEX+offset;
    local_camera=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.0)).xyz+offset;
    world_per_local=length(MODEL_MATRIX[0].xyz);
}

// Finite conical frustum, in beam-length units. Start is z=0, end z=-1.
vec2 interval(vec3 ro,vec3 rd,float limit) {
    if (abs(rd.z)<0.000001) {
        if (ro.z>0.0 || ro.z< -1.0) return vec2(0.0);
    }
    float dz=abs(rd.z)<0.000001 ? 0.000001 : rd.z;
    float z0=(-1.0-ro.z)/dz, z1=-ro.z/dz;
    float enter=max(0.0,min(z0,z1)), leave=min(limit,max(z0,z1));
    if (abs(rd.z)<0.000001) { enter=0.0; leave=limit; }
    float r0=beam_source_radius/beam_length;
    float k=(beam_radius-beam_source_radius)/beam_length;
    float r=r0-k*ro.z;
    float a=dot(rd.xy,rd.xy)-k*k*rd.z*rd.z;
    float b=2.0*(dot(ro.xy,rd.xy)+r*k*rd.z);
    float c=dot(ro.xy,ro.xy)-r*r;
    if (abs(a)<0.000001) {
        if (abs(b)<0.000001) { if(c>0.0)return vec2(0.0); }
        else if(b>0.0) leave=min(leave,-c/b);
        else enter=max(enter,-c/b);
    } else {
        float discriminant=b*b-4.0*a*c;
        if(discriminant<0.0) { if(a>0.0)return vec2(0.0); }
        else {
            float root=sqrt(max(discriminant,0.0));
            float t0=(-b-root)/(2.0*a),t1=(-b+root)/(2.0*a);
            float lo=min(t0,t1),hi=max(t0,t1);
            if(a>0.0) {enter=max(enter,lo);leave=min(leave,hi);}
            else if(enter<lo) leave=min(leave,lo);
            else enter=max(enter,hi);
        }
    }
    return vec2(enter,max(enter,leave));
}

void fragment() {
    float depth=texture(depth_texture,SCREEN_UV).r;
    vec3 ndc=vec3(SCREEN_UV,depth)*2.0-1.0;
    vec4 view=INV_PROJECTION_MATRIX*vec4(ndc,1.0);
    vec3 surface=view.xyz/view.w;
    float limit=length(surface)/(world_per_local*beam_length);
    vec3 ro=local_camera/beam_length;
    vec3 rd=normalize(local_position-local_camera);
    vec2 span=interval(ro,rd,limit);
    float step_size=(span.y-span.x)/16.0;
    float optical_depth=0.0;
    for(int i=0;i<16;i++) {
        vec3 p=ro+rd*(span.x+(float(i)+0.5)*step_size);
        float along=clamp(-p.z,0.0,1.0);
        float radius=mix(beam_source_radius,beam_radius,along)/beam_length;
        float rho=length(p.xy)/max(radius,0.000001);
        float profile=exp(-3.5*rho*rho)*(1.0-smoothstep(0.72,1.0,rho));
        float ends=smoothstep(0.0,0.003,along)*(1.0-smoothstep(0.65,1.0,along));
        optical_depth+=profile*ends*exp(-along*1.1)*step_size*volume_density;
    }
    float phase=0.55+0.45*pow(max(rd.z,0.0),4.0);
    ALBEDO=beam_color*beam_energy;
    // Static lives on the lantern. The player can be inside this immense
    // cone, so screen-space grain here would become an unwanted view overlay.
    ALPHA=(1.0-exp(-optical_depth))*phase*(1.0-static_amount*0.18);
}
