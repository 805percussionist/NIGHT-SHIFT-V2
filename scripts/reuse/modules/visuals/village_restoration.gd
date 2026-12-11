extends Node3D
class_name NightShiftReuseVillageRestoration
signal stage_changed(stage: int)
enum Stage { ABANDONED, RECLAIMED, FORTIFIED }
@export var geometry: NightShiftReuseVillageGeometry
@export var art: NightShiftReuseVillageArt
@export var houses: Array[Node3D] = []
@export var defense_anchors: Array[Marker3D] = []
@export var facility_anchors: Array[Marker3D] = []
@export var initial_stage: Stage = Stage.ABANDONED
var stage: int = -1
var overlay: Node3D
var lights: Array[OmniLight3D] = []
var original_transforms: Dictionary = {}
func _ready() -> void:
	set_stage(initial_stage)
func set_stage(value: int) -> void:
	value = clampi(value,0,2)
	if stage == value or not is_instance_valid(geometry):
		return
	if is_instance_valid(overlay):
		remove_child(overlay)
		overlay.queue_free()
	for light in lights:
		if is_instance_valid(light):
			light.queue_free()
	lights.clear()
	overlay = Node3D.new()
	overlay.name = "RestorationVisuals"
	add_child(overlay)
	stage = value
	for i in range(houses.size()):
		var house := houses[i]
		if not is_instance_valid(house):
			continue
		_restore_house(house)
		if stage == Stage.ABANDONED:
			_damage_house(house,i)
		else:
			_reclaim_house(house,i)
	for anchor in defense_anchors:
		if is_instance_valid(anchor):
			_defense(overlay.to_local(anchor.global_position))
	if stage >= Stage.RECLAIMED:
		for i in range(facility_anchors.size()):
			if is_instance_valid(facility_anchors[i]):
				_facility(overlay.to_local(facility_anchors[i].global_position),i)
	stage_changed.emit(stage)
func _restore_house(house: Node3D) -> void:
	for child in house.get_children():
		if child is MeshInstance3D:
			var mesh := child as MeshInstance3D
			var key := mesh.get_instance_id()
			if not original_transforms.has(key):
				original_transforms[key] = [mesh.transform,mesh.visible]
			var original: Array = original_transforms[key]
			mesh.transform = original[0]
			mesh.visible = original[1]
func _damage_house(house: Node3D, index: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4400+index
	var at := overlay.to_local(house.global_position)
	for child in house.get_children():
		if child is MeshInstance3D:
			var mesh := child as MeshInstance3D
			if mesh.position.y > 3.0 and rng.randf() < 0.24:
				mesh.rotation.z += rng.randf_range(-0.18,0.18)
				mesh.position.y -= rng.randf_range(0.08,0.35)
	for i in range(8):
		var p := at+Vector3(rng.randf_range(-3,3),0.08,rng.randf_range(2.8,4.5))
		geometry.box(overlay,p,Vector3(rng.randf_range(0.2,0.8),0.12,0.25),"wood",Vector3(0,rng.randf_range(0,PI),0))
	for i in range(4):
		var p := at+Vector3(-2.5+i*1.5,0.3,3.1)
		for j in range(3):
			var blade := geometry.box(overlay,p+Vector3(j*0.07,0,0),Vector3(0.035,0.6,0.04),"earth",Vector3(0,0,(j-1)*0.35))
			var green := StandardMaterial3D.new()
			green.albedo_color = Color("#414E3B")
			blade.material_override = green
func _reclaim_house(house: Node3D, index: int) -> void:
	var at := overlay.to_local(house.global_position)
	if is_instance_valid(art):
		lights.append(art.add_lantern(house.global_position+Vector3(0,2.2,3.0)))
	if stage == Stage.FORTIFIED:
		for x in [-2.0,2.0]:
			geometry.box(overlay,at+Vector3(x,1.3,3.0),Vector3(0.12,2.6,0.15),"steel")
		geometry.box(overlay,at+Vector3(0,2.6,3.0),Vector3(4.2,0.15,0.2),"steel")
func _defense(at: Vector3) -> void:
	for x in [-1.2,1.2]:
		geometry.box(overlay,at+Vector3(x,0.7,0),Vector3(0.18,1.4,0.18),"wood")
	for y in [0.35,0.8]:
		geometry.box(overlay,at+Vector3(0,y,0),Vector3(2.6,0.22,0.18),"wood")
	if stage >= Stage.RECLAIMED:
		geometry.box(overlay,at+Vector3(0,0.5,0.2),Vector3(2.5,1.0,0.18),"steel")
	if stage == Stage.FORTIFIED:
		geometry.box(overlay,at+Vector3(0,0.3,-0.35),Vector3(2.8,0.6,0.6),"stone")
		for i in range(9):
			geometry.box(overlay,at+Vector3(-1.2+i*0.3,1.5,0),Vector3(0.04,0.55,0.04),"steel",Vector3(0,0,0.55))
func _facility(at: Vector3, index: int) -> void:
	geometry.box(overlay,at+Vector3(0,0.5,0),Vector3(2,1,1.2),"wood")
	geometry.box(overlay,at+Vector3(0,1.05,0),Vector3(2.1,0.1,1.3),"steel")
	var label := Label3D.new()
	label.text = ["WORKSHOP","MEDICAL","SUPPLY"][index%3] if stage == Stage.RECLAIMED else ["ENGINEERING","MEDICAL","DRONE CONTROL"][index%3]
	label.font_size = 32
	label.modulate = Color("#E5A34C")
	overlay.add_child(label)
	label.position = at+Vector3(0,1.5,0.7)
	if stage == Stage.FORTIFIED:
		geometry.box(overlay,at+Vector3(0,1.3,0),Vector3(0.8,0.45,0.6),"steel")
