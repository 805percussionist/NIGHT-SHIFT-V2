extends SceneTree
const Switch = preload("res://scripts/camera/cinematic_switch.gd")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var tactical := Camera3D.new()
	var low := Camera3D.new()
	var switcher := Switch.new()
	root.add_child(tactical)
	root.add_child(low)
	root.add_child(switcher)
	tactical.position = Vector3(4, 10, 2)
	tactical.rotation_degrees = Vector3(-52, 3, 0)
	tactical.projection = Camera3D.PROJECTION_ORTHOGONAL
	tactical.size = 31
	tactical.make_current()
	var transform := tactical.global_transform
	var viewport := tactical.get_viewport()
	var ok := not switcher.restore_tactical() and switcher.bind(tactical, low)
	ok = ok and not switcher.enter_preview(Vector3.ZERO, Vector3.ZERO)
	ok = ok and switcher.enter_preview(Vector3(0, 0, -9), Vector3(8, 3, 10)) and viewport.get_camera_3d() == low
	ok = ok and switcher.preview_active and switcher.restore_tactical() and viewport.get_camera_3d() == tactical
	ok = ok and not switcher.preview_active and tactical.global_transform.is_equal_approx(transform) and tactical.size == 31
	if ok:
		print("W05 fixture PASS: separate cinematic camera returns exactly to the last tactical framing.")
	else:
		printerr("W05 fixture failed.")
	quit(int(not ok))
