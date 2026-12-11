extends Resource
@export var starting_count: int = 30
@export var additional_per_wave: int = 12
@export var max_wave_count: int = 2000
@export var starting_runner_fraction: float = 0.05
@export var runner_growth: float = 0.01
@export var max_runner_fraction: float = 0.45

func count_for(wave: int) -> int:
	return clampi(starting_count + maxi(wave - 1, 0) * maxi(additional_per_wave, 0), 0, maxi(max_wave_count, 0))

func runners_for(wave: int) -> float:
	return clampf(starting_runner_fraction + maxi(wave - 1, 0) * runner_growth, 0.0, clampf(max_runner_fraction, 0.0, 1.0))
