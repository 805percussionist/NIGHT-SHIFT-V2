extends RefCounted
const Horde = preload("res://scripts/infected/horde_sim.gd")
const Scheduler = preload("res://scripts/infected/spawn_scheduler.gd")
const Plan = preload("res://scripts/infected/wave_spawn_plan.gd")
var horde = Horde.new()
var scheduler = Scheduler.new()
var kills: int = 0
var breaches: int = 0
var running: bool = false

func begin(count: int, fraction: float, seed_value: int) -> bool:
	if running or count <= 0:
		return false
	horde.agents.clear()
	horde.rng.seed = seed_value
	scheduler.begin(Plan.build(count, fraction, seed_value))
	kills = 0
	breaches = 0
	running = true
	return true

func tick(delta: float, lane_length: float) -> bool:
	if not running:
		return false
	scheduler.tick(delta, horde)
	breaches += horde.tick(delta, lane_length).size()
	if scheduler.finished() and horde.agents.is_empty():
		running = false
		return true
	return false

func damage(id: int, amount: float) -> bool:
	if running and horde.damage(id, amount):
		kills += 1
		return true
	return false
