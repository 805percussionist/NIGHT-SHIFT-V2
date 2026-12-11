extends SceneTree
const Session = preload("res://scripts/infected/wave_session.gd")
const Budget = preload("res://scripts/infected/impact_budget.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _initialize() -> void:
	var session = Session.new()
	check(session.begin(2, 0.5, 10), "Begin wave")
	check(not session.begin(2, 0.5, 10), "Reject overlapping wave")
	session.tick(1.0, 1000.0)
	for id in session.horde.agents.keys():
		check(session.damage(id, 1000.0), "Kill active agent")
		check(not session.damage(id, 1000.0), "No duplicate kill")
	check(session.tick(0.0, 1000.0), "Complete wave")
	check(session.kills == 2 and session.breaches == 0, "Exact accounting")
	var budget = Budget.new()
	budget.capacity = 1
	var token: int = budget.acquire(1.0)
	check(token > 0 and budget.acquire(1.0) == -1, "Bound allocation")
	check(budget.tick(1.0).has(token), "Expire impact")
	check(budget.acquire(1.0) > 0, "Reuse capacity")
	quit(1 if failures else 0)
