extends Node
## Atomic build transactions; caller supplies approved pad IDs and the price table.
const Run = preload("res://scripts/run_controller.gd")
const Hud = preload("res://scripts/hud_port.gd")
signal quote_changed
signal purchase_committed(pad: StringName, role: StringName, paid: int)

var _run: Run
var _roles: Dictionary[StringName, StringName] = {}
var _prices: Dictionary[StringName, int] = {}
var _selected: StringName
var _quote: Hud.Quote
var _revision := 0
var _credits := 0
var credits: int:
	get:
		return _credits
var selected_pad: StringName:
	get:
		return _selected


func configure(run: Run, pad_ids: Array[StringName], prices: Dictionary[StringName, int], starting_credits: int) -> bool:
	if is_instance_valid(_run) or not is_instance_valid(run) or starting_credits < 0 or pad_ids.is_empty() or prices.is_empty():
		return false
	var slots: Dictionary[StringName, StringName] = {}
	for id in pad_ids:
		if id == &"" or slots.has(id):
			return false
		slots[id] = &""
	for id in prices:
		if id == &"" or prices[id] <= 0:
			return false
	_roles.assign(slots)
	_prices.assign(prices)
	_run = run
	_credits = starting_credits
	_run.phase_changed.connect(_on_phase_changed)
	_run.simulation_paused_changed.connect(_on_pause_changed)
	return true


func role_at(pad: StringName) -> StringName:
	return _roles.get(pad, &"")


func select_pad(pad: StringName) -> bool:
	if not _may_build():
		return false
	if not _roles.has(pad):
		_selected = &""
		cancel_quote()
		return false
	if _selected != pad:
		_selected = pad
		cancel_quote()
	return true


func preview(role: StringName) -> Hud.Quote:
	if not _may_build() or not _roles.has(_selected) or role_at(_selected) != &"" or not _prices.has(role):
		cancel_quote()
		return null
	_revision += 1
	var quote := Hud.Quote.new()
	quote.pad = _selected
	quote.role = role
	quote.price = _prices[role]
	quote.revision = _revision
	_quote = quote
	quote_changed.emit()
	return quote.copy()


func read_quote() -> Hud.Quote:
	return _quote.copy() if _quote != null else null


func set_price(role: StringName, value: int) -> bool:
	if not _may_build() or not _prices.has(role) or value <= 0:
		return false
	if _prices[role] != value:
		_prices[role] = value
		if _quote != null and _quote.role == role:
			cancel_quote()
	return true


func confirm(pad: StringName, quoted_revision: int) -> bool:
	if not _may_build() or _quote == null or _quote.revision != quoted_revision or _quote.pad != pad or _selected != pad:
		return false
	if not _roles.has(pad) or role_at(pad) != &"" or not _prices.has(_quote.role) or _prices[_quote.role] != _quote.price or _credits < _quote.price:
		return false
	var paid := _quote.price
	var role := _quote.role
	_credits -= paid
	_roles[pad] = role
	_quote = null
	# Economic and occupancy state are committed before any observer can submit another command.
	purchase_committed.emit(pad, role, paid)
	quote_changed.emit()
	return true


func cancel_quote() -> void:
	if _quote != null:
		_quote = null
		quote_changed.emit()


func _may_build() -> bool:
	return is_instance_valid(_run) and _run.phase == Run.Phase.PREP and not _run.simulation_paused


func _on_phase_changed(_old: int, next: int) -> void:
	if next != Run.Phase.PREP:
		cancel_quote()


func _on_pause_changed(paused: bool) -> void:
	if paused:
		cancel_quote()


var _last_clear_reward := 0

func award_clear(wave: int, reward: int) -> bool:
	if not is_instance_valid(_run) or _run.phase != Run.Phase.REPORT or _run.wave != wave or wave <= _last_clear_reward or reward < 0:
		return false
	_last_clear_reward = wave
	_credits += reward
	return true
