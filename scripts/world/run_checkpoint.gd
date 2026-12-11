extends Node
## Continue preserves the last safe preparation. It never serializes a live encounter.
const Store := preload("res://scripts/world/prep_checkpoint_store.gd")
const Defense := preload("res://scripts/world/first_defense.gd")
const FILE := "user://night_shift_v2_prep_v1.json"
signal availability_changed
var _game: Defense
var _store: Store
var _existing: Dictionary = {}
var _writable := false
var _warned := false

func bind(game: Defense) -> void:
	_game = game
	_game.checkpoint_wanted.connect(_save_safe)
	_activate_standalone.call_deferred()

func _activate_standalone() -> void:
	if _store == null and get_tree().current_scene == get_parent():
		activate(FILE)

func activate(path: String) -> void:
	if _store != null:
		return
	_store = Store.new(path)
	_existing = _store.read()
	_writable = _existing.is_empty()
	_game.set_resume_pending(not _writable)
	availability_changed.emit()

func saved_summary() -> Dictionary:
	return _existing.duplicate(true)

func continue_saved() -> bool:
	if _existing.is_empty() or not _game.restore_preparation(_existing):
		return false
	_writable = true
	_game.set_resume_pending(false)
	availability_changed.emit()
	return true

func _save_safe() -> void:
	if not _writable or _store == null:
		return
	var payload := _game.checkpoint_snapshot()
	if payload.is_empty():
		return
	if _store.write(payload):
		_existing = payload
		_warned = false
		availability_changed.emit()
	elif not _warned:
		_warned = true
		_game.feedback.emit("Newer save left untouched" if _store.has_newer_primary() else "Could not save this preparation.")


func choice_pending() -> bool:
	return _store != null and not _writable and not _existing.is_empty()

func start_new() -> bool:
	if not choice_pending() or not _game.can_restore_preparation():
		return false
	_writable = true
	_game.set_resume_pending(false)
	availability_changed.emit()
	return true
