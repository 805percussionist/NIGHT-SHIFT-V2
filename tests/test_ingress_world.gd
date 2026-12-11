extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var route := world.get_node("NorthLane/NorthRoute") as Path3D
	var marker := world.get_node_or_null("NorthLane/NorthRoute/Ingress")
	if marker == null:
		printerr("active North Lane is missing route-driven entrance signage")
		quit(1)
		return
	var label := marker.get_node("EntryLabel") as Label3D
	var arrow := marker.get_node("DirectionArrow") as MeshInstance3D
	var camera := root.get_camera_3d()
	if not is_equal_approx(marker.length_meters,29.0) or not label.text.contains("NORTH ENTRY") or not label.text.contains("29 m") or arrow.mesh == null:
		printerr("incorrect entry label or lane distance")
		quit(1)
		return
	if not marker.global_position.is_equal_approx(route.to_global(route.curve.get_point_position(0))) or not root.get_visible_rect().grow(-10).has_point(camera.unproject_position(label.global_position)):
		printerr("entry marker not aligned or out of opening frame")
		quit(1)
		return
	var cinema := world.get_node("BattlefieldCinema")
	cinema.get_node("Controls/Row/Mode").pressed.emit()
	if label.is_visible_in_tree() or arrow.is_visible_in_tree():
		printerr("tactical signage leaked into cinema")
		quit(1)
		return
	cinema.get_node("Controls/Row/Restore").pressed.emit()
	if not label.is_visible_in_tree():
		printerr("route indicator did not return with tactical mode")
		quit(1)
		return
	route.curve = route.curve.duplicate()
	route.curve.set_point_position(0,Vector3(0,0,-35))
	if not is_equal_approx(marker.length_meters,32.0) or not label.text.contains("32 m") or not marker.global_position.is_equal_approx(Vector3(0,0,-35)):
		printerr("changing the route did not refresh entrance and distance")
		quit(1)
		return
	print("W06 PASS: measured native route, shape plus label, exact entry, rebuild on edits, clean cinematic handoff.")
	quit()
