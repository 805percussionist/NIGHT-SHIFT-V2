extends Node3D
## Thin playable vertical-slice proof. Only vetted native scenes and fallback meshes.
const Run := preload("res://scripts/run_controller.gd")
const Placement := preload("res://scripts/placement_transaction.gd")
const Director := preload("res://scripts/world/encounter_director.gd")
const Slot := preload("res://scripts/visual_slot.gd")
const Targeting := preload("res://scripts/world/tower_targeting.gd")
const TierVisual := preload("res://scripts/tower_tier_visual.gd")
const Hud := preload("res://scripts/hud_port.gd")
const Horde := preload("res://scripts/world/horde_rules.gd")
const TOWER_PRICE := 60
const TOWER_RANGE := 9.0
const FIRE_TICKS := 10
const WAVE_REWARD := 35
signal changed
signal feedback(text: String)

class Enemy:
	var follower: PathFollow3D
	var hp: int
	var speed: float
	var breach: int
	var route_length: float
	var wave: int
	var id: int

class Tower:
	var mesh: Node3D
	var cooldown := 0
	var flash: MeshInstance3D
	var appearance: Node3D
	var radius := TOWER_RANGE
	var damage := 20
	var fire_ticks := FIRE_TICKS

var run: Run
var _director: Director
var _placement: Placement
var _camera: Camera3D
var _routes: Dictionary[StringName,Path3D] = {}
var _pads: Dictionary[StringName, MeshInstance3D] = {}
var _enemies: Dictionary[int, Enemy] = {}
var _towers: Dictionary[StringName, Tower] = {}
var _killed := 0
var _breached := 0

func bind(phase: Run, director: Director, routes: Dictionary[StringName,Path3D], pad_roots: Array[Node3D], camera: Camera3D) -> bool:
	run = phase
	_director = director
	_routes.assign(routes)
	_camera = camera
	var names: Array[StringName] = []
	for pads in pad_roots:
		for pad: MeshInstance3D in pads.get_children():
			_pads[pad.name] = pad
			names.append(pad.name)
	_placement = Placement.new()
	add_child(_placement)
	var prices: Dictionary[StringName, int] = {&"ballistic": TOWER_PRICE}
	if not _placement.configure(run,names,prices,150):
		return false
	_placement.purchase_committed.connect(_mount_tower)
	_placement.upgrade_committed.connect(_upgrade_tower)
	_placement.quote_changed.connect(func() -> void: changed.emit())
	_director.actor_spawned.connect(_spawn)
	run.fixed_tick.connect(_tick)
	run.phase_changed.connect(_phase_changed)
	return true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION and pick_pad(event.position):
		get_viewport().set_input_as_handled()

func pick_pad(pixel: Vector2) -> bool:
	if not is_instance_valid(_camera) or not _camera.is_current() or run.phase != Run.Phase.PREP:
		return false
	var hit: Variant = Plane(Vector3.UP,0.0).intersects_ray(_camera.project_ray_origin(pixel),_camera.project_ray_normal(pixel))
	if hit == null:
		return false
	for key in _pads:
		var pad := _pads[key]
		if not pad.is_visible_in_tree():
			continue
		var local: Vector3 = pad.to_local(hit)
		var bb := pad.get_aabb().grow(0.22)
		if local.x >= bb.position.x and local.x <= bb.end.x and local.z >= bb.position.z and local.z <= bb.end.z:
			if _placement.select_pad(key):
				feedback.emit("Pad selected" if not _towers.has(key) else ("Repeater · Tier %d" % tower_tier(key)))
				changed.emit()
				return true
	return false

func selected_pad() -> StringName: return _placement.selected_pad
func credits() -> int: return _placement.credits
func tower_count() -> int: return _towers.size()
func tower_tier(pad: StringName) -> int: return _placement.tier_at(pad)
func next_upgrade_price() -> int: return _placement.next_upgrade_price(selected_pad())
func killed() -> int: return _killed
func breached() -> int: return _breached
func home_health() -> int: return _director.home_health()
func inbound_count() -> int: return _director.pending_count()
func active_count() -> int: return _director.active_count()
func quote() -> Hud.Quote: return _placement.read_quote()
func pad_can_build() -> bool:
	return run.phase == Run.Phase.PREP and _pads.has(selected_pad()) and _pads[selected_pad()].is_visible_in_tree() and not _towers.has(selected_pad()) and credits() >= TOWER_PRICE
func maximum_progress() -> float:
	var greatest := 0.0
	for enemy in _enemies.values():
		greatest = maxf(greatest,enemy.follower.progress)
	return greatest

func preview_purchase() -> bool:
	if tower_tier(selected_pad()) > 0:
		return _placement.preview_upgrade() != null
	return _placement.preview(&"ballistic") != null
func confirm_purchase() -> bool:
	var q := _placement.read_quote()
	return q != null and _placement.confirm(q.pad,q.revision)
func cancel_purchase() -> void:
	_placement.cancel_quote()
func next_wave() -> bool:
	return run.begin_next_preparation()
