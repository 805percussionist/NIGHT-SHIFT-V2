extends SceneTree
## Test the mounted 60-second visual clock and real run phase events.
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
func _initialize() -> void:
	_verify.call_deferred()
func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var sky := scene.get_node("SolarSky")
	var run := scene.get_node("RunController") as Run
	for conn in run.fixed_tick.get_connections():
		run.fixed_tick.disconnect(conn.callable)
	for conn in run.phase_changed.get_connections():
		if conn.callable.get_object() != sky:
			run.phase_changed.disconnect(conn.callable)
	run.set_physics_process(false)
	sky.set_process(false)
	var sun := scene.get_node("BlockoutSun") as DirectionalLight3D
	var camera := root.get_camera_3d()
	var pose := camera.global_transform
	var credits: int = scene.get_node("FirstDefense").credits()
	var ok := is_equal_approx(float(sky.hour),10.0) and sun.light_energy > 0.5
	ok = ok and run.begin_defense(7)
	sky.advance_atmosphere(15)
	ok = ok and sky.night_feature_weight > 0.0 and sky.night_feature_weight < 0.5
	ok = ok and is_equal_approx(float(sky.transition_progress),0.25)
	run.set_simulation_paused(true)
	var before: float = sky.hour
	sky.advance_atmosphere(20)
	ok = ok and sky.hour==before and is_equal_approx(float(sky.transition_progress),0.25)
	run.set_simulation_paused(false)
	# A short wave ends before dusk, but the minute-long sunset finishes.
	run.advance_seconds(0.05)
	ok = ok and run.publish_wave_state(0,0,100)
	ok = ok and run.begin_next_preparation()
	sky.advance_atmosphere(15)
	ok = ok and is_equal_approx(float(sky.night_feature_weight),0.5)
	sky.advance_atmosphere(29)
	ok = ok and sky.phase_name=="DUSK" and sky.night_feature_weight<1.0
	sky.advance_atmosphere(1)
	ok = ok and absf(sky.hour-21.5)<0.02 and sky.phase_name=="DAWN"
	ok = ok and sun.light_energy<0.05 and not sky.dawn_mix().birds_allowed
	run.set_simulation_paused(true)
	sky.advance_atmosphere(10)
	ok = ok and absf(sky.hour-21.5)<0.02
	run.set_simulation_paused(false)
	sky.advance_atmosphere(60.0*14.0/52.0)
	ok = ok and absf(sky.hour-6.0)<0.02 and not sky.dawn_mix().birds_allowed
	sky.advance_atmosphere(60.0*13.0/52.0+0.01)
	ok = ok and sky.dawn_mix().birds_allowed
	sky.advance_atmosphere(59.0-60.0*27.0/52.0-0.01)
	ok = ok and sky.phase_name=="DAWN" and sky.day_feature_weight<1.0
	sky.advance_atmosphere(1.0)
	ok = ok and absf(sky.hour-10.0)<0.02 and sky.phase_name=="DAYLIGHT"
	ok = ok and sky.day_feature_weight==1.0 and sky.night_feature_weight==0.0
	ok = ok and run.wave==2 and run.phase==Run.Phase.PREP and camera.global_transform==pose
	ok = ok and scene.get_node("FirstDefense").credits()==credits
	ok = ok and run.begin_defense(8) and sky.weather_name=="LOW MIST"
	sky.advance_atmosphere(30)
	ok = ok and is_equal_approx(float(sky.night_feature_weight),0.5)
	sky.advance_atmosphere(30)
	ok = ok and sky.phase_name=="NIGHT" and absf(sky.hour-21.5)<0.02
	run.advance_seconds(0.05)
	ok = ok and run.publish_wave_state(0,0,100) and run.begin_next_preparation()
	sky.advance_atmosphere(26)
	before = sky.hour
	var night_weight: float = sky.night_feature_weight
	ok = ok and run.begin_defense(9) and sky.hour==before and sky.night_feature_weight==night_weight
	sky.advance_atmosphere(60)
	ok = ok and sky.phase_name=="NIGHT" and sky.night_feature_weight==1.0
	run.advance_seconds(0.05)
	ok = ok and run.publish_wave_state(1,1,0)
	before = sky.hour
	sky.advance_atmosphere(55)
	ok = ok and sky.hour==before and not sky.dawn_mix().birds_allowed
	scene.free()
	if not ok:
		printerr("DAY/NIGHT FAIL: minute transitions, pause, feature blend, weather, short wave or isolation failed")
		quit(1)
		return
	print("DAY/NIGHT PASS: 60s each, feature blend, scaled dawn cues, short waves, pause, redeploy and defeat; camera and credits unchanged.")
	quit()
