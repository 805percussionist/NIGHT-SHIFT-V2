extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController") as Run
	run.set_physics_process(false)
	run._wave = 2
	run._phase = Run.Phase.REPORT
	run.begin_next_preparation()
	var defense := scene.get_node("FirstDefense")
	var plan: Dictionary = defense.wave_forecast()
	var signs: Array[Label3D] = [
		scene.get_node("NorthLane/NorthRoute/Ingress/EntryLabel"),
		scene.get_node("ExpansionFronts/EastRoute/Ingress/EntryLabel"),
		scene.get_node("ExpansionFronts/WestRoute/Ingress/EntryLabel")
	]
	var names: Array[StringName] = [&"north",&"east",&"west"]
	for i in range(3):
		if not signs[i].is_visible_in_tree() or not signs[i].text.contains("%d inbound" % plan.front_totals[names[i]]):
			printerr("front prep sign did not show the true planned count")
			quit(1)
			return
	var live: Dictionary = {}
	scene.get_node("EncounterDirector").actor_spawned.connect(func(_wave:int,_id:int,_role:StringName,lane:StringName,_entry:Vector3)->void:
		live[lane] = live.get(lane,0)+1)
	defense.deploy()
	for _i in range(650):
		if live.values().reduce(func(a,b):return a+b,0)==plan.total:
			break
		run.advance_seconds(0.05)
	if live!=plan.front_totals or signs[0].text.contains("inbound"):
		printerr("preview counts differed from actual spawns or stayed up mid-defense")
		quit(1)
		return
	print("FRONT SIGNS PASS: all projected counts match actual native spawn distribution.")
	quit()
