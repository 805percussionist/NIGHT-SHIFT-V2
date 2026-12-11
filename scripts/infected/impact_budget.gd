extends RefCounted
var capacity: int = 24
var active: Dictionary = {}
var next_token: int = 1

func acquire(lifetime: float) -> int:
	if active.size() >= maxi(capacity, 0) or lifetime <= 0.0:
		return -1
	var token := next_token
	next_token += 1
	active[token] = lifetime
	return token

func release(token: int) -> void:
	active.erase(token)

func tick(delta: float) -> Array[int]:
	var expired: Array[int] = []
	for token in active:
		active[token] = float(active[token]) - maxf(delta, 0.0)
		if active[token] <= 0.0:
			expired.append(token)
	for token in expired:
		active.erase(token)
	return expired
