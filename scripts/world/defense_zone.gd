extends Node3D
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
func road(a: Vector3,b: Vector3) -> void:
	var mesh := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(LANE_WIDTH,0.08,a.distance_to(b))
	mesh.mesh = slab
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#59574e")
	mat.roughness = 0.92
	mesh.material_override = mat
	add_child(mesh)
	mesh.position = (a+b)*0.5 + Vector3.UP*0.04
	mesh.look_at(b+Vector3.UP*0.04,Vector3.UP)
