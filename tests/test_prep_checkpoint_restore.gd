extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var opening := Boot.instantiate()
	root.add_child(opening)
	var defense := opening.get_node("FirstDefense")
	var run := opening.get_node("RunController") as Run
	run.set_physics_process(false)
	if not defense.has_method("restore_preparation"):
		printerr("no live checkpoint hydration")
		quit(1)
		return
	var prepared := {"version":1,"wave":4,"credits":121,"gate":62,"spent":70,"repaired":10,
		"towers":[{"pad":"WestFlank","role":"frost","tier":3},{"pad":"NorthWestForward","role":"precision","tier":2}]}
	var bad := prepared.duplicate(true)
	bad.towers[0].pad="NotAPad"
	if defense.restore_preparation(bad) or defense.tower_count()!=0 or defense.credits()!=150 or not defense.restore_preparation(prepared):
		printerr("invalid save mutated live state, or valid restore was refused")
		quit(1)
		return
	var clean: Dictionary = defense.checkpoint_snapshot()
	if run.wave!=4 or defense.home_health()!=62 or defense.credits()!=121 or defense.tower_tier(&"WestFlank")!=3 or defense.tower_tier(&"NorthWestForward")!=2 or clean.credits!=prepared.credits or clean.spent!=70 or clean.repaired!=10 or not opening.get_node("ExpansionFronts").visible:
		printerr("restored native preparation differs from the checkpoint")
		quit(1)
		return
	if defense.restore_preparation(prepared) or not defense.deploy() or not defense.checkpoint_snapshot().is_empty():
		printerr("duplicate restore or active defense persisted")
		quit(1)
		return
	print("CHECKPOINT RESTORE PASS: wave, exact credits, damage, flanks and upgraded native towers resume.")
	quit()
