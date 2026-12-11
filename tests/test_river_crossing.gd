extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var crossing := scene.get_node_or_null("RiversideCrossing")
	if crossing == null:
		printerr("The main scene needs its riverside crossing.")
		quit(1)
		return
	var deck := crossing.get_node("Deck") as MultiMeshInstance3D
	var approach := crossing.get_node("Footpath") as MultiMeshInstance3D
	if deck.multimesh.instance_count < 12 or approach.multimesh.instance_count < 10:
		printerr("Missing board decking or stepping stones.")
		quit(1)
		return
	var river := scene.get_node("RiverDressing")
	if river.distance_to_center(crossing.to_global(Vector3.ZERO)) > 0.55:
		printerr("Bridge is not centered across the river.")
		quit(1)
		return
	for landing: Marker3D in [crossing.get_node("CampLanding"),crossing.get_node("FarLanding")]:
		if river.distance_to_center(landing.global_position) < 3.0:
			printerr("Bridge landing is still over water.")
			quit(1)
			return
		for g in ["VillageLandmarks","VillageOutskirts"]:
			for r: Rect2 in scene.get_node(g).footprints:
				if r.grow(0.4).has_point(Vector2(landing.global_position.x,landing.global_position.z)):
					printerr("Bridge landing overlaps a reserved building.")
					quit(1)
					return
	var fronts: Dictionary = scene.get_node("ExpansionFronts").routes.duplicate()
	fronts[&"north"] = scene.get_node("NorthLane/NorthRoute")
	for route: Path3D in fronts.values():
		for p in route.curve.get_baked_points():
			if p.distance_to(crossing.position) < 7.0:
				printerr("Crossing interferes with an enemy route.")
				quit(1)
				return
	if not crossing.find_children("*","CollisionObject3D",true,false).is_empty():
		printerr("Decorative crossing adds forbidden collision.")
		quit(1)
		return
	print("CROSSING PASS: bridge spans both banks and does not change combat paths.")
	quit()
