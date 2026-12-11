extends Node3D
signal wave_completed(kills: int, breaches: int)
const Session = preload("res://scripts/infected/wave_session.gd")
const Positions = preload("res://scripts/infected/horde_positions.gd")
const Target = preload("res://scripts/infected/target_query.gd")
@export var lane: Path3D
@export var visual: MultiMeshInstance3D
var session = Session.new()
var world_positions = Positions.new()

func begin_wave(count: int, runner_fraction: float, seed_value: int) -> bool:
	if lane == null or lane.curve == null or lane.curve.get_baked_length() <= 0.0:
		return false
	return session.begin(count, runner_fraction, seed_value)

func _physics_process(delta: float) -> void:
	if lane == null or lane.curve == null:
		return
	var completed: bool = session.tick(delta, lane.curve.get_baked_length())
	world_positions.sync(session.horde.agents, lane.curve, lane.global_transform)
	if is_instance_valid(visual) and visual.has_method("sync_positions"):
		visual.call("sync_positions", world_positions.positions)
	if completed:
		wave_completed.emit(session.kills, session.breaches)

func target(origin: Vector3, radius: float) -> int:
	return Target.leading_in_range(session.horde.agents, origin, radius, world_positions.positions)

func hit(id: int, amount: float) -> bool:
	return session.damage(id, amount)

func blast(center: Vector3, radius: float, amount: float) -> int:
	if radius <= 0.0 or amount <= 0.0:
		return 0
	var killed := 0
	for id in world_positions.positions:
		var point: Vector3 = world_positions.positions[id]
		var distance := center.distance_to(point)
		if distance < radius and hit(id, amount * (1.0 - distance / radius)):
			killed += 1
	return killed
