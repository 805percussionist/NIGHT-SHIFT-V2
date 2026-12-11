shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

void fragment() {
	float falloff = 1.0-smoothstep(0.19,0.98,length((UV-vec2(0.5))*2.0));
	ALBEDO = vec3(0.090,0.044,0.040);
	ALPHA = falloff*0.89;
}
