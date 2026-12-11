extends Node3D
signal hour_changed(hour: float)
signal atmosphere_changed(phase_name: String, weather_name: String)
const Run := preload("res://scripts/run_controller.gd")
const Dawn := preload("res://scripts/world/dawn_timing.gd")
# NIGHTFALL battle_atmosphere.gd: weather sequence and staged dusk curve.
# Owner direction: both transitions take 60 seconds of unpaused visual time.
const TRANSITION_SECONDS := 60.0
const WEATHER := ["CLEAR", "LOW MIST", "LIGHT RAIN", "CEDAR WIND", "HEAVY RAIN"]
var _run: Run
var _dawn_elapsed := Dawn.FULL_DAY
var _transition_elapsed := TRANSITION_SECONDS
var _transition_start_hour := 10.0
var _transition_start_night := 0.0
var _transition_target_night := 0.0
var _weather := 0
var _weather_from := 0.0
var _weather_blend := 0.0
var _weather_elapsed := TRANSITION_SECONDS
var _dawn_pending := false
var _transition_active := false
var visual_elapsed := 0.0
var phase_name := "DAYLIGHT"
var night_feature_weight := 0.0
var day_feature_weight: float:
	get: return 1.0 - night_feature_weight
var transition_progress: float:
	get: return clampf(_transition_elapsed / TRANSITION_SECONDS, 0.0, 1.0)
var weather_name: String:
	get: return WEATHER[_weather]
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
	field_fill.light_color = Color("#b4c8e0")
	field_fill.shadow_enabled = false
	add_child(field_fill)
	apply_hour(hour)
func _process(delta: float) -> void:
	if is_instance_valid(_run):
		advance_atmosphere(delta)
	elif preview_cycle:
		visual_elapsed += delta
		apply_hour(hour + delta * 24.0 / maxf(seconds_per_day, 1.0))

func bind_run(run: Run) -> void:
	if is_instance_valid(_run):
		return
	_run = run
	_run.phase_changed.connect(_on_run_phase)

func _on_run_phase(before: int, after: int) -> void:
	if after == Run.Phase.DEFENDING:
		_dawn_pending = false
		var old_weather := _weather
		_weather = (maxi(1, _run.wave)-1) % WEATHER.size()
		if old_weather != _weather:
			_weather_from = _weather_blend
			_weather_elapsed = 0.0
			atmosphere_changed.emit(phase_name, weather_name)
		if not (_transition_active and _transition_target_night == 1.0) and night_feature_weight < 1.0:
			_begin_transition(1.0)
	elif after == Run.Phase.REPORT and before == Run.Phase.DEFENDING:
		# Short encounters don't cut sunset short. Complete dusk before beginning
		# the minute-long dawn; construction and deployment remain available.
		if _transition_active and _transition_target_night == 1.0:
			_dawn_pending = true
		else:
			_begin_transition(0.0)
	elif after == Run.Phase.DEFEAT:
		_dawn_pending = false
		_transition_active = false

func _begin_transition(target_night: float) -> void:
	_transition_start_hour = hour
	_transition_start_night = night_feature_weight
	_transition_target_night = target_night
	_transition_elapsed = 0.0
	_transition_active = true
	if target_night == 0.0:
		_dawn_elapsed = 0.0
		_set_phase_name("DAWN")
	else:
		_dawn_elapsed = Dawn.FULL_DAY
		_set_phase_name("SUNSET" if hour >= 6.0 and hour < 18.5 else "DUSK")

