extends RefCounted
## Spawns QA-only appearance previews; it has no reference to targeting or cost.

func make_preview(tier: int) -> Node3D:
	if tier < 1 or tier > 3:
		return null
	var root := Node3D.new()
	root.name = "Tier" + str(tier)
	var origin := Marker3D.new()
	origin.name = "PadOrigin"
	root.add_child(origin)
	var neutral := StandardMaterial3D.new()
	neutral.albedo_color = Color("#b6b6b6")
	neutral.roughness = 0.82
	_box(root, "Footprint", Vector3(1.45, 0.20, 1.45), Vector3(0, 0.10, 0), neutral)
	_box(root, "Plinth", Vector3(0.75, 0.74, 0.75), Vector3(0, 0.57, 0), neutral)
	if tier == 1:
		_box(root, "SingleCap", Vector3(0.78, 0.36, 0.65), Vector3(0, 1.09, 0), neutral)
	elif tier == 2:
		for direction in [-1, 1]:
			_box(root, "Fork" + str(direction), Vector3(0.4, 0.60, 0.97), Vector3(direction * 0.50, 1.18, 0), neutral)
		_box(root, "CrossBrace", Vector3(1.42, 0.18, 0.3), Vector3(0, 0.89, 0), neutral)
	else:
		for x in [-1, 1]:
			for z in [-1, 1]:
				_box(root, "Pillar%s%s" % [x, z], Vector3(0.27, 1.46, 0.27), Vector3(x * 0.57, 0.93, z * 0.57), neutral)
		for axis in [-1, 1]:
			_box(root, "LongRim" + str(axis), Vector3(1.43, 0.22, 0.23), Vector3(0, 1.67, axis * 0.59), neutral)
			_box(root, "SideRim" + str(axis), Vector3(0.23, 0.22, 0.95), Vector3(axis * 0.60, 1.67, 0), neutral)
	return root


func _box(root: Node3D, label: String, dimensions: Vector3, where: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = dimensions
	part.name = label
	part.mesh = shape
	part.position = where
	part.material_override = material
	root.add_child(part)
