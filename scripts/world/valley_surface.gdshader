shader_type spatial;
render_mode specular_disabled;
uniform sampler2D meadow_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest_floor_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 ground_position;

void vertex() {
	ground_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = ground_position.xz;
	float broad = sin(p.x * 0.165 + p.y * 0.061) * sin(p.y * 0.094 - p.x * 0.031);
	float grain = 0.5 * sin(p.x * 0.77 + sin(p.y * 0.58)) + 0.5 * sin(p.y * 0.66 + p.x * 0.47);
	float edge = length((p - vec2(0.0, -9.0)) / vec2(17.0, 31.0));
	float worn = (1.0 - smoothstep(0.57, 1.13, edge + broad * 0.26 + grain * 0.10)) * 0.68;
	float upland = smoothstep(0.8, 12.0, ground_position.y);
	float bank = 1.0 - smoothstep(2.0, 8.0, abs(p.y - (12.4 + abs(p.x) * 0.24)));
	float soil_mix = clamp(worn + upland * 0.52 + bank * 0.20, 0.0, 0.88);
	vec3 grass = texture(meadow_map, p / 3.75).rgb * vec3(0.54, 0.80, 0.65);
	vec3 forest = texture(forest_floor_map, (p + vec2(0.86, 0.41)) / 3.10).rgb * vec3(0.59, 0.57, 0.56);
	vec3 color = mix(grass, forest, soil_mix);
	color *= 0.94 + 0.11 * broad;
	ALBEDO = color;
	ROUGHNESS = mix(0.97, 0.88, soil_mix);
}
