extends Resource
## Standalone movement profile; values are provisional until playtesting.
@export_range(0.1, 20.0) var speed_mps: float = 1.2
@export_range(1.0, 10000.0) var max_health: float = 20.0
@export_range(0.0, 0.9) var speed_variation: float = 0.15
@export_range(0.0, 10.0) var lateral_limit: float = 1.5

func sampled_speed(rng: RandomNumberGenerator) -> float:
	return speed_mps * rng.randf_range(1.0 - speed_variation, 1.0 + speed_variation)
