extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var game := scene.get_node("FirstDefense")
	var run := scene.get_node("RunController") as Run
	run.set_physics_process(false)
	var controls := scene.get_node("DefenseControls")
	var row := controls.get_node("Bar/Row")
	var recap := row.get_node_or_null("RecapActions/LastRecap") as Button
	var identity := {"version":1,"wave":1,"credits":25,"gate":100,"spent":0,"repaired":0,
		"towers":[{"pad":"NorthWestForward","role":"precision","tier":1}]}
	if recap == null or recap.visible or not game.restore_preparation(identity) or not game.deploy():
		printerr("Missing recap button or button exists before any report.")
		quit(1)
		return
	for _i in 1000:
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(Run.STEP_SECONDS)
	var message := row.get_node("PlacementMessage") as Label
	if run.phase != Run.Phase.REPORT or not message.text.contains("320 tower damage") or not message.text.contains("Wave 1 clear"):
		printerr("Wave results did not show verified in-game totals.")
		quit(1)
		return
	row.get_node("Actions/Next").pressed.emit()
	var before := game.checkpoint_snapshot() as Dictionary
	var reopen_state: bool = recap.visible and run.phase == Run.Phase.PREP and run.wave == 2
	recap.pressed.emit()
	var reopened: bool = message.text.contains("Wave 1 clear") and not row.get_node("Actions/Deploy").visible
	var same_state: bool = game.checkpoint_snapshot() == before and run.phase == Run.Phase.PREP
	controls.set_cinematic(true)
	controls.set_cinematic(false)
	var returned: bool = row.get_node("Forecast").visible and row.get_node("Actions/Deploy").visible
	if not (reopen_state and reopened and same_state and returned):
		printerr("Reopening a recap must leave phase and credits unchanged; Cinema must clear the recap view.")
		quit(1)
		return
	print("RECAP CONTROLS PASS: existing results reopen safely, prep stays idle, Cinema returns to forecast.")
	quit()
