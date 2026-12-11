shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;

// A quiet, cool silhouette pass on the approved skinned mesh only.
// It doesn't light the road, change the head texture, or add point lights.
uniform float night_mix : hint_range(0.0, 1.0) = 0.0;
uniform vec3 moon_edge : source_color = vec3(0.47, 0.66, 0.76);

void fragment() {
	if (night_mix < 0.01) {
		discard;
	}
	float grazing = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = smoothstep(0.15, 0.82, grazing);
	ALBEDO = moon_edge;
	ALPHA = night_mix * (0.11 + 0.52 * edge);
}
