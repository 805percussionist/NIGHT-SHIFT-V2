extends Node
## Switches only cameras; the tactical rig retains its own transform, zoom and input state.
signal preview_changed(active: bool)

var _tactical: Camera3D
var _cinematic: Camera3D
var _preview_active := false
var preview_active: bool:
	get:
		return _preview_active

func bind(tactical: Camera3D, cinematic: Camera3D) -> bool:
	if not is_instance_valid(tactical) or not is_instance_valid(cinematic) or tactical == cinematic:
		return false
	if not tactical.is_inside_tree() or not cinematic.is_inside_tree() or tactical.get_viewport() != cinematic.get_viewport():
		return false
	if _preview_active and not restore_tactical():
		return false
	_tactical = tactical
	_cinematic = cinematic
	return true


func enter_preview(target: Vector3, offset: Vector3) -> bool:
	if not is_instance_valid(_tactical) or not is_instance_valid(_cinematic) or not _cinematic.is_inside_tree() or not target.is_finite() or not offset.is_finite():
		return false
	if Vector2(offset.x, offset.z).length_squared() < 0.25:
		return false
	_cinematic.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cinematic.fov = 50.0
	_cinematic.global_position = target + offset
	_cinematic.look_at(target)
	_cinematic.make_current()
	if not _preview_active:
		_preview_active = true
		preview_changed.emit(true)
	return true


func restore_tactical() -> bool:
	if not _preview_active or not is_instance_valid(_tactical) or not _tactical.is_inside_tree():
		return false
	_tactical.make_current()
	_preview_active = false
	preview_changed.emit(false)
	return true
