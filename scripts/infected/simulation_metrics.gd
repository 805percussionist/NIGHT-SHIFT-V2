extends RefCounted
var samples := PackedFloat64Array()
var capacity: int = 120
var peak_agents: int = 0

func record(elapsed_usec: int, active_agents: int) -> void:
	samples.append(float(maxi(elapsed_usec, 0)) / 1000.0)
	while samples.size() > maxi(capacity, 1):
		samples.remove_at(0)
	peak_agents = maxi(peak_agents, active_agents)

func percentile(fraction: float) -> float:
	if samples.is_empty():
		return 0.0
	var sorted := samples.duplicate()
	sorted.sort()
	return sorted[clampi(ceili(clampf(fraction, 0.0, 1.0) * sorted.size()) - 1, 0, sorted.size() - 1)]
