extends Camera3D
## Fits world-space landmarks without editing the lane, actor, HUD or selected pad.

const ORTHO_VIEW_FROM := Vector3(0.0, 1.25, 1.0)
const MIN_FRAME_HEIGHT := 2.0
var _home: Transform3D
var _home_size: float
var _home_far: float
var _configured := false


func calibrate_home(landmarks: PackedVector3Array, minimum_aspect: float = 16.0 / 9.0, edge_margin: float = 0.10) -> bool:
	if not is_inside_tree() or landmarks.size() < 2 or not is_finite(minimum_aspect) or minimum_aspect < 1.0:
		return false
	if not is_finite(edge_margin) or edge_margin < 0.0 or edge_margin >= 0.4:
		return false
	var view_back := ORTHO_VIEW_FROM.normalized()
	var view_basis := Basis.looking_at(-view_back, Vector3.UP)
	var world_to_camera_axes := view_basis.transposed()
	var minimum := Vector3.INF
	var maximum := -Vector3.INF
	for world_point in landmarks:
		if not world_point.is_finite():
			return false
		var p := world_to_camera_axes * world_point
		minimum = minimum.min(p)
		maximum = maximum.max(p)
	var width := maximum.x - minimum.x
	var height := maximum.y - minimum.y
	var depth := maximum.z - minimum.z
	var axes_center := (minimum + maximum) * 0.5
	if not axes_center.is_finite() or not Vector3(width, height, depth).is_finite():
		return false
	var usable := 1.0 - 2.0 * edge_margin
	_home_size = maxf(MIN_FRAME_HEIGHT, maxf(height, width / minimum_aspect) / usable)
	var standoff := maxf(30.0, depth * 0.5 + 20.0)
	_home_far = standoff + depth * 0.5 + 40.0
	_home = Transform3D(view_basis, view_basis * axes_center + view_back * standoff)
	_configured = true
	return restore_home()


func restore_home() -> bool:
	if not _configured:
		return false
	projection = Camera3D.PROJECTION_ORTHOGONAL
	keep_aspect = Camera3D.KEEP_HEIGHT
	size = _home_size
	near = 0.1
	far = _home_far
	h_offset = 0.0
	v_offset = 0.0
	global_transform = _home
	return true
