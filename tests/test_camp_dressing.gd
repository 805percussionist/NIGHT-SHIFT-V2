extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var opening := (load("res://scenes/bootstrap.tscn") as PackedScene).instantiate()
	root.add_child(opening)
	var camp := opening.get_node_or_null("CampDressing")
	if camp == null:
		printerr("opening camp is missing")
		quit(1)
		return
	if not camp.keeps_opening_strip_clear():
		printerr("camp transforms overlap the protected road/pad strip")
		quit(1)
		return
	var total := 0
	for batch in camp.get_children():
		if not batch is MultiMeshInstance3D:
			continue
		total += batch.multimesh.instance_count
		if DisplayServer.get_name() == "headless":
			continue
		for i in range(batch.multimesh.instance_count):
			var pose: Transform3D = batch.multimesh.get_instance_transform(i)
			if absf(pose.origin.x) - pose.basis.x.length() * 0.5 < 6.4:
				printerr("dressing overlaps protected road/pad strip: ", batch.name, " ", i, " ", pose)
				quit(1)
				return
	if camp.get_child_count() != 8 or total != 114 or not camp.get_node("Timber").material_override.albedo_texture or not camp.get_node("SteppingStone").material_override.albedo_texture:
		printerr("unexpected camp layout or unloaded registered material")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		var light := opening.get_node("BlockoutSun") as DirectionalLight3D
		light.light_color = Color(1.0,0.77,0.59)
		light.light_energy = 0.7
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0]) != OK:
			quit(1)
			return
	print("Camp PASS: 114 dressing pieces in eight batches; registered surfaces; corridor and pads clear.")
	quit()
