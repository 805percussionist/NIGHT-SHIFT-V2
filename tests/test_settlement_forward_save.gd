extends SceneTree

const State := preload("res://scripts/world/settlement_state.gd")

func _initialize() -> void:
	var path := "user://future_settlement_%d.json" % OS.get_process_id()
	var setup := State.new()
	setup.open(path)
	setup.build("lanterns")
	setup.record_clear(4)
	var future := '{"format":2,"highest":40,"projects":["upstream"]}'
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(future)
	file.close()
	var restored := State.new()
	restored.open(path)
	var ok := restored.owns("lanterns") and not restored.record_clear(5)
	ok = not restored.build("stoop") and ok
	ok = FileAccess.get_file_as_string(path) == future and ok
	for suffix in ["", ".bak", ".stage", ".bak.stage"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))
	if not ok:
		printerr("A newer village save was not protected from older game writes.")
	else:
		print("SETTLEMENT DOWNGRADE PASS: newer primary preserved, known backup remains readable.")
	quit(0 if ok else 1)
