extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")
const Run = preload("res://scripts/run_controller.gd")
const Placement = preload("res://scripts/placement_transaction.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var opening := Boot.instantiate()
	root.add_child(opening)
	var cinema := opening.get_node_or_null("BattlefieldCinema")
	if cinema == null:
		printerr("no cinematic control in opening scene")
		quit(1)
		return
	var run := Run.new()
	var placement := Placement.new()
	root.add_child(run)
	root.add_child(placement)
	placement.configure(run,[&"first_pad"],{&"ballistic":60},100)
	placement.select_pad(&"first_pad")
	var tact := root.get_camera_3d()
	tact.global_position += Vector3(2,0,-3)
	tact.size *= 0.86
	var saved := tact.global_transform
	var zoom := tact.size
	var mode := cinema.get_node("Controls/Row/Mode") as Button
	var next := cinema.get_node("Controls/Row/NextAngle") as Button
	var back := cinema.get_node("Controls/Row/Restore") as Button
	var args := OS.get_cmdline_user_args()
	mode.pressed.emit()
	var shot := root.get_camera_3d()
	if shot == tact or shot.projection != Camera3D.PROJECTION_PERSPECTIVE or not back.visible or not next.visible:
		printerr("screen controls did not switch to a true perspective view")
		quit(1)
		return
	var first := shot.global_transform
	if not args.is_empty():
		await capture(args[0]+"-approach.png")
	next.pressed.emit()
	if root.get_camera_3d() != shot or shot.global_transform.is_equal_approx(first) or not back.visible:
		printerr("second shot not distinct, or return unavailable")
		quit(1)
		return
	if not args.is_empty():
		await capture(args[0]+"-ryokan.png")
	var ryokan := shot.global_transform
	if next.text != "View Riverside":
		printerr("Riverside camera is not exposed in the existing controls.")
		quit(1)
		return
	next.pressed.emit()
	var bridge := opening.get_node("RiversideCrossing") as Node3D
	if shot.global_transform.is_equal_approx(ryokan) or not shot.is_position_in_frustum(bridge.global_position+Vector3.UP*0.6):
		printerr("Riverside angle does not clearly frame the bridge.")
		quit(1)
		return
	if not args.is_empty():
		await capture(args[0]+"-riverside.png")
	back.pressed.emit()
	if root.get_camera_3d() != tact or not tact.global_transform.is_equal_approx(saved) or not is_equal_approx(tact.size,zoom) or back.visible:
		printerr("return lost tactical framing")
		quit(1)
		return
	if placement.selected_pad != &"first_pad" or placement.credits != 100:
		printerr("camera changed build state")
		quit(1)
		return
	print("W05 PASS: real perspective camera, distinct approach, ryokan and riverside shots, visible return, no mutation of tactical framing or build state.")
	quit()

func capture(at: String) -> void:
	for _i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(at) != OK:
		printerr("failed to save camera proof: ",at)
		quit(1)
