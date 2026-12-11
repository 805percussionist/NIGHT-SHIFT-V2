extends SceneTree
const Difficulty = preload("res://scripts/infected/wave_difficulty.gd")
const Metrics = preload("res://scripts/infected/simulation_metrics.gd")

func _initialize() -> void:
	var d = Difficulty.new()
	var m = Metrics.new()
	m.capacity = 2
	m.record(1000, 5)
	m.record(2000, 10)
	m.record(3000, 7)
	var ok: bool = d.count_for(1) == 30 and d.count_for(2) > 30 and d.count_for(10000) == 2000
	ok = ok and d.runners_for(10000) <= 0.45
	ok = ok and m.samples.size() == 2 and m.peak_agents == 10 and is_equal_approx(m.percentile(0.95), 3.0)
	if not ok:
		push_error("Difficulty or metrics regression")
	quit(0 if ok else 1)
