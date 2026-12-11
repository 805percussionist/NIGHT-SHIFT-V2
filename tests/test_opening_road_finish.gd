extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var trim := scene.get_node_or_null("OpeningRoadFinish")
	if trim == null:
		printerr("Main scene has no opening road finish.")
		quit(1)
		return
	var road := scene.get_node("NorthLane/Road") as MeshInstance3D
	var wet := road.get_active_material(0) as StandardMaterial3D
	if wet == null or wet.albedo_texture == null or wet.roughness >= 0.60:
		printerr("Road needs a textured damp finish.")
		quit(1)
		return
	var curbs := trim.get_node("DressedStone") as MultiMeshInstance3D
	if curbs.multimesh.instance_count < 40:
		printerr("The approach should have a properly dressed curb on both sides.")
		quit(1)
		return
	for i in range(curbs.multimesh.instance_count):
		var tile: Transform3D = trim.curb_pose(i)
		var x := absf(tile.origin.x)
		if x-tile.basis.x.length()*0.5 < 2.0 or x+tile.basis.x.length()*0.5 > 3.1:
			printerr("Curb encroaches onto combat paving or a build pad.")
			quit(1)
			return
	var sky := scene.get_node("SolarSky")
	sky.apply_hour(10.0)
	var lamps := trim.find_children("*","OmniLight3D",true,false)
	if lamps.size() != 2:
		printerr("Use exactly two gate lights.")
		quit(1)
		return
	for lamp: OmniLight3D in lamps:
		if lamp.shadow_enabled or lamp.light_energy > 0.03:
			printerr("Daylight should not spend energy on extra shadows or gate illumination.")
			quit(1)
			return
	sky.apply_hour(18.2)
	for lamp: OmniLight3D in lamps:
		if lamp.light_energy < 0.2 or lamp.omni_range > 5.0:
			printerr("Dusk gate light is missing or spills into combat space.")
			quit(1)
			return
	var pads := scene.get_node("NorthLane/Pads")
	for pad: MeshInstance3D in pads.get_children():
		if not scene.get_node("FirstDefense").pick_pad(root.get_camera_3d().unproject_position(pad.global_position)):
			printerr("Road dressing interfered with selecting a pad.")
			quit(1)
			return
	if not trim.find_children("*","CollisionObject3D",true,false).is_empty():
		printerr("Art nodes must not add combat collision.")
		quit(1)
		return
	print("OPENING FINISH PASS: textured damp paving, clear pads and lanes, bounded dusk lights.")
	quit()
