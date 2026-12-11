extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var river := scene.get_node_or_null("RiverDressing")
	if river == null or river.get_node_or_null("Water") == null:
		printerr("Opening scene has no river.")
		quit(1)
		return
	var water := river.get_node("Water") as MeshInstance3D
	if water.mesh.get_aabb().size.x < 100.0 or not water.material_override is ShaderMaterial:
		printerr("The river must have a continuous valley span and animated water material.")
		quit(1)
		return
	var fronts: Dictionary = scene.get_node("ExpansionFronts").routes.duplicate()
	fronts[&"north"] = scene.get_node("NorthLane/NorthRoute")
	for route: Path3D in fronts.values():
		for p in route.curve.get_baked_points():
			if river.distance_to_center(route.to_global(p)) < 5.0:
				printerr("River encroaches on an enemy route.")
				quit(1)
				return
	for group: Node3D in [scene.get_node("NorthLane/Pads"),scene.get_node("ExpansionFronts/Pads")]:
		for pad: Node3D in group.get_children():
			if river.distance_to_center(pad.global_position) < 5.0:
				printerr("River encroaches on a tower pad.")
				quit(1)
				return
	for group_name: String in ["VillageLandmarks","VillageOutskirts"]:
		for footprint: Rect2 in scene.get_node(group_name).footprints:
			for i in range(4):
				var corner := footprint.position+Vector2(footprint.size.x*(i%2),footprint.size.y*floori(float(i)/2.0))
				if river.distance_to_center(Vector3(corner.x,0,corner.y)) < 4.0:
					printerr("River encroaches on a village footprint.")
					quit(1)
					return
	if not river.find_children("*","CollisionObject3D",true,false).is_empty():
		printerr("Decorative water must not own gameplay collision.")
		quit(1)
		return
	print("RIVER PASS: continuous animated water and clear routes, pads, and village footprints.")
	quit()
