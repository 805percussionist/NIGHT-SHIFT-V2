extends SceneTree

const Queue = preload("res://scripts/wave_queue.gd")
var failures := 0

func _initialize() -> void:
	var a := Queue.new()
	var b := Queue.new()
	var roles: Dictionary[StringName, int] = {&"walker": 23, &"runner": 9}
	var reversed: Dictionary[StringName, int] = {&"runner": 9, &"walker": 23}
	var lanes: Array[StringName] = [&"fixture_north", &"fixture_east"]
	check(a.configure(7, 3, roles, lanes, 4), "valid configuration")
	check(b.configure(7, 3, reversed, [&"fixture_east", &"fixture_north"], 1), "valid alternate configuration")
	check(a.pending_count() == 32 and a.active_count() == 0, "initial counts")
	var opening := a.take_ready(99)
	check(opening.size() == 4 and a.pending_count() == 28, "cap does not drop queued units")
	check(a.take_ready(99).is_empty() and not a.is_clear(), "cap leaves queue intact")
	check(not a.configure(7, 4, roles, lanes, 4), "refuses replacement of active wave")
	check(not a.resolve(3, 99) and not a.resolve(2, 1), "unknown and stale actors rejected")
	var profile: Dictionary = {}
	var stitched: Array[Dictionary] = []
	while not a.is_clear():
		if opening.is_empty():
			check(false, "wave stalled")
			break
		for e in opening:
			stitched.append(e.duplicate())
			profile[e.role] = profile.get(e.role, 0) + 1
			check(a.resolve(3, e.id) and not a.resolve(3, e.id), "resolve exactly once")
		opening = a.take_ready(4)
	check(profile == roles and stitched.size() == 32, "every requested actor deployed")
	for expected in stitched:
		var next := b.take_ready(1)
		check(next.size() == 1 and next[0] == expected, "stable seed ignores setup ordering and cap")
		if not next.is_empty():
			b.resolve(3, next[0].id)
	check(b.is_clear(), "last active actor is required for clear")
	check(not b.configure(7, 0, roles, lanes, 1), "invalid encounter rejected")
	check(not b.configure(7, 4, {&"walker": 0}, lanes, 1), "empty encounter rejected")
	check(not b.configure(7, 4, roles, [&"same", &"same"], 1), "duplicate lanes rejected")
	var finale := Queue.new()
	var tail_roles: Dictionary[StringName, int] = {&"walker":4,&"brute":2}
	check(not finale.call("configure",19,10,tail_roles,lanes,6,&"", &"runner"),"unavailable finale role rejected")
	var has_tail := bool(finale.call("configure",19,10,tail_roles,lanes,6,&"", &"brute"))
	check(has_tail,"finale role accepted")
	if has_tail:
		var cast := finale.take_ready(6)
		check(cast.size() == 6 and cast[5].role == &"brute", "existing brute enters last")
		var brutes := 0
		for actor in cast:
			brutes += int(actor.role == &"brute")
		check(brutes == 2, "no new brute added to the roster")
	if failures == 0:
		print("C03 fixture PASS: same seed/order, cap retains pending, all 32 resolve exactly once.")
	quit(int(failures > 0))

func check(result: bool, detail: String) -> void:
	if not result:
		failures += 1
		printerr(detail)
