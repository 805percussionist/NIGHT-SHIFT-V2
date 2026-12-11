extends SceneTree
## Reproduce A02 with --path . --script tools/inspect_turret.gd -- SOURCE.glb OUTPUT.png
## The source and output may both stay outside this public repository.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DisplayServer.get_name() == "headless":
		printerr("A02 requires a GLB, a PNG path and a renderer.")
		quit(2)
		return
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var code := document.append_from_file(args[0], state)
	if code != OK:
		printerr("A02 GLB load failed: ", code)
		quit(1)
		return
	var tower := document.generate_scene(state) as Node3D
	if tower == null:
		printerr("A02 native scene generation failed.")
		quit(1)
		return
	var world := Node3D.new()
	root.add_child(world)
	world.add_child(tower)
	var bounds := AABB()
	var count := 0
	var surfaces := 0
	for child in tower.find_children("*", "MeshInstance3D", true, false):
		var geometry := child as MeshInstance3D
		if geometry.mesh == null:
			continue
		var item := geometry.global_transform * geometry.get_aabb()
		bounds = item if count == 0 else bounds.merge(item)
		count += 1
		surfaces += geometry.mesh.get_surface_count()
	if count == 0:
		printerr("A02 found no visible mesh.")
		quit(1)
		return
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = maxf(1.0, bounds.size.y * 1.38)
	var center := bounds.get_center()
	camera.position = center + Vector3(6, 3, 9)
	camera.look_at(center)
	camera.make_current()
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-32, -29, 0)
	sun.light_energy = 1.3
	var ambient := WorldEnvironment.new()
	ambient.environment = Environment.new()
	ambient.environment.background_mode = Environment.BG_COLOR
	ambient.environment.background_color = Color("#263247")
	ambient.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambient.environment.ambient_light_color = Color("#96b7e2")
	ambient.environment.ambient_light_energy = 0.75
	world.add_child(ambient)
	print("A02 native GLB root: ", tower.name, "; meshes: ", count, "; surfaces: ", surfaces,
		"; minimum: ", bounds.position, "; size in meters: ", bounds.size)
	print("A02 named yaw: ", tower.find_children("*Yaw*", "Node3D", true, false).size(),
		"; named pitch: ", tower.find_children("*Pitch*", "Node3D", true, false).size(),
		"; named muzzle: ", tower.find_children("*Muzzle*", "Node3D", true, false).size())
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.is_empty() or frame.save_png(args[1]) != OK:
		printerr("A02 frame capture failed.")
		quit(1)
		return
	print("A02 rendered ", frame.get_width(), " x ", frame.get_height())
	quit(0)
