extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var alone := play(false)
	var recovered := play(true)
	if not alone or not recovered:
		quit(1)
		return
	print("OPENING RECOVERY PASS: solo Frost loses; keeping Frost and adding a Repeater clears the first three waves.")
	quit()

func play(recover: bool) -> bool:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController") as Run
	var defense := scene.get_node("FirstDefense")
	var forecast := scene.get_node("DefenseControls/Bar/Row/Forecast") as Label
	run.set_physics_process(false)
	var ok := buy(scene,defense,"NorthWestForward",&"frost")
	ok = ok and defense.credits() == 85 and forecast.text.contains("Pair Frost with a damage tower.")
	if recover:
		ok = ok and buy(scene,defense,"NorthEastRear",&"ballistic")
		ok = ok and defense.credits() == 25 and not forecast.text.contains("Pair Frost with a damage tower.")
	for wave in range(1,4 if recover else 2):
		ok = defense.deploy() and ok
		for _tick in 2400:
			if run.phase != Run.Phase.DEFENDING:
				break
			run.advance_seconds(0.1)
		var report: Dictionary = defense.last_report()
		if recover:
			ok = ok and run.phase == Run.Phase.REPORT and report.stopped+report.breached == 6+2*wave
			ok = ok and report.earned == 35 and report.gate > 0
			print("Recovered opening W",wave,": ",report.gate," gate HP, ",defense.credits()," credits")
			if wave < 3:
				ok = defense.next_wave() and ok
		else:
			ok = ok and run.phase == Run.Phase.DEFEAT and report.earned == 0
	scene.free()
	if not ok:
		printerr("Frost opening fixture failed for recover=",recover)
	return ok

func buy(scene: Node, defense: Node, name: String, role: StringName) -> bool:
	var pad := scene.get_node("NorthLane/Pads/"+name) as Node3D
	return defense.select_role(role) and defense.pick_pad(root.get_camera_3d().unproject_position(pad.global_position)) and defense.preview_purchase() and defense.confirm_purchase()
