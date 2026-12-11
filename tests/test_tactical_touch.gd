extends SceneTree
const Touch = preload("res://scripts/camera/tactical_touch.gd")

func _initialize() -> void:
	_check.call_deferred()

func tap(id: int, p: Vector2, down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = id; e.position = p; e.pressed = down
	return e

func drag(id: int, p: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = id; e.position = p
	return e

func _check() -> void:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16
	var controller := Touch.new()
	root.add_child(camera)
	root.add_child(controller)
	var ok := controller.bind(camera, Rect2(-8, -12, 16, 24), 4, 30)
	var home := camera.position
	ok = ok and not controller.handle_touch(tap(1, Vector2(10, 10), true), true)
	ok = ok and not controller.handle_touch(drag(1, Vector2(160, 10))) and camera.position == home
	ok = ok and controller.handle_touch(tap(1, Vector2(10, 10), true))
	ok = ok and controller.handle_touch(drag(1, Vector2(9000, 10)))
	ok = ok and is_equal_approx(camera.position.x, -8.0) and camera.position.y == home.y
	controller.cancel_gestures()
	controller.handle_touch(tap(1, Vector2(10, 10), true))
	controller.handle_touch(tap(2, Vector2(30, 10), true))
	var before := camera.position
	ok = ok and controller.handle_touch(drag(2, Vector2(110, 10))) and is_equal_approx(camera.size, 4.0) and camera.position == before
	controller.set_suspended(true)
	ok = ok and not controller.handle_touch(drag(2, Vector2(12, 10))) and is_equal_approx(camera.size, 4.0)
	controller.set_suspended(false)
	ok = ok and not controller.handle_touch(drag(2, Vector2(110, 10)))
	if ok:
		print("W04 fixture PASS: UI capture prevents camera motion, pan and zoom bounded, suspend clears touches.")
	else:
		printerr("W04 fixture failed.")
	quit(int(not ok))
