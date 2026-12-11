extends Node3D
## Thin playable vertical-slice proof. Only vetted native scenes and fallback meshes.
const Run := preload("res://scripts/run_controller.gd")
const Placement := preload("res://scripts/placement_transaction.gd")
const Director := preload("res://scripts/world/encounter_director.gd")
const Queue := preload("res://scripts/wave_queue.gd")
const Checkpoint := preload("res://scripts/world/prep_checkpoint_store.gd")
const Slot := preload("res://scripts/visual_slot.gd")
const Targeting := preload("res://scripts/world/tower_targeting.gd")
const TierVisual := preload("res://scripts/tower_tier_visual.gd")
const Hud := preload("res://scripts/hud_port.gd")
const Horde := preload("res://scripts/world/horde_rules.gd")
const Roles := preload("res://scripts/world/tower_roles.gd")
const FiringHead := preload("res://scripts/world/turret_firing_head.gd")
const WalkerSkin := preload("res://scripts/world/walker_skin.gd")
const TOWER_RANGE := 9.0
const FIRE_TICKS := 10
const WAVE_REWARD := 35
signal changed
signal preparation_restored
signal checkpoint_wanted
signal feedback(text: String)

class Enemy:
	var follower: PathFollow3D
	var skin: Node3D
	var hp: int
	var speed: float
	var breach: int
	var armor: int
	var slow_ticks := 0
	var route_length: float
	var wave: int
	var id: int

class Tower:
	var mesh: Node3D
	var cooldown := 0
	var firing_head: FiringHead
	var appearance: Node3D
	var role: StringName = &"ballistic"
	var chill_ticks := 0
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
var _detailed_walkers := 0
var _walker_readability: ShaderMaterial
var _walker_night_mix := 0.0
var _killed := 0
var _breached := 0
var _wave_spent := 0
var _wave_repaired := 0
var _wave_damage := 0
var _wave_initial_gate := 100
var _wave_total := 0
var _last_report: Dictionary = {}
var _restored := false
var _resume_pending := false
var _build_role: StringName = &"ballistic"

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
	var prices: Dictionary[StringName, int] = {}
	prices.assign(Roles.PRICES)
	if not _placement.configure(run,names,prices,150):
		return false
	_placement.purchase_committed.connect(_mount_tower)
	_placement.upgrade_committed.connect(_upgrade_tower)
	_placement.quote_changed.connect(func() -> void: changed.emit())
	_director.actor_spawned.connect(_spawn)
	run.fixed_tick.connect(_tick)
	run.phase_changed.connect(_phase_changed)
	return true

