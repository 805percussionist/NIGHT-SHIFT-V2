extends SceneTree
const Boot = preload("res://scenes/bootstrap.tscn")
var failures := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var rules := load("res://scripts/world/horde_rules.gd") as Script
	if rules == null:
		quit(1)
		return
	var a: Dictionary = rules.wave_plan(1)
	var b: Dictionary = rules.wave_plan(2)
	var c: Dictionary = rules.wave_plan(4)
	var stress: Dictionary = rules.wave_plan(500)
	check(a.roles == {&"walker":8} and a.spacing == 12, "opening roster or cadence changed")
	check(b.roles == {&"walker":9,&"runner":1} and b.spacing == 12,"second wave changed")
	check(c.roles.get(&"brute",0)>0 and c.roles.get(&"runner",0)>0, "later groups lack distinct enemy roles")
	check(rules.enemy_profile(&"brute").hp > rules.enemy_profile(&"walker").hp and rules.enemy_profile(&"runner").speed > rules.enemy_profile(&"walker").speed,"role profiles not differentiated")
	check(stress.total == 768 and stress.cap == 96 and stress.roles.values().reduce(func(x,y):return x+y) == stress.total, "horde budget or roster accounting")
	var opening := Boot.instantiate()
	root.add_child(opening)
	var run = opening.get_node("RunController")
	run.set_physics_process(false)
	var director = opening.get_node("EncounterDirector")
	var trace: Array[int] = []
	director.actor_spawned.connect(func(_wave:int,_id:int,_role:StringName,_lane:StringName,_at:Vector3) -> void: trace.append(run.encounter_tick))
	var pack: Dictionary[StringName,int] = {&"walker":6}
	check(director.deploy(11,pack,8,2,3,7), "mounted director rejected pack timing")
	run.advance_seconds(0.4)
	run.advance_seconds(0.4)
	check(trace.slice(0,4)==[2,4,6,13],"pack pause did not happen between thirds")
	opening.free()
	var large := Boot.instantiate()
	root.add_child(large)
	run = large.get_node("RunController")
	run.set_physics_process(false)
	director = large.get_node("EncounterDirector")
	var defense := large.get_node("FirstDefense")
	director.actor_spawned.disconnect(defense._spawn)
	run.fixed_tick.disconnect(defense._tick)
	var ids: Array[int] = []
	director.actor_spawned.connect(func(_wave:int,id:int,_role:StringName,_lane:StringName,_at:Vector3) -> void: ids.append(id))
	var stress_roles: Dictionary[StringName,int] = {}
	stress_roles.assign(stress.roles)
	check(director.deploy(81,stress_roles,96,1), "mounted director rejects a large roster")
	for _i in range(96):
		run.advance_seconds(0.05)
	check(director.active_count()==96 and director.pending_count()==672,"the live cap dropped pending actors")
	var i := 0
	while i < ids.size() and i < 800:
		check(director.resolve(1,ids[i]),"roster lost an actor")
		i += 1
		run.advance_seconds(0.05)
	check(i == 768 and director.pending_count()==0 and director.active_count()==0 and run.phase==2, "horde failed to account for every actor and report")
	if failures==0:
		print("HORDE PASS: two opening rosters unchanged; pack intervals exact; 768 units accounted for, at most 96 active.")
	quit(int(failures>0))

func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		printerr(text)
