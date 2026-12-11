extends "res://scripts/camera/cinematic_switch.gd"
## Authored gameplay-geometry shots only. No cuts affect phase or economy.
const Touch := preload("res://scripts/camera/battlefield_touch.gd")
@onready var _mode: Button = $Controls/Row/Mode
@onready var _next: Button = $Controls/Row/NextAngle
@onready var _restore: Button = $Controls/Row/Restore
@onready var _lens: Camera3D = $Lens
var _index := 0

func install(tactical: Camera3D, touch: Touch) -> bool:
	if not bind(tactical, _lens):
		return false
	_mode.pressed.connect(func() -> void: _show_shot(0))
	_next.pressed.connect(func() -> void: _show_shot((_index + 1) % $Shots.get_child_count()))
	_restore.pressed.connect(restore_tactical)
	preview_changed.connect(func(active: bool) -> void:
		touch.set_suspended(active)
		_mode.visible = not active
		_next.visible = active
		_restore.visible = active
		if not active:
			_mode.grab_focus()
	)
	return true

func _show_shot(index: int) -> void:
	var shot := $Shots.get_child(index) as Node3D
	var eye := shot.get_node("Eye") as Marker3D
	var target := shot.get_node("Target") as Marker3D
	if enter_preview(target.global_position, eye.global_position - target.global_position):
		_index = index
		var next_name := String($Shots.get_child((index + 1) % $Shots.get_child_count()).name)
		_next.text = "View " + next_name
		_next.grab_focus()
