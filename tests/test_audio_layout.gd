extends SceneTree

func _initialize() -> void:
	var expected := ["DayAmbience", "NightAmbience", "Combat", "Alerts", "Interface", "Music"]
	var errors := 0
	for name in expected:
		var i := AudioServer.get_bus_index(name)
		if i < 1 or AudioServer.get_bus_send(i) != &"Master":
			printerr("Missing or misrouted bus: ", name)
			errors += 1
	if errors == 0:
		var alarms := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Alerts"))
		var combat := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Combat"))
		var night := AudioServer.get_bus_volume_db(AudioServer.get_bus_index("NightAmbience"))
		if not (alarms > combat and combat > night):
			printerr("Initial bus priority must keep alerts above combat and nighttime ambience.")
			errors += 1
	if errors == 0:
		print("V01 PASS: six named buses route to Master with alert priority.")
	quit(int(errors > 0))
