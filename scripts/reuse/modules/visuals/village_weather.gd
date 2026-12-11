extends Node3D
class_name NightShiftReuseVillageWeather
@export var follow_target: Node3D
@export_range(0.0, 1.0) var intensity := 0.6
@export var enabled := true
var rain: CPUParticles3D
var ash: CPUParticles3D
func _ready() -> void:
	rain = _make_particles(true)
	ash = _make_particles(false)
func _process(_delta: float) -> void:
	if is_instance_valid(follow_target):
		global_position = follow_target.global_position
	rain.emitting = enabled and intensity > 0.01
	ash.emitting = enabled
	var desired_amount := maxi(1, roundi(320.0 * intensity))
	if rain.amount != desired_amount:
		rain.amount = desired_amount
func _make_particles(is_rain: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 320 if is_rain else 40
	p.lifetime = 1.2 if is_rain else 5.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(16, 0.5, 16)
	p.position.y = 12.0 if is_rain else 2.0
	p.direction = Vector3(0.12, -1, 0) if is_rain else Vector3(1, 0.15, 0)
	p.spread = 8.0 if is_rain else 45.0
	p.initial_velocity_min = 10.0 if is_rain else 0.2
	p.initial_velocity_max = 14.0 if is_rain else 0.7
	p.gravity = Vector3(0,-2,0) if is_rain else Vector3.ZERO
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.012, 0.22, 0.012) if is_rain else Vector3.ONE * 0.025
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.65,0.75,0.83,0.35) if is_rain else Color(0.7,0.65,0.52,0.5)
	mesh.material = mat
	p.mesh = mesh
	add_child(p)
	return p
