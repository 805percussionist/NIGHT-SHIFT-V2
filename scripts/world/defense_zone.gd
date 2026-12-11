extends Node3D
const TIMBER_MATERIAL = preload("res://assets/materials/timber.tres")
const PAVING_MATERIAL = preload("res://assets/materials/paving.tres")
## Provisional meter-scale layout. Keep all progression props visible during development.
const WIDTH: float = 180.0
const DEPTH: float = 220.0
const LANE_WIDTH: float = 7.0
const APPROACHES: Array[Vector3] = [Vector3(-60,0,-100),Vector3(0,0,-105),Vector3(60,0,-100)]
func _ready() -> void:
	for i in range(APPROACHES.size()):
		var entry: Vector3 = APPROACHES[i]
		var bend := Vector3(entry.x * 0.8,0,-48)
		var end := Vector3(entry.x * 0.35,0,24)
		var lane := Path3D.new()
		lane.name = "DefenseLane%d" % i
		lane.curve = Curve3D.new()
		for p in [entry,bend,end]:
			lane.curve.add_point(p)
		add_child(lane)
		road(entry,bend)
		road(bend,end)
		for j in range(4):
			var center := bend.lerp(end,float(j+1)/5.0)
			for side in [-1,1]:
				var pad := Marker3D.new()
				pad.name = "TowerPad%d_%d_%d" % [i,j,side+1]
				pad.position = center + Vector3(float(side)*8.0,0,0)
				add_child(pad)
	var refuge := Marker3D.new()
	refuge.name = "VillageDefenseAnchor"
	refuge.position = Vector3(0,0,48)
	add_child(refuge)
	_build_refuge()
	_build_courtyard()
	_build_gate()
	_build_garden()
	_build_village_details()
func road(a: Vector3,b: Vector3) -> void:
	var mesh := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(LANE_WIDTH,0.08,a.distance_to(b))
	mesh.mesh = slab
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#59574e")
	mat.roughness = 0.92
	mesh.material_override = PAVING_MATERIAL
	add_child(mesh)
	mesh.position = (a+b)*0.5 + Vector3.UP*0.04
	mesh.look_at(b+Vector3.UP*0.04,Vector3.UP)

func _build_refuge() -> void:
	var timber := Color("#45372c")
	var plaster := Color("#b6aa8e")
	var tile := Color("#333d42")
	# Keep structures behind the approach endpoints.
	for center in [Vector3(-22,0,46), Vector3(0,0,58), Vector3(22,0,46)]:
		_piece(center+Vector3.UP*0.3,Vector3(15,0.6,11),Color("#66645b"))
		_piece(center+Vector3.UP*2.5,Vector3(13,4.4,9),plaster)
		for x in [-6.2,0.0,6.2]:
			_piece(center+Vector3(x,2.5,4.6),Vector3(0.3,4.4,0.3),timber)
		_piece(center+Vector3(0,4.6,0),Vector3(15,0.45,11),timber)
		for side in [-1.0,1.0]:
			var roof := _piece(center+Vector3(0,6.0,side*2.6),Vector3(15.6,0.45,6.2),tile)
			roof.rotation.x = side*0.38
		_piece(center+Vector3(0,7.1,0),Vector3(16,0.55,0.7),tile)
		_piece(center+Vector3(0,1.9,4.6),Vector3(2.2,3.6,0.25),timber)
		for x in [-4.0,4.0]:
			_piece(center+Vector3(x,2.6,4.65),Vector3(2.6,1.7,0.18),timber)
			for bar in [-0.8,0.0,0.8]:
				_piece(center+Vector3(x+bar,2.6,4.8),Vector3(0.12,1.6,0.1),plaster)
