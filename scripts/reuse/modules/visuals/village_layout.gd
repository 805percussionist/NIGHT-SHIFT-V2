extends Node3D
class_name NightShiftReuseVillageLayout
@export var geometry: NightShiftReuseVillageGeometry
@export var art: NightShiftReuseVillageArt
var built := false
func build() -> void:
	if built or not is_instance_valid(geometry):
		return
	built = true
	geometry.box(self, Vector3(0,-0.25,0), Vector3(54,0.5,64),"earth")
	geometry.box(self, Vector3(0,0.02,0), Vector3(7,0.08,58),"stone")
	for i in range(6):
		var z := -23.0 + i*8.5
		for side in [-1.0,1.0]:
			var x: float = side*(8.0+float(i%2)*1.5)
			geometry.house(Vector3(x,0,z),5.5+float(i%3)*0.5,5.5)
			if is_instance_valid(art):
				art.add_lantern(to_global(Vector3(x-side*3.2,2.1,z+2.5)))
			if i%2 == 0:
				geometry.clutter(Vector3(x-side*3.5,0,z-2.0))
	for side in [-1.0,1.0]:
		geometry.barricade(Vector3(side*2.8,0,8),0)
		geometry.barricade(Vector3(side*4.2,0,11),PI/2.0)
		geometry.box(self,Vector3(side*4.6,0.65,17),Vector3(2.8,1.3,3.0),"wood")
		_anchor("FiringPositionLeft" if side < 0 else "FiringPositionRight",Vector3(side*4.6,1.3,17))
	_anchor("SurvivorPosition",Vector3(0,0,18))
	_anchor("HordeEntrance",Vector3(0,0,-28))
	_anchor("Chokepoint",Vector3(0,0,8))
	_anchor("BattlefieldCenter",Vector3(0,0,0))
	_anchor("RooftopCamera",Vector3(-12,8,12))
func _anchor(label: String, at: Vector3) -> void:
	var marker := Marker3D.new()
	marker.name = label
	add_child(marker)
	marker.position = at
