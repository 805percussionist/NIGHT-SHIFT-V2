extends RefCounted
const Motion = preload("res://scripts/infected/lane_motion.gd")
const Life = preload("res://scripts/infected/infected_life.gd")
const Profile = preload("res://scripts/infected/infected_motion_profile.gd")
var motion = Motion.new()
var life
var speed: float
var reached_goal: bool = false

func _init(profile: Profile, rng: RandomNumberGenerator) -> void:
	life = Life.new(profile.max_health)
	speed = profile.sampled_speed(rng)
	motion.set_lateral(rng.randf_range(-profile.lateral_limit, profile.lateral_limit), profile.lateral_limit)

func tick(delta: float, length: float, crowd_factor: float) -> bool:
	if life.dead or reached_goal:
		return false
	reached_goal = motion.advance(delta, speed, length, crowd_factor)
	return reached_goal

func damage(amount: float) -> bool:
	if reached_goal:
		return false
	return life.apply_damage(amount)
