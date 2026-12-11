extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var game := world.get_node("FirstDefense")
	var run := world.get_node("RunController") as Run
	run.set_physics_process(false)
	var actions := world.get_node("DefenseControls/Bar/Row/Actions")
	var start := actions.get_node("Deploy") as Button
	var back := actions.get_node_or_null("BackToBuild") as Button
	start.pressed.emit()
	if run.phase != Run.Phase.PREP or back == null or not back.visible or not start.text.contains("undefended"):
		printerr("An empty defense must warn before starting.")
		quit(1)
		return
	back.pressed.emit()
	if run.phase != Run.Phase.PREP or back.visible or game.credits()!=150:
		printerr("Returning to build should not spend or start a wave.")
		quit(1)
		return
	start.pressed.emit()
	start.pressed.emit()
	if run.phase != Run.Phase.DEFENDING or back.visible:
		printerr("An intentional undefended start did not work.")
		quit(1)
		return
	print("UNDEFENDED PASS: first tap warns, back stays in prep, explicit confirmation launches.")
	quit()
