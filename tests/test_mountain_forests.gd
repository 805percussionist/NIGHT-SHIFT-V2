extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
func _initialize() -> void:
	_verify.call_deferred()
func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var horizon := scene.get_node("MountainHorizon")
	var forest_count := 0
	var ok: bool = horizon.get_child_count()==3
	for ridge: MeshInstance3D in horizon.get_children():
		var aabb := ridge.get_aabb()
		ok = ok and aabb.size.y>35.0 and aabb.size.x>250.0 and aabb.position.is_finite()
		var arrays := ridge.mesh.surface_get_arrays(0)
		for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			ok = ok and p.is_finite()
		for forest: MultiMeshInstance3D in ridge.get_children():
			forest_count += forest.multimesh.instance_count
			var positions: PackedVector3Array = horizon.forest_positions[StringName(str(ridge.name)+"/"+str(forest.name))]
			ok = ok and positions.size()==forest.multimesh.instance_count
			for i in range(positions.size()):
				var p: Vector3 = positions[i]
				ok = ok and p.is_finite() and Vector2(p.x,p.z).length()>82.0
				if DisplayServer.get_name()!="headless":
					ok = ok and forest.multimesh.get_instance_transform(i).origin.is_equal_approx(p)
	ok = ok and forest_count==2270
	ok = ok and horizon.find_children("*","CollisionObject3D",true,false).is_empty()
	var cinema := scene.get_node("BattlefieldCinema")
	var tact := root.get_camera_3d()
	var pose := tact.global_transform
	cinema._show_shot(3)
	var camera := root.get_camera_3d()
	ok = ok and camera!=tact and camera.far>=800.0
	ok = ok and camera.is_position_in_frustum(Vector3(-5,6,-30))
	cinema._show_shot(4)
	ok = ok and (-camera.global_transform.basis.z).dot(Vector3.RIGHT)>0.9 and camera.far>=800.0
	cinema._show_shot(5)
	ok = ok and (-camera.global_transform.basis.z).dot(Vector3.LEFT)>0.9 and camera.far>=800.0
	ok = ok and cinema.restore_tactical() and tact.global_transform==pose
	scene.free()
	if not ok:
		printerr("MOUNTAIN FAIL: invalid geometry, trees, collision or panorama")
		quit(1)
		return
	print("MOUNTAIN PASS: three continuous ridges, 2270 bounded cedar instances, no collision, panorama, east/west sun shots and exact tactical return.")
	quit()
