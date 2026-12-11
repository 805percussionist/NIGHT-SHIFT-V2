extends Node3D
## Dress the existing objective; no added colliders, navigation, or pad geometry.
const Timber := preload("res://assets/materials/timber.tres")
const Stone := preload("res://assets/materials/road_paving.tres")
var _beam_mesh := BoxMesh.new()

func _ready() -> void:
	var dark := Timber.duplicate() as StandardMaterial3D
	dark.albedo_color = Color("#715848")
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color("#f0c488")
	paper.emission_enabled = true
	paper.emission = Color("#bc8038")
	paper.emission_energy_multiplier = 0.42
	var roof := StandardMaterial3D.new()
	roof.albedo_color = Color("#253342")
	roof.roughness = 0.62
	for side: float in [-1.0,1.0]:
		var x := side*2.57
		_box(Vector3(x,1.60,-0.46),Vector3(1.43,0.88,0.06),paper)
		for dx in [-0.70,-0.34,0.0,0.34,0.70]:
			_box(Vector3(x+dx,1.60,-0.51),Vector3(0.045,0.92,0.042),dark)
		for dy in [-0.43,0.0,0.43]:
			_box(Vector3(x,1.60+dy,-0.51),Vector3(1.46,0.048,0.042),dark)
		for y in [0.30,0.69,1.08]:
			_box(Vector3(side*3.43,y,-0.44),Vector3(1.25,0.10,0.10),dark)
		for i in range(7):
			var offset := float(i)*0.62
			_box(Vector3(side*(0.43+offset),4.37-offset*0.425,2.61),Vector3(0.068,0.13,6.82),roof)
	for i in range(3):
		_box(Vector3(0,0.052,-0.82-float(i)*0.32),Vector3(1.98,0.08,0.31),Stone)

func _box(at: Vector3, dimensions: Vector3, surface: Material) -> void:
	var part := MeshInstance3D.new()
	part.mesh = _beam_mesh
	part.position = at
	part.scale = dimensions
	part.material_override = surface
	add_child(part)
