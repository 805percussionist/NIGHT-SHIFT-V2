extends Node3D
class_name NightShiftReuseCombatFX
@export_range(1, 24) var max_effects := 8
var active: Array[Node3D] = []
func burst(at: Vector3, kind: String = "explosion") -> void:
	while active.size() >= max_effects:
		var oldest: Node3D = active.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
	var root := Node3D.new()
	add_child(root)
	root.global_position = at
	active.append(root)
	var explosion := kind == "explosion"
	var light := OmniLight3D.new()
	light.light_color = Color("#FFB45A")
	light.light_energy = 4.0 if explosion else 2.0
	light.omni_range = 10.0 if explosion else 3.0
	root.add_child(light)
	var tween := root.create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.24 if explosion else 0.08)
	_particles(root, Color("#FFB45A"), 24 if explosion else 5, 0.45, 7.0 if explosion else 2.0, 0.055, true)
	if explosion:
		_particles(root, Color("#45474A"), 16, 1.8, 2.5, 0.35, false)
		_particles(root, Color("#776858"), 12, 1.2, 4.0, 0.09, false)
	get_tree().create_timer(2.2).timeout.connect(func():
		if is_instance_valid(root):
			active.erase(root)
			root.queue_free())
func _particles(root: Node3D, tint: Color, count: int, lifetime: float, speed: float, size: float, glowing: bool) -> void:
	var p := GPUParticles3D.new()
	p.emitting = false
	p.amount = count
	p.lifetime = lifetime
	p.one_shot = true
	p.explosiveness = 1.0
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3.UP
	process.spread = 160.0
	process.initial_velocity_min = speed * 0.3
	process.initial_velocity_max = speed
	process.gravity = Vector3(0, -4.0 if glowing or size < 0.2 else 0.4, 0)
	p.process_material = process
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if glowing:
		mat.emission_enabled = true
		mat.emission = tint
	mesh.material = mat
	p.draw_pass_1 = mesh
	root.add_child(p)
	p.emitting = true
