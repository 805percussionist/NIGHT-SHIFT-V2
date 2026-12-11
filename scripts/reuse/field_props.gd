extends Node3D
class_name NightShiftReuseFieldProps
func part(root: Node3D, mesh: Mesh, at: Vector3, color: Color, rotation_deg := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.86
	n.material_override = m
	root.add_child(n)
	n.position = at
	n.rotation_degrees = rotation_deg
	return n
func box(root: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(root,mesh,at,color)
func cylinder(root: Node3D, at: Vector3, radius: float, height: float, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	return part(root,mesh,at,color,rot)
func create(kind: String, at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = kind
	add_child(root)
	root.position = at
	var steel := Color("#343b40")
	var wood := Color("#69513a")
	var canvas := Color("#82765a")
	match kind:
		"sandbags":
			for y in range(3):
				for x in range(4):
					var mesh := CapsuleMesh.new()
					mesh.radius = 0.18
					mesh.height = 0.75
					part(root,mesh,Vector3(x*0.65-1.0+(y%2)*0.16,0.18+y*0.28,0),canvas,Vector3(0,0,90))
		"crate","medical":
			box(root,Vector3(0,0.35,0),Vector3(0.9,0.7,0.65),wood if kind=="crate" else Color("#c2bdb0"))
			for x in [-0.35,0.35]:
				box(root,Vector3(x,0.36,0.34),Vector3(0.08,0.7,0.04),steel)
			if kind=="medical":
				box(root,Vector3(0,0.37,0.37),Vector3(0.09,0.3,0.02),Color("#872c35"))
				box(root,Vector3(0,0.37,0.38),Vector3(0.3,0.09,0.02),Color("#872c35"))
		"wire":
			for x in [-1.4,1.4]:
				box(root,Vector3(x,0.7,0),Vector3(0.1,1.4,0.1),steel)
			for i in range(12):
				var mesh := TorusMesh.new()
				mesh.inner_radius = 0.32
				mesh.outer_radius = 0.35
				mesh.rings = 12
				mesh.ring_segments = 8
				part(root,mesh,Vector3(-1.3+i*0.23,0.65,0),steel,Vector3(0,0,90))
		"turret":
			cylinder(root,Vector3(0,0.15,0),0.48,0.3,steel)
			cylinder(root,Vector3(0,0.55,0),0.16,0.8,steel)
			var pivot := Node3D.new()
			pivot.name = "YawPivot"
			root.add_child(pivot)
			pivot.position.y = 1.0
			box(pivot,Vector3.ZERO,Vector3(0.5,0.35,0.55),steel)
			cylinder(pivot,Vector3(0,0,-0.65),0.06,0.95,steel,Vector3(90,0,0))
		"vehicle":
			box(root,Vector3(0,0.65,0),Vector3(1.7,0.65,3.8),Color("#535b55"))
			box(root,Vector3(0,1.15,0.25),Vector3(1.45,0.65,1.8),steel)
			for x in [-0.85,0.85]:
				for z in [-1.2,1.2]:
					cylinder(root,Vector3(x,0.35,z),0.36,0.23,Color("#202020"),Vector3(0,0,90))
		"tree":
			cylinder(root,Vector3(0,1.5,0),0.17,3.0,wood)
			for i in range(3):
				var mesh := CylinderMesh.new()
				mesh.top_radius = 0.0
				mesh.bottom_radius = 1.15-i*0.22
				mesh.height = 1.7
				mesh.radial_segments = 9
				part(root,mesh,Vector3(0,2.1+i*0.8,0),Color("#414e3b"))
		"debris":
			for i in range(6):
				var n := box(root,Vector3(sin(i*2.4)*0.6,0.08,cos(i*2.4)*0.6),Vector3(0.6,0.12,0.17),wood)
				n.rotation.y = i*1.7
	return root
