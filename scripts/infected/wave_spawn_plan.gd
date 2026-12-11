extends RefCounted
const WALKER = preload("res://scripts/infected/profiles/walker.tres")
const RUNNER = preload("res://scripts/infected/profiles/runner.tres")

static func build(count: int, runner_fraction: float, seed_value: int) -> Array[Resource]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var result: Array[Resource] = []
	var total := maxi(0, count)
	var runners := roundi(total * clampf(runner_fraction, 0.0, 1.0))
	for i in range(total):
		result.append(RUNNER if i < runners else WALKER)
	for i in range(total - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := result[i]
		result[i] = result[j]
		result[j] = temp
	return result
