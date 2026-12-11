extends RefCounted

static func position(curve: Curve3D, distance: float, lateral: float) -> Vector3:
	if curve == null or curve.point_count < 2:
		return Vector3.ZERO
	var length := curve.get_baked_length()
	var d := clampf(distance, 0.0, length)
	var center := curve.sample_baked(d)
	var tangent := curve.sample_baked(minf(length, d + 0.2)) - curve.sample_baked(maxf(0.0, d - 0.2))
	var right := tangent.normalized().cross(Vector3.UP).normalized()
	return center + right * lateral
