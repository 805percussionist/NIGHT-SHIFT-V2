extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var river := world.get_node("RiverDressing")
	var water := river.get_node("Water") as MeshInstance3D
	var bank := river.get_node("NearBank") as MeshInstance3D
	var material := water.material_override as ShaderMaterial
	if material.get_shader_parameter("flow_time") == null:
		printerr("Playable river has no weather-driven current.")
		quit(1)
		return
	var sky := world.get_node("SolarSky")
	var run := world.get_node("RunController") as Run
	var defense := world.get_node("FirstDefense")
	var camera := root.get_camera_3d()
	var funds: int = defense.credits()
	run.set_physics_process(false)
	sky.set_process(false)
	sky.advance_atmosphere(1.0)
	river._process(0.0)
	var day: float = material.get_shader_parameter("night_mix")
	var t: float = material.get_shader_parameter("flow_time")
	var ok: bool = day < 0.01 and t > 0.99
	ok = ok and defense.deploy()
	sky.advance_atmosphere(60.0)
	river._process(0.0)
	var night: float = material.get_shader_parameter("night_mix")
	var elapsed: float = material.get_shader_parameter("flow_time")
	ok = ok and night > 0.99 and elapsed > t + 59.9
	run.set_simulation_paused(true)
	sky.advance_atmosphere(2.0)
	river._process(0.0)
	ok = ok and is_equal_approx(elapsed,float(material.get_shader_parameter("flow_time")))
	ok = ok and bank.material_override is StandardMaterial3D and bank.material_override.albedo_texture != null
	ok = ok and camera == root.get_camera_3d() and funds == defense.credits() and river.find_children("*","CollisionObject3D",true,false).is_empty()
	if not ok:
		printerr("River current did not follow the environment and pause or changed gameplay.")
		quit(1)
		return
	print("RIVER LIGHT PASS: animated current, moonlight fade, paused clock and textured bank in the actual scene.")
	quit()
