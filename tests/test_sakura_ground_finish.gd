extends SceneTree
const Scene := preload("res://scenes/bootstrap.tscn")
const Sakura := preload("res://assets/environment/mint/pink-cherry-blossom-tree.glb")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world := Scene.instantiate()
	root.add_child(world)
	var a := world.get_node("VillageLandmarks/Sakura").find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var b := world.get_node("RiversideGrove").get_child(2).find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var original := Sakura.instantiate() as Node3D
	var orig_mesh := original.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	var mat := a.get_surface_override_material(0) as ShaderMaterial
	var old := orig_mesh.mesh.surface_get_material(0) as StandardMaterial3D
	var ok: bool = mat != null and mat == b.get_surface_override_material(0) and a.mesh == b.mesh \
		and a.mesh == orig_mesh.mesh and a.get_aabb().is_equal_approx(orig_mesh.get_aabb()) \
		and mat.get_shader_parameter("original_color") == old.albedo_texture \
		and mat.get_shader_parameter("original_normal") == old.normal_texture \
		and mat.get_shader_parameter("meadow_map") == preload("res://assets/materials/valley_meadow.webp") \
		and mat.get_shader_parameter("mesh_height") == Vector2(a.get_aabb().position.y,a.get_aabb().size.y)
	original.free()
	if not ok:
		printerr("SAKURA FAIL: shared finish, original art, or controlled palette changed.")
		quit(1)
		return
	print("SAKURA PASS: shaded footing, preserved geometry/textures/UV, one shared visual resource.")
	quit()
