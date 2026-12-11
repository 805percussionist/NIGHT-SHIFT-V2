extends Node3D
class_name NightShiftReuseVillageGeometry
@export var art: NightShiftReuseVillageArt
var materials: Dictionary = {}
func _material(kind: String) -> Material:
	if not materials.has(kind):
		if is_instance_valid(art):
			materials[kind] = art.material_for(kind)
		else:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("#514039") if kind == "wood" else Color("#535A56")
			materials[kind] = mat
	return materials[kind]
func box(parent: Node3D, at: Vector3, dimensions: Vector3, kind: String, angle: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(kind)
	parent.add_child(node)
	node.position = at
	node.rotation = angle
	return node
func house(at: Vector3, width: float = 6.0, depth: float = 5.0) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	box(root, Vector3(0,0.2,0), Vector3(width+0.3,0.4,depth+0.3),"stone")
	box(root, Vector3(0,1.65,0), Vector3(width,2.5,depth),"plaster")
	for x in [-width/2.0+0.12, 0.0, width/2.0-0.12]:
		for z in [-depth/2.0, depth/2.0]:
			box(root, Vector3(x,1.65,z),Vector3(0.18,2.5,0.18),"wood")
	for z in [-depth/2.0,depth/2.0]:
		for y in [0.55,2.8]:
			box(root,Vector3(0,y,z),Vector3(width,0.18,0.18),"wood")
	var slope := deg_to_rad(30.0)
	var half_span := depth/2.0+0.45
	var roof_length := half_span/cos(slope)
	for side in [-1.0,1.0]:
		box(root,Vector3(0,3.0+half_span*tan(slope)/2.0,side*half_span/2.0),Vector3(width+0.9,0.18,roof_length),"roof",Vector3(side*slope,0,0))
		for i in range(1,5):
			var z: float = side*half_span*float(i)/5.0
			box(root,Vector3(0,3.12+(half_span-absf(z))*tan(slope),z),Vector3(width+0.95,0.09,0.11),"roof")
	box(root,Vector3(0,3.13+half_span*tan(slope),0),Vector3(width+1.0,0.18,0.22),"roof")
	box(root,Vector3(0,1.35,depth/2.0+0.04),Vector3(1.1,1.9,0.12),"wood")
	for x in [-width*0.3,width*0.3]:
		box(root,Vector3(x,1.85,depth/2.0+0.06),Vector3(0.95,0.85,0.12),"wood")
		for i in range(3):
			box(root,Vector3(x-0.3+i*0.3,1.85,depth/2.0+0.14),Vector3(0.07,0.8,0.07),"steel")
	return root
func barricade(at: Vector3, yaw: float = 0.0) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	root.rotation.y = yaw
	for x in [-1.1,1.1]:
		box(root,Vector3(x,0.8,0),Vector3(0.18,1.6,0.22),"wood")
	for y in [0.35,0.75,1.15]:
		box(root,Vector3(0,y,0),Vector3(2.6,0.22,0.15),"wood")
	for i in range(9):
		box(root,Vector3(-1.2+i*0.3,1.45,0),Vector3(0.035,0.45,0.035),"steel",Vector3(0,0,0.65))
	return root
func clutter(at: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.position = at
	for i in range(3):
		box(root,Vector3(i*0.65,0.28,0),Vector3(0.58,0.56,0.58),"wood")
		for y in [0.12,0.44]:
			box(root,Vector3(i*0.65,y,0.3),Vector3(0.6,0.08,0.04),"steel")
	return root
