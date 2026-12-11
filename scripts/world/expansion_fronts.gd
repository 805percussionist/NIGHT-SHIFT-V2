extends Node3D
## Native 3D road blockout: mirrored approaches meet the starter road at the gate.
const Sign := preload("res://scripts/world/ingress_marker.gd")
var routes: Dictionary[StringName, Path3D] = {}
var pads: Node3D

func _ready() -> void:
	pads = Node3D.new()
	pads.name = "Pads"
	add_child(pads)
	var paving := StandardMaterial3D.new()
	paving.albedo_color = Color("#726354")
	paving.roughness = 0.93
	var cast_stone := StandardMaterial3D.new()
	cast_stone.albedo_color = Color("#4c738b")
	for side in [-1.0,1.0]:
		var east: bool = side > 0.0
		var id: StringName = &"east" if east else &"west"
		var title := "East" if east else "West"
		var points := PackedVector3Array([Vector3(side*23,0,-65),Vector3(side*23,0,-36),Vector3(side*22,0,-25),
			Vector3(side*20,0,-15),Vector3(0,0,-15),Vector3(0,0,-3)])
		var route := Path3D.new()
		route.name = title+"Route"
		route.curve = Curve3D.new()
		for point in points:
			route.curve.add_point(point)
		add_child(route)
		var sign_node := Sign.new()
		sign_node.name = "Ingress"
		sign_node.entry_name = title.to_upper()+" ENTRY"
		sign_node.label_pixel_size = 0.030
		route.add_child(sign_node)
		routes[id] = route
		for i in range(points.size()-2):
			_road(points[i],points[i+1],paving)
			if i > 0:
				_join(points[i],paving)
		var pad := MeshInstance3D.new()
		pad.name = title+"Flank"
		var shape := BoxMesh.new()
		shape.size = Vector3(2.4,0.24,2.4)
		pad.mesh = shape
		pad.material_override = cast_stone
		pad.position = Vector3(side*24.9,0.1,-17)
		pads.add_child(pad)
	hide()

func _road(a: Vector3, b: Vector3, surface: Material) -> void:
	var piece := MeshInstance3D.new()
	var road := BoxMesh.new()
	road.size = Vector3(4.0,0.04,a.distance_to(b)+0.40)
	piece.mesh = road
	piece.material_override = surface
	piece.position = (a+b)*0.5 + Vector3.DOWN*0.025
	piece.rotation.y = atan2(b.x-a.x,b.z-a.z)
	add_child(piece)

func set_cinematic(active: bool) -> void:
	for route in routes.values():
		route.get_node("Ingress").set_cinematic(active)


func _join(at: Vector3, surface: Material) -> void:
	var joint := MeshInstance3D.new()
	var profile := CylinderMesh.new()
	profile.top_radius = 2.0
	profile.bottom_radius = 2.0
	profile.height = 0.04
	profile.radial_segments = 16
	joint.mesh = profile
	joint.material_override = surface
	joint.position = at + Vector3.DOWN * 0.024
	add_child(joint)
