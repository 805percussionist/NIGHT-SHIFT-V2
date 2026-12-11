extends RefCounted

static func apply(horde: RefCounted, positions: Dictionary, center: Vector3, radius: float, damage: float) -> Array[int]:
	var killed: Array[int] = []
	if radius <= 0.0 or damage <= 0.0:
		return killed
	for id in positions:
		var point: Vector3 = positions[id]
		var distance := center.distance_to(point)
		if distance >= radius:
			continue
		if horde.call("damage", id, damage * (1.0 - distance / radius)):
			killed.append(id)
	return killed
