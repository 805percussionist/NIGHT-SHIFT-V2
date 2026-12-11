extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
const Director := preload("res://scripts/world/encounter_director.gd")
const Horde := preload("res://scripts/world/horde_rules.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController") as Run
	var director := scene.get_node("EncounterDirector") as Director
	var route := scene.get_node("NorthLane/NorthRoute") as Path3D
	run.set_physics_process(false)
	# Fixture injects a late wave and accelerates intake to fill the cap.
	# It is not a claim about standard late-wave pacing or Android frame rate.
	run._wave = 500
	var roles: Dictionary[StringName,int] = {}
	roles.assign(Horde.wave_plan(500).roles)
	if not director.deploy(500,roles,96,1):
		quit(1)
		return
	for _tick in range(96):
		run.advance_seconds(0.05)
	var visible_units := 0
	var x_min := INF
	var x_max := -INF
	for actor in route.get_children():
		if actor is PathFollow3D and actor.is_visible_in_tree():
			visible_units += 1
			x_min = minf(x_min,actor.global_position.x)
			x_max = maxf(x_max,actor.global_position.x)
	if visible_units != 96 or director.active_count() != 96 or director.pending_count() != 672 or x_min >= -0.8 or x_max <= 0.8 or x_min <= -2.0 or x_max >= 2.0:
		printerr("native crowd/corridor mismatch: ", visible_units, " ", x_min, " ", x_max)
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0]) != OK:
			quit(1)
			return
	print("HORDE NATIVE PASS: 96 actual native actors, 672 queued, lateral spread inside the road.")
	quit()
