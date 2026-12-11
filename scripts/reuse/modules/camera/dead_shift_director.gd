extends Camera3D
class_name NightShiftReuseDirector

signal hud_visibility_requested(visible: bool)
signal shot_changed(preset: int)
enum Mode { TACTICAL, CINEMATIC, DIRECTOR }
enum Shot { OVERVIEW, SHOULDER, HORDE, ROOFTOP, HERO, DRONE }
@export var survivor: Node3D
@export var battlefield: Node3D
@export var rooftop: Node3D
@export var shake_strength: float = 0.35
@export var depth_of_field: bool = false
@export var hide_cinematic_hud: bool = true
@export var collision_mask: int = 1
var mode: int = Mode.TACTICAL
var shot: int = Shot.OVERVIEW
var elapsed: float = 0.0
var trauma: float = 0.0
var focus: Vector3
var event_focus: bool = false
var priority: int = 0
var pending: Dictionary = {}
var orbit: float = 0.0
var smooth_position: Vector3
var initialized: bool = false

func set_mode(value: int) -> void:
	if value < 0 or value > 2:
		return
	mode = value
	pending.clear()
	event_focus = false
	priority = 0
	if mode == Mode.TACTICAL:
		_select(Shot.OVERVIEW)
		initialized = false
	elif mode == Mode.DIRECTOR:
		_select(Shot.DRONE)
	hud_visibility_requested.emit(mode == Mode.TACTICAL or not hide_cinematic_hud)

func select_preset(value: int) -> void:
	if value < 0 or value > 5:
		return
	set_mode(Mode.CINEMATIC)
	_select(value)

func _select(value: int) -> void:
	shot = value
	elapsed = 0.0
	shot_changed.emit(shot)

func combat_event(kind: StringName, position: Vector3) -> void:
	if kind == &"explosion":
		trauma = minf(1.0, trauma + 0.7)
	if mode != Mode.DIRECTOR:
		return
	var rules := {
		&"explosion": [Shot.OVERVIEW, 3],
		&"elite": [Shot.HORDE, 5],
		&"critical": [Shot.HERO, 2],
		&"horde": [Shot.DRONE, 2],
		&"breach": [Shot.SHOULDER, 6],
		&"wave_complete": [Shot.ROOFTOP, 4],
		&"intermission": [Shot.ROOFTOP, 1]
	}
	if not rules.has(kind):
		return
	var rule: Array = rules[kind]
	if pending.is_empty() or int(rule[1]) >= int(pending["priority"]):
		pending = {"shot": rule[0], "priority": rule[1], "position": position, "age": 0.0}

func _physics_process(delta: float) -> void:
	if not is_instance_valid(survivor):
		return
	elapsed += delta
	orbit += delta * 0.12
	trauma = move_toward(trauma, 0.0, delta * 1.5)
	if not pending.is_empty():
		pending["age"] = float(pending["age"]) + delta
		if float(pending["age"]) > 5.0:
			pending.clear()
	if mode == Mode.DIRECTOR:
		if not pending.is_empty() and elapsed >= 3.5 and (int(pending["priority"]) >= priority or elapsed >= 6.0):
			focus = pending["position"]
			event_focus = true
			priority = int(pending["priority"])
			_select(int(pending["shot"]))
			pending.clear()
		elif elapsed >= 8.0:
			event_focus = false
			priority = 0
			_select(Shot.DRONE if shot != Shot.DRONE else Shot.SHOULDER)
	var origin := survivor.global_position
	var center := battlefield.global_position if is_instance_valid(battlefield) else origin
	var target := focus if event_focus else center
	var forward := -survivor.global_transform.basis.z.normalized()
	var side := survivor.global_transform.basis.x.normalized()
	var desired := center + Vector3(14, 18, 20)
	var lens := 55.0
	match shot:
		Shot.SHOULDER:
			desired = origin - forward * 4.0 + side * 1.4 + Vector3.UP * 2.5
			target = focus if event_focus else origin + forward * 10.0 + Vector3.UP
			lens = 65.0
		Shot.HORDE:
			desired = target + side * 6.0 + forward * 4.0 + Vector3.UP * 1.1
			target += Vector3.UP
			lens = 70.0
		Shot.ROOFTOP:
			desired = rooftop.global_position if is_instance_valid(rooftop) else center + Vector3(-12, 10, 8)
			lens = 48.0
		Shot.HERO:
			desired = origin + side * 5.0 + forward * 2.0 + Vector3.UP * 2.0
			target = origin + Vector3.UP * 1.3
			lens = 45.0
		Shot.DRONE:
			desired = target + Vector3(cos(orbit) * 20.0, 14.0, sin(orbit) * 20.0)
			lens = 58.0
		_:
			if event_focus:
				desired = target + Vector3(14, 18, 20)
	var ray := PhysicsRayQueryParameters3D.create(target, desired, collision_mask)
	if survivor is CollisionObject3D:
		ray.exclude = [(survivor as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		desired = hit["position"] + hit["normal"] * 0.4
	var blend := 1.0 - exp(-delta * 4.0)
	if not initialized:
		smooth_position = desired
		initialized = true
	else:
		smooth_position = smooth_position.lerp(desired, blend)
	var noise := Vector3(sin(elapsed * 43.0), cos(elapsed * 37.0), 0.0)
	global_position = smooth_position + noise * trauma * trauma * shake_strength
	if global_position.distance_squared_to(target) > 0.01:
		var direction := (target - global_position).normalized()
		var up := Vector3.FORWARD if absf(direction.dot(Vector3.UP)) > 0.98 else Vector3.UP
		var goal := Basis.looking_at(direction, up)
		global_basis = global_basis.orthonormalized().slerp(goal, blend)
	fov = lerpf(fov, lens, blend)
	if self.attributes is CameraAttributesPractical:
		var lens_attributes := self.attributes as CameraAttributesPractical
		lens_attributes.dof_blur_far_enabled = depth_of_field and mode != Mode.TACTICAL
		lens_attributes.dof_blur_far_distance = maxf(1.0, global_position.distance_to(target) + 3.0)
