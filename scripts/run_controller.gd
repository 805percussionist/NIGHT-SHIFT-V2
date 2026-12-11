extends Node
## Authoritative run phases and fixed ticks. No world, HUD or artifact dependencies.

signal phase_changed(previous: int, current: int)
signal simulation_paused_changed(paused: bool)
signal fixed_tick(encounter_seed: int, index: int)

enum Phase { PREP, DEFENDING, REPORT, DEFEAT }
const STEP_SECONDS: float = 0.05
const MAX_STEPS: int = 8
const EPSILON: float = 0.000000001

var _phase: Phase = Phase.PREP
var phase: Phase:
	get:
		return _phase
var _wave: int = 1
var wave: int:
	get:
		return _wave
var _encounter_tick: int = 0
var encounter_tick: int:
	get:
		return _encounter_tick
var _paused: bool = false
var simulation_paused: bool:
	get:
		return _paused
var _timing_loss: float = 0.0
var timing_debt_dropped_seconds: float:
	get:
		return _timing_loss
var _seed: int = 0
var _accumulator: float = 0.0
var _processing: bool = false


func _physics_process(delta: float) -> void:
	advance_seconds(delta)


func set_simulation_paused(value: bool) -> void:
	if _paused == value:
		return
	_paused = value
	simulation_paused_changed.emit(value)


func begin_defense(new_seed: int) -> bool:
	if _phase != Phase.PREP or _paused or _processing or new_seed < 0:
		return false
	_seed = new_seed
	_encounter_tick = 0
	_accumulator = 0.0
	_timing_loss = 0.0
	_set_phase(Phase.DEFENDING)
	return true


func advance_seconds(elapsed: float) -> int:
	if _phase != Phase.DEFENDING or _paused or _processing or not is_finite(elapsed) or elapsed <= 0.0:
		return 0
	_processing = true
	var remaining_budget := maxf(0.0, STEP_SECONDS * MAX_STEPS - _accumulator)
	var accepted := minf(elapsed, remaining_budget)
	_timing_loss += elapsed - accepted
	_accumulator += accepted
	var advanced := 0
	while advanced < MAX_STEPS and _accumulator + EPSILON >= STEP_SECONDS and _phase == Phase.DEFENDING and not _paused:
		_accumulator = maxf(0.0, _accumulator - STEP_SECONDS)
		_encounter_tick += 1
		advanced += 1
		fixed_tick.emit(_seed, _encounter_tick)
	_processing = false
	return advanced


func publish_wave_state(queued: int, living: int, home_hp: int) -> bool:
	if _phase != Phase.DEFENDING or _paused or _encounter_tick < 1 or queued < 0 or living < 0 or home_hp < 0:
		return false
	if home_hp == 0:
		_set_phase(Phase.DEFEAT)
	elif queued == 0 and living == 0:
		_set_phase(Phase.REPORT)
	return true


func begin_next_preparation() -> bool:
	if _phase != Phase.REPORT or _paused or _processing:
		return false
	_wave += 1
	_set_phase(Phase.PREP)
	return true


func _set_phase(next: Phase) -> void:
	if _phase == next:
		return
	var previous := _phase
	_phase = next
	if next != Phase.DEFENDING:
		_accumulator = 0.0
	phase_changed.emit(previous, next)


func restore_preparation_wave(target: int) -> bool:
	if _phase != Phase.PREP or _wave != 1 or _encounter_tick != 0 or target < 1 or _paused:
		return false
	_wave = target
	return true
