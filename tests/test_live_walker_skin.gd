extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")

func _initialize() -> void:
	_check.call_deferred()

func _check() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController")
	var combat := scene.get_node("FirstDefense")
	run.set_physics_process(false)
	if not combat.deploy():
		printerr("Cannot launch the opening wave.")
		quit(1)
		return
	for i in range(106):
		run.advance_seconds(0.05)
	var route := scene.get_node("NorthLane/NorthRoute")
	var rigs := route.find_children("WalkerRig","Node3D",true,false)
	if combat.active_count() != 8 or rigs.size() != 8:
		printerr("All eight live opening walkers must have the approved rig.")
		quit(1)
		return
	for rig: Node3D in rigs:
		var player := rig.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
		if rig.get_parent().get_node_or_null("WalkerContact") == null:
			printerr("A walker has no overhead contact contrast.")
			quit(1)
			return
		var moving := (rig.get_parent() as PathFollow3D).progress > 1.0
		if not rig.is_visible_in_tree() or not moving or not player.is_playing() or not String(player.current_animation).to_lower().contains("walk"):
			printerr("A live walker is not moving and animating.")
			quit(1)
			return
	combat._spawn(3,101,&"walker",&"north",Vector3.ZERO)
	combat._spawn(3,102,&"runner",&"north",Vector3.ZERO)
	if route.find_children("WalkerRig","Node3D",true,false).size()!=8 or combat._enemies.size()!=10:
		printerr("Art budget changed total spawn count or exceeded eight rigs.")
		quit(1)
		return
	print("WALKER SKIN PASS: eight textured walking rigs; additional units keep the fallback.")
	quit()
