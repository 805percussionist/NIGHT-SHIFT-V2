extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var rules := load("res://scripts/world/tower_targeting.gd") as Script
	if rules == null:
		quit(1)
		return
	var opening := Boot.instantiate()
	root.add_child(opening)
	await physics_frame
	await process_frame
	var space := root.world_3d.direct_space_state
	var from := Vector3(0,0,-8)
	var ok: bool = rules.reachable(space,from,Vector3(0,0,-2),9.0)
	ok = ok and not rules.reachable(space,from,Vector3(0,0,-20),9.0)
	var post := opening.get_node("RyokanObjective/GateLeft") as Node3D
	var x := post.global_position.x
	ok = ok and not rules.reachable(space,Vector3(x,0,-6),Vector3(x,0,0),9.0)
	ok = ok and rules.prefers(2.0,9,8.0,1) and rules.prefers(3.0,1,3.0,2)
	ok = ok and not rules.prefers(3.0,2,3.0,1)
	if not ok:
		printerr("range, authored gate obstruction or deterministic priority failed")
		quit(1)
		return
	print("TARGETING PASS: actual gate opening visible, gate post blocks shots, out-of-range rejected, stable threat ties.")
	quit()
