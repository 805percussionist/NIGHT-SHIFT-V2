extends SceneTree
const CameraScene = preload("res://scenes/cameras/tactical_camera.tscn")
const CameraRig = preload("res://scripts/camera/tactical_camera.gd")

var failures: int = 0

func _initialize() -> void:
	_verify.call_deferred()

func _expect(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr(message)

func _verify() -> void:
	var vault := SubViewport.new()
	vault.own_world_3d = true
	vault.size = Vector2i(960, 540)
	root.add_child(vault)
	var marker_container := Node3D.new()
	vault.add_child(marker_container)
	var camera := CameraScene.instantiate() as CameraRig
	vault.add_child(camera)
	camera.make_current()
	var points := PackedVector3Array([
		Vector3(0, 0, -32), Vector3(-2, 0, -32), Vector3(2, 0, -32),
		Vector3(-4.4, 0, -19), Vector3(4.4, 0, -19),
		Vector3(-4.4, 0, -10), Vector3(4.4, 0, -10),
		Vector3(0, 0, -3), Vector3(0, 3, -3), Vector3(0, 3, 1)
	])
	_expect(not camera.restore_home(), "unconfigured camera claimed a valid home")
	_expect(camera.calibrate_home(points), "blueprint target frame rejected")
	var home := camera.global_transform
	var home_size := camera.size
	for resolution in [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1600, 720)]:
		vault.size = resolution
		await process_frame
		for p in points:
			var pixel := camera.unproject_position(p)
			var outer := Rect2(Vector2(resolution) * 0.07, Vector2(resolution) * 0.86)
			_expect(outer.has_point(pixel) and not camera.is_position_behind(p),
				"landmark outside tactical safe area at %s: %s -> %s" % [resolution, p, pixel])
	var input_copy := points.duplicate()
	camera.global_position += Vector3(10, 0, 4)
	camera.rotate_y(0.4)
	camera.size *= 0.7
	camera.h_offset = 1.1
	camera.v_offset = 0.5
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_expect(camera.restore_home(), "restore rejected")
	_expect(camera.global_transform.is_equal_approx(home) and is_equal_approx(camera.size, home_size)
		and camera.projection == Camera3D.PROJECTION_ORTHOGONAL and camera.h_offset == 0 and camera.v_offset == 0,
		"restore did not reset exact home state")
	_expect(points == input_copy and marker_container.position == Vector3.ZERO, "camera mutated geometry")
	_expect(not camera.calibrate_home(PackedVector3Array([Vector3.INF])), "invalid landmarks accepted")
	_expect(camera.global_transform.is_equal_approx(home) and is_equal_approx(camera.size, home_size),
		"failed calibration destroyed existing home")
	vault.queue_free()
	if failures == 0:
		print("W03 fixture PASS: all landmarks visible at 960x540, 1280x720 and 1600x720; exact home restore.")
	quit(int(failures > 0))
