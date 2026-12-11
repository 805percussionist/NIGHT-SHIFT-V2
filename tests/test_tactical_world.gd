extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")
const Tactical = preload("res://scripts/camera/tactical_camera.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(960, 540)
	root.add_child(viewport)
	var opening := Boot.instantiate()
	viewport.add_child(opening)
	var camera := viewport.get_camera_3d() as Tactical
	if camera == null:
		printerr("opening scene does not own the calibrated tactical camera")
		quit(1)
		return
	var bounds := PackedVector3Array()
	var route := opening.get_node("NorthLane/NorthRoute") as Path3D
	for i in range(route.curve.point_count):
		var p := route.curve.get_point_position(i)
		bounds.append(route.to_global(p + Vector3.LEFT * 2))
		bounds.append(route.to_global(p + Vector3.RIGHT * 2))
	var pieces := [
		opening.get_node("RyokanObjective/GateHeader"), opening.get_node("RyokanObjective/RidgeEast"),
		opening.get_node("RyokanObjective/RidgeWest"), opening.get_node("RyokanObjective/ProtectedHome")
	]
	pieces.append_array(opening.get_node("NorthLane/Pads").get_children())
	for part: MeshInstance3D in pieces:
		for i in range(8):
			bounds.append(part.to_global(part.get_aabb().get_endpoint(i)))
	for size_px in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,720)]:
		viewport.size = size_px
		await process_frame
		var region := Rect2(Vector2(size_px)*0.065,Vector2(size_px)*0.870)
		for p in bounds:
			if not region.has_point(camera.unproject_position(p)) or camera.is_position_behind(p):
				printerr("opening landmark out of frame at ", size_px, ": ", p)
				quit(1)
				return
	var pose := camera.global_transform
	var height := camera.size
	camera.global_position += Vector3(2, 0, -4)
	camera.size += 2.0
	if not camera.restore_home() or not camera.global_transform.is_equal_approx(pose) or not is_equal_approx(camera.size,height):
		printerr("home does not restore the battlefield framing")
		quit(1)
		return
	print("W03 PASS: actual North Lane and complete ryokan bounds fit three landscape ratios; home restores exact framing.")
	quit()

