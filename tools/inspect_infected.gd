extends SceneTree
## Godot Compatibility graphical probe: -- SOURCE.glb EXISTING_OUTPUT_DIR
const CLIPS := ["Idle", "Walk", "Run", "Hit", "Death"]
const FRACTIONS := [0.20, 0.68]

func _initialize() -> void:
	_run.call_deferred()

func _fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DisplayServer.get_name() == "headless":
		_fail("A03 requires a renderer, an exact GLB and an output directory.")
		return
	var importer := GLTFDocument.new()
	var state := GLTFState.new()
	if importer.append_from_file(args[0], state) != OK:
		_fail("GLB import failed.")
		return
	var world := Node3D.new()
	root.add_child(world)
	var actor := importer.generate_scene(state) as Node3D
	if actor == null:
		_fail("No native actor.")
		return
	world.add_child(actor)
	var players := actor.find_children("*", "AnimationPlayer", true, false)
	var skeletons := actor.find_children("*", "Skeleton3D", true, false)
	var meshes := actor.find_children("*", "MeshInstance3D", true, false)
	if players.size() != 1 or skeletons.size() != 1 or meshes.size() != 1:
		_fail("Expected one player, skeleton, and skin mesh.")
		return
	var animator := players[0] as AnimationPlayer
	var skeleton := skeletons[0] as Skeleton3D
	var body := meshes[0] as MeshInstance3D
	if body.skin == null:
		_fail("Mesh is not skinned.")
		return
	var left := skeleton.find_bone("mixamorig_LeftToeBase")
	var right := skeleton.find_bone("mixamorig_RightToeBase")
	if left < 0 or right < 0:
		for i in skeleton.get_bone_count():
			var name := skeleton.get_bone_name(i)
			if name.ends_with("LeftToeBase"):
				left = i
			if name.ends_with("RightToeBase"):
				right = i
	if left < 0 or right < 0:
		_fail("Toe markers missing.")
		return
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.0
	camera.position = Vector3(8.0, 7.0, 8.0)
	camera.look_at(Vector3(0.0, 0.65, 0.0))
	camera.make_current()
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(6.0, 6.0)
	floor_mesh.mesh = plane
	world.add_child(floor_mesh)
	floor_mesh.position.y = -0.008
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#35464a")
	floor_mesh.material_override = mat
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-47, -30, 0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	var ambient := WorldEnvironment.new()
	ambient.environment = Environment.new()
	ambient.environment.background_mode = Environment.BG_COLOR
	ambient.environment.background_color = Color("#202b39")
	ambient.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambient.environment.ambient_light_color = Color("#a6c4dc")
	ambient.environment.ambient_light_energy = 0.8
	world.add_child(ambient)
	print("A03 bones=", skeleton.get_bone_count(), " skin binds=", body.skin.get_bind_count(),
		" surfaces=", body.mesh.get_surface_count(), " bounds=", body.get_aabb())
	var frame_index := 0
	for desired in CLIPS:
		var clip := StringName()
		for name in animator.get_animation_list():
			if String(name).get_file().to_lower() == desired.to_lower():
				clip = name
		if clip == StringName():
			_fail("Missing animation " + desired)
			return
		var duration := animator.get_animation(clip).length
		if duration <= 0.0:
			_fail("Invalid animation duration.")
			return
		for fraction in FRACTIONS:
			animator.play(clip)
			animator.pause()
			animator.seek(duration * fraction, true)
			animator.advance(0.0)
			await process_frame
			skeleton.force_update_all_bone_transforms()
			var l := skeleton.to_global(skeleton.get_bone_global_pose(left).origin)
			var r := skeleton.to_global(skeleton.get_bone_global_pose(right).origin)
			print("%s @ %.2f s; toes Y: %.3f, %.3f" % [desired, duration * fraction, l.y, r.y])
			await RenderingServer.frame_post_draw
			var dest := args[1].path_join("frame%02d.png" % frame_index)
			if root.get_texture().get_image().save_png(dest) != OK:
				_fail("Could not save " + dest)
				return
			frame_index += 1
	quit(0)
