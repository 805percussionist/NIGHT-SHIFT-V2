extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var ryokan := scene.get_node("RyokanObjective")
	var details := scene.get_node("RyokanDetail")
	var tiles := details.get_node_or_null("RoofTileCourses") as MultiMeshInstance3D
	var veranda := details.get_node_or_null("FrontVeranda") as MultiMeshInstance3D
	if tiles == null or tiles.multimesh.instance_count < 50 or veranda == null or veranda.multimesh.instance_count < 12:
		printerr("Visible roof courses and front veranda must load in the main scene.")
		quit(1)
		return
	if not details.find_children("*","CollisionObject3D",true,false).is_empty():
		printerr("Ryokan dressing introduced new gameplay colliders.")
		quit(1)
		return
	var home := ryokan.get_node("ProtectedHome") as MeshInstance3D
	var route := scene.get_node("NorthLane/NorthRoute") as Path3D
	if not home.position.is_equal_approx(Vector3(0,1.45,2.6)) or not is_equal_approx(route.curve.get_baked_length(),29.0):
		printerr("The original objective or 29-meter route moved.")
		quit(1)
		return
	for prop in ["Residence","Machiya","RamenShop"]:
		if scene.get_node("VillageLandmarks/"+prop).visible:
			printerr("An unearned building was shown at launch.")
			quit(1)
			return
	print("RYOKAN PASS: roof and veranda load without moving the objective or unlocking buildings.")
	quit()
