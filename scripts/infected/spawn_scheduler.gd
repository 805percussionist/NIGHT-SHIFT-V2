extends RefCounted
var queue: Array[Resource] = []
var cursor: int = 0
var elapsed: float = 0.0
var interval: float = 0.15
var burst_limit: int = 16

func begin(plan: Array[Resource]) -> void:
	queue = plan.duplicate()
	cursor = 0
	elapsed = 0.0

func tick(delta: float, horde: RefCounted) -> int:
	var step := maxf(interval, 0.01)
	elapsed = minf(elapsed + maxf(delta, 0.0), step * maxi(burst_limit, 1))
	var spawned := 0
	while cursor < queue.size() and elapsed >= step and spawned < maxi(burst_limit, 1):
		if horde.call("spawn", queue[cursor]) < 0:
			break
		cursor += 1
		elapsed -= step
		spawned += 1
	return spawned

func finished() -> bool:
	return cursor >= queue.size()
