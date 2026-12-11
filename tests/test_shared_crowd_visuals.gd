extends SceneTree
const Slot := preload("res://scripts/visual_slot.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var meshes: Dictionary[int,bool] = {}
	var surfaces: Dictionary[int,bool] = {}
	var visuals := Node3D.new()
	root.add_child(visuals)
	for i in range(96):
		var slot := Slot.new()
		visuals.add_child(slot)
		slot.position.x = i*0.1
		var display := slot.update_mesh(StringName("enemy_%d"%i),Slot.Kind.INFECTED,null,false)
		meshes[display.mesh.get_instance_id()] = true
		surfaces[display.material_override.get_instance_id()] = true
		if not slot.using_fallback or slot.requested_visual_id != StringName("enemy_%d"%i) or not is_equal_approx(slot.position.x,i*0.1):
			printerr("sharing changed actor identity or transform")
			quit(1)
			return
	if meshes.size()!=1 or surfaces.size()!=1:
		printerr("crowd allocated ",meshes.size()," meshes and ",surfaces.size()," materials")
		quit(1)
		return
	print("CROWD RESOURCE PASS: one shared fallback mesh and material for 96 independent actors.")
	quit()
