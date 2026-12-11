extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var ryokan := scene.get_node("RyokanObjective")
	var decor := scene.get_node("RyokanDetail")
	var cap := decor.get_node_or_null("GateCeramicTrim") as MultiMeshInstance3D
	if cap == null or cap.multimesh.instance_count < 15:
		printerr("Gate roof and stone screen caps are missing.")
		quit(1)
		return
	for id in ["WestScreen","EastScreen"]:
		var wall := ryokan.get_node(id) as MeshInstance3D
		var stone := wall.get_active_material(0) as StandardMaterial3D
		if stone == null or stone.albedo_texture == null or wall.get_node_or_null("TowerLineBlocker") == null:
			printerr("Gate screen should look like dressed stone without changing its blocker.")
			quit(1)
			return
	for id in ["GateLeft","GateRight"]:
		var post := ryokan.get_node(id) as MeshInstance3D
		if not post.position.is_equal_approx(Vector3(-2.3 if id == "GateLeft" else 2.3,1.4,-3)) or post.get_node_or_null("TowerLineBlocker") == null:
			printerr("A defensive gate post moved or lost its blocker.")
			quit(1)
			return
	print("GATE PASS: textured screens and ceramic trim keep the original defense blockers and lane.")
	quit()