func advance_atmosphere(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0 or (is_instance_valid(_run) and (_run.simulation_paused or _run.phase == Run.Phase.DEFEAT)):
		return
	visual_elapsed += delta
	var old_blend := _weather_blend
	_weather_elapsed = minf(TRANSITION_SECONDS, _weather_elapsed + delta)
	_weather_blend = lerpf(_weather_from, float(_weather), smoothstep(0.0, TRANSITION_SECONDS, _weather_elapsed))
	var remaining := delta
	while _transition_active and remaining > 0.0:
		var step := minf(remaining, TRANSITION_SECONDS - _transition_elapsed)
		_transition_elapsed += step
		remaining -= step
		var progress := transition_progress
		night_feature_weight = lerpf(_transition_start_night, _transition_target_night, smoothstep(0.0, 1.0, progress))
		if _transition_target_night == 1.0:
			# Smoothly travel towards evening from the current time, including
			# a redeployment during dawn. No reset of an in-flight dusk.
			var travel := fposmod(21.5-_transition_start_hour+12.0,24.0)-12.0
			apply_hour(_transition_start_hour + travel*smoothstep(0.0,1.0,progress))
			if hour >= 18.5 or hour < 6.0:
				_set_phase_name("DUSK")
		else:
			# Reuse the original 52-second Nightfall timing curve at a slower
			# 60-second scale; sunrise and birds retain their relative order.
			_dawn_elapsed = progress * Dawn.FULL_DAY
			if _dawn_elapsed < Dawn.SUN_APPEARS:
				var travel := fposmod(6.0 - _transition_start_hour,24.0)
				apply_hour(_transition_start_hour+travel*smoothstep(0.0,Dawn.SUN_APPEARS,_dawn_elapsed))
			else:
				apply_hour(6.0+4.0*Dawn.rise(_dawn_elapsed))
		if progress >= 1.0:
			_transition_active = false
			_set_phase_name("NIGHT" if _transition_target_night == 1.0 else "DAYLIGHT")
			if _dawn_pending:
				_dawn_pending = false
				_begin_transition(0.0)
	# Refresh settled weather and lantern flicker even while the sun is still.
	if not _transition_active:
		if not is_equal_approx(old_blend, _weather_blend):
			apply_hour(hour)
		elif night_feature_weight > 0.01:
			hour_changed.emit(hour)

# Continuous art/FX contract: weights are complementary, and independent of
# gameplay state. HUD, village activity, lights and ambience can crossfade.
func is_transitioning() -> bool:
	return _transition_active

func atmosphere_mix() -> Dictionary:
	return {"day": day_feature_weight, "night": night_feature_weight,
		"progress": transition_progress, "phase": phase_name, "weather": weather_name}

func _set_phase_name(value: String) -> void:
	if phase_name != value:
		phase_name = value
		atmosphere_changed.emit(phase_name, weather_name)

# Audio envelopes imported from NIGHTFALL are available to V05 without
# loading uncleared audio or creating a second gameplay clock.
func dawn_mix() -> Dictionary:
	return {"bird_db": lerpf(-80.0, Dawn.bird_db(_dawn_elapsed), day_feature_weight), "birds_allowed": _dawn_elapsed >= Dawn.BIRDS_ENTER and day_feature_weight > 0.01 and (not is_instance_valid(_run) or _run.phase != Run.Phase.DEFEAT) and phase_name != "NIGHT" and not (_transition_active and _transition_target_night == 1.0 and day_feature_weight <= 0.15),
		"wind_db": Dawn.wind_db(_dawn_elapsed), "cue_db": Dawn.cue_db(_dawn_elapsed)}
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
	sky_material.set_shader_parameter("cloud_coverage", _sample_weather([0.0,0.12,0.22,0.16,0.35]))
	sky_material.set_shader_parameter("sun_direction", Vector3(cos(angle), elevation, 0.12).normalized())
	var env := world.environment
	var dusk_fill := twilight*(1.0-day)
	var light_day := day_feature_weight if _transition_active else day
	# Dead-Shift village_art_direction.gd moon/fog palette, adapted to V2.
	env.ambient_light_color = Color("#9aa9b6").lerp(Color("#fff0d3"), day)
	env.ambient_light_energy = lerpf(0.28, 0.75, light_day)+0.24*dusk_fill
	env.fog_light_color = horizon
	var weather_fog := _sample_weather([0.0,0.0011,0.00045,0.00025,0.00065])
	env.fog_density = lerpf(0.00085, 0.00045, light_day) + weather_fog
	# Distant atmospheric perspective without the legacy game's dense field fog.
	if is_instance_valid(field_fill):
		field_fill.light_energy = lerpf(0.5, 0.0, light_day)+0.22*dusk_fill
	if is_instance_valid(sun):
		var direction := Vector3(cos(angle), elevation, 0.12).normalized()
		sun.look_at_from_position(sun.global_position, sun.global_position - direction, Vector3.UP)
		sun.light_color = Color("#b0c4ee").lerp(Color("#fff0d2"), day).lerp(Color("#ffb478"), twilight * 0.7)
		sun.light_energy = maxf(0.0, elevation) * 1.4
		sun.shadow_enabled = elevation > 0.04
	hour_changed.emit(hour)

# Public continuous wind channel for weather-reactive environment details.
func wind_strength() -> float:
	return _sample_weather([0.45,0.38,0.60,0.95,0.88])

func _sample_weather(values: Array) -> float:
	var lo := clampi(floori(_weather_blend),0,values.size()-1)
	var hi := mini(lo+1, values.size()-1)
	return lerpf(float(values[lo]),float(values[hi]),(_weather_blend - floorf(_weather_blend)))
