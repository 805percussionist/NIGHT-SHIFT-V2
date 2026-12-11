extends SceneTree

func _initialize() -> void:
	var errors := 0
	for family in ["timber", "paving"]:
		var path: String = "res://assets/materials/" + family + ".tres"
		var mat := load(path) as StandardMaterial3D
		if mat == null or mat.albedo_texture == null or mat.normal_texture == null or mat.roughness_texture == null:
			errors += 1
			printerr("Missing material or texture for ", family)
			continue
		if mat.albedo_texture.get_size() != Vector2(512, 512) or mat.normal_texture.get_size() != Vector2(512, 512) or mat.roughness_texture.get_size() != Vector2(256, 256) or not mat.normal_enabled:
			errors += 1
			printerr("Unexpected dimensions or missing normal detail for ", family)
	if errors == 0:
		print("A04 PASS: both tiled materials load color, normal and roughness maps.")
	quit(int(errors > 0))
