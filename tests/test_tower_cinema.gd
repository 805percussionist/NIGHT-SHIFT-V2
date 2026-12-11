extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var run := world.get_node("RunController") as Run
	run.set_physics_process(false)
	var defense := world.get_node("FirstDefense")
	var tact := root.get_camera_3d()
	var tactical_pose := tact.global_transform
	var controls := world.get_node("BattlefieldCinema/Controls/Row")
	var control := controls.get_node_or_null("TowerView") as Button
	if control == null:
		printerr("Tower View is missing from the live player controls.")
		quit(1)
		return
	await process_frame
	var ok := not control.visible
	for path: String in ["NorthWestForward","NorthEastRear"]:
		var at := world.get_node("NorthLane/Pads/"+path) as Node3D
		ok = ok and defense.pick_pad(tact.unproject_position(at.global_position)) and defense.preview_purchase() and defense.confirm_purchase()
	await process_frame
	ok = ok and control.visible and defense.deploy()
	var before_tick := run.encounter_tick
	control.pressed.emit()
	var lens := root.get_camera_3d()
	ok = ok and lens != tact and controls.get_node("Restore").visible
	var where := lens.global_position
	var original := lens.global_transform
	var head := world.find_child("FiringHead",true,false)
	if head != null:
		head.get_node("Pivot").rotation.y += PI/2.0
	await process_frame
	await process_frame
	ok = ok and not original.is_equal_approx(lens.global_transform)
	controls.get_node("NextAngle").pressed.emit()
	ok = ok and lens.global_position.distance_to(where) > 2.0
	ok = ok and run.encounter_tick == before_tick and not run.simulation_paused and defense.tower_count() == 2
	controls.get_node("Restore").pressed.emit()
	ok = ok and root.get_camera_3d() == tact and tact.global_transform.is_equal_approx(tactical_pose)
	if not ok:
		printerr("Tower view did not follow head rotation, cycle, preserve wave, or restore the tactical pose.")
		quit(1)
		return
	print("TOWER CINEMA PASS: deployed tower yaw, cycle, live simulation, unchanged tactical return.")
	quit()
