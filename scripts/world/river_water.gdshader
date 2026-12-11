shader_type spatial;
render_mode cull_disabled;

uniform float flow_time = 0.0;
uniform float night_mix : hint_range(0.0, 1.0) = 0.0;
uniform vec3 shallows : source_color = vec3(0.22, 0.35, 0.27);
uniform vec3 deep : source_color = vec3(0.075, 0.25, 0.23);
uniform vec3 moon : source_color = vec3(0.17, 0.30, 0.39);

void fragment() {
	float x = UV.x;
	float run = UV.y - flow_time * 0.34;
	float bend = sin(run * 0.79 + x * 5.1);
	float tide = sin(run * 2.35 + x * 8.0 + bend * 0.8);
	float riffle = sin(run * 7.29 - x * 21.3 + tide * 1.1);
	float current = sin(run * 1.16 - x * 16.2 + bend) * 0.5 + 0.5;
	float edge = min(x, 1.0 - x);
	float shallow = 1.0 - smoothstep(0.02, 0.28, edge);
	float broken = smoothstep(0.25, 0.87, sin(run * 4.2 + x * 16.4) * 0.5 + 0.5);
	float foam = (1.0 - smoothstep(0.009, 0.054, edge)) * broken;
	float glint = smoothstep(0.63, 0.99, tide * 0.52 + riffle * 0.48);
	vec3 bed = mix(deep, shallows, shallow * (0.59 + current * 0.34));
	bed *= 0.86 + current * 0.18 + tide * 0.06;
	bed = mix(bed, moon * 0.66, night_mix * 0.64);
	ALBEDO = mix(bed, vec3(0.52, 0.65, 0.60), foam * 0.30 + glint * 0.15);
	NORMAL_MAP = vec3(0.5 + tide * 0.10 + riffle * 0.037, 0.5 + bend * 0.06, 1.0);
	NORMAL_MAP_DEPTH = 0.52;
	ROUGHNESS = 0.28 + foam * 0.33 + (1.0 - current) * 0.11;
	SPECULAR = 0.65;
	EMISSION = moon * night_mix * (0.13 + glint * 0.31);
}
