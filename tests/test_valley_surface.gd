extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var flat := scene.get_node("ExpansionGround") as MeshInstance3D
	var terrain := scene.get_node("ValleyTerrain")
	var surface := flat.get_active_material(0) as ShaderMaterial
	var relief := terrain.get_child(0) as MeshInstance3D
	if surface == null or relief.get_active_material(0) != surface:
		printerr("Valley base and relief must share one seamless world-space surface.")
		quit(1)
		return
	for name in ["meadow_map","forest_floor_map"]:
		var map := surface.get_shader_parameter(name) as Texture2D
		if map == null or map.get_width() < 256 or map.get_width() > 768:
			printerr("Missing bounded-size terrain map: "+name)
			quit(1)
			return
	if (flat.mesh as PlaneMesh).size != Vector2(256,256) or not is_equal_approx(flat.position.y,-0.024):
		printerr("Surface pass changed the existing ground footprint.")
		quit(1)
		return
	var route := scene.get_node("NorthLane/NorthRoute") as Path3D
	var road := scene.get_node("NorthLane/Road") as MeshInstance3D
	if not is_equal_approx(route.curve.get_baked_length(),29.0) or road.get_active_material(0) == surface:
		printerr("Ground art replaced the existing cobblestone lane.")
		quit(1)
		return
	print("VALLEY SURFACE PASS: shared mobile-size maps; paving, route and footprint unchanged.")
	quit()
