extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var controls := scene.get_node("DefenseControls")
	var bar := controls.get_node("Bar") as Control
	var combat := scene.get_node("FirstDefense")
	var run := scene.get_node("RunController")
	run.set_physics_process(false)
	if not combat.deploy():
		printerr("Could not launch wave.")
		quit(1)
		return
	await process_frame
	await process_frame
	for res: Vector2i in [Vector2i(1280,720),Vector2i(960,540),Vector2i(854,480)]:
		root.size = res
		await process_frame
		var bounds := bar.get_global_rect()
		if bounds.size.y > 80.0 or not is_equal_approx(bounds.get_center().x,root.get_visible_rect().get_center().x):
			printerr("Active wave should use a shallow bottom-centered readout.")
			quit(1)
			return
		var cam := root.get_camera_3d()
		for path in ["NorthLane/Pads/NorthWestRear","NorthLane/Pads/NorthEastRear","RyokanObjective/GateLeft","RyokanObjective/GateRight"]:
			var point := scene.get_node(path) as Node3D
			if bounds.has_point(cam.unproject_position(point.global_position)):
				printerr("Combat HUD covers an important field control or landmark.")
				quit(1)
				return
	controls.set_cinematic(true)
	if bar.visible:
		printerr("Combat bar did not hide in Cinema.")
		quit(1)
		return
	print("COMBAT BAR PASS: compact and centered at three landscape sizes, with field controls clear.")
	quit()
