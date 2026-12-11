extends Node
## Binds the deterministic roster to fixed ticks and the authored lane entrance.
const Run := preload("res://scripts/run_controller.gd")
const Queue := preload("res://scripts/wave_queue.gd")
signal actor_spawned(wave: int, id: int, role: StringName, lane: StringName, world_entry: Vector3)
signal counts_changed(inbound: int, active: int)

var _run: Run
var _routes: Dictionary[StringName, Path3D] = {}
var _wave := 0
var _entry_by_lane: Dictionary[StringName, Vector3] = {}
var _step_every := 1
var _pack_size := 0
var _pack_break := 0
var _next_tick := 0
var _sent := 0
var _queue := Queue.new()
var _home_hp := 100

func bind(run: Run, routes: Dictionary[StringName, Path3D]) -> bool:
	if _run != null or not is_instance_valid(run) or routes.is_empty():
		return false
	_run = run
	_routes.assign(routes)
	_run.fixed_tick.connect(_on_tick)
	_run.phase_changed.connect(_on_phase_changed)
	return true

func deploy(seed_value: int, roles: Dictionary[StringName, int], max_active: int, interval_ticks: int, pack_size: int = 0, pack_break_ticks: int = 0, active_lanes: Array[StringName] = [], leading_lane: StringName = &"", closing_role: StringName = &"") -> bool:
	if _run == null or _run.phase != Run.Phase.PREP or _run.simulation_paused or seed_value < 0 or interval_ticks < 1 or pack_size < 0 or pack_break_ticks < 0:
		return false
	var entries: Dictionary[StringName, Vector3] = {}
	var chosen: Array[StringName] = active_lanes.duplicate()
	if chosen.is_empty():
		if _routes.has(&"north"):
			chosen.append(&"north")
		else:
			chosen.assign(_routes.keys())
	for lane in chosen:
		var route: Path3D = _routes.get(lane)
		if lane.is_empty() or not is_instance_valid(route) or route.curve == null or route.curve.point_count < 2:
			return false
		var entry := route.to_global(route.curve.get_point_position(0))
		if not entry.is_finite() or route.curve.get_baked_length() <= 0:
			return false
		entries[lane] = entry
	var lanes: Array[StringName] = []
	lanes.assign(entries.keys())
	if not _queue.configure(seed_value,_run.wave,roles,lanes,max_active,leading_lane,closing_role):
		return false
	_wave = _run.wave
	_entry_by_lane = entries
	_step_every = interval_ticks
	_pack_size = pack_size
	_pack_break = maxi(interval_ticks,pack_break_ticks)
	_next_tick = interval_ticks
	_sent = 0
	if not _run.begin_defense(seed_value):
		return false
	counts_changed.emit(pending_count(),active_count())
	return true

func resolve(wave: int, id: int, breach_damage: int = 0) -> bool:
	if _run == null or _run.phase != Run.Phase.DEFENDING or _run.simulation_paused or breach_damage < 0 or not _queue.resolve(wave,id):
		return false
	_home_hp = maxi(0, _home_hp - breach_damage)
	counts_changed.emit(pending_count(),active_count())
	return true

func home_health() -> int:
	return _home_hp


func restore_gate(amount: int) -> bool:
	if _run == null or _run.phase != Run.Phase.PREP or _run.simulation_paused or amount <= 0 or _home_hp <= 0 or amount > 100-_home_hp:
		return false
	_home_hp += amount
	return true

func pending_count() -> int:
	return _queue.pending_count()

func active_count() -> int:
	return _queue.active_count()

func _on_tick(_seed: int, tick: int) -> void:
	if _home_hp == 0:
		_run.publish_wave_state(pending_count(),active_count(),_home_hp)
		return
	if tick >= _next_tick:
		var batch := _queue.take_ready(1)
		for actor in batch:
			actor_spawned.emit(_wave,actor.id,actor.role,actor.lane,_entry_by_lane[actor.lane])
		if not batch.is_empty():
			_sent += batch.size()
			_next_tick = tick + (_pack_break if _pack_size > 0 and _sent % _pack_size == 0 else _step_every)
			counts_changed.emit(pending_count(),active_count())
	_run.publish_wave_state(pending_count(),active_count(),_home_hp)


func _on_phase_changed(_before: int, after: int) -> void:
	if after == Run.Phase.DEFEAT:
		_queue.abort()
		counts_changed.emit(0,0)


func restore_preparation_gate(value: int) -> bool:
	if _run == null or _run.phase != Run.Phase.PREP or value < 1 or value > 100:
		return false
	_home_hp = value
	return true
