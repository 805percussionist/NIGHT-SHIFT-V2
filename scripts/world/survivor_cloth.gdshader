shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 fabric : source_color = vec4(0.58, 0.51, 0.37, 1.0);
uniform float wind_time = 0.0;
uniform float wind_strength = 0.45;
uniform bool ink_mark = false;
void vertex(){
    // Top seam is anchored; the loose hem ripples in the valley wind.
    float slack = pow(UV.y, 1.7);
    VERTEX.z += slack * wind_strength * (sin(UV.x*8.0+wind_time*2.0)*0.09 + sin(wind_time*1.1+UV.y*4.0)*0.07);
}
void fragment(){
    float weave = sin(UV.x*410.0)*sin(UV.y*345.0)*0.035;
    float seam = smoothstep(0.018,0.04,min(UV.x,1.0-UV.x));
    vec3 col=fabric.rgb*(0.89+0.11*seam+weave);
    // Original weathered ink emblem: a broken ring and asymmetric hatch marks.
    vec2 p=(UV-vec2(0.5,0.48))*vec2(1.0,1.18);
    float r=length(p);
    float angle=atan(p.y,p.x);
    float ring=1.0-smoothstep(0.009,0.022,abs(r-0.235-0.007*sin(angle*9.0)));
    float broken=smoothstep(-0.6,-0.2,sin(angle*1.9+0.4));
    float hatch=(1.0-smoothstep(0.007,0.016,abs(sin((p.x+p.y*0.49)*48.0))))*step(r,0.16);
    float stem=(1.0-smoothstep(0.012,0.028,abs(p.x+0.19*p.y)))*step(abs(p.y),0.27);
    if(ink_mark){ col=mix(col,vec3(0.075,0.068,0.057),clamp(ring*broken+stem+hatch*0.8,0.0,1.0)*0.75); }
    ALBEDO=col;
    ROUGHNESS=0.96;
}
