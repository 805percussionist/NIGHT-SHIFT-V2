extends Node3D
class_name NightShiftReuseVillageArt
const SURFACE = preload("village_surface.gdshader")
const PALETTE = {
	"obsidian": Color("#17191D"), "fog": Color("#84908D"),
	"moss": Color("#414E3B"), "blood": Color("#872C35"),
	"amber": Color("#E5A34C"), "bone": Color("#D8D0BD")
}
const SURFACES = {
	"wood": [Color("#514039"), Color("#80766A"), 0.55, 0.25, 42.0],
	"plaster": [Color("#B0A797"), Color("#686F66"), 0.65, 0.15, 22.0],
	"roof": [Color("#30363B"), Color("#626A69"), 0.45, 0.65, 30.0],
	"stone": [Color("#535A56"), Color("#858B81"), 0.6, 0.75, 28.0],
	"steel": [Color("#34383B"), Color("#80563C"), 0.55, 0.5, 35.0],
	"earth": [Color("#454439"), Color("#666A50"), 0.6, 0.4, 25.0]
}
@export var environment_node: WorldEnvironment
@export var moon: DirectionalLight3D
@export var apply_on_ready := true
@export_range(0.0, 1.0) var rain := 0.5
@export var fog_density := 0.012
func _ready() -> void:
	if apply_on_ready:
		apply_atmosphere()
var surface_counts: Dictionary = {}
var texture_cache: Dictionary = {}
func material_for(kind: String, texture: Texture2D = null) -> ShaderMaterial:
	var values: Array = SURFACES.get(kind, SURFACES["stone"])
	var mat := ShaderMaterial.new()
	mat.shader = SURFACE
	mat.set_shader_parameter("base_color", values[0])
	mat.set_shader_parameter("weather_color", values[1])
	mat.set_shader_parameter("weathering", values[2])
	mat.set_shader_parameter("wetness", clampf(float(values[3]) * rain * 2.0, 0.0, 1.0))
	mat.set_shader_parameter("grain_scale", values[4])
	if texture == null:
		if not texture_cache.has(kind):
			var variants: Array[Texture2D] = []
			for i in range(6):
				var suffix := "" if i == 0 else "_" + str(i)
				for ext in [".jpg", ".png"]:
					var path: String = "res://assets/ambientcg/" + kind + suffix + "_Color" + ext
					if ResourceLoader.exists(path):
						var candidate := load(path) as Texture2D
						if candidate != null:
							variants.append(candidate)
						break
			texture_cache[kind] = variants
		var available: Array = texture_cache.get(kind, [])
		if not available.is_empty():
			var index: int = surface_counts.get(kind, 0)
			texture = available[index % available.size()]
			surface_counts[kind] = index + 1
	if texture != null:
		mat.set_shader_parameter("albedo_texture", texture)
		mat.set_shader_parameter("use_texture", true)
		for channel in ["NormalGL", "Roughness"]:
			for ext in [".jpg", ".png"]:
				var map_path: String = texture.resource_path.get_basename().replace("_Color", "_" + str(channel)) + str(ext)
				if ResourceLoader.exists(map_path):
					var detail := load(map_path) as Texture2D
					if detail != null:
						var parameter := "normal" if channel == "NormalGL" else "roughness"
						mat.set_shader_parameter(parameter + "_texture", detail)
						mat.set_shader_parameter("use_" + parameter, true)
					break
	return mat
func apply_atmosphere() -> void:
	if is_instance_valid(environment_node):
		var env := Environment.new()
		if environment_node.environment != null:
			env = environment_node.environment.duplicate() as Environment
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("#29343E")
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color("#9AA9B6")
		env.ambient_light_energy = 0.55
		env.fog_enabled = true
		env.fog_light_color = PALETTE["fog"]
		env.fog_density = fog_density
		environment_node.environment = env
	if is_instance_valid(moon):
		moon.light_color = Color("#B4C8E0")
		moon.light_energy = 0.75
		moon.shadow_enabled = true
func add_lantern(at: Vector3) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = PALETTE["amber"]
	light.light_energy = 1.5
	light.omni_range = 7.0
	light.shadow_enabled = false
	add_child(light)
	light.global_position = at
	return light
