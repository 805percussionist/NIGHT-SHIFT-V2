extends Node3D
@export var terrain: Node3D
@export var tree_count: int = 900
func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 731
	var points: Array[Vector3] = []
	var scales: Array[float] = []
	for i in range(tree_count*4):
		if points.size() >= tree_count: break
		var x := rng.randf_range(-170.0,170.0)
		var z := rng.randf_range(-170.0,170.0)
		if absf(x) < 85.0 and z > -120.0: continue
		var y: float = terrain.call("elevation",x,z) if terrain else 0.0
		points.append(Vector3(x,y,z))
		scales.append(rng.randf_range(0.65,1.45))
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.25
	trunk.height = 5.0
	trunk.radial_segments = 6
	var crown := CylinderMesh.new()
	crown.top_radius = 0.0
	crown.bottom_radius = 2.1
	crown.height = 7.0
	crown.radial_segments = 8
	_layer(trunk,Color("#514438"),points,scales,2.5)
	_layer(crown,Color("#344b39"),points,scales,5.8)
	var upper := CylinderMesh.new()
	upper.top_radius = 0.08
	upper.bottom_radius = 1.55
	upper.height = 5.0
	upper.radial_segments = 9
	_layer(upper,Color("#40583d"),points,scales,8.0)
	var lower := CylinderMesh.new()
	lower.top_radius = 0.45
	lower.bottom_radius = 2.5
	lower.height = 3.2
	lower.radial_segments = 9
	_layer(lower,Color("#293e32"),points,scales,4.6)
	_build_understory(rng)
func _layer(mesh: Mesh,tint: Color,points: Array[Vector3],scales: Array[float],offset: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 1.0
	mat.vertex_color_use_as_albedo = true
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.use_colors = true
	mm.instance_count = points.size()
	for i in range(points.size()):
		var s := scales[i]
		var yaw := float(i) * 2.399963
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE*s)
		mm.set_instance_transform(i,Transform3D(basis,points[i]+Vector3.UP*offset*s))
		var variation := 0.82 + 0.18 * sin(float(i) * 1.71)
		mm.set_instance_color(i, Color(variation, variation, variation))
	var layer := MultiMeshInstance3D.new()
	layer.multimesh = mm
	layer.material_override = mat
	add_child(layer)

func _build_understory(rng: RandomNumberGenerator) -> void:
	var points: Array[Vector3] = []
	var scales: Array[float] = []
	for i in range(600):
		var x := rng.randf_range(-165.0,165.0)
		var z := rng.randf_range(-165.0,165.0)
		if absf(x) < 86.0 and z > -120.0: continue
		var y: float = terrain.call("elevation",x,z) if terrain else 0.0
		points.append(Vector3(x,y,z))
		scales.append(rng.randf_range(0.5,1.4))
	var shrub := SphereMesh.new()
	shrub.radius = 0.9
	shrub.height = 1.1
	shrub.radial_segments = 6
	shrub.rings = 4
	_layer(shrub,Color("#526044"),points,scales,0.4)
