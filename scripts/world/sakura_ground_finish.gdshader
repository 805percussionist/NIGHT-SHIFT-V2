shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D original_color : source_color, filter_linear_mipmap, hint_default_white;
uniform sampler2D original_normal : hint_normal, filter_linear_mipmap;
uniform vec2 mesh_height = vec2(-0.88, 1.76);
uniform sampler2D meadow_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D forest_floor_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 bark : source_color = vec3(0.77, 0.68, 0.59);
uniform vec3 blossoms : source_color = vec3(0.94, 0.70, 0.77);
varying float height;
varying vec2 ground_uv;
void vertex() {
	height = (VERTEX.y - mesh_height.x) / mesh_height.y;
	ground_uv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	vec3 original = texture(original_color, UV).rgb;
	vec3 above_soil = mix(bark, blossoms, smoothstep(0.48, 0.76, height));
	vec3 grass = texture(meadow_map, ground_uv / 3.75).rgb * vec3(0.54, 0.80, 0.65);
	vec3 floor = texture(forest_floor_map, (ground_uv + vec2(0.86, 0.41)) / 3.10).rgb * vec3(0.59, 0.57, 0.56);
	ALBEDO = mix(mix(grass, floor, 0.26), original * above_soil, smoothstep(0.025, 0.12, height));
	NORMAL_MAP = texture(original_normal, UV).rgb;
	NORMAL_MAP_DEPTH = 0.75;
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
}
