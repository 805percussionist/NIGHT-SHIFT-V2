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
	_mount_roof(roof)
	_mount_veranda(dark,roof,paper)
	_mount_gate(roof)
	for side: float in [-1.0,1.0]:
		var x := side*2.57
		_box(Vector3(x,1.60,-0.46),Vector3(1.43,0.88,0.06),paper)
		for dx in [-0.70,-0.34,0.0,0.34,0.70]:
			_box(Vector3(x+dx,1.60,-0.51),Vector3(0.045,0.92,0.042),dark)
		for dy in [-0.43,0.0,0.43]:
			_box(Vector3(x,1.60+dy,-0.51),Vector3(1.46,0.048,0.042),dark)
		for y in [0.30,0.69,1.08]:
			_box(Vector3(side*3.43,y,-0.44),Vector3(1.25,0.10,0.10),dark)
	for i in range(3):
		_box(Vector3(0,0.052,-0.82-float(i)*0.32),Vector3(1.98,0.08,0.31),Stone)

func _box(at: Vector3, dimensions: Vector3, surface: Material) -> void:
	var part := MeshInstance3D.new()
	part.mesh = _beam_mesh
	part.position = at
	part.scale = dimensions
	part.material_override = surface
	add_child(part)

func _mount_roof(clay: StandardMaterial3D) -> void:
	var roof := get_node("../RyokanObjective")
	var courses: Array[Transform3D] = []
	var edges: Array[Transform3D] = []
	for id in ["RidgeWest","RidgeEast"]:
		var panel := roof.get_node(id) as MeshInstance3D
		var pose := panel.transform
		var size := (panel.mesh as BoxMesh).size
		for i in range(31):
			var z := -3.31+float(i)*0.22
			var ridge := Transform3D(Basis.IDENTITY.scaled(Vector3(size.x,0.13,0.108)),Vector3(0,0.19,z))
			courses.append(pose*ridge)
		for sign_z: float in [-1.0,1.0]:
			edges.append(pose*Transform3D(Basis.IDENTITY.scaled(Vector3(size.x+0.10,0.19,0.15)),Vector3(0,0.21,sign_z*3.44)))
	var ridge_cap := BoxMesh.new()
	ridge_cap.size = Vector3(0.60,0.16,0.19)
	var crest: Array[Transform3D] = []
	for i in range(33):
		crest.append(Transform3D(Basis(Vector3.RIGHT,0.05*sin(float(i))),Vector3(0,4.76,-0.83+0.212*i)))
	var glaze := clay.duplicate() as StandardMaterial3D
	glaze.albedo_color = Color("#3e5368")
	glaze.vertex_color_use_as_albedo = true
	glaze.roughness = 0.68
	_batch("RoofTileCourses",courses,glaze,_beam_mesh,true)
	_batch("GableTrim",edges,clay,_beam_mesh)
	_batch("CappedRidge",crest,glaze,ridge_cap,true)

