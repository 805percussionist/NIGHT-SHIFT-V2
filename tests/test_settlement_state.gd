extends SceneTree

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var Rules := load("res://scripts/world/settlement_state.gd") as Script
	if Rules == null:
		quit(1)
		return
	var path := "user://v2_settlement_test_%d.json" % OS.get_process_id()
	var data = Rules.new()
	data.open(path)
	var ok: bool = data.materials()==1 and data.residents()==["Innkeeper"]
	ok = ok and not data.build("shack") and data.build("lanterns")
	ok = ok and data.materials()==0 and data.residents()==["Innkeeper","Carpenter"]
	for wave in range(1,6):
		ok = ok and data.record_clear(wave)
	ok = ok and not data.record_clear(5) and not data.record_clear(1)
	ok = ok and data.build("shack") and data.residents()==["Innkeeper","Carpenter","Mender"]
	ok = ok and data.materials()==2 and data.build("stoop") and data.materials()==0
	var loaded = Rules.new()
	loaded.open(path)
	ok = ok and loaded.owns("stoop") and loaded.residents()==data.residents()
	FileAccess.open(path,FileAccess.WRITE).store_string("{corrupt")
	var recovery = Rules.new()
	recovery.open(path)
	ok = ok and recovery.owns("shack") and not recovery.owns("stoop") and recovery.materials()==2
	for suffix in ["",".bak",".stage",".bak.stage"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	if ok:
		print("SETTLEMENT PASS: staged projects, one-time recruits, unique wave rewards, persistence, and last-good recovery.")
	else:
		printerr("settlement progression or recovery mismatch")
	quit(int(not ok))
