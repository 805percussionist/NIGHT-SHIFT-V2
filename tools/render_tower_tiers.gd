extends SceneTree
const Tiers = preload("res://scripts/tower_tier_visual.gd")

func _initialize() -> void:
	_render.call_deferred()

func _render() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		quit(2)
		return
	var world := Node3D.new()
	root.add_child(world)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#474747")
	var stage := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(9.5, 6)
	stage.mesh = plane
	stage.material_override = material
	world.add_child(stage)
	for i in range(1, 4):
		var preview := Tiers.new().make_preview(i)
		world.add_child(preview)
		preview.position.x = (i - 2) * 2.55
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.1
	camera.make_current()
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.48
	var ambient := WorldEnvironment.new()
	ambient.environment = Environment.new()
	ambient.environment.background_mode = Environment.BG_COLOR
	ambient.environment.background_color = Color("#262626")
	ambient.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambient.environment.ambient_light_color = Color("#cccccc")
	ambient.environment.ambient_light_energy = 0.30
	world.add_child(ambient)
	for i in 2:
		camera.position = Vector3(0, 12, 3) if i == 0 else Vector3(1.6, 3.2, 10)
		camera.look_at(Vector3(0, 0.75, 0))
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := root.get_texture().get_image()
		if frame == null or frame.is_empty() or frame.save_png(args[0].path_join("tier%d.png" % i)) != OK:
			quit(1)
			return
	quit(0)
