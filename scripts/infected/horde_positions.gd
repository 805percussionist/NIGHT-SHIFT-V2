extends RefCounted
const LaneProjection = preload("res://scripts/infected/lane_projection.gd")
var positions: Dictionary = {}

func sync(agents: Dictionary, curve: Curve3D, transform: Transform3D = Transform3D.IDENTITY) -> void:
	positions.clear()
	for id in agents:
		var motion = agents[id].motion
		positions[id] = transform * LaneProjection.position(curve, motion.distance, motion.lateral)
