extends Node3D
## Adapts the transform batching from legacy NIGHTFALL's compound_meshes.gd.
## This scene uses native meters and its own placements; it does not import that map.
const TIMBER := preload("res://assets/materials/timber.tres")
const STONE := preload("res://assets/materials/paving.tres")
var _groups: Dictionary[StringName, Array] = {}
var _protected_strip_clear := true
var _west_roof: Array[Transform3D] = []

func _ready() -> void:
	for side in [-1.0, 1.0]:
		var shelter := Vector3(side * 9.1, 0, -6.0)
		for x in [-1.35, 1.35]:
			for z in [-0.92, 0.92]:
				_part(&"Timber", shelter + Vector3(x, 0.91, z), Vector3(0.13, 1.8, 0.13))
		_part(&"Timber", shelter + Vector3(0,0.11,0), Vector3(2.8,0.18,2.05))
		_part(&"Timber", shelter + Vector3(-0.87,0.31,1.50), Vector3(0.76,0.61,0.62))
		_part(&"Timber", shelter + Vector3(0.75,0.23,1.66), Vector3(0.65,0.43,0.56))
		_part(&"Timber", Vector3(side*7.15,0.78,-3.9), Vector3(0.16,1.56,0.16))
		for face in [-1.0, 1.0]:
			_part(&"Canvas", shelter + Vector3(0,2.13,face*0.68), Vector3(3.45,0.045,1.55), 0.39*face)
		_part(&"Lantern", shelter + Vector3(0,1.35,-0.92), Vector3(0.25,0.34,0.26))
		_part(&"Lantern", Vector3(side*7.15,1.64,-3.9), Vector3(0.30,0.33,0.30))
		for i in range(5):
			_part(&"SteppingStone", Vector3(side*(7.10+0.43*i),0.016,-3.7-0.37*i), Vector3(0.65,0.075,0.47))
		var trees: Array[Vector3] = [Vector3(side*11.1,0,-20.7), Vector3(side*14.5,0,-20.0),
			Vector3(side*12.9,0,-10.9), Vector3(side*15.4,0,-4.5)]
		for i in range(trees.size()):
			_cedar(trees[i], float(i) * 0.15 + 0.87)
		for j in range(12):
			var band := float(j)
			var at := Vector3(side*(8.9+float(j%4)*2.1),0,-29.5+band*2.45)
			var spread := 0.65+0.17*float(j%5)
			_part(&"Understory",at+Vector3(0,0.20,0),Vector3(1.38,0.57,1.03)*spread)
			_part(&"Boulder",at+Vector3(0.51,0.12,0.44),Vector3(0.86,0.39,0.62)*spread)
	var shrub := SphereMesh.new()
	shrub.radial_segments = 8
	shrub.rings = 4
	_emit_batch(&"Understory",shrub,_mat(Color("#566650")))
	_emit_batch(&"Boulder",shrub,_mat(Color("#545953")))
	_emit_batch(&"Timber", BoxMesh.new(), TIMBER)
	_emit_batch(&"SteppingStone", BoxMesh.new(), STONE)
	_west_roof.assign(_groups[&"Canvas"].slice(0,2))
	_emit_batch(&"Canvas", BoxMesh.new(), _mat(Color("#887052")))
	var glow := _mat(Color("#ffc784"))
	glow.emission_enabled = true
	glow.emission = Color("#e7a359")
	glow.emission_energy_multiplier = 0.46
	_emit_batch(&"Lantern", BoxMesh.new(), glow)
	var pine := CylinderMesh.new()
	pine.top_radius = 0
	pine.bottom_radius = 0.5
	pine.height = 1.0
	pine.radial_segments = 8
	_emit_batch(&"Cedar", pine, _mat(Color("#395848")))
	_emit_batch(&"Trunk", BoxMesh.new(), _mat(Color("#554132")))
	_groups.clear()

func _cedar(at: Vector3, scale_factor: float) -> void:
	_part(&"Trunk", at + Vector3(0,0.67,0), Vector3(0.21,1.34,0.21)*scale_factor)
	for tier in range(3):
		var f := 1.0 - 0.20 * tier
		_part(&"Cedar", at + Vector3(0,(1.65+0.69*tier)*scale_factor,0), Vector3(2.02*f,1.76,2.02*f)*scale_factor)

func keeps_opening_strip_clear() -> bool:
	return _protected_strip_clear

func _part(group: StringName, at: Vector3, dimensions: Vector3, pitch := 0.0) -> void:
	if not _groups.has(group):
		_groups[group] = []
	_groups[group].append(Transform3D(Basis(Vector3.RIGHT,pitch).scaled_local(dimensions),at))

func _emit_batch(group: StringName, primitive: Mesh, surface: Material) -> void:
	var transforms: Array = _groups[group]
	var bounds := primitive.get_aabb()
	for pose: Transform3D in transforms:
		var aabb := pose * bounds
		if aabb.position.x < 6.4 and aabb.end.x > -6.4:
			_protected_strip_clear = false
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = primitive
	instances.instance_count = transforms.size()
	for i in range(transforms.size()):
		instances.set_instance_transform(i, transforms[i])
	var batch := MultiMeshInstance3D.new()
	batch.name = group
	batch.multimesh = instances
	batch.material_override = surface
	add_child(batch)

func _mat(color: Color) -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = 0.93
	return surface


func set_west_canvas_hidden(value: bool) -> void:
	var canvas := $Canvas as MultiMeshInstance3D
	for i in range(_west_roof.size()):
		var place := _west_roof[i]
		if value:
			place.basis = place.basis.scaled_local(Vector3.ONE*0.001)
		canvas.multimesh.set_instance_transform(i,place)
