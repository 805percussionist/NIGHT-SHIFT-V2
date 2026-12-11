extends Node
## The viewport's GUI gets first refusal. Only an unclaimed, stationary touch
## can emit a field selection intent; this node never sends purchase commands.
const Rig := preload("res://scripts/camera/tactical_touch.gd")
const TAP_SLOP := 10.0
signal field_tapped(position: Vector2)

var _rig: Rig
var _contacts: Dictionary[int, Dictionary] = {}
var _serial := 0
var _suspended := false

func bind(camera: Camera3D) -> bool:
	if _rig == null:
		_rig = Rig.new()
		add_child(_rig)
	_contacts.clear()
	var center := Vector2(camera.global_position.x, camera.global_position.z)
	var excursion := Vector2(camera.size * 0.34, camera.size * 0.31)
	return _rig.bind(camera, Rect2(center - excursion, excursion * 2.0),
		camera.size * 0.60, camera.size * 1.18)

func set_suspended(suspended: bool) -> void:
	_suspended = suspended
	_contacts.clear()
	if _rig != null:
		_rig.cancel_gestures()
		_rig.set_suspended(suspended)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_contacts.clear()
		if _rig != null:
			_rig.cancel_gestures()

func _input(event: InputEvent) -> void:
	# A GUI may catch a finger's release even though the field owned the press.
	# Allow normal GUI/unhandled routing first, then clear only that contact.
	if event is InputEventScreenTouch and not event.pressed and _contacts.has(event.index):
		_cleanup_claimed_release.call_deferred(event.index, int(_contacts[event.index].serial), event.position)

func _cleanup_claimed_release(index: int, serial: int, at: Vector2) -> void:
	if not _contacts.has(index) or int(_contacts[index].serial) != serial:
		return
	var release := InputEventScreenTouch.new()
	release.index = index
	release.position = at
	_rig.handle_touch(release)
	_contacts.erase(index)

func _unhandled_input(event: InputEvent) -> void:
	if _rig == null or _suspended:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if _rig.handle_touch(event):
				_serial += 1
				_contacts[event.index] = {"start": event.position, "serial": _serial, "gesture": false}
				if _contacts.size() > 1:
					for id in _contacts:
						_contacts[id].gesture = true
			get_viewport().set_input_as_handled()
		elif _contacts.has(event.index):
			var info := _contacts[event.index]
			_contacts.erase(event.index)
			_rig.handle_touch(event)
			get_viewport().set_input_as_handled()
			if not event.canceled and not bool(info.gesture) and event.position.distance_to(info.start) <= TAP_SLOP:
				field_tapped.emit(event.position)
	elif event is InputEventScreenDrag and _contacts.has(event.index):
		var info := _contacts[event.index]
		if bool(info.gesture) or event.position.distance_to(info.start) > TAP_SLOP:
			info.gesture = true
			_rig.handle_touch(event)
		get_viewport().set_input_as_handled()
