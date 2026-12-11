extends Node3D
@export var world_seed: int = 731
@export var ridge_segments: int = 96
func _ready() -> void:
	build()
func build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var noise := FastNoiseLite.new()
	noise.seed = world_seed
	noise.frequency = 0.025
	for layer in range(3):
		var distance: float = [180.0, 340.0, 650.0][layer]
		var height: float = [55.0, 105.0, 190.0][layer]
		var tint: Color = [Color("#35483e"), Color("#647c80"), Color("#8d9da8")][layer]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var count := maxi(16, ridge_segments)
		for i in range(count):
			var a := TAU * float(i) / count
			var b := TAU * float(i + 1) / count
			var p := Vector3(cos(a)*distance, -8.0, sin(a)*distance)
			var q := Vector3(cos(b)*distance, -8.0, sin(b)*distance)
			var h1 := height * (0.55 + 0.42 * noise.get_noise_2d(p.x,p.z))
			var h2 := height * (0.55 + 0.42 * noise.get_noise_2d(q.x,q.z))
			var r := p * 1.15 + Vector3.UP * h1
			var s := q * 1.15 + Vector3.UP * h2
			for v in [p,q,r,q,s,r]:
				st.add_vertex(v)
		st.generate_normals()
		var ridge := MeshInstance3D.new()
		ridge.mesh = st.commit()
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		ridge.material_override = mat
		ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ridge)
