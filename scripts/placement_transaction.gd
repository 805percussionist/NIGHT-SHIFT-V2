extends Node
## Atomic build transactions; caller supplies approved pad IDs and the price table.
const Run = preload("res://scripts/run_controller.gd")
const Hud = preload("res://scripts/hud_port.gd")
signal quote_changed
signal purchase_committed(pad: StringName, role: StringName, paid: int)
signal upgrade_committed(pad: StringName, tier: int, paid: int)
const UPGRADE_PRICES := {2: 70, 3: 115}

var _run: Run
var _roles: Dictionary[StringName, StringName] = {}
var _tiers: Dictionary[StringName, int] = {}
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


func tier_at(pad: StringName) -> int:
	return _tiers.get(pad,0)


func next_upgrade_price(pad: StringName) -> int:
	return UPGRADE_PRICES.get(tier_at(pad)+1,0) if role_at(pad) != &"" else 0


func preview_upgrade() -> Hud.Quote:
	var price := next_upgrade_price(_selected)
	if not _may_build() or price <= 0:
		cancel_quote()
		return null
	_revision += 1
	var q := Hud.Quote.new()
	q.pad = _selected
	q.role = role_at(_selected)
	q.price = price
	q.revision = _revision
	q.target_tier = tier_at(_selected)+1
	_quote = q
	quote_changed.emit()
	return q.copy()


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
	var tier := _quote.target_tier
	var paid := _quote.price
	var role := _quote.role
	if not _roles.has(pad) or _credits < paid:
		return false
	if tier == 1:
		if role_at(pad) != &"" or not _prices.has(role) or _prices[role] != paid:
			return false
	elif role_at(pad) != role or tier_at(pad)+1 != tier or next_upgrade_price(pad) != paid or paid <= 0:
		return false
	_credits -= paid
	_tiers[pad] = tier
	_quote = null
	# Commit state before observers receive changes, preventing duplicate debits.
	if tier == 1:
		_roles[pad] = role
		purchase_committed.emit(pad, role, paid)
	else:
		upgrade_committed.emit(pad, tier, paid)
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


func debit_preparation_service(cost: int) -> bool:
	if not _may_build() or cost <= 0 or cost > _credits:
		return false
	_credits -= cost
	return true


func checkpoint_layout() -> Array[Dictionary]:
	var layout: Array[Dictionary] = []
	var pads := _roles.keys()
	pads.sort()
	for pad in pads:
		if _roles[pad] != &"":
			layout.append({"pad":String(pad),"role":String(_roles[pad]),"tier":tier_at(pad)})
	return layout


func restore_preparation(entries: Array, credits_after: int) -> bool:
	if not _may_build() or not _tiers.is_empty() or credits_after < 0:
		return false
	var next: Dictionary[StringName,StringName] = {}
	var tiers: Dictionary[StringName,int] = {}
	for item in entries:
		var pad := StringName(item.pad)
		var role := StringName(item.role)
		var tier := int(item.tier)
		if not _roles.has(pad) or next.has(pad) or not _prices.has(role) or tier<1 or tier>3:
			return false
		next[pad] = role
		tiers[pad] = tier
	for pad in next:
		_roles[pad] = next[pad]
	_tiers.assign(tiers)
	_credits = credits_after
	_selected = &""
	_quote = null
	_last_clear_reward = _run.wave-1
	return true
