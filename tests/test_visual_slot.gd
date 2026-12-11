extends SceneTree
const Slot = preload("res://scripts/visual_slot.gd")
var errors := 0

func expect(value: bool, what: String) -> void:
	if not value:
		errors += 1
		printerr(what)

func _initialize() -> void:
	var owner := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	owner.add_child(collider)
	var slot := Slot.new()
	owner.add_child(slot)
	var real_mesh := BoxMesh.new()
	var first := slot.update_mesh(&"tower_ballistic_01", Slot.Kind.TOWER, real_mesh, true)
	expect(first != null and first.mesh == real_mesh, "valid visual did not mount")
	var missing := slot.update_mesh(&"tower_ballistic_01", Slot.Kind.TOWER, null, false)
	expect(missing != null and slot.using_fallback, "missing mesh does not show fallback")
	expect(missing != first and slot.get_child_count() == 1, "stale presentation children remain")
	var miss_clip := slot.update_mesh(&"infected_woman_01", Slot.Kind.INFECTED, real_mesh, false)
	expect(miss_clip.mesh is CapsuleMesh and slot.using_fallback, "missing clip did not show the infected fallback")
	expect(slot.requested_visual_id == &"infected_woman_01", "fallback rewrote requested visual")
	expect(owner.get_child_count() == 2 and owner.get_child(0) == collider and collider.shape is BoxShape3D, "fallback altered gameplay collision")
	expect(slot.find_children("*", "CollisionObject3D", true, false).is_empty(), "visual slot created collision")
	owner.free()
	if errors == 0:
		print("A06 PASS: mesh/clip fallbacks keep caller IDs and collision apart.")
	quit(int(errors > 0))