func _mount_veranda(timber: StandardMaterial3D, clay: StandardMaterial3D, paper: StandardMaterial3D) -> void:
	var veranda: Array[Transform3D] = []
	var awning: Array[Transform3D] = []
	var stone: Array[Transform3D] = []
	var shoji: Array[Transform3D] = []
	var light_wood := timber.duplicate() as StandardMaterial3D
	light_wood.albedo_color = Color("#a1835e")
	light_wood.uv1_triplanar = true
	light_wood.uv1_world_triplanar = true
	light_wood.uv1_scale = Vector3(0.71,0.71,0.71)
	# Roofed timber porch is entirely behind the gate and lane endpoint.
	for i in range(13):
		var x := -2.00+float(i)*0.335
		veranda.append(_shape(Vector3(x,0.28,-0.81),Vector3(0.31,0.12,1.13)))
	for side: float in [-1.0,1.0]:
		var x := side*2.10
		veranda.append(_shape(Vector3(x,1.48,-1.26),Vector3(0.16,2.21,0.17)))
		veranda.append(_shape(Vector3(x*0.88,2.31,-1.26),Vector3(0.13,0.55,0.14),side*-0.64))
		stone.append(_shape(Vector3(x,0.13,-1.26),Vector3(0.29,0.27,0.29)))
		# Window boxes and the dark dado break up the once-blank side elevations.
		shoji.append(_shape(Vector3(side*4.168,1.65,1.05),Vector3(0.08,0.84,1.30)))
		for j in range(5):
			veranda.append(_shape(Vector3(side*4.22,1.65,0.41+0.32*j),Vector3(0.07,0.90,0.055)))
		for y: float in [1.22,1.66,2.08]:
			veranda.append(_shape(Vector3(side*4.23,y,1.05),Vector3(0.09,0.058,1.39)))
		veranda.append(_shape(Vector3(side*4.186,0.41,2.6),Vector3(0.09,0.47,5.76)))
	for i in range(3):
		stone.append(_shape(Vector3(0,0.065+0.047*i,-1.87+0.255*i),Vector3(2.12-0.082*i,0.13+0.094*i,0.26)))
	veranda.append(_shape(Vector3(0,2.60,-1.28),Vector3(4.52,0.16,0.15)))
	awning.append(Transform3D(Basis(Vector3.RIGHT,-0.12).scaled_local(Vector3(4.55,0.16,1.35)),Vector3(0,2.76,-0.92)))
	awning.append(_shape(Vector3(0,2.66,-1.58),Vector3(4.63,0.14,0.13)))
	_batch("FrontVeranda",veranda,light_wood,_beam_mesh)
	_batch("VerandaAwning",awning,clay,_beam_mesh)
	_batch("VerandaSteps",stone,Stone,_beam_mesh)
	_batch("SideShoji",shoji,paper,_beam_mesh)

func _shape(at: Vector3,size: Vector3,roll := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK,roll).scaled_local(size),at)

func _batch(label: String, parts: Array[Transform3D], surface: Material, mesh: Mesh, vary := false) -> void:
	var instances := MultiMesh.new()
	instances.mesh = mesh
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.use_colors = vary
	instances.instance_count = parts.size()
	for i in range(parts.size()):
		instances.set_instance_transform(i,parts[i])
		if vary:
			var tint := 0.84+0.16*sin(float(i)*2.39)*sin(float(i)*2.39)
			instances.set_instance_color(i,Color(tint,tint,tint))
	var node := MultiMeshInstance3D.new()
	node.name = label
	node.multimesh = instances
	node.material_override = surface
	add_child(node)

func _mount_gate(clay: StandardMaterial3D) -> void:
	var objective := get_node("../RyokanObjective")
	var stone := Stone.duplicate() as StandardMaterial3D
	stone.albedo_color = Color("#8b8274")
	stone.roughness = 0.91
	stone.uv1_scale = Vector3(0.64,0.64,0.64)
	var red := Timber.duplicate() as StandardMaterial3D
	red.albedo_color = Color("#964739")
	red.roughness = 0.77
	red.uv1_triplanar = true
	red.uv1_world_triplanar = true
	red.uv1_scale = Vector3(0.69,0.69,0.69)
	var trim: Array[Transform3D] = []
	var footings: Array[Transform3D] = []
	var screens: Array[Transform3D] = []
	for id in ["WestScreen","EastScreen"]:
		var panel := objective.get_node(id) as MeshInstance3D
		panel.material_override = stone
		var at := panel.position
		for i in range(9):
			trim.append(_shape(Vector3(at.x-1.13+0.282*i,1.139,at.z),Vector3(0.263,0.128,0.68)))
		screens.append(_shape(Vector3(at.x,0.17,at.z),Vector3(2.45,0.32,0.55)))
	for id in ["GateLeft","GateRight","GateHeader"]:
		var beam := objective.get_node(id) as MeshInstance3D
		beam.material_override = red
		if id != "GateHeader":
			footings.append(_shape(Vector3(beam.position.x,0.18,beam.position.z),Vector3(0.59,0.34,0.58)))
			trim.append(_shape(Vector3(beam.position.x,0.41,beam.position.z),Vector3(0.51,0.11,0.55)))
	var roof := objective.get_node("GateRoof") as MeshInstance3D
	for i in range(25):
		var x := -2.86+0.24*i
		trim.append(_shape(Vector3(x,roof.position.y+0.147,roof.position.z),Vector3(0.12,0.10,1.24)))
	_batch("GateCeramicTrim",trim,clay,_beam_mesh)
	footings.append_array(screens)
	_batch("GateStoneFootings",footings,stone,_beam_mesh)
