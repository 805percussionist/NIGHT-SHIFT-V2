extends SceneTree
const SCENE := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var path := "user://guide-test-%s.cfg" % Time.get_ticks_usec()
	var scene := _boot(path)
	var ui := scene.get_node("DefenseControls")
	var game := scene.get_node("FirstDefense")
	var skip := ui.find_child("Skip",true,false) as Button
	var message := ui.find_child("PlacementMessage",true,false) as Label
	var pad := scene.get_node("NorthLane/Pads/NorthWestRear") as Node3D
	var ok := skip.is_visible_in_tree() and message.text.contains("Tap a blue pad")
	ok = ok and game.pick_pad(root.get_camera_3d().unproject_position(pad.global_position))
	ok = ok and message.text.contains("Tap Preview")
	(ui.find_child("Build",true,false) as Button).pressed.emit()
	ok = ok and game.quote() != null and not skip.is_visible_in_tree()
	(ui.find_child("Confirm",true,false) as Button).pressed.emit()
	ok = ok and game.tower_count() == 1 and message.text.contains("Tap Start wave")
	(ui.find_child("Deploy",true,false) as Button).pressed.emit()
	ok = ok and game.run.phase == 1 and not skip.is_visible_in_tree()
	scene.free()
	scene = _boot(path)
	ui = scene.get_node("DefenseControls")
	ok = ok and not (ui.find_child("Skip",true,false) as Button).is_visible_in_tree()
	scene.free()
	var skip_path := "user://guide-skip-test-%s.cfg" % Time.get_ticks_usec()
	scene = _boot(skip_path)
	ui = scene.get_node("DefenseControls")
	game = scene.get_node("FirstDefense")
	skip = ui.find_child("Skip",true,false) as Button
	ok = ok and skip.is_visible_in_tree()
	skip.pressed.emit()
	ok = ok and not skip.is_visible_in_tree() and game.credits() == 150 and game.tower_count() == 0
	scene.free()
	scene = _boot(skip_path)
	ok = ok and not (scene.get_node("DefenseControls").find_child("Skip",true,false) as Button).is_visible_in_tree()
	scene.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(skip_path))
	if not ok:
		printerr("GUIDE FAIL: selection, purchase/deploy, dismissal or persistence.")
		quit(1)
		return
	print("GUIDE PASS: actual pad preview, confirm, deploy, skip and returning-user preference.")
	quit()

func _boot(path: String) -> Node3D:
	var scene := SCENE.instantiate() as Node3D
	scene.get_node("DefenseControls").guide_path = path
	root.add_child(scene)
	scene.get_node("RunController").set_physics_process(false)
	return scene
