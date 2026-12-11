extends SceneTree
const Horde = preload("res://scripts/infected/horde_sim.gd")
const Plan = preload("res://scripts/infected/wave_spawn_plan.gd")
const Scheduler = preload("res://scripts/infected/spawn_scheduler.gd")
const Walker = preload("res://scripts/infected/profiles/walker.tres")
const Runner = preload("res://scripts/infected/profiles/runner.tres")
var failures: int = 0

func check(condition: bool, label: String) -> void:
	if not condition:
		push_error(label)
		failures += 1

func _initialize() -> void:
	var horde = Horde.new()
	horde.rng.seed = 42
	var w: int = horde.spawn(Walker)
	var r: int = horde.spawn(Runner)
	horde.tick(1.0, 100.0)
	check(horde.agents[r].motion.distance > horde.agents[w].motion.distance, "Runner must outrun walker")
	check(horde.damage(w, 1000.0), "Lethal damage must report death")
	check(not horde.damage(w, 1000.0), "Death must not repeat")
	check(horde.tick(100.0, 100.0).has(r), "Runner must reach goal")
	check(horde.tick(100.0, 100.0).is_empty(), "Goal must not repeat")
	var plan = Plan.build(20, 0.25, 7)
	check(plan.size() == 20 and plan.count(Runner) == 5, "Exact wave mix")
	check(plan == Plan.build(20, 0.25, 7), "Seeded order")
	var scheduler = Scheduler.new()
	horde.max_agents = 1
	scheduler.begin(plan)
	scheduler.tick(1.0, horde)
	check(horde.agents.size() == 1 and not scheduler.finished(), "Capacity backpressure")
	quit(1 if failures > 0 else 0)
