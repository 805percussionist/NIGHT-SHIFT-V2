extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Store := preload("res://scripts/world/prep_checkpoint_store.gd")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var checkpoint := scene.get_node_or_null("RunCheckpoint")
	if checkpoint==null:
		printerr("no mounted checkpoint autosave")
		quit(1)
		return
	var name := "user://v2-autosave-%d.json" % OS.get_process_id()
	checkpoint.activate(name)
	var disk := Store.new(name)
	var game := scene.get_node("FirstDefense")
	var director := scene.get_node("EncounterDirector")
	var run := scene.get_node("RunController") as Run
	run.set_physics_process(false)
	var scout: Dictionary[StringName,int] = {&"walker":1}
	if not director.deploy(2,scout,1,1):
		quit(1)
		return
	settle(run)
	var cleared := disk.read()
	if run.phase!=Run.Phase.REPORT or cleared.is_empty() or cleared.wave!=2 or cleared.gate!=80 or cleared.credits!=185:
		printerr("a genuine clear didn't produce correct next preparation")
		quit(1)
		return
	game.next_wave()
	var pad := scene.get_node("NorthLane/Pads/NorthWestForward") as Node3D
	game.pick_pad(root.get_camera_3d().unproject_position(pad.global_position))
	game.preview_purchase()
	game.confirm_purchase()
	var prep := disk.read()
	if prep.credits!=125 or prep.towers.size()!=1 or prep.gate!=80:
		printerr("confirmed purchase did not reach the saved preparation")
		quit(1)
		return
	var pressure: Dictionary[StringName,int] = {&"brute":26}
	if not director.deploy(3,pressure,24,1):
		quit(1)
		return
	settle(run)
	if run.phase!=Run.Phase.DEFEAT or disk.read()!=prep:
		printerr("defeat replaced the last good checkpoint or did not finish")
		quit(1)
		return
	scene.free()
	scene = Boot.instantiate()
	root.add_child(scene)
	checkpoint = scene.get_node("RunCheckpoint")
	checkpoint.activate(name)
	if not checkpoint.continue_saved() or scene.get_node("FirstDefense").checkpoint_snapshot()!=prep:
		printerr("new scene did not restore the exact prior preparation")
		quit(1)
		return
	for suffix in ["",".bak",".stage",".bak.stage"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(name+suffix))
	print("CHECKPOINT AUTOSAVE PASS: earned payout and bought tower saved, defeat writes nothing, next session resumes exact prep.")
	quit()

func settle(run: Run) -> void:
	for _i in range(2200):
		if run.phase!=Run.Phase.DEFENDING:
			return
		run.advance_seconds(0.05)
