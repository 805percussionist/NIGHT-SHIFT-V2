extends RefCounted

static func leading_in_range(agents: Dictionary, origin: Vector3, radius: float, positions: Dictionary) -> int:
	if radius <= 0.0:
		return -1
	var best: int = -1
	var progress: float = -1.0
	var radius_squared := maxf(radius, 0.0) ** 2
	for id in agents:
		if not positions.has(id):
			continue
		var point: Vector3 = positions[id]
		if origin.distance_squared_to(point) > radius_squared:
			continue
		var distance: float = agents[id].motion.distance
		if distance > progress or (distance == progress and (best < 0 or id < best)):
			best = id
			progress = distance
	return best
