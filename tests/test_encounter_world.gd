extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")
const Run = preload("res://scripts/run_controller.gd")
var failures := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var world := Boot.instantiate()
	root.add_child(world)
	var run := world.get_node_or_null("RunController") as Run
	var director := world.get_node_or_null("EncounterDirector")
	if run == null or director == null:
		printerr("opening battlefield has no mounted encounter runtime")
		quit(1)
		return
	run.set_physics_process(false)
	var route := world.get_node("NorthLane/NorthRoute") as Path3D
	var events: Array[Dictionary] = []
	director.actor_spawned.connect(func(wave: int, id: int, role: StringName, lane: StringName, at: Vector3) -> void:
		events.append({"wave":wave,"id":id,"role":role,"lane":lane,"at":at}))
	var mix: Dictionary[StringName, int] = {&"walker":3,&"runner":2}
	var single: Dictionary[StringName, int] = {&"walker":1}
	check(director.deploy(11,mix,2,1), "cannot deploy")
	check(not director.deploy(13,single,2,1), "duplicate deploy replaced the deck")
	run.advance_seconds(0.20)
	check(events.size() == 2 and director.pending_count() == 3 and director.active_count() == 2, "cap lost or mislabeled inbound actors")
	run.set_simulation_paused(true)
	run.advance_seconds(0.20)
	check(events.size() == 2 and not director.resolve(1,1), "pause advanced/resolved encounter")
	run.set_simulation_paused(false)
	check(not director.resolve(2,1) and director.resolve(1,1) and not director.resolve(1,1), "stale or duplicate resolution")
	run.advance_seconds(0.05)
	check(events.size() == 3 and director.active_count() == 2 and director.pending_count() == 2, "queue did not refill")
	var next := 2
	for _i in range(5):
		if next <= events.size():
			check(director.resolve(1,next), "active actor did not resolve")
			next += 1
			run.advance_seconds(0.05)
	check(run.phase == Run.Phase.REPORT and events.size() == 5 and director.pending_count() == 0 and director.active_count() == 0, "full encounter did not reach report exactly once")
	for e in events:
		check(e.at == route.to_global(route.curve.get_point_position(0)) and e.lane == &"north","spawn event not attached to native ingress")
	check(run.begin_next_preparation() and director.deploy(11,single,1,2), "next wave cannot deploy")
	run.advance_seconds(0.05)
	check(events.size() == 5, "spawn interval not respected")
	run.advance_seconds(0.05)
	check(events.size() == 6 and events[-1].wave == 2 and not director.resolve(1,1), "wave ID not protecting recycled actor IDs")
	if failures==0:
		print("C03 PASS: mounted seeded director uses real North Lane, respects cadence and cap, distinguishes pending/active, and reaches report after every resolved event.")
	quit(int(failures>0))

func check(ok: bool, detail: String) -> void:
	if not ok:
		failures += 1
		printerr(detail)
