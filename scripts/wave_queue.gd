extends RefCounted
## Seeded encounter deck. RunController owns timing and calls only on simulation ticks.
const MAX_WAVE_UNITS := 8192
var _encounter := 0
var _deck: Array[Dictionary] = []
var _cursor := 0
var _cap := 0
var _aborted := false
var _active: Dictionary[int, bool] = {}

func configure(seed_value: int, encounter: int, roles: Dictionary[StringName, int], lanes: Array[StringName], cap: int, leading_lane: StringName = &"") -> bool:
	if encounter <= _encounter or cap < 1 or lanes.is_empty() or roles.is_empty() or (_encounter > 0 and not is_clear() and not _aborted):
		return false
	var canonical_lanes := lanes.duplicate()
	canonical_lanes.sort()
	if not leading_lane.is_empty():
		if not canonical_lanes.has(leading_lane):
			return false
		canonical_lanes.erase(leading_lane)
		canonical_lanes.push_front(leading_lane)
	var named: Dictionary[StringName,bool] = {}
	for lane in canonical_lanes:
		if lane.is_empty() or named.has(lane):
			return false
		named[lane] = true
	if named.size()!=lanes.size():
		return false
	var canonical_roles := roles.keys()
	canonical_roles.sort()
	var total := 0
	for role in canonical_roles:
		if role.is_empty() or roles[role] < 1 or roles[role] > MAX_WAVE_UNITS - total:
			return false
		total += roles[role]
	var mix: Array[StringName] = []
	for role in canonical_roles:
		for _i in range(roles[role]):
			mix.append(role)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(mix.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var role := mix[i]
		mix[i] = mix[j]
		mix[j] = role
	_deck.clear()
	for i in range(mix.size()):
		var lane_index := rng.randi_range(0,canonical_lanes.size()-1)
		if not leading_lane.is_empty():
			@warning_ignore("integer_division")
			var rank := i / canonical_lanes.size()
			lane_index = (i + rank) % canonical_lanes.size()
		_deck.append({&"id": i + 1, &"role": mix[i], &"lane": canonical_lanes[lane_index]})
	_cursor = 0
	_encounter = encounter
	_aborted = false
	_cap = cap
	return true

func take_ready(limit: int) -> Array[Dictionary]:
	var batch: Array[Dictionary] = []
	for _i in range(maxi(0, mini(limit, mini(pending_count(), _cap - active_count())))):
		var actor := _deck[_cursor]
		_cursor += 1
		_active[actor.id] = true
		batch.append(actor.duplicate())
	return batch

func resolve(encounter: int, actor_id: int) -> bool:
	return encounter == _encounter and _active.erase(actor_id)

func pending_count() -> int:
	return _deck.size() - _cursor

func active_count() -> int:
	return _active.size()

func is_clear() -> bool:
	return _encounter > 0 and not _aborted and pending_count() == 0 and active_count() == 0

func abort() -> void:
	_deck.clear()
	_cursor = 0
	_active.clear()
	_aborted = true
