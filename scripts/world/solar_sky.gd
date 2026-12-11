extends Node3D
signal hour_changed(hour: float)
@export var world: WorldEnvironment
@export var sun: DirectionalLight3D
@export_range(0.0, 24.0) var hour: float = 6.0
@export var preview_cycle: bool = false
@export var seconds_per_day: float = 360.0
var sky_material: ShaderMaterial
var field_fill: DirectionalLight3D
func _ready() -> void:
	if not is_instance_valid(world):
		return
	world.environment = Environment.new() if world.environment == null else world.environment.duplicate() as Environment
	var env := world.environment
	sky_material = ShaderMaterial.new()
	sky_material.shader = preload("res://scripts/world/sky_atmosphere.gdshader")
	var sky := Sky.new()
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.sky_material = sky_material
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	field_fill = DirectionalLight3D.new()
	field_fill.name = "FieldFill"
	field_fill.rotation_degrees = Vector3(-61.0, -25.0, 0.0)
	field_fill.light_color = Color("#becdee")
	field_fill.shadow_enabled = false
	add_child(field_fill)
	apply_hour(hour)
func _process(delta: float) -> void:
	if preview_cycle:
		apply_hour(hour + delta * 24.0 / maxf(seconds_per_day, 1.0))
func apply_hour(value: float) -> void:
	hour = fposmod(value, 24.0)
	if sky_material == null or not is_instance_valid(world):
		return
	var angle := (hour - 6.0) * TAU / 24.0
	var elevation := sin(angle)
	var day := smoothstep(-0.12, 0.28, elevation)
	var twilight := 1.0 - smoothstep(0.0, 0.35, absf(elevation))
	var horizon := Color("#28354d").lerp(Color("#c4d2ce"), day).lerp(Color("#e6a16b"), twilight * 0.8)
	sky_material.set_shader_parameter("zenith", Color("#10182c").lerp(Color("#6595b0"), day))
	sky_material.set_shader_parameter("horizon", horizon)
	sky_material.set_shader_parameter("night", 1.0 - day)
	sky_material.set_shader_parameter("sun_direction", Vector3(cos(angle), elevation, 0.12).normalized())
	var env := world.environment
	var dusk_fill := twilight*(1.0-day)
	env.ambient_light_color = Color("#8594bc").lerp(Color("#fff0d3"), day)
	env.ambient_light_energy = lerpf(0.28, 0.75, day)+0.24*dusk_fill
	env.fog_light_color = horizon
	env.fog_density = lerpf(0.0008, 0.0005, day)
	if is_instance_valid(field_fill):
		field_fill.light_energy = lerpf(0.5, 0.0, day)+0.22*dusk_fill
	if is_instance_valid(sun):
		var direction := Vector3(cos(angle), elevation, 0.12).normalized()
		sun.look_at_from_position(sun.global_position, sun.global_position - direction, Vector3.UP)
		sun.light_color = Color("#b0c4ee").lerp(Color("#fff0d2"), day).lerp(Color("#ffb478"), twilight * 0.7)
		sun.light_energy = maxf(0.0, elevation) * 1.4
		sun.shadow_enabled = elevation > 0.04
	hour_changed.emit(hour)
