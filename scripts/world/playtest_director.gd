extends Node3D
const HordeController = preload("res://scripts/infected/horde_controller.gd")
const Difficulty = preload("res://scripts/infected/wave_difficulty.gd")
var difficulty = Difficulty.new()
var groups: Array[Dictionary] = []
var queued: Array[int] = []
var wave := 0
var health := 100
var credits := 100
var damage := 12.0
var cooldown := 0.0
var status: Label
var next_button: Button
var retry_button: Button
var upgrade: Button
@onready var clock = $Clock
@onready var zone = $DefenseZone
func _ready() -> void:
	clock.wave_requested.connect(_queue_wave)
	var hud := CanvasLayer.new()
	add_child(hud)
	var panel := VBoxContainer.new()
	panel.position = Vector2(20,20)
	hud.add_child(panel)
	status = Label.new()
	panel.add_child(status)
	next_button = Button.new()
	next_button.text = "NEW WAVE"
	next_button.custom_minimum_size = Vector2(220,64)
	panel.add_child(next_button)
	next_button.pressed.connect(func(): clock.request_wave())
	upgrade = Button.new()
	upgrade.text = "UPGRADE DAMAGE (50)"
	upgrade.custom_minimum_size = Vector2(220,64)
	panel.add_child(upgrade)
	upgrade.pressed.connect(func():
		if health > 0 and credits >= 50:
			credits -= 50
			damage += 5.0)
	retry_button = Button.new()
	retry_button.text = "RETRY"
	retry_button.custom_minimum_size = Vector2(220,64)
	panel.add_child(retry_button)
	retry_button.hide()
	retry_button.pressed.connect(func(): get_tree().reload_current_scene())
func _queue_wave() -> void:
	wave += 1
	queued.append(wave)
func _process(delta: float) -> void:
	if health <= 0:
		next_button.disabled = true
		upgrade.disabled = true
		retry_button.show()
		status.text = "DEFENSE LOST — restart game"
		for g in groups:
			for c in g.controllers: c.set_physics_process(false)
		clock.set_process(false)
		return
	if not queued.is_empty() and groups.size() < 4:
		_spawn_group(queued.pop_front())
	cooldown -= delta
	for g in groups.duplicate():
		var controllers: Array = g.controllers
		for c in controllers:
			_sync_visual(c)
			if cooldown <= 0.0:
				var target_id: int = c.target(Vector3(0,0,24),95.0)
				if target_id >= 0: c.hit(target_id,damage)
		if g.remaining == 0:
			groups.erase(g)
			for c in controllers: c.queue_free()
			credits += 25
			clock.complete_wave()
	if cooldown <= 0.0: cooldown = 0.3
	status.text = "Wave %d | Active %d | Queued %d | HQ %d | Credits %d" % [wave,groups.size(),queued.size(),health,credits]
func _spawn_group(number: int) -> void:
	var g := {"controllers":[],"remaining":3}
	groups.append(g)
	for i in range(3):
		var c = HordeController.new()
		c.lane = zone.get_node("DefenseLane%d" % i)
		add_child(c)
		var v := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.35
		capsule.height = 1.8
		mm.mesh = capsule
		mm.instance_count = 512
		mm.visible_instance_count = 0
		v.multimesh = mm
		c.add_child(v)
		c.set_meta("preview_visual",v)
		g.controllers.append(c)
		c.wave_completed.connect(func(kills: int, breaches: int):
			credits += kills
			health = maxi(0,health-breaches)
			g.remaining -= 1)
		if not c.begin_wave(floori(float(difficulty.count_for(number))/3.0) + (1 if i < difficulty.count_for(number)%3 else 0),difficulty.runners_for(number),number*31+i):
			g.remaining -= 1
func _sync_visual(c: Node) -> void:
	var v: MultiMeshInstance3D = c.get_meta("preview_visual")
	var positions: Dictionary = c.world_positions.positions
	var n := mini(positions.size(),512)
	v.multimesh.visible_instance_count = n
	var i := 0
	for p in positions.values():
		if i >= n: break
		v.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,p+Vector3.UP*0.9))
		i += 1
