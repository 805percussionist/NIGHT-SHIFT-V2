extends RefCounted
## Returns true exactly once on a lethal damage transition.
var health: float
var dead: bool = false

func _init(initial_health: float = 1.0) -> void:
	health = maxf(1.0, initial_health)

func apply_damage(amount: float) -> bool:
	if dead or amount <= 0.0:
		return false
	health = maxf(0.0, health - amount)
	if health > 0.0:
		return false
	dead = true
	return true
