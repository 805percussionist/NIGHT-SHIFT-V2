extends MultiMeshInstance3D
## Mesh and material are supplied by the integrating scene.
func sync_positions(positions: Dictionary) -> void:
	if multimesh == null:
		return
	var count := mini(positions.size(), multimesh.instance_count)
	multimesh.visible_instance_count = count
	var index := 0
	for id in positions:
		if index >= count:
			break
		var point: Vector3 = positions[id]
		multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, to_local(point)))
		index += 1
