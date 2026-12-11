extends SceneTree
const Tiers = preload("res://scripts/tower_tier_visual.gd")

func _initialize() -> void:
	var validator := Tiers.new()
	var results: Array[int] = []
	var owners: Array[Node3D] = []
	for i in range(1, 4):
		var model := validator.make_preview(i)
		if model == null or model.position != Vector3.ZERO or model.get_node_or_null("PadOrigin") == null:
			quit(1)
			return
		if not model.find_children("*", "CollisionObject3D", true, false).is_empty():
			quit(1)
			return
		results.append(model.get_child_count())
		owners.append(model)
	var passed := results[0] < results[1] and results[1] < results[2] and validator.make_preview(4) == null
	for model in owners:
		model.free()
	if passed:
		print("A07 PASS: three distinct tier shapes; root and pad origin stable; no collision.")
	quit(int(not passed))
