extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
var failed := 0
func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var opening := Boot.instantiate()
	root.add_child(opening)
	var flanks := opening.get_node_or_null("ExpansionFronts") as Node3D
	if flanks == null:
		printerr("expansion fronts missing")
		quit(1)
		return
	var run := opening.get_node("RunController") as Run
	run.set_physics_process(false)
	var defense = opening.get_node("FirstDefense")
	var director = opening.get_node("EncounterDirector")
	var camera := root.get_camera_3d()
	var opening_frame := camera.size
	check(not flanks.visible,"flanks appear before unlocked")
	var east := flanks.get_node("EastRoute") as Path3D
	var west := flanks.get_node("WestRoute") as Path3D
	for route in [east,west]:
		var pad := flanks.get_node("Pads/EastFlank" if route == east else "Pads/WestFlank") as MeshInstance3D
		var closest: Vector3 = route.to_global(route.curve.get_closest_point(route.to_local(pad.global_position)))
		var clearance := Vector2(closest.x,closest.z).distance_to(Vector2(pad.global_position.x,pad.global_position.z))
		check(clearance > 2.0 + sqrt(2.0)*1.2 and clearance < 9.0, "flank pad clips the road or cannot reach it")
	var all_pads := opening.get_node("NorthLane/Pads").get_children()
	all_pads.append_array(flanks.get_node("Pads").get_children())
	for pad: MeshInstance3D in all_pads:
		for route in [east,west]:
			var closest: Vector3 = route.to_global(route.curve.get_closest_point(route.to_local(pad.global_position)))
			var clearance := Vector2(closest.x,closest.z).distance_to(Vector2(pad.global_position.x,pad.global_position.z))
			check(clearance > 2.0 + sqrt(2.0)*1.2, "a pad touches a newly opened approach: "+String(pad.name))
	var entry := east.curve.get_point_position(0)
	check(east.curve.get_baked_length()>65.0 and is_equal_approx(east.curve.get_baked_length(),west.curve.get_baked_length()),"flanks not longer and mirrored")
	var active_lanes: Dictionary[StringName,int] = {}
	director.actor_spawned.connect(func(_wave:int,_id:int,_role:StringName,lane:StringName,_where:Vector3) -> void:
		active_lanes[lane] = active_lanes.get(lane,0)+1)
	# Prove wave three unlock independently of balance, using the same PREP event.
	run._wave = 2
	run._phase = Run.Phase.REPORT
	check(run.begin_next_preparation(), "cannot advance to third deployment")
	check(flanks.visible and camera.size>opening_frame,"flanks did not unlock or change framing")
	check(root.get_visible_rect().grow(-8).has_point(camera.unproject_position(east.to_global(entry))),"east entry not in expanded frame")
	check(defense.deploy(),"expanded wave could not deploy")
	for _i in range(310):
		run.advance_seconds(0.05)
	check(active_lanes.has(&"east") and active_lanes.has(&"west") and active_lanes.has(&"north"),"expanded wave did not use all entrances")
	check(east.get_children().any(func(n):return n is PathFollow3D) and west.get_children().any(func(n):return n is PathFollow3D),"actors did not follow the allocated side route")
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(args[0])==OK,"capture failed")
	if failed==0:
		print("EXPANSION PASS: two mirrored long fronts unlock at wave three and actually carry enemies.")
	quit(int(failed>0))

func check(ok:bool,why:String) -> void:
	if not ok:
		failed += 1
		printerr(why)
