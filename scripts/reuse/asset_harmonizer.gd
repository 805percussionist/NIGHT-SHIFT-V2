extends RefCounted
# Non-destructive material variants shared across instances.
static var cache: Dictionary = {}
static func clear_cache() -> void:
	cache.clear()
static func apply(root: Node3D, profile: String) -> void:
	var tint := Color(0.91, 0.94, 0.92)
	var rough_floor := 0.48
	match profile:
		"building": tint = Color(0.91, 0.94, 0.91)
		"nature": tint = Color(0.89, 0.94, 0.87)
		"equipment":
			tint = Color(0.92, 0.94, 0.96)
			rough_floor = 0.35
		"survivor": tint = Color(0.96, 0.97, 0.94)
		"infected": tint = Color(0.94, 0.95, 0.91)
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		meshes.push_front(root)
	for child in meshes:
		var mesh := child as MeshInstance3D
		if mesh.mesh == null or mesh.material_override != null:
			continue
		for i in range(mesh.mesh.get_surface_count()):
			var original := mesh.get_active_material(i) as StandardMaterial3D
			if original == null or original.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
				continue
			var key := [original, profile]
			if not cache.has(key):
				var mat := original.duplicate() as StandardMaterial3D
				var c := mat.albedo_color
				var gray := c.get_luminance()
				var muted := c.lerp(Color(gray, gray, gray, c.a), 0.12)
				mat.albedo_color = Color(muted.r * tint.r, muted.g * tint.g, muted.b * tint.b, c.a)
				mat.roughness = maxf(mat.roughness, rough_floor)
				if cache.size() >= 512:
					cache.clear()
				cache[key] = mat
			mesh.set_surface_override_material(i, cache[key])
