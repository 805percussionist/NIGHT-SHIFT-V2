extends SceneTree

const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var battle := world.get_node("FirstDefense")
	var run := world.get_node("RunController")
	run.set_physics_process(false)
	if not battle.deploy():
		quit(1)
		return
	for i in range(106):
		run.advance_seconds(0.05)
	var route := world.get_node("NorthLane/NorthRoute")
	var rigs := route.find_children("WalkerRig","Node3D",true,false)
	var hollows: Array[Node3D] = []
	for rig: Node3D in rigs:
		if rig.get_meta(&"hollow_pilot",false):
			hollows.append(rig)
	if rigs.size() != 8 or hollows.size() != 1:
		printerr("Expected exactly one Hollow among the eight opening walkers.")
		quit(1)
		return
	var hollow := hollows[0]
	var actor = battle._enemies[1]
	var follower := hollow.get_parent() as PathFollow3D
	var before := follower.progress
	var player := hollow.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	var arg := OS.get_cmdline_user_args()
	if not arg.is_empty() and DisplayServer.get_name() != "headless":
		var camera := root.get_camera_3d()
		for f in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(arg[0]+"/full.png")
		var originally := camera.global_position
		var zoom := camera.size
		camera.size = 7.0
		var from := originally - Vector3(0,0,-10)
		camera.global_position = hollow.global_position + from.normalized()*20.0
		camera.look_at(hollow.global_position + Vector3.UP*0.65)
		player.seek(0.38,true)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(arg[0]+"/close.png")
		camera.global_position = originally
		camera.size = zoom
	run.advance_seconds(0.20)
	var moving := is_equal_approx(follower.progress-before,actor.speed*0.20)
	if actor.skin != hollow or actor.hp != 40 or not is_equal_approx(actor.speed,2.8) or not moving or not player.is_playing() or player.current_animation != "Walk":
		printerr("Hollow visual, standard stats, motion, or walk clip failed.")
		quit(1)
		return
	for i in range(1600):
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(0.05)
	if run.phase != Run.Phase.DEFEAT or battle.credits() != 150:
		printerr("Undefended field did not resolve normally.")
		quit(1)
		return
	print("HOLLOW PASS: exactly one in Wave 1, standard health and speed, live walk, no defeat payout.")
	quit()
