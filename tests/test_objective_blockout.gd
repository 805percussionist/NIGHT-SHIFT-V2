extends SceneTree

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := (load("res://scenes/bootstrap.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	var home := scene.get_node_or_null("RyokanObjective") as Node3D
	if home == null:
		quit(1)
		return
	var path := scene.get_node("NorthLane/NorthRoute") as Path3D
	var target := home.get_node("ProtectedHome") as MeshInstance3D
	var left := home.get_node("GateLeft") as MeshInstance3D
	var right := home.get_node("GateRight") as MeshInstance3D
	var crossbar := home.get_node("GateHeader") as MeshInstance3D
	var gate_center := (left.global_position + right.global_position) / 2.0
	var left_inner := left.position.x + (left.mesh as BoxMesh).size.x / 2.0
	var right_inner := right.position.x - (right.mesh as BoxMesh).size.x / 2.0
	var clearance := crossbar.position.y - (crossbar.mesh as BoxMesh).size.y / 2.0
	var endpoint := path.to_global(path.curve.get_point_position(path.curve.point_count - 1))
	if not is_equal_approx(gate_center.x,endpoint.x) or not is_equal_approx(gate_center.z,endpoint.z) or left_inner > -2.0 or right_inner < 2.0 or clearance < 2.0 or target.global_position.z <= gate_center.z:
		printerr("W02 gate misaligned or obstructed")
		quit(1)
		return
	var terrain := scene.get_node_or_null("ExpansionGround") as MeshInstance3D
	if terrain == null or (terrain.mesh as PlaneMesh).size != Vector2(256, 256):
		printerr("W02 village has no 256 m expansion blockout")
		quit(1)
		return
	var camera := root.get_camera_3d()
	for subject: MeshInstance3D in [left, right, target, home.get_node("RidgeWest"), home.get_node("RidgeEast")]:
		var bounds := subject.get_aabb()
		for corner in range(8):
			var point := subject.to_global(bounds.get_endpoint(corner))
			if not root.get_visible_rect().grow(-10).has_point(camera.unproject_position(point)):
				printerr("W02 cropped geometry: ", subject.name)
				quit(1)
				return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0]) != OK:
			quit(1)
			return
	print("W02 PASS: gate meets the 4 m route without obstruction; house set back and camera framing checked.")
	quit()
