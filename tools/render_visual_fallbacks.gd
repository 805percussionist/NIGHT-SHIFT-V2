extends SceneTree
const Slot = preload("res://scripts/visual_slot.gd")

func _initialize() -> void:
	_render.call_deferred()

func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var world := Node3D.new()
	root.add_child(world)
	var stage := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(10, 5)
	stage.mesh = floor_mesh
	var floor_color := StandardMaterial3D.new()
	floor_color.albedo_color = Color("#263344")
	stage.material_override = floor_color
	world.add_child(stage)
	for i in 3:
		var slot := Slot.new()
		world.add_child(slot)
		slot.position.x = (i - 1) * 2.25
		slot.update_mesh(StringName(["tower_ballistic_01", "infected_movement_01", "home_shell_01"][i]), i, null, false)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.4
	camera.position = Vector3(0, 5.6, 7.8)
	camera.look_at(Vector3(0, 0.65, 0))
	camera.make_current()
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-61, -30, 0)
	sun.shadow_enabled = true
	var sky := WorldEnvironment.new()
	sky.environment = Environment.new()
	sky.environment.background_mode = Environment.BG_COLOR
	sky.environment.background_color = Color("#172431")
	sky.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.environment.ambient_light_color = Color("#b7d1ee")
	sky.environment.ambient_light_energy = 0.8
	world.add_child(sky)
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	quit(int(frame == null or frame.is_empty() or frame.save_png(args[0]) != OK))
