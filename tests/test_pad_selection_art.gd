extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var defense := scene.get_node("FirstDefense")
	var camera := root.get_camera_3d()
	var first := scene.get_node("NorthLane/Pads/NorthWestRear") as MeshInstance3D
	var second := scene.get_node("NorthLane/Pads/NorthEastRear") as MeshInstance3D
	var halo := scene.find_child("SelectedHalo",true,false) as MeshInstance3D
	if halo == null or halo.visible:
		printerr("Selection art should exist but stay hidden until a pad is selected.")
		quit(1)
		return
	for pad in [first,second]:
		if not defense.pick_pad(camera.unproject_position(pad.global_position)) or not halo.is_visible_in_tree() or halo.get_parent()!=pad or defense.credits()!=150:
			printerr("A selected pad must have visible feedback without spending credits.")
			quit(1)
			return
	var plain := (halo.material_override as StandardMaterial3D).albedo_color
	if not defense.preview_purchase() or (halo.material_override as StandardMaterial3D).albedo_color == plain or defense.credits()!=150:
		printerr("The pending purchase should visibly change the selected pad without charging.")
		quit(1)
		return
	defense.cancel_purchase()
	var cinema := scene.get_node("BattlefieldCinema")
	cinema._show_shot(0)
	if halo.visible:
		printerr("Selection halo leaked into Cinema.")
		quit(1)
		return
	cinema.restore_tactical()
	if not halo.visible or not defense.deploy() or halo.visible:
		printerr("Selection halo must return in prep and hide during combat.")
		quit(1)
		return
	print("PAD ART PASS: selected and pending states are visible, and no purchase semantics changed.")
	quit()