func bind_walker_readability(sky: Node) -> void:
	_walker_readability = WalkerSkin.readability_material()
	_walker_night_mix = sky.night_feature_weight
	_walker_readability.set_shader_parameter("night_mix",_walker_night_mix)
	sky.hour_changed.connect(func(_hour: float) -> void:
		var weight: float = sky.night_feature_weight
		if not is_equal_approx(_walker_night_mix,weight):
			_walker_night_mix = weight
			_walker_readability.set_shader_parameter("night_mix",weight)
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION and pick_pad(event.position):
		get_viewport().set_input_as_handled()

func pick_pad(pixel: Vector2) -> bool:
	if _resume_pending or not is_instance_valid(_camera) or not _camera.is_current() or run.phase != Run.Phase.PREP:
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
				feedback.emit("Pad selected" if not _towers.has(key) else ("%s · Tier %d" % [Roles.label(_towers[key].role),tower_tier(key)]))
				changed.emit()
				return true
	return false

func selected_pad() -> StringName: return _placement.selected_pad
func credits() -> int: return _placement.credits
func tower_count() -> int: return _towers.size()

func tower_view_anchors() -> Array[Node3D]:
	var anchors: Array[Node3D] = []
	for tower in _towers.values():
		if is_instance_valid(tower.firing_head):
			anchors.append(tower.firing_head.view_anchor())
	return anchors
func tower_tier(pad: StringName) -> int: return _placement.tier_at(pad)
func next_upgrade_price() -> int: return _placement.next_upgrade_price(selected_pad())
func killed() -> int: return _killed
func breached() -> int: return _breached
func home_health() -> int: return _director.home_health()
func inbound_count() -> int: return _director.pending_count()
func active_count() -> int: return _director.active_count()
func quote() -> Hud.Quote: return _placement.read_quote()
func pad_can_build() -> bool:
	return run.phase == Run.Phase.PREP and _pads.has(selected_pad()) and _pads[selected_pad()].is_visible_in_tree() and not _towers.has(selected_pad()) and credits() >= int(Roles.PRICES[_build_role])
func maximum_progress() -> float:
	var greatest := 0.0
	for enemy in _enemies.values():
		greatest = maxf(greatest,enemy.follower.progress)
	return greatest


func repair_offer() -> int:
	if _resume_pending or run.phase != Run.Phase.PREP or run.simulation_paused or home_health() <= 0:
		return 0
	return mini(25,mini(100-home_health(),credits()))

func repair_gate() -> bool:
	var points := repair_offer()
	if points <= 0 or not _placement.debit_preparation_service(points):
		return false
	# Both checks use the same PREP state, with no callbacks before health is restored.
	if not _director.restore_gate(points):
		push_error("Gate repair transaction invariant failed.")
		return false
	_wave_spent += points
	_wave_repaired += points
	feedback.emit("Gate repaired +%d" % points)
	changed.emit()
	checkpoint_wanted.emit()
	return true

func last_report() -> Dictionary:
	return _last_report.duplicate()

func build_role() -> StringName:
	return _build_role

func select_role(role: StringName) -> bool:
	if _resume_pending or run.phase != Run.Phase.PREP or not Roles.PRICES.has(role):
		return false
	if _build_role != role:
		_build_role = role
		_placement.cancel_quote()
		changed.emit()
	return true

func preview_purchase() -> bool:
	if _resume_pending:
		return false
	if tower_tier(selected_pad()) > 0:
		return _placement.preview_upgrade() != null
	return _placement.preview(_build_role) != null
func confirm_purchase() -> bool:
	var q := _placement.read_quote()
	return not _resume_pending and q != null and _placement.confirm(q.pad,q.revision)
func cancel_purchase() -> void:
	_placement.cancel_quote()
func next_wave() -> bool:
	return run.begin_next_preparation()
func only_support_towers() -> bool:
	if _towers.is_empty():
		return false
	for tower in _towers.values():
		if tower.role != &"frost":
			return false
	return true


func wave_forecast() -> Dictionary:
	var next := Horde.wave_plan(run.wave)
	var fronts: Array[StringName] = [&"north"]
	if run.wave >= 3:
		fronts.assign(_routes.keys())
		fronts = Queue.order_fronts(fronts,&"north")
	next["fronts"] = fronts
	var totals: Dictionary[StringName,int] = {}
	for i in range(int(next.total)):
		var id := fronts[Queue.front_index(i,fronts.size())]
		totals[id] = totals.get(id,0)+1
	next["front_totals"] = totals
	return next

func deploy() -> bool:
	if _resume_pending:
		return false
	var plan := wave_forecast()
	var roles: Dictionary[StringName,int] = {}
	roles.assign(plan.roles)
	var open_lanes: Array[StringName] = []
	open_lanes.assign(plan.fronts)
	var leading := &"north" if open_lanes.size() > 1 else &""
	var closing: StringName = plan.get("closing_role",&"")
	if not _director.deploy(4701+run.wave,roles,plan.cap,plan.spacing,plan.pack,plan.breath,open_lanes,leading,closing):
		return false
	_killed = 0
	_breached = 0
	_wave_damage = 0
	_wave_initial_gate = home_health()
	_wave_total = plan.total
	for tower in _towers.values():
		tower.cooldown = 0
	changed.emit()
	return true

func _mount_tower(pad: StringName, role: StringName, price: int) -> void:
	_wave_spent += price
	var tower := Tower.new()
	var visual := Slot.new()
	add_child(visual)
	visual.global_position = _pads[pad].global_position + Vector3.UP * 0.14
	tower.role = role
	var skin := visual.update_mesh(role,Slot.Kind.TOWER,null,false)
	if role != &"ballistic":
		var per_role := skin.material_override.duplicate() as StandardMaterial3D
		per_role.albedo_color = Roles.tint(role)
		skin.material_override = per_role
		skin.scale = Vector3(0.68,1.42,0.68) if role==&"precision" else Vector3(1.25,0.76,1.25)
	tower.appearance = skin
	_set_tower_stats(tower,1)
	tower.mesh = visual
	tower.firing_head = FiringHead.new()
	visual.add_child(tower.firing_head)
	tower.firing_head.bind(role)
	_towers[pad] = tower
	feedback.emit("%s built" % Roles.label(role))
	changed.emit()
	if price>0:
		checkpoint_wanted.emit()


func _upgrade_tower(pad: StringName, tier: int, price: int) -> void:
	_wave_spent += price
	var tower := _towers[pad]
	var replacement := TierVisual.new().make_preview(tier)
	tower.appearance.hide()
	tower.appearance.queue_free()
	tower.mesh.add_child(replacement)
	tower.appearance = replacement
	if tower.role != &"ballistic":
		var toned := StandardMaterial3D.new()
		toned.albedo_color = Roles.tint(tower.role)
		for part in replacement.get_children():
			if part is MeshInstance3D:
				part.material_override = toned
	_set_tower_stats(tower,tier)
	tower.firing_head.set_tier(tier)
	feedback.emit("%s upgraded to tier %d" % [Roles.label(tower.role),tier])
	changed.emit()
	if price>0:
		checkpoint_wanted.emit()

func _set_tower_stats(tower: Tower, tier: int) -> void:
	var stats := Roles.stats(tower.role,tier)
	tower.damage = stats.damage
	tower.radius = stats.radius
	tower.fire_ticks = stats.cooldown
	tower.chill_ticks = stats.chill

func _spawn(wave: int, id: int, role: StringName, lane: StringName, _entry: Vector3) -> void:
	var enemy := Enemy.new()
	enemy.wave = wave
	enemy.id = id
	var profile := Horde.enemy_profile(role)
	enemy.speed = profile.speed
	enemy.hp = profile.hp
	enemy.breach = profile.breach
	enemy.armor = 12 if role == &"brute" else 0
	enemy.route_length = _routes[lane].curve.get_baked_length()
	var follower := PathFollow3D.new()
	follower.rotation_mode = PathFollow3D.ROTATION_NONE
	follower.loop = false
	_routes[lane].add_child(follower)
	follower.h_offset = Horde.lateral_offset(wave,id)
	enemy.follower = follower
	if role == &"walker" and _detailed_walkers < WalkerSkin.MAX_ACTIVE:
		enemy.skin = WalkerSkin.mount(follower,id,wave == 1 and id == 1,_walker_readability)
	if enemy.skin != null:
		_detailed_walkers += 1
	else:
		var shape := Slot.new()
		follower.add_child(shape)
		shape.scale = profile.scale
		shape.update_mesh(role,Slot.Kind.INFECTED,null,false)
	_enemies[id] = enemy

func _tick(_seed: int, tick: int) -> void:
	if run.phase != Run.Phase.DEFENDING:
		return
	for tower in _towers.values():
		tower.firing_head.step()
		tower.cooldown = maxi(0,tower.cooldown-1)
		if tower.cooldown > 0:
			continue
		var target := _target(tower.mesh.global_position,tower.radius)
		if target == null:
			continue
		tower.cooldown = tower.fire_ticks
		tower.firing_head.fire(target.follower.global_position)
		var impact := Roles.damage_against(tower.role,tower.damage,target.armor)
		_wave_damage += mini(target.hp,impact)
		target.hp -= impact
		target.slow_ticks = maxi(target.slow_ticks,tower.chill_ticks)
		if target.hp <= 0 and _director.resolve(target.wave,target.id):
			_killed += 1
			_remove(target)
	for enemy in _enemies.values():
		var pace: float = 0.62 if enemy.slow_ticks > 0 else 1.0
		enemy.follower.progress += enemy.speed * pace * Run.STEP_SECONDS
		if is_instance_valid(enemy.skin):
			WalkerSkin.update_heading(enemy.follower,enemy.skin,pace)
		enemy.slow_ticks = maxi(0,enemy.slow_ticks-1)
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
	if not _enemies.erase(actor.id):
		return
	if is_instance_valid(actor.skin):
		_detailed_walkers = maxi(0,_detailed_walkers-1)
	actor.follower.hide()
	actor.follower.queue_free()

func _phase_changed(_before: int, after: int) -> void:
	if after == Run.Phase.PREP:
		_wave_spent = 0
		_wave_repaired = 0
	elif after == Run.Phase.REPORT:
		var earned := WAVE_REWARD if _placement.award_clear(run.wave,WAVE_REWARD) else 0
		_record_report(earned)
		if earned>0:
			checkpoint_wanted.emit()
		feedback.emit("Wave cleared  +%d credits" % earned)
	elif after == Run.Phase.DEFEAT:
		_record_report(0)
		feedback.emit("The gate fell")
		for actor in _enemies.values():
			_remove(actor)
	if after == Run.Phase.REPORT or after == Run.Phase.DEFEAT:
		for tower in _towers.values():
			tower.firing_head.clear()
	changed.emit()


func _record_report(earned: int) -> void:
	_last_report = {"wave":run.wave, "earned":earned, "spent":_wave_spent,
		"repaired":_wave_repaired, "stopped":_killed, "breached":_breached, "gate":home_health(),
		"seconds":run.encounter_tick*Run.STEP_SECONDS,"net":earned-_wave_spent,
		"damage":_wave_damage,"gate_loss":_wave_initial_gate-home_health(),
		"unresolved":maxi(0,_wave_total-_killed-_breached),"cleared":run.phase==Run.Phase.REPORT}


func checkpoint_snapshot() -> Dictionary:
	if not is_instance_valid(run) or not run.phase in [Run.Phase.PREP,Run.Phase.REPORT] or home_health() <= 0:
		return {}
	var cleared := run.phase == Run.Phase.REPORT
	return Checkpoint.validate({"version":1,"wave":run.wave+(1 if cleared else 0),
		"credits":credits(),"gate":home_health(),"spent":0 if cleared else _wave_spent,
		"repaired":0 if cleared else _wave_repaired,"towers":_placement.checkpoint_layout()})

func can_restore_preparation() -> bool:
	return not _restored and run.phase == Run.Phase.PREP and run.wave == 1 and run.encounter_tick == 0 and _towers.is_empty() and credits() == 150 and not run.simulation_paused

func restore_preparation(raw: Dictionary) -> bool:
	if not can_restore_preparation():
		return false
	var clean := Checkpoint.validate(raw)
	if clean.is_empty():
		return false
	for item in clean.towers:
		if not _pads.has(StringName(item.pad)):
			return false
	# Up-front validation uses the same pad and role registry as the stores.
	if not run.restore_preparation_wave(clean.wave) or not _placement.restore_preparation(clean.towers,clean.credits) or not _director.restore_preparation_gate(clean.gate):
		return false
	_restored = true
	for item in clean.towers:
		_mount_tower(StringName(item.pad),StringName(item.role),0)
		if item.tier > 1:
			_upgrade_tower(StringName(item.pad),item.tier,0)
	_wave_spent = clean.spent
	_wave_repaired = clean.repaired
	preparation_restored.emit()
	changed.emit()
	return true


func set_resume_pending(value: bool) -> void:
	_resume_pending = value
	changed.emit()
