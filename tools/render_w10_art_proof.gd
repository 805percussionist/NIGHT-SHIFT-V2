extends SceneTree
## W10: reproduce matched daylight/night shots from the actual startup scene.
const SCENE := preload("res://scenes/bootstrap.tscn")
const SHOTS := [&"ValleyPanorama", &"Riverside"]
const LANDMARKS := [&"NorthLane", &"RyokanObjective", &"RiverDressing", &"RiversideGrove", &"MountainHorizon", &"SurvivorCampDetails"]

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ""
	if output != "" and (DisplayServer.get_name() == "headless" or not DirAccess.dir_exists_absolute(output)):
		_fail("Use a graphical renderer and an existing output directory.")
		return
	var world := SCENE.instantiate() as Node3D
	root.add_child(world)
	var run := world.get_node("RunController")
	var sky := world.get_node("SolarSky")
	var defense := world.get_node("FirstDefense")
	var cinema := world.get_node("BattlefieldCinema")
	var tactical := root.get_camera_3d()
	var home := tactical.global_transform
	var size := tactical.size
	run.set_physics_process(false)
	sky.set_process(false)
	var route := world.get_node("NorthLane/NorthRoute") as Path3D
	var pad := world.get_node("NorthLane/Pads/NorthWestRear") as Node3D
	var gate := world.get_node("RyokanObjective/GateLeft") as Node3D
	var ground := world.get_node("ExpansionGround") as MeshInstance3D
	var floor_size := (ground.mesh as PlaneMesh).size
	for label in LANDMARKS:
		if not world.has_node(NodePath(label)):
			_fail("Missing representative scene node: " + str(label))
			return
	if floor_size != Vector2(256.0,256.0) or not is_equal_approx(route.curve.get_baked_length(),29.0):
		_fail("Measured frame or route dimensions changed.")
		return
	if not defense.pick_pad(tactical.unproject_position(pad.global_position)) or not defense.preview_purchase() or not defense.confirm_purchase():
		_fail("Could not mount the existing Repeater on the real pad.")
		return
	for state in ["day","night"]:
		if state == "night":
			if not defense.deploy():
				_fail("Cannot start Wave 1 on the actual battlefield.")
				return
			for tick in range(82):
				run.advance_seconds(0.05)
			sky.advance_atmosphere(60.0)
		var observed_night: float = sky.night_feature_weight
		if not is_equal_approx(observed_night, 1.0 if state == "night" else 0.0):
			_fail("Capture did not reach the expected solar state.")
			return
		for point in [pad.global_position,gate.global_position]:
			if not root.get_visible_rect().grow(-8).has_point(tactical.unproject_position(point)):
				_fail("Tactical camera clips a defender or the outer gate.")
				return
		if state == "night":
			var visible_walkers := 0
			for enemy in route.get_children():
				if enemy is PathFollow3D and enemy.is_visible_in_tree() and root.get_visible_rect().grow(-8).has_point(tactical.unproject_position(enemy.global_position+Vector3.UP)):
					visible_walkers += 1
			if defense.active_count() < 3 or visible_walkers < 2:
				_fail("Night shot lacks a representative active wave on the route.")
				return
		if output != "" and not await _capture(output, state+"-tactical"):
			return
		for label in SHOTS:
			var mark := cinema.get_node("Shots/"+str(label)) as Node3D
			cinema._show_shot(mark.get_index())
			if root.get_camera_3d() == tactical:
				_fail("Mounting the named perspective failed: "+str(label))
				return
			if output != "" and not await _capture(output,state+"-"+str(label).to_snake_case()):
				return
			if not cinema.restore_tactical() or root.get_camera_3d() != tactical or tactical.global_transform != home or tactical.size != size:
				_fail("Cinema preview altered tactical framing.")
				return
	var terrain := world.get_node("ValleyTerrain")
	print("W10 PASS: floor=",floor_size," route=",route.curve.get_baked_length()," m terrain span=",float(terrain.extent)*2.0," m pads=",world.get_node("NorthLane/Pads").get_child_count()," tactical=",home.origin," orthographic_size=",size," active=",defense.active_count())
	quit()

func _capture(output: String, name: String) -> bool:
	for frame in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(output.path_join(name+".png")) != OK:
		_fail("Couldn't write "+name)
		return false
	return true

func _fail(reason: String) -> void:
	printerr("W10 FAIL: "+reason)
	quit(1)
