extends SceneTree

const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var camp := world.get_node("SettlementGrowth")
	var details := world.get_node("SurvivorCampDetails")
	var cinema := world.get_node("BattlefieldCinema")
	var tact := root.get_camera_3d()
	var pose := tact.global_transform
	var row := cinema.get_node("Controls/Row")
	row.get_node("Mode").pressed.emit()
	for _i in range(5):
		row.get_node("NextAngle").pressed.emit()
	if row.get_node("NextAngle").text != "View Camp":
		printerr("Camp view is missing from the player's Cinema controls.")
		quit(1)
		return
	row.get_node("NextAngle").pressed.emit()
	var lens := root.get_camera_3d()
	var day_one: bool = not details.get_node("RainwaterShelter").visible
	var supplies := details.get_node("WaterAndSupplies") as Node3D
	var ok: bool = lens != tact and lens.is_position_in_frustum(supplies.global_position + Vector3.UP * 0.5)
	ok = ok and day_one and not details.get_node("BridgekeeperStation").visible
	ok = ok and camp.build("lanterns") and details.get_node("RainwaterShelter").visible
	for wave in range(1, 6):
		camp.state.record_clear(wave)
	ok = ok and camp.build("shack") and details.get_node("BridgekeeperStation").visible
	ok = ok and row.get_node("NextAngle").text == "View Bridgekeeper"
	row.get_node("NextAngle").pressed.emit()
	var station := details.get_node("BridgekeeperStation") as Node3D
	ok = ok and lens.is_position_in_frustum(station.global_position + Vector3.UP)
	row.get_node("Restore").pressed.emit()
	ok = ok and root.get_camera_3d() == tact and tact.global_transform.is_equal_approx(pose)
	if not ok:
		printerr("Camp views lost the parcels, launch unlocks, or exact tactical return.")
		quit(1)
		return
	print("CAMP CINEMA PASS: actual controls frame starting supplies and unlocked outpost; tactical returns unchanged.")
	quit()
