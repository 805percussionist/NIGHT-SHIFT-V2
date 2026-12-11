extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var run := world.get_node("RunController") as Run
	run.set_physics_process(false)
	var defense := world.get_node("FirstDefense")
	var tactical := root.get_camera_3d()
	if not defense.deploy():
		quit(1)
		return
	for _i in range(106):
		run.advance_seconds(0.05)
	var rig := world.find_child("WalkerRig",true,false) as Node3D
	if rig == null:
		printerr("Wave one did not spawn its actual first walker.")
		quit(1)
		return
	var meshes := rig.find_children("*","MeshInstance3D",true,false)
	var material: ShaderMaterial
	for child in meshes:
		var mesh := child as MeshInstance3D
		if not mesh.material_overlay is ShaderMaterial:
			printerr("Live walker has no silhouette pass for night readability.")
			quit(1)
			return
		var overlay := mesh.material_overlay as ShaderMaterial
		if material != null and material != overlay:
			printerr("Walker silhouette pass must share one material, not duplicate it per mesh.")
			quit(1)
			return
		material = overlay
	var day_gain := float(material.get_shader_parameter("night_mix"))
	var phase := run.phase
	var funds: int = defense.credits()
	var sky := world.get_node("SolarSky")
	sky.set_process(false)
	sky.advance_atmosphere(60.0)
	await process_frame
	if meshes.is_empty() or day_gain > 0.01 or float(material.get_shader_parameter("night_mix")) < 0.99 or run.phase != phase or defense.credits() != funds or tactical != root.get_camera_3d():
		printerr("Readability overlay mutated combat, spending, or camera.")
		quit(1)
		return
	print("WALKER READABILITY PASS: actual rig meshes share one silhouette pass; night preserves gameplay and camera.")
	quit()
