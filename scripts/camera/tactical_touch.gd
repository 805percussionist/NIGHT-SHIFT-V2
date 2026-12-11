extends Node
## Use the view's input router so UI never leaks touch ownership to the camera.
var _camera: Camera3D
var _pan_bounds: Rect2
var _min_size: float
var _max_size: float
var _touches: Dictionary[int, Vector2] = {}
var _suspended := false

func bind(camera: Camera3D, world_xz_bounds: Rect2, min_size: float, max_size: float) -> bool:
	if not is_instance_valid(camera) or not camera.is_inside_tree() or camera.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return false
	if not world_xz_bounds.position.is_finite() or not world_xz_bounds.size.is_finite() or not world_xz_bounds.has_area():
		return false
	if not is_finite(min_size) or not is_finite(max_size) or min_size <= 0.0 or min_size > max_size:
		return false
	_camera = camera
	_pan_bounds = world_xz_bounds
	_min_size = min_size
	_max_size = max_size
	cancel_gestures()
	return true

func cancel_gestures() -> void:
	_touches.clear()

func set_suspended(value: bool) -> void:
	_suspended = value
	if value:
		cancel_gestures()

func handle_touch(event: InputEvent, captured_by_ui: bool = false) -> bool:
	if not is_instance_valid(_camera) or not _camera.is_inside_tree() or _camera.projection != Camera3D.PROJECTION_ORTHOGONAL or _suspended:
		return false
	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled or captured_by_ui:
			return _touches.erase(event.index)
		if _touches.size() >= 2 or not event.position.is_finite():
			return false
		_touches[event.index] = event.position
		return true
	if not event is InputEventScreenDrag or not _touches.has(event.index):
		return false
	if captured_by_ui or not event.position.is_finite():
		_touches.erase(event.index)
		return false
	var previous: Vector2 = _touches[event.index]
	if _touches.size() == 2:
		var keys := _touches.keys()
		var other: Vector2 = _touches[keys[0] if keys[0] != event.index else keys[1]]
		var old_distance := previous.distance_to(other)
		var new_distance: float = event.position.distance_to(other)
		if old_distance > 2.0 and new_distance > 2.0:
			_camera.size = clampf(_camera.size * old_distance / new_distance, _min_size, _max_size)
	else:
		var delta: Vector2 = event.position - previous
		var units_per_pixel := _camera.size / maxf(1.0, _camera.get_viewport().get_visible_rect().size.y)
		var across := Vector3(_camera.global_basis.x.x, 0, _camera.global_basis.x.z).normalized()
		var upwards := Vector3(_camera.global_basis.y.x, 0, _camera.global_basis.y.z).normalized()
		var position := _camera.global_position - (across * delta.x - upwards * delta.y) * units_per_pixel
		position.x = clampf(position.x, _pan_bounds.position.x, _pan_bounds.end.x)
		position.z = clampf(position.z, _pan_bounds.position.y, _pan_bounds.end.y)
		_camera.global_position = position
	_touches[event.index] = event.position
	return true
