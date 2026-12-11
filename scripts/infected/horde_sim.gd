extends RefCounted
const MotionProfile = preload("res://scripts/infected/infected_motion_profile.gd")
const Agent = preload("res://scripts/infected/infected_sim_agent.gd")
const Density = preload("res://scripts/infected/crowd_density.gd")
var agents: Dictionary = {}
var density = Density.new()
var next_id: int = 1
var max_agents: int = 512
var rng := RandomNumberGenerator.new()

func spawn(profile: Resource) -> int:
	if not (profile is MotionProfile) or agents.size() >= max_agents:
		return -1
	var id := next_id
	next_id += 1
	agents[id] = Agent.new(profile, rng)
	return id

func tick(delta: float, lane_length: float) -> Array[int]:
	var distances := PackedFloat32Array()
	for agent in agents.values():
		distances.append(agent.motion.distance)
	density.rebuild(distances)
	var arrivals: Array[int] = []
	for id in agents:
		var agent = agents[id]
		if agent.tick(delta, lane_length, density.speed_factor(agent.motion.distance)):
			arrivals.append(id)
	for id in arrivals:
		agents.erase(id)
	return arrivals

func damage(id: int, amount: float) -> bool:
	if not agents.has(id):
		return false
	if agents[id].damage(amount):
		agents.erase(id)
		return true
	return false
