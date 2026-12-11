extends SceneTree

func _initialize() -> void:
	var lane := load("res://scenes/bootstrap.tscn") as PackedScene
	if lane == null:
		quit(1)
		return
	var world := lane.instantiate()
	root.add_child.call_deferred(world)
	_verify.call_deferred(world)

func _verify(scene: Node3D) -> void:
	var world := scene.get_node("NorthLane") as Node3D
	var camera := scene.get_node("BootstrapCamera") as Camera3D
	var frame := root.get_visible_rect().grow(-10.0)
	var path := world.get_node("NorthRoute") as Path3D
	var road := world.get_node("Road") as MeshInstance3D
	var pads := world.get_node("Pads")
	var expected := [Vector3(0,0,-32),Vector3(0,0,-19),Vector3(0,0,-9),Vector3(0,0,-3)]
	if path.curve.point_count != expected.size() or pads.get_child_count() != 4:
		quit(1)
		return
	for i in expected.size():
		if path.curve.get_point_position(i) != expected[i] or not frame.has_point(camera.unproject_position(world.to_global(expected[i]))):
			quit(1)
			return
	var road_size := (road.mesh as BoxMesh).size
	if road_size.x != 4.0 or not is_equal_approx(path.curve.get_baked_length(),29.0) or road_size.z != 29.0:
		quit(1)
		return
	var pad_ids: Array[StringName] = [&"NorthWestForward",&"NorthEastForward",&"NorthWestRear",&"NorthEastRear"]
	var positions := [Vector2(-4.4,-19), Vector2(4.4,-19), Vector2(-4.4,-10), Vector2(4.4,-10)]
	for i in pad_ids.size():
		var pad := pads.get_node(NodePath(pad_ids[i])) as MeshInstance3D
		var clear := absf(pad.position.x) - (pad.mesh as BoxMesh).size.x / 2.0 - road_size.x / 2.0
		if not Vector2(pad.position.x,pad.position.z).is_equal_approx(positions[i]) or clear < 1.0 or not frame.has_point(camera.unproject_position(pad.global_position)):
			quit(1)
			return
	print("W01 PASS: 29 m route; 4 m road; 4 blueprint pads, at least 1 m clear on both sides.")
	quit()
