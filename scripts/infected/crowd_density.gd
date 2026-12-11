extends RefCounted
var bins: Dictionary = {}
var cell_size: float = 3.0

func rebuild(distances: PackedFloat32Array) -> void:
	bins.clear()
	for distance in distances:
		var cell := floori(distance / maxf(cell_size, 0.1))
		bins[cell] = int(bins.get(cell, 0)) + 1

func speed_factor(distance: float, capacity: int = 8) -> float:
	var cell := floori(distance / maxf(cell_size, 0.1))
	var count := int(bins.get(cell, 0))
	return clampf(float(maxi(capacity, 1)) / float(maxi(count, 1)), 0.25, 1.0)
