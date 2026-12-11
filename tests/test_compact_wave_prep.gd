extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(960,540)
	viewport.own_world_3d = true
	root.add_child(viewport)
	var scene := Boot.instantiate()
	viewport.add_child(scene)
	var run := scene.get_node("RunController") as Run
	run.set_physics_process(false)
	# Force the large late-wave label to test layout, not to give a playtest reward.
	run._wave = 499
	run._phase = Run.Phase.REPORT
	run.begin_next_preparation()
	await process_frame
	await process_frame
	var bar := scene.get_node("DefenseControls/Bar") as Control
	var forecast := scene.get_node("DefenseControls/Bar/Row/Forecast") as Label
	var deploy := scene.get_node("DefenseControls/Bar/Row/Actions/Deploy") as Button
	var pads := scene.get_node("NorthLane/Pads").get_children()
	pads.append_array(scene.get_node("ExpansionFronts/Pads").get_children())
	var camera := viewport.get_camera_3d()
	var frame := viewport.get_visible_rect()
	var bounds := bar.get_global_rect()
	if not frame.encloses(bounds)  or forecast.get_line_count()>4 or deploy.size.y<48:
		printerr("compact forecast clips, covers a pad, or shrinks the deploy target: ",bounds," / ",frame)
		quit(1)
		return
	for pad: Node3D in pads:
		if bounds.has_point(camera.unproject_position(pad.global_position)):
			printerr("forecast covers build pad ",pad.name)
			quit(1)
			return
	if not forecast.text.contains("Brutes") or not forecast.text.contains("Precision") or not bar.get_global_rect().encloses(deploy.get_global_rect()):
		printerr("important prep text or deploy action is missing")
		quit(1)
		return
	print("COMPACT PREP PASS: long roster and counterplay fit 960x540 without hiding a pad.")
	quit()
