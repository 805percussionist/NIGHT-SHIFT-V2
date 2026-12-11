shader_type sky;
uniform vec4 zenith : source_color = vec4(0.15,0.25,0.4,1.0);
uniform vec4 horizon : source_color = vec4(0.8,0.55,0.35,1.0);
uniform float night : hint_range(0,1) = 0.0;
uniform float cloud_coverage = 0.0;
uniform vec3 sun_direction = vec3(1.0,0.2,0.0);
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void sky(){
 float y=max(EYEDIR.y,0.0);
 vec3 col=mix(horizon.rgb,zenith.rgb,smoothstep(0.0,0.85,y));
 float d=max(dot(normalize(sun_direction),EYEDIR),0.0);
 col+=vec3(1.0,0.62,0.25)*pow(d,32.0)*0.35*(1.0-night);
 col+=vec3(1.0,0.88,0.65)*smoothstep(0.9995,0.9999,d)*(1.0-night);
 vec2 p=EYEDIR.xz/max(y+0.2,0.2)*4.0+vec2(TIME*0.008,0.0);
 float cloud=smoothstep(0.52,0.78,noise2(p)*0.7+noise2(p*2.1)*0.3)*smoothstep(0.02,0.2,y);
 cloud = clamp(cloud + cloud_coverage*smoothstep(0.0,0.28,y),0.0,1.0);
 col=mix(col,mix(horizon.rgb*1.1,vec3(0.12,0.16,0.24),night),cloud*0.65);
 vec2 cell=floor(SKY_COORDS*vec2(900.0,450.0));
 float star=step(0.998,hash(cell))*night*(1.0-cloud)*smoothstep(0.1,0.4,y);
 COLOR=col+vec3(star*0.65);
}
