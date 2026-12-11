extends Node3D
## Mesh-only presentation slot; never owns the actor, collider, targeting or save data.
enum Kind { TOWER, INFECTED, STRUCTURE }

var _requested: StringName
var requested_visual_id: StringName:
	get:
		return _requested
var _fallback: bool
var using_fallback: bool:
	get:
		return _fallback
var _view: MeshInstance3D


func update_mesh(visual_id: StringName, kind: Kind, vetted_mesh: Mesh, required_clips_available: bool, appearance: Material = null) -> MeshInstance3D:
	_requested = visual_id
	if is_instance_valid(_view):
		remove_child(_view)
		_view.queue_free()
	_view = MeshInstance3D.new()
	_view.name = "Display"
	add_child(_view)
	_fallback = vetted_mesh == null or not required_clips_available
	if not _fallback:
		_view.mesh = vetted_mesh
		_view.material_override = appearance
		return _view
	var fallback_material := StandardMaterial3D.new()
	fallback_material.roughness = 0.88
	match kind:
		Kind.TOWER:
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.34
			mesh.bottom_radius = 0.52
			mesh.height = 1.15
			mesh.radial_segments = 8
			_view.mesh = mesh
			_view.position.y = mesh.height * 0.5
			fallback_material.albedo_color = Color("#be9c62")
		Kind.INFECTED:
			var mesh := CapsuleMesh.new()
			mesh.radius = 0.27
			mesh.height = 1.62
			mesh.radial_segments = 8
			mesh.rings = 3
			_view.mesh = mesh
			_view.position.y = mesh.height * 0.5
			fallback_material.albedo_color = Color("#a65b49")
		_:
			var mesh := BoxMesh.new()
			mesh.size = Vector3(1.6, 1.2, 1.3)
			_view.mesh = mesh
			_view.position.y = mesh.size.y * 0.5
			fallback_material.albedo_color = Color("#607990")
	_view.material_override = fallback_material
	return _view
