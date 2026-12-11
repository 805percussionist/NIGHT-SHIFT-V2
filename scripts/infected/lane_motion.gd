extends RefCounted
## Pure lane progression; no scene dependencies or per-agent pathfinding.
var distance: float = 0.0
var lateral: float = 0.0

func advance(delta: float, speed: float, lane_length: float, crowd_factor: float = 1.0) -> bool:
	var length := maxf(0.0, lane_length)
	distance = clampf(distance + maxf(delta, 0.0) * maxf(speed, 0.0) * clampf(crowd_factor, 0.0, 1.0), 0.0, length)
	return distance >= length

func set_lateral(target: float, limit: float) -> void:
	var bound := maxf(limit, 0.0)
	lateral = clampf(target, -bound, bound)
