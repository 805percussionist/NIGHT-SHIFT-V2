extends SceneTree
## -- ORIGINAL_MAPS_DIR OUTPUT_PNG; original source stays outside V2.

func _initialize() -> void:
	_render.call_deferred()

func original(directory: String, family: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var images: Array[ImageTexture] = []
	for suffix in ["color", "normal", "rough"]:
		var source := Image.load_from_file(directory.path_join(family + "_" + suffix + ".webp"))
		if source == null or source.is_empty():
			return null
		source.generate_mipmaps(suffix == "normal")
		images.append(ImageTexture.create_from_image(source))
	mat.albedo_texture = images[0]
	mat.normal_enabled = true
	mat.normal_texture = images[1]
	mat.roughness_texture = images[2]
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return mat

func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var world := Node3D.new()
	root.add_child(world)
	for i in 2:
		var before := original(args[0], ["cedar", "paving"][i])
		var after := load("res://assets/materials/" + ["timber", "paving"][i] + ".tres") as StandardMaterial3D
		if before == null or after == null:
			quit(1)
			return
		for variant in 2:
			var surface := MeshInstance3D.new()
			var plane := PlaneMesh.new()
			plane.size = Vector2(3.2, 2.2)
			surface.mesh = plane
			surface.material_override = before if variant == 0 else after
			world.add_child(surface)
			surface.position = Vector3((variant - 0.5) * 3.55, 0, (i - 0.5) * 2.45)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.55
	camera.position = Vector3(0, 9, 0.001)
	camera.look_at(Vector3.ZERO, Vector3(0, 0, -1))
	camera.make_current()
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-45, -32, 0)
	sun.light_energy = 1.0
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("#202a39")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("#d8dfed")
	sky.environment.ambient_light_energy = 0.7
	world.add_child(sky)
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	quit(int(frame == null or frame.is_empty() or frame.save_png(args[1]) != OK))
