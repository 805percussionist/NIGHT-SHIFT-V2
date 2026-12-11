extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var grove := scene.get_node_or_null("RiversideGrove")
	if grove == null or grove.get_child_count() != 5:
		printerr("The startup scene needs five bounded, decorated grove trees.")
		quit(1)
		return
	var river := scene.get_node("RiverDressing")
	for tree: Node3D in grove.get_children():
		var meshes := tree.find_children("*","MeshInstance3D",true,false)
		if meshes.is_empty() or not String(tree.scene_file_path).ends_with(".glb"):
			printerr("Grove uses a placeholder instead of an imported tree.")
			quit(1)
			return
		if river.distance_to_center(tree.global_position) < 4.6 or tree.global_position.z < 15.0:
			printerr("Tree is too close to water or combat.")
			quit(1)
			return
		if not tree.find_children("*","CollisionObject3D",true,false).is_empty():
			printerr("Tree unexpectedly adds gameplay collision.")
			quit(1)
			return
		for group_name in ["VillageLandmarks","VillageOutskirts"]:
			for footprint: Rect2 in scene.get_node(group_name).footprints:
				if footprint.grow(2.8).has_point(Vector2(tree.position.x,tree.position.z)):
					printerr("Grove overlaps a reserved village footprint.")
					quit(1)
					return
	print("GROVE PASS: five original GLB instances, reserved building space and shoreline remain clear.")
	quit()
