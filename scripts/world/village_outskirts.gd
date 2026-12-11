extends Node3D
## Visible but not purchasable scenery. These are the old settlement's unoccupied
## outer buildings; the working camp and its upgrades stay separate.
const Timber := preload("res://assets/materials/timber.tres")
const Paving := preload("res://assets/materials/road_paving.tres")
const HOMES := [
	Vector3(-29.4,0,-12.0), Vector3(29.4,0,-12.0),
	Vector3(-30.6,0,-33.0), Vector3(30.6,0,-33.0),
]
var footprints: Array[Rect2] = []
var _rows: Dictionary[StringName, Array] = {}

func _ready() -> void:
	for i in range(HOMES.size()):
		var at: Vector3 = HOMES[i]
		var wide := i < 2
		var width := 4.5 if wide else 3.8
		var height := 2.55 if wide else 2.15
		var depth := 3.8 if wide else 3.15
		var spread := Vector2(width+1.0,depth+1.2)
		footprints.append(Rect2(Vector2(at.x,at.z)-spread*0.5,spread))
		_home(at,width,height,depth,wide,i%3)
	var roof_a := _mat(Color("#354353"))
	var roof_b := _mat(Color("#48534a"))
	var wood := Timber.duplicate() as StandardMaterial3D
	wood.albedo_color = Color("#796253")
	wood.uv1_triplanar = true
	wood.uv1_scale = Vector3(0.65,0.65,0.65)
	var paper := _mat(Color("#dca670"))
	paper.emission_enabled = true
	paper.emission = Color("#af6f29")
	paper.emission_energy_multiplier = 0.23
	_batch(&"Stone",Paving)
	_batch(&"Plaster",_mat(Color("#b6aa92")))
	_batch(&"Siding",wood)
	_batch(&"IndigoRoof",roof_a)
	_batch(&"MossRoof",roof_b)
	_batch(&"Paper",paper)
	_rows.clear()

func _home(at: Vector3, width: float, height: float, depth: float, wide: bool, style: int) -> void:
	_add(&"Stone",at+Vector3(0,0.12,0),Vector3(width+0.26,0.24,depth+0.26))
	_add(&"Plaster",at+Vector3(0,0.24+height*0.5,0),Vector3(width,height,depth))
	var roof := &"MossRoof" if style == 2 else &"IndigoRoof"
	var front := -depth*0.5-0.041
	for side: float in [-1.0,1.0]:
		_add(roof,at+Vector3(side*(width+0.7)*0.25,height+0.69,0),Vector3((width+0.7)*0.55,0.19,depth+0.7),side*-0.38)
		_add(&"Siding",at+Vector3(side*(width*0.5-0.13),0.25+height*0.5,front),Vector3(0.17,height,0.15))
		var window_x := side*width*0.27
		_add(&"Paper",at+Vector3(window_x,1.35,front-0.011),Vector3(1.04,0.64,0.06))
		for off in [-0.53,0.0,0.53]:
			_add(&"Siding",at+Vector3(window_x+off,1.35,front-0.05),Vector3(0.046,0.73,0.055))
		for dy in [-0.34,0.0,0.34]:
			_add(&"Siding",at+Vector3(window_x,1.35+dy,front-0.06),Vector3(1.12,0.046,0.06))
	_add(roof,at+Vector3(0,height+1.19,0),Vector3(0.20,0.17,depth+0.74))
	_add(&"Siding",at+Vector3(0,1.01,front-0.02),Vector3(0.87,1.66,0.09))
	_add(&"Siding",at+Vector3(0,0.49,front-0.03),Vector3(width,0.36,0.1))
	if wide:
		_add(roof,at+Vector3(0,2.28,front-0.32),Vector3(width+0.18,0.12,0.78))
		_add(&"Stone",at+Vector3(0,0.10,front-0.25),Vector3(1.32,0.18,0.5))

func _add(group: StringName, at: Vector3, size: Vector3, roll: float = 0.0) -> void:
	if not _rows.has(group):
		_rows[group] = []
	_rows[group].append(Transform3D(Basis(Vector3.BACK,roll).scaled_local(size),at))

func _batch(group: StringName, material: Material) -> void:
	var instance := MultiMeshInstance3D.new()
	instance.name = group
	var set := MultiMesh.new()
	set.mesh = BoxMesh.new()
	set.transform_format = MultiMesh.TRANSFORM_3D
	set.instance_count = _rows[group].size()
	for i in range(set.instance_count):
		set.set_instance_transform(i,_rows[group][i])
	instance.multimesh = set
	instance.material_override = material
	add_child(instance)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
