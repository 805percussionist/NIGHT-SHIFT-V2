extends Node
## Presentation boundary. Gameplay supplies snapshots and decides whether to accept intent.
signal display_changed(revision: int)
signal command_requested(command: int, target: StringName, observed_revision: int)

enum Action { SELECT_PAD, PREVIEW_ROLE, CONFIRM, CANCEL, DEPLOY, PAUSE, CAMERA_MODE, REOPEN_REPORT }


class Quote:
	var pad: StringName
	var role: StringName
	var price: int
	var revision: int
	var target_tier: int = 1

	func copy() -> Quote:
		var value := Quote.new()
		value.pad = pad
		value.role = role
		value.price = price
		value.revision = revision
		value.target_tier = target_tier
		return value


class Report:
	var killed: int
	var breached: int
	var earned: int
	var spent: int

	func copy() -> Report:
		var value := Report.new()
		value.killed = killed
		value.breached = breached
		value.earned = earned
		value.spent = spent
		return value


class Snapshot:
	var phase: int
	var wave: int = 1
	var queued: int
	var living: int
	var credits: int
	var vitality: int
	var max_vitality: int = 100
	var selected_pad: StringName
	var threat_summary: String
	var camera_mode: StringName = &"tactical"
	var last_result: StringName
	var quote: Quote
	var report: Report

	func copy() -> Snapshot:
		var value := Snapshot.new()
		value.phase = phase
		value.wave = wave
		value.queued = queued
		value.living = living
		value.credits = credits
		value.vitality = vitality
		value.max_vitality = max_vitality
		value.selected_pad = selected_pad
		value.threat_summary = threat_summary
		value.camera_mode = camera_mode
		value.last_result = last_result
		value.quote = quote.copy() if quote != null else null
		value.report = report.copy() if report != null else null
		return value


var _current := Snapshot.new()
var _revision: int = 0


func publish(value: Snapshot) -> bool:
	if value == null or value.phase < 0 or value.phase > 3 or value.wave < 1 or value.queued < 0 or value.living < 0 or value.credits < 0:
		return false
	if value.max_vitality < 1 or value.vitality < 0 or value.vitality > value.max_vitality:
		return false
	if value.quote != null and (value.quote.pad == &"" or value.quote.role == &"" or value.quote.price < 0 or value.quote.revision < 0):
		return false
	if value.report != null and (value.report.killed < 0 or value.report.breached < 0 or value.report.earned < 0 or value.report.spent < 0):
		return false
	_current = value.copy()
	_revision += 1
	display_changed.emit(_revision)
	return true


func read_snapshot() -> Snapshot:
	return _current.copy()


func request(command: int, target: StringName = &"", observed_revision: int = -1) -> bool:
	match command:
		Action.SELECT_PAD, Action.PREVIEW_ROLE, Action.CAMERA_MODE:
			if target == &"" or observed_revision != -1:
				return false
		Action.CONFIRM:
			if target == &"" or observed_revision < 0:
				return false
		Action.CANCEL, Action.DEPLOY, Action.PAUSE, Action.REOPEN_REPORT:
			if target != &"" or observed_revision != -1:
				return false
		_:
			return false
	command_requested.emit(command, target, observed_revision)
	return true
