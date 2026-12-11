extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var defense := scene.get_node("FirstDefense")
	var control := scene.get_node("DefenseControls")
	var button := control.get_node("Bar/Row/Actions/Confirm") as Button
	var message := control.get_node_or_null("Bar/Row/PlacementMessage") as Label
	if message == null:
		printerr("No readable placement message on the actual prep HUD.")
		quit(1)
		return
	var camera := root.get_camera_3d()
	var pads := scene.get_node("NorthLane/Pads")
	for pad_id: String in ["NorthWestRear","NorthEastRear"]:
		var pad := pads.get_node(pad_id) as MeshInstance3D
		if not defense.pick_pad(camera.unproject_position(pad.global_position)) or not defense.preview_purchase():
			printerr("Could not get a quote on the tested pad.")
			quit(1)
			return
		if not message.text.contains("Rear") or not button.text.contains("60"):
			printerr("Quote is missing the actual pad or payment amount.")
			quit(1)
			return
		var credits: int = defense.credits()
		defense.cancel_purchase()
		if defense.credits()!=credits or button.visible:
			printerr("Cancel charged or left an old confirm visible.")
			quit(1)
			return
		defense.preview_purchase()
		button.pressed.emit()
		button.pressed.emit()
		if defense.credits()!=credits-60:
			printerr("Confirm bought the tower more or less than once.")
			quit(1)
			return
	var last := pads.get_node("NorthWestForward") as MeshInstance3D
	defense.pick_pad(camera.unproject_position(last.global_position))
	defense.preview_purchase()
	if not button.disabled or not message.text.contains("30 more") or defense.credits()!=30:
		printerr("Unaffordable quote did not explain the exact credit shortfall.")
		quit(1)
		return
	print("PAD QUOTE PASS: exact pad, exact cost, shortfall and unchanged confirmation behavior.")
	quit()
