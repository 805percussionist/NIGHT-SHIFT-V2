extends SceneTree
## Actual opening replay. Render PNGs only when a destination is passed: -- OUTPUT_DIR.

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var args := OS.get_cmdline_user_args()
	var output := args[0] if not args.is_empty() else ""
	if output != "" and (DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(output)):
		printerr("Capture requires a live renderer and an existing output directory.")
		quit(1)
		return
	var world := load("res://scenes/bootstrap.tscn").instantiate() as Node3D
	root.add_child(world)
	var camp := world.get_node("FirstDefense")
	var run := world.get_node("RunController")
	run.set_physics_process(false)
	var camera := root.get_camera_3d()
	var pad := world.get_node("NorthLane/Pads/NorthWestRear") as Node3D
	if not camp.pick_pad(camera.unproject_position(pad.global_position)) or not camp.preview_purchase() :
		printerr("Could not place a real tower and start a wave.")
		quit(1)
		return
	if output != "" and not await _capture(output,"pad-preview"):
		return
	if not camp.confirm_purchase() or not camp.deploy():
		printerr("Could not confirm placement and deploy.")
		quit(1)
		return
	for i in range(144):
		run.advance_seconds(0.05)
	var gate := world.get_node("RyokanObjective/GateLeft") as Node3D
	var rig := world.get_node("BattlefieldTouch").get("_rig") as Node
	var nearest := Vector3(0,0,-100)
	for foe in world.get_node("NorthLane/NorthRoute").get_children():
		if foe is PathFollow3D and foe.is_visible_in_tree() and foe.global_position.z > nearest.z:
			nearest = foe.global_position
	if camp.tower_count()!=1 or camp.active_count()<3 or nearest.z < -90.0:
		printerr("No meaningful live-wave composition for pressure capture.")
		quit(1)
		return
	var home := camera.size
	for frame in ["normal","max"]:
		if frame == "max":
			for i in range(2):
				var contact := InputEventScreenTouch.new()
				contact.index = i
				contact.pressed = true
				contact.position = Vector2(530+170*i,370)
				rig.handle_touch(contact)
			var pinch := InputEventScreenDrag.new()
			pinch.index = 1
			pinch.position = Vector2(1010,370)
			rig.handle_touch(pinch)
			if not is_equal_approx(camera.size,home*0.6):
				printerr("Pinch did not reach the actual maximum zoom.")
				quit(1)
				return
		var bounds := root.get_visible_rect().grow(-8)
		for point in [pad.global_position,gate.global_position,nearest+Vector3.UP]:
			if not bounds.has_point(camera.unproject_position(point)):
				printerr(frame," view clips nearest threat, gate post, or occupied pad at ",camera.unproject_position(point))
				quit(1)
				return
		if output != "" and not await _capture(output,frame):
			return
	print("PRESSURE PASS: one live tower and active walkers, with near threat, pad and gate visible at both zooms.")
	quit()

func _capture(output: String, frame: String) -> bool:
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(output.path_join("pressure-"+frame+".png")) != OK:
		printerr("Could not save visual pressure proof.")
		quit(1)
		return false
	return true
