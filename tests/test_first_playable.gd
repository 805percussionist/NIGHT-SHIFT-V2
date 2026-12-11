extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")
const Run = preload("res://scripts/run_controller.gd")
var errors := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var stage := Boot.instantiate()
	root.add_child(stage)
	var battle := stage.get_node_or_null("FirstDefense")
	if battle == null:
		printerr("no mounted first-defense loop")
		quit(1)
		return
	var controls := stage.get_node("DefenseControls")
	var run := stage.get_node("RunController") as Run
	var camera := root.get_camera_3d()
	run.set_physics_process(false)
	var first := stage.get_node("NorthLane/Pads/NorthWestForward") as Node3D
	click(camera.unproject_position(first.global_position))
	check(battle.selected_pad() == &"NorthWestForward", "could not select native pad from screen")
	check(battle.preview_purchase() and battle.credits() == 150,"quote spent credits")
	await press(controls.get_node("Bar/Row/Actions/Cancel"))
	check(battle.credits() == 150 and battle.tower_count() == 0,"cancel charged")
	for pad in [&"NorthWestForward",&"NorthEastRear"]:
		var node := stage.get_node(NodePath("NorthLane/Pads/"+String(pad))) as Node3D
		click(camera.unproject_position(node.global_position))
		check(battle.selected_pad() == pad, "missing pad")
		await press(controls.get_node("Bar/Row/Actions/Build"))
		await press(controls.get_node("Bar/Row/Actions/Confirm"))
	check(battle.tower_count() == 2 and battle.credits() == 30,"purchase not applied exactly once")
	await press(controls.get_node("Bar/Row/Actions/Deploy"))
	check(run.phase == Run.Phase.DEFENDING,"button did not deploy")
	for i in range(140):
		run.advance_seconds(0.05)
	check(battle.active_count() > 0 and battle.maximum_progress() > 2.0,"visible enemies never arrived or moved")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(args[0])==OK,"capture failed")
	check(finish(run) == Run.Phase.REPORT and battle.killed() >= 6 and battle.killed()+battle.breached() == 8 and battle.inbound_count() == 0 and battle.active_count() == 0,"wave one never reached recap")
	var after: int = battle.credits()
	check(after > 30 and controls.get_node("Bar/Row/Actions/Next").visible,"report or reward missing")
	for _i in range(50):
		run.advance_seconds(0.05)
	check(battle.credits() == after,"duplicate wave reward")
	await press(controls.get_node("Bar/Row/Actions/Next"))
	await press(controls.get_node("Bar/Row/Actions/Deploy"))
	check(run.wave == 2 and finish(run) == Run.Phase.REPORT,"wave two loop failed")
	await press(controls.get_node("Bar/Row/Actions/Next"))
	var flank := stage.get_node("ExpansionFronts/Pads/EastFlank") as Node3D
	check(run.wave == 3 and flank.is_visible_in_tree(),"wave three did not reveal the flanks")
	click(camera.unproject_position(flank.global_position))
	check(battle.selected_pad() == &"EastFlank","opened flank pad cannot be selected")
	await press(controls.get_node("Bar/Row/Actions/Build"))
	await press(controls.get_node("Bar/Row/Actions/Confirm"))
	check(battle.tower_count() == 3,"flank tower did not install")
	await press(controls.get_node("Bar/Row/Actions/Deploy"))
	check(finish(run) == Run.Phase.REPORT and battle.home_health() > 0,"third wave on real flanks failed to clear")
	stage.free()
	var losing := Boot.instantiate()
	root.add_child(losing)
	var losing_run := losing.get_node("RunController") as Run
	losing_run.set_physics_process(false)
	var defense := losing.get_node("FirstDefense")
	check(defense.deploy() and finish(losing_run) == Run.Phase.DEFEAT,"no-tower loss did not end the shift")
	check(defense.credits() == 150 and defense.home_health() == 0,"defeated run received payout or wrong home health")
	if errors == 0:
		print("PLAYABLE PASS: real pad selection, quote, cancel, purchase, movement, three clears, one payout per clear, and a tested defeat.")
	quit(int(errors > 0))

func finish(run: Run) -> int:
	for _i in range(1800):
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(0.05)
	return run.phase

func check(ok: bool, why: String) -> void:
	if not ok:
		printerr(why)
		errors += 1


func press(button: Button) -> void:
	await process_frame
	click(button.get_global_rect().get_center())

func click(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	root.push_input(motion,true)
	for down in [true,false]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = down
		mouse.position = at
		root.push_input(mouse,true)
