extends Node3D
class_name NightShiftReuseUpgradeVisuals
signal visual_missing(trait_id: String, reason: String)
signal visual_changed(trait_id: String, tier: int)
@export var socket_root: Node3D
var definitions: Dictionary = {}
var equipped: Dictionary = {}
func register_trait(id: String, socket: NodePath, models: Array[PackedScene], physical: bool = true) -> void:
	definitions[id] = {"socket":socket,"models":models,"physical":physical}
func apply_trait(id: String, tier: int) -> bool:
	if not definitions.has(id):
		visual_missing.emit(id,"Unregistered trait")
		return false
	var entry: Dictionary = definitions[id]
	if not entry["physical"]:
		visual_changed.emit(id,tier)
		return true
	if tier <= 0:
		_remove(id)
		visual_changed.emit(id,0)
		return true
	var root := socket_root if is_instance_valid(socket_root) else self
	var socket := root.get_node_or_null(entry["socket"]) as Node3D
	if socket == null:
		visual_missing.emit(id,"Missing attachment socket")
		return false
	var models: Array = entry["models"]
	if tier > models.size() or models[tier-1] == null:
		visual_missing.emit(id,"Missing tier model")
		return false
	var instance: Node = models[tier-1].instantiate()
	if not instance is Node3D:
		instance.free()
		visual_missing.emit(id,"Model root must be Node3D")
		return false
	_remove(id)
	socket.add_child(instance)
	(instance as Node3D).transform = Transform3D.IDENTITY
	equipped[id] = instance
	visual_changed.emit(id,tier)
	return true
func _remove(id: String) -> void:
	if equipped.has(id):
		var old: Node = equipped[id]
		if is_instance_valid(old):
			old.get_parent().remove_child(old)
			old.queue_free()
		equipped.erase(id)
func audit_assets() -> Array[String]:
	var missing: Array[String] = []
	var root := socket_root if is_instance_valid(socket_root) else self
	for id in definitions:
		var entry: Dictionary = definitions[id]
		if not entry["physical"]:
			continue
		if not root.get_node_or_null(entry["socket"]) is Node3D:
			missing.append(id+": missing socket")
		var models: Array = entry["models"]
		if models.is_empty():
			missing.append(id+": no models")
		for i in range(models.size()):
			if models[i] == null:
				missing.append(id+": missing tier "+str(i+1))
	return missing
