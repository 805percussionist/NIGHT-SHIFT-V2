extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
func _initialize() -> void:
	_check.call_deferred()
func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var road := scene.get_node("NorthLane/Road") as MeshInstance3D
	var surface := road.get_active_material(0) as StandardMaterial3D
	var trim := scene.get_node_or_null("RyokanDetail")
	var lens := scene.get_node("BattlefieldCinema/Lens") as Camera3D
	if lens.environment != null or lens.far < 700.0:
		printerr("Cinematic view overrides the actual daylight or clips the valley horizon.")
		quit(1)
		return
	if surface == null or surface.albedo_texture == null or trim == null or trim.get_child_count() < 10:
		printerr("Opening environment lacks real paving or the restored ryokan facade.")
		quit(1)
		return
	var path := scene.get_node("NorthLane/NorthRoute") as Path3D
	var pads := scene.get_node("NorthLane/Pads")
	if not is_equal_approx(path.curve.get_baked_length(),29.0) or pads.get_child_count()!=4:
		printerr("Art changed the original route geometry or pad count.")
		quit(1)
		return
	for pad: MeshInstance3D in pads.get_children():
		if pad.get_node_or_null("BuildInlay")==null or not scene.get_node("FirstDefense").pick_pad(root.get_camera_3d().unproject_position(pad.global_position)):
			printerr("A dressed pad cannot still be selected.")
			quit(1)
			return
	var village := scene.get_node("VillageOutskirts")
	if village.footprints.size() != 4 or village.get_child_count() != 6:
		printerr("The scene did not mount the expected village district batches.")
		quit(1)
		return
	var imported := scene.get_node("VillageLandmarks")
	if imported.footprints.size() != 13 or imported.get_child_count() != 14 or imported.get_node("VillageFootpaths").get_child_count() != 6:
		printerr("The scene did not load all thirteen approved GLB landmarks.")
		quit(1)
		return
	var built := scene.get_node("SettlementGrowth")
	if imported.get_node("Residence").visible or imported.get_node("Machiya").visible or village.visible:
		printerr("New campaign showed the later neighborhoods before earning them.")
		quit(1)
		return
	for wave in range(1,6):
		built.state.record_clear(wave)
	if not built.build("shack") or not imported.get_node("Residence").visible or imported.get_node("School").visible:
		printerr("Housing milestone did not reveal only its matching home.")
		quit(1)
		return
	var occupied: Array[Rect2] = []
	occupied.append_array(village.footprints)
	occupied.append_array(imported.footprints)
	var fronts: Dictionary = scene.get_node("ExpansionFronts").routes
	fronts = fronts.duplicate()
	fronts[&"north"] = path
	for route: Path3D in fronts.values():
		for point in route.curve.get_baked_points():
			for bounds: Rect2 in occupied:
				if bounds.grow(2.5).has_point(Vector2(point.x,point.z)):
					printerr("Village building overlaps a tower-defense approach.")
					quit(1)
					return
	print("OPENING ART PASS: actual textured road, ryokan facade, and all four original pads remain selectable.")
	quit()
