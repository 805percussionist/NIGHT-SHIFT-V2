extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Store := preload("res://scripts/world/prep_checkpoint_store.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var path := "user://v2-choice-%d.json" % OS.get_process_id()
	var db := Store.new(path)
	var state := {"version":1,"wave":6,"credits":180,"gate":74,"spent":0,"repaired":0,"towers":[]}
	db.write(state)
	var scene := Boot.instantiate()
	root.add_child(scene)
	var chooser := scene.get_node_or_null("CheckpointChoice")
	if chooser==null:
		printerr("no safe startup checkpoint choice")
		quit(1)
		return
	scene.get_node("RunCheckpoint").activate(path)
	var overlay := chooser.get_node("Overlay") as Control
	var defense := scene.get_node("FirstDefense")
	if not overlay.visible or defense.deploy():
		printerr("the battlefield advanced before choosing Continue or New run")
		quit(1)
		return
	chooser.get_node("Overlay/Card/Rows/Continue").pressed.emit()
	if overlay.visible or defense.checkpoint_snapshot()!=state:
		printerr("Continue did not restore the displayed state")
		quit(1)
		return
	scene.free()
	scene = Boot.instantiate()
	root.add_child(scene)
	scene.get_node("RunCheckpoint").activate(path)
	chooser = scene.get_node("CheckpointChoice")
	chooser.get_node("Overlay/Card/Rows/NewRun").pressed.emit()
	if chooser.get_node("Overlay").visible or scene.get_node("RunController").wave!=1 or db.read()!=state:
		printerr("New run overwrote the last good file before a safe action")
		quit(1)
		return
	for suffix in ["",".bak",".stage",".bak.stage"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("CHECKPOINT CHOICE PASS: Continue restores, New run is explicit, and no early overwrite.")
	quit()
