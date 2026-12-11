extends "res://scripts/camera/cinematic_switch.gd"
## Authored gameplay-geometry shots only. No cuts affect phase or economy.
const Touch := preload("res://scripts/camera/battlefield_touch.gd")
@onready var _mode: Button = $Controls/Row/Mode
@onready var _tower_view: Button = $Controls/Row/TowerView
@onready var _next: Button = $Controls/Row/NextAngle
@onready var _restore: Button = $Controls/Row/Restore
@onready var _lens: Camera3D = $Lens
var _index := 0
var _tower_index := -1
var _tower_anchor: Node3D
var _defense: Node

func install(tactical: Camera3D, touch: Touch) -> bool:
	if not bind(tactical, _lens):
		return false
	_mode.pressed.connect(func() -> void: _show_shot(0))
	_next.pressed.connect(_advance_view)
	_tower_view.pressed.connect(func() -> void: _show_tower(0))
	_restore.pressed.connect(restore_tactical)
	preview_changed.connect(func(active: bool) -> void:
		touch.set_suspended(active)
		_mode.visible = not active
		if not active:
			_tower_anchor = null
			_tower_index = -1
		_refresh_tower_button()
		_next.visible = active
		_restore.visible = active
		if not active:
			_mode.grab_focus()
	)
	return true

func bind_tower_views(defense: Node) -> void:
	_defense = defense
	_defense.changed.connect(_refresh_tower_button)
	_refresh_tower_button()

func _refresh_tower_button() -> void:
	_tower_view.visible = not preview_active and is_instance_valid(_defense) and _defense.tower_count() > 0

func _advance_view() -> void:
	if _tower_index >= 0 and is_instance_valid(_defense):
		var anchors: Array[Node3D] = _defense.tower_view_anchors()
		if not anchors.is_empty():
			_show_tower((_tower_index + 1) % anchors.size())
			return
		restore_tactical()
		return
	_show_shot((_index + 1) % $Shots.get_child_count())

func _show_tower(index: int) -> void:
	if not is_instance_valid(_defense):
		return
	var anchors: Array[Node3D] = _defense.tower_view_anchors()
	if index < 0 or index >= anchors.size():
		return
	_tower_anchor = anchors[index]
	_tower_index = index
	var eye := _tower_anchor.to_global(Vector3(0.30,0.88,1.32))
	var target := _tower_anchor.to_global(Vector3(0,0.12,-9.0))
	if enter_preview(target,eye-target):
		_lens.fov = 66.0
		_next.text = "Next tower" if anchors.size() > 1 else "Tower 1"
		_next.disabled = anchors.size() < 2
		_restore.grab_focus()

func _process(_delta: float) -> void:
	if _tower_index < 0:
		return
	if not is_instance_valid(_tower_anchor) or not _tower_anchor.is_inside_tree():
		restore_tactical()
		return
	_lens.global_position = _tower_anchor.to_global(Vector3(0.30,0.88,1.32))
	_lens.look_at(_tower_anchor.to_global(Vector3(0,0.12,-9.0)))

func _show_shot(index: int) -> void:
	_tower_anchor = null
	_tower_index = -1
	_next.disabled = false
	var shot := $Shots.get_child(index) as Node3D
	var eye := shot.get_node("Eye") as Marker3D
	var target := shot.get_node("Target") as Marker3D
	if enter_preview(target.global_position, eye.global_position - target.global_position):
		_index = index
		var next_name := String($Shots.get_child((index + 1) % $Shots.get_child_count()).name)
		_next.text = "View " + next_name
		_next.grab_focus()
