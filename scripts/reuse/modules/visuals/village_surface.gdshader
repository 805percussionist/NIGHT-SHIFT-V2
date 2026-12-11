shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.25,0.30,0.23,1.0);
uniform vec4 weather_color : source_color = vec4(0.52,0.56,0.55,1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_texture = false;
uniform sampler2D normal_texture : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D roughness_texture : filter_linear_mipmap, repeat_enable;
uniform bool use_normal = false;
uniform bool use_roughness = false;
uniform float weathering : hint_range(0.0,1.0) = 0.45;
uniform float wetness : hint_range(0.0,1.0) = 0.35;
uniform float grain_scale = 18.0;
uniform float ink_strength : hint_range(0.0,1.0) = 0.25;
uniform vec2 uv_scale = vec2(1.0);
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 uv=UV*uv_scale;
 float grain=noise2(uv*grain_scale);
 float stain=noise2(uv*5.0)*0.65+grain*0.35;
 vec3 surface=base_color.rgb;
 if(use_texture){surface=mix(texture(albedo_texture,uv).rgb, texture(albedo_texture,uv).rgb*base_color.rgb,0.28);}
 surface=mix(surface,weather_color.rgb,weathering*smoothstep(0.35,0.85,stain));
 float rim=pow(1.0-max(dot(normalize(NORMAL),normalize(VIEW)),0.0),3.0);
 ALBEDO=surface*(0.85+grain*0.3)*(1.0-rim*ink_strength);
 if(use_normal){NORMAL_MAP=texture(normal_texture,uv).rgb; NORMAL_MAP_DEPTH=0.75;}
 float dry_roughness=use_roughness?texture(roughness_texture,uv).r:0.88;
 ROUGHNESS=mix(dry_roughness,0.22,wetness*smoothstep(0.2,0.8,stain));
 SPECULAR=mix(0.25,0.5,wetness);
}
