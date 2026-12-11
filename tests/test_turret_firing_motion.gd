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
	var checkpoint := {"version":1,"wave":1,"credits":5,"gate":100,"spent":0,"repaired":0,
		"towers":[{"pad":"NorthWestForward","role":"ballistic","tier":1},
			{"pad":"NorthEastForward","role":"precision","tier":2},
			{"pad":"NorthEastRear","role":"frost","tier":3}]}
	if not game.restore_preparation(checkpoint):
		quit(1)
		return
	var heads := game.find_children("FiringHead","Node3D",true,false)
	if heads.size() != 3:
		printerr("Restored towers lack three mounted firing visuals.")
		quit(1)
		return
	var styles := {}
	var observed_shot := false
	for head in heads:
		styles[head.role] = head.get_node("Pivot/Head").mesh.get_class()
		if head.get_node("Pivot/Pulse").visible:
			quit(1)
			return
	if styles.size() != 3 or styles[&"ballistic"] == styles[&"precision"] or styles[&"frost"] == styles[&"ballistic"]:
		printerr("Roles lost their distinct turret silhouettes.")
		quit(1)
		return
	if not game.deploy():
		quit(1)
		return
	for i in 600:
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(Run.STEP_SECONDS)
		for head in heads:
			observed_shot = observed_shot or head.get_node("Pivot/Pulse").visible
	if run.phase != Run.Phase.REPORT or not observed_shot or game.killed() != 8:
		printerr("Firing feedback did not follow actual successful tower combat.")
		quit(1)
		return
	for head in heads:
		if head.get_node("Pivot/Pulse").visible or head.get_node("Pivot/Head").position != Vector3.ZERO:
			printerr("Recap retained a firing pose.")
			quit(1)
			return
	print("TOWER MOTION PASS: distinct saved tiers, real shot cues, all eight stopped, clean recap pose.")
	quit()
