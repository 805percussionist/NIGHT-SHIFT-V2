extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
var failures := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var rules := load("res://scripts/world/tower_roles.gd") as Script
	if rules == null:
		quit(1)
		return
	var scene := Boot.instantiate()
	root.add_child(scene)
	var run := scene.get_node("RunController") as Run
	var director := scene.get_node("EncounterDirector")
	var battle := scene.get_node("FirstDefense")
	var control := scene.get_node("DefenseControls")
	run.set_physics_process(false)
	var camera := root.get_camera_3d()
	var west := scene.get_node("NorthLane/Pads/NorthWestForward") as Node3D
	var east := scene.get_node("NorthLane/Pads/NorthEastForward") as Node3D
	var picker := control.get_node("Bar/Row/Actions/Role") as OptionButton
	check(picker.item_count==3,"build picker does not have all three roles")
	check(battle.pick_pad(camera.unproject_position(west.global_position)),"missing native frost pad")
	picker.item_selected.emit(2)
	check(battle.preview_purchase() and battle.quote().role==&"frost" and battle.confirm_purchase(),"Frost purchase did not use selected role")
	check(battle.pick_pad(camera.unproject_position(east.global_position)),"missing native precision pad")
	picker.item_selected.emit(1)
	check(battle.preview_purchase() and battle.quote().role==&"precision" and battle.confirm_purchase(),"Precision purchase did not use selected role")
	check(battle.credits()==0 and battle.tower_count()==2,"role prices did not reconcile")
	check(rules.damage_against(&"precision",46,12)==46 and rules.damage_against(&"ballistic",20,12)==8,"precision does not counter armor")
	for key: StringName in [&"ballistic",&"precision",&"frost"]:
		var base: Dictionary = rules.stats(key,1)
		var maxed: Dictionary = rules.stats(key,3)
		check(maxed.damage>base.damage and maxed.radius>base.radius and maxed.cooldown<base.cooldown and maxed.chill>=base.chill,"tier penalized a base stat")
	var mix: Dictionary[StringName,int] = {&"brute":1}
	check(director.deploy(36,mix,4,1),"could not spawn live armored fixture")
	run.advance_seconds(0.05)
	var actor = battle._enemies.get(1)
	if actor == null:
		printerr("fixture has no live enemy")
		quit(1)
		return
	actor.follower.progress=12.0
	run.advance_seconds(0.05)
	check(actor.hp==25 and actor.slow_ticks>0,"expected Precision damage plus Frost chip and chill")
	check(actor.follower.progress>12.0 and actor.follower.progress<12.08,"Frost did not slow actual movement")
	check(battle._towers[&"NorthEastForward"].cooldown>battle._towers[&"NorthWestForward"].cooldown,"Precision and Frost cadence are indistinguishable")
	if failures==0:
		print("C06 PASS: three build roles, live armor penetration and slow, and no tier downgrades.")
	quit(int(failures>0))

func check(ok:bool,why:String) -> void:
	if not ok:
		failures+=1
		printerr(why)
