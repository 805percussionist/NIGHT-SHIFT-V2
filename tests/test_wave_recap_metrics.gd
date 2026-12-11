extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var won := play(true)
	var lost := play(false)
	if not won or not lost:
		quit(1)
		return
	print("RECAP METRICS PASS: effective damage, time, gate loss, unresolved enemies, and net credits verified.")
	quit()

func play(armed: bool) -> bool:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController") as Run
	var defense := scene.get_node("FirstDefense")
	run.set_physics_process(false)
	if armed:
		var pad := scene.get_node("NorthLane/Pads/NorthWestForward") as Node3D
		if not defense.select_role(&"precision") or not defense.pick_pad(root.get_camera_3d().unproject_position(pad.global_position)) or not defense.preview_purchase() or not defense.confirm_purchase():
			scene.free()
			return false
	if not defense.deploy():
		scene.free()
		return false
	for _tick in 1000:
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(Run.STEP_SECONDS)
	var report: Dictionary = defense.last_report()
	var ok := is_equal_approx(float(report.get("seconds",-1.0)),run.encounter_tick*Run.STEP_SECONDS)
	ok = ok and int(report.get("net",999)) == report.earned - report.spent
	if armed:
		# Precision's 46-point hits remove only the 40 HP each walker actually has.
		ok = ok and run.phase == Run.Phase.REPORT and report.get("damage",-1) == 8*40
		ok = ok and report.get("gate_loss",-1) == 0 and report.get("unresolved",-1) == 0
	else:
		ok = ok and run.phase == Run.Phase.DEFEAT and report.get("damage",-1) == 0
		ok = ok and report.get("gate_loss",-1) == 100 and report.get("unresolved",-1) == 3 and report.earned == 0
	scene.free()
	if not ok:
		printerr("Recap metrics mismatch armed=",armed,": ",report)
	return ok
