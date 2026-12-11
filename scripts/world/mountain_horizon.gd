extends Node3D
@export var world_seed: int = 731
@export var ridge_segments: int = 192
func _ready() -> void:
	build()
func build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var noise := FastNoiseLite.new()
	noise.seed = world_seed
	noise.frequency = 0.012
	var radii: Array[float] = [175.0,230.0,300.0,390.0,500.0,650.0,850.0,1100.0,1700.0]
	var heights: Array[float] = [0.0,45.0,18.0,95.0,38.0,180.0,80.0,220.0,0.0]
	var colors: Array[Color] = [Color("#414e3b"),Color("#35483e"),Color("#40564c"),Color("#526965"),Color("#647c80"),Color("#74878d"),Color("#8d9da8"),Color("#9aaab1"),Color("#a3afb3")]
	var count := maxi(32,ridge_segments)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for layer in range(radii.size()-1):
		for i in range(count):
			var a := TAU*float(i)/count
			var b := TAU*float(i+1)/count
			var p := point(a,radii[layer],heights[layer],noise)
			var q := point(b,radii[layer],heights[layer],noise)
			var r := point(a,radii[layer+1],heights[layer+1],noise)
			var s := point(b,radii[layer+1],heights[layer+1],noise)
			for v in [p,r,q,q,r,s]:
				st.set_color(colors[layer] if v == p or v == q else colors[layer+1])
				st.add_vertex(v)
	st.generate_normals()
	var ridge := MeshInstance3D.new()
	ridge.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ridge.material_override = mat
	ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ridge)
func point(angle: float,radius: float,height: float,noise: FastNoiseLite) -> Vector3:
	var x := cos(angle)*radius
	var z := sin(angle)*radius
	var relief := 0.75 + 0.38 * noise.get_noise_2d(x,z) + 0.12 * noise.get_noise_2d(x*3.1,z*3.1)
	# Lower east and west saddles preserve sunrise and sunset sightlines.
	var saddle := lerpf(0.42,1.0,smoothstep(0.0,0.65,absf(sin(angle))))
	return Vector3(x,-2.0+height*relief*saddle,z)