func deploy() -> bool:
	var plan := Horde.wave_plan(run.wave)
	var roles: Dictionary[StringName,int] = {}
	roles.assign(plan.roles)
	var open_lanes: Array[StringName] = [&"north"]
	if run.wave >= 3:
		open_lanes.assign(_routes.keys())
	if not _director.deploy(4701+run.wave,roles,plan.cap,plan.spacing,plan.pack,plan.breath,open_lanes):
		return false
	_killed = 0
	_breached = 0
	for tower in _towers.values():
		tower.cooldown = 0
	changed.emit()
	return true

func _mount_tower(pad: StringName, _role: StringName, _price: int) -> void:
	var tower := Tower.new()
	var visual := Slot.new()
	add_child(visual)
	visual.global_position = _pads[pad].global_position + Vector3.UP * 0.14
	tower.appearance = visual.update_mesh(&"opening_tower",Slot.Kind.TOWER,null,false)
	tower.mesh = visual
	var flash := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.bottom_radius = 0.28
	ring.top_radius = 0.12
	ring.height = 0.24
	flash.mesh = ring
	flash.position = Vector3(0,1.24,0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ffe7a3")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.material_override = material
	flash.hide()
	visual.add_child(flash)
	tower.flash = flash
	_towers[pad] = tower
	feedback.emit("Repeater built")
	changed.emit()


func _upgrade_tower(pad: StringName, tier: int, _price: int) -> void:
	var tower := _towers[pad]
	var replacement := TierVisual.new().make_preview(tier)
	tower.appearance.hide()
	tower.appearance.queue_free()
	tower.mesh.add_child(replacement)
	tower.appearance = replacement
	tower.damage = 31 if tier == 2 else 44
	tower.radius = 10.0 if tier == 2 else 11.0
	tower.fire_ticks = 9 if tier == 2 else 8
	tower.flash.position.y = 1.53 if tier == 2 else 1.89
	feedback.emit("Repeater upgraded to tier %d" % tier)
	changed.emit()

func _spawn(wave: int, id: int, role: StringName, lane: StringName, _entry: Vector3) -> void:
	var enemy := Enemy.new()
	enemy.wave = wave
	enemy.id = id
	var profile := Horde.enemy_profile(role)
	enemy.speed = profile.speed
	enemy.hp = profile.hp
	enemy.breach = profile.breach
	enemy.route_length = _routes[lane].curve.get_baked_length()
	var follower := PathFollow3D.new()
	follower.rotation_mode = PathFollow3D.ROTATION_NONE
	follower.loop = false
	_routes[lane].add_child(follower)
	follower.h_offset = Horde.lateral_offset(wave,id)
	enemy.follower = follower
	var shape := Slot.new()
	follower.add_child(shape)
	shape.scale = profile.scale
	shape.update_mesh(role,Slot.Kind.INFECTED,null,false)
	_enemies[id] = enemy

func _tick(_seed: int, tick: int) -> void:
	if run.phase != Run.Phase.DEFENDING:
		return
	for tower in _towers.values():
		tower.flash.hide()
		tower.cooldown = maxi(0,tower.cooldown-1)
		if tower.cooldown > 0:
			continue
		var target := _target(tower.mesh.global_position,tower.radius)
		if target == null:
			continue
		tower.cooldown = tower.fire_ticks
		tower.flash.show()
		target.hp -= tower.damage
		if target.hp <= 0 and _director.resolve(target.wave,target.id):
			_killed += 1
			_remove(target)
	for enemy in _enemies.values():
		enemy.follower.progress += enemy.speed * Run.STEP_SECONDS
		if enemy.follower.progress_ratio >= 0.99999 and _director.resolve(enemy.wave,enemy.id,enemy.breach):
			_breached += 1
			_remove(enemy)
			if home_health() == 0:
				break
	if tick % 4 == 0:
		changed.emit()

func _target(at: Vector3, radius: float) -> Enemy:
	var best: Enemy
	var best_distance := INF
	var space := get_world_3d().direct_space_state
	for actor: Enemy in _enemies.values():
		var remaining := actor.route_length - actor.follower.progress
		if best != null and not Targeting.prefers(remaining,actor.id,best_distance,best.id):
			continue
		if not Targeting.reachable(space,at,actor.follower.global_position,radius):
			continue
		best = actor
		best_distance = remaining
	return best

func _remove(actor: Enemy) -> void:
	_enemies.erase(actor.id)
	actor.follower.hide()
	actor.follower.queue_free()

func _phase_changed(_before: int, after: int) -> void:
	if after == Run.Phase.REPORT:
		_placement.award_clear(run.wave,WAVE_REWARD)
		feedback.emit("Wave cleared  +%d credits" % WAVE_REWARD)
	elif after == Run.Phase.DEFEAT:
		feedback.emit("The gate fell")
		for actor in _enemies.values():
			_remove(actor)
	if after == Run.Phase.REPORT or after == Run.Phase.DEFEAT:
		for tower in _towers.values():
			tower.flash.hide()
	changed.emit()
