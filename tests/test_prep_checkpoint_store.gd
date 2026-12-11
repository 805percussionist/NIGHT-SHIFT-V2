extends SceneTree
func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var type := load("res://scripts/world/prep_checkpoint_store.gd") as Script
	if type == null:
		quit(1)
		return
	var path := "user://v2-checkpoint-store-%d.json" % OS.get_process_id()
	var db = type.new(path)
	var initial := {"version":1,"wave":4,"credits":103,"gate":61,"spent":25,"repaired":20,"towers":[{"pad":"EastFlank","role":"precision","tier":2}]}
	var next := initial.duplicate(true)
	next.credits=138
	next.wave=5
	var invalid := next.duplicate(true)
	invalid.gate=0
	var ok: bool = db.read().is_empty() and db.write(initial) and db.write(next) and not db.write(invalid) and db.read().credits==138
	invalid = next.duplicate(true)
	invalid.towers.append(invalid.towers[0])
	ok = ok and not db.write(invalid)
	invalid = next.duplicate(true)
	invalid.wave=2
	ok = ok and not db.write(invalid)
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string('{"version":90}')
	file.close()
	ok = ok and db.read().credits==103 and db.read().gate==61 and db.read().towers[0].tier==2
	ok = ok and not db.write(next) and FileAccess.get_file_as_string(path)=='{"version":90}'
	for suffix in ["",".bak",".stage",".bak.stage"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	if ok:
		print("CHECKPOINT STORE PASS: validate schema, hurt gate retained, safe backup and no defeat write.")
	else:
		printerr("checkpoint validation or recovery failed")
	quit(int(not ok))
