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
func _layer(mesh: Mesh,tint: Color,points: Array[Vector3],scales: Array[float],offset: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 1.0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = points.size()
	for i in range(points.size()):
		var s := scales[i]
		mm.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s),points[i]+Vector3.UP*offset*s))
	var layer := MultiMeshInstance3D.new()
	layer.multimesh = mm
	layer.material_override = mat
	add_child(layer)