func _piece(at: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	if tint == Color("#45372c") or tint == Color("#483b30"):
		instance.material_override = TIMBER_MATERIAL
	elif tint == Color("#777363") or tint == Color("#66645b") or tint == Color("#8b8575"):
		instance.material_override = PAVING_MATERIAL
	else:
		instance.material_override = material
	add_child(instance)
	instance.position = at
	return instance

func _build_courtyard() -> void:
	_piece(Vector3(0,0.06,45),Vector3(64,0.12,34),Color("#777363"))
	for x in [-30.0,-15.0,15.0,30.0]:
		_piece(Vector3(x,1.8,32),Vector3(0.32,3.6,0.32),Color("#483b30"))
		_piece(Vector3(x,3.3,32),Vector3(0.85,0.9,0.85),Color("#e2b57b"))
		_piece(Vector3(x,3.85,32),Vector3(1.2,0.2,1.2),Color("#343b3d"))
	for x in range(-30,31,3):
		_piece(Vector3(float(x),0.12,28),Vector3(2.5,0.24,1.1),Color("#68645a"))

func _build_gate() -> void:
	var red := Color("#783b30")
	var dark := Color("#302e2b")
	for x in [-5.0,5.0]:
		_piece(Vector3(x,3.5,34),Vector3(0.85,7.0,0.85),red)
		_piece(Vector3(x,0.45,34),Vector3(1.15,0.9,1.15),dark)
	_piece(Vector3(0,6.3,34),Vector3(12,0.55,0.8),red)
	_piece(Vector3(0,7.5,34),Vector3(14,0.65,1.25),dark)
	for side in [-1.0,1.0]:
		var cap := _piece(Vector3(side*7.0,7.8,34),Vector3(2.1,0.65,1.25),dark)
		cap.rotation.z = side*0.19
		for i in range(7):
			var x := side*(8.0+float(i)*3.4)
			_piece(Vector3(x,0.65,35),Vector3(3.2,1.3,0.7),Color("#66635a"))
			_piece(Vector3(x,1.4,35),Vector3(3.4,0.2,0.95),dark)

func _build_garden() -> void:
	for side in [-1.0,1.0]:
		var center := Vector3(side*39.0,0,48)
		_piece(center+Vector3.UP*0.18,Vector3(12,0.36,18),Color("#555846"))
		for j in range(4):
			var p := center+Vector3(0,0,float(j)*4.0-6.0)
			_piece(p+Vector3.UP*0.24,Vector3(3,0.18,2.2),Color("#8b8575"))
		for j in range(3):
			var p := center+Vector3(side*3.0,0,float(j)*6.0-6.0)
			_piece(p+Vector3.UP*2.0,Vector3(0.55,4,0.55),Color("#514034"))
			var crown := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = 2.5
			mesh.height = 3.2
			mesh.radial_segments = 12
			mesh.rings = 6
			crown.mesh = mesh
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("#9c514c")
			mat.roughness = 0.9
			crown.material_override = mat
			add_child(crown)
			crown.position = p+Vector3.UP*4.2

func _build_village_details() -> void:
	var wood := Color("#45372c")
	var roof_color := Color("#333d42")
	for center in [Vector3(-22,0,46),Vector3(0,0,58),Vector3(22,0,46)]:
		# Roof ribs and extended entry awnings.
		for i in range(13):
			for side in [-1.0,1.0]:
				var rib := _piece(center+Vector3(float(i)-6.0,6.27,side*2.6),Vector3(0.12,0.15,6.2),roof_color)
				rib.rotation.x = side*0.38
		_piece(center+Vector3(0,3.9,5.5),Vector3(5.5,0.25,2.5),roof_color)
		for x in [-2.4,2.4]:
			_piece(center+Vector3(x,1.9,6.3),Vector3(0.22,3.8,0.22),wood)
		_piece(center+Vector3(0,0.2,5.8),Vector3(5.5,0.4,2.6),Color("#66645b"))
		# Warm paper windows with horizontal lattice.
		for x in [-4.0,4.0]:
			var pane := _piece(center+Vector3(x,2.6,4.77),Vector3(2.4,1.5,0.08),Color("#d5b681"))
			var glow := StandardMaterial3D.new()
			glow.albedo_color = Color("#d5b681")
			glow.emission_enabled = true
			glow.emission = Color("#d5a46b")
			glow.emission_energy_multiplier = 0.45
			pane.material_override = glow
			_piece(center+Vector3(x,2.6,4.88),Vector3(2.5,0.09,0.1),wood)
	for x in [-30.0,-15.0,15.0,30.0]:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("#ffb66e")
		lamp.light_energy = 0.65
		lamp.omni_range = 9.0
		add_child(lamp)
		lamp.position = Vector3(x,3.4,32)
