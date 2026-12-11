extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
const Director := preload("res://scripts/world/encounter_director.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var opening := Boot.instantiate()
	root.add_child(opening)
	var run := opening.get_node("RunController") as Run
	var director := opening.get_node("EncounterDirector") as Director
	var defense := opening.get_node("FirstDefense")
	run.set_physics_process(false)
	var counts: Array[Vector2i] = []
	director.counts_changed.connect(func(inbound:int,active:int)->void: counts.append(Vector2i(inbound,active)))
	if not defense.deploy():
		quit(1)
		return
	for _tick in range(900):
		run.advance_seconds(0.05)
		if run.phase == Run.Phase.DEFEAT:
			break
	if run.phase != Run.Phase.DEFEAT or director.active_count()!=0 or director.pending_count()!=0 or counts[-1]!=Vector2i.ZERO or defense.credits()!=150:
		printerr("defeat left enemy state behind or paid a reward: ",director.active_count(),"/",director.pending_count())
		quit(1)
		return
	for _tick in range(20):
		run.advance_seconds(0.05)
	if director.resolve(1,8) or defense.credits()!=150:
		printerr("defeated run resumed or paid twice")
		quit(1)
		return
	print("DEFEAT CLEANUP PASS: terminal roster and counts cleared, no payout, stale actor callback rejected.")
	quit()
