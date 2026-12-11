shader_type spatial;
render_mode cull_disabled;
uniform vec4 deep : source_color = vec4(0.055,0.20,0.19,1.0);
uniform vec4 foam : source_color = vec4(0.78,0.9,0.88,1.0);
uniform float speed = 1.0;

void fragment(){
 vec2 p=UV*vec2(11.0,3.6);
 p.y-=TIME*speed;
 float a=sin(p.y*2.0+sin(p.x*1.8))*0.5+0.5;
 float b=sin(p.x*3.0+p.y*0.8)*0.5+0.5;
 float streak=smoothstep(0.77,0.98,a*b);
 float edge=1.0-smoothstep(0.02,0.12,min(UV.x,1.0-UV.x));
 ALBEDO=mix(deep.rgb,foam.rgb,max(streak*0.48,edge*0.42));
 ROUGHNESS=mix(0.18,0.65,streak);
 SPECULAR=0.7;
}
