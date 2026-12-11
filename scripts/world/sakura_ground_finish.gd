extends RefCounted
## Shared visual-only shading for the downloaded Sakura. Keeps its original
## mesh, import LODs, textures and placements at both sites.
const MEADOW := preload("res://assets/materials/valley_meadow.webp")
const FLOOR := preload("res://assets/materials/valley_forest_floor.webp")
const Finish := preload("res://scripts/world/sakura_ground_finish.gdshader")
static var _override: ShaderMaterial

static func apply(tree: Node3D) -> bool:
	var meshes := tree.find_children("*","MeshInstance3D",true,false)
	if meshes.size() != 1:
		return false
	var part := meshes[0] as MeshInstance3D
	if part.mesh == null or part.mesh.get_surface_count() != 1:
		return false
	if _override == null:
		var old := part.mesh.surface_get_material(0) as StandardMaterial3D
		var bounds := part.get_aabb()
		if old == null or old.albedo_texture == null or old.normal_texture == null or bounds.size.y <= 0:
			return false
		_override = ShaderMaterial.new()
		_override.shader = Finish
		_override.set_shader_parameter("mesh_height",Vector2(bounds.position.y,bounds.size.y))
		_override.set_shader_parameter("original_color",old.albedo_texture)
		_override.set_shader_parameter("original_normal",old.normal_texture)
		_override.set_shader_parameter("meadow_map",MEADOW)
		_override.set_shader_parameter("forest_floor_map",FLOOR)
	part.set_surface_override_material(0,_override)
	return true
