extends SceneTree

const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var sun := scene.get_node("BlockoutSun") as DirectionalLight3D
	var sky := scene.get_node("SolarSky")
	var ground := scene.get_node("ValleyTerrain")
	var env := scene.get_node("ValleyEnvironment") as WorldEnvironment
	var route := scene.get_node("NorthLane/NorthRoute") as Path3D
	var run := scene.get_node("RunController") as Run
	var defense := scene.get_node("FirstDefense")
	var camera := root.get_camera_3d()
	var ok: bool = env.environment.sky != null and sun.light_energy > 0.5
	ok = ok and scene.get_node("MountainHorizon").get_child_count() == 3
	ok = ok and ground.get_child(0) is MeshInstance3D and ground.extent == 180.0
	for front in [route, scene.get_node("ExpansionFronts/EastRoute"), scene.get_node("ExpansionFronts/WestRoute")]:
		for point: Vector3 in front.curve.get_baked_points():
			ok = ok and ground.elevation(point.x,point.z) == 0.0
	var pose := camera.global_transform
	sky.apply_hour(19.7)
	ok = ok and sun.light_energy < 0.05 and run.phase == Run.Phase.PREP
	ok = ok and sky.get_node("FieldFill").light_energy > 0.3
	ok = ok and defense.credits() == 150 and camera.global_transform == pose
	scene.free()
	if not ok:
		printerr("Valley scene did not preserve flat lanes, controls, or independent light profiles.")
		quit(1)
		return
	print("VALLEY PASS: three ridges, flat lanes, day/night lighting, unchanged gameplay and camera.")
	quit()
