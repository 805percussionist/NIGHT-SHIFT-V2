extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
const State := preload("res://scripts/world/settlement_state.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var details := scene.get_node("SurvivorCampDetails")
	var settlement := scene.get_node("SettlementGrowth")
	var run := scene.get_node("RunController") as Run
	var sky := scene.get_node("SolarSky")
	var river := scene.get_node("RiverDressing")
	var landmarks := scene.get_node("VillageLandmarks")
	var fronts: Array = scene.get_node("ExpansionFronts").routes.values()
	fronts.append(scene.get_node("NorthLane/NorthRoute"))
	var ok: bool = details.get_node("WaterAndSupplies").visible and not details.get_node("RainwaterShelter").visible
	ok = ok and not details.get_node("DryingRack").visible and not details.get_node("StorehouseFinish").visible and not details.get_node("BridgekeeperStation").visible
	ok = ok and not landmarks.get_node("PottedBonsai").visible and details.dust_burst_count==0
	for id in details.footprints:
		var parcel: Rect2 = details.footprints[id]
		for reserved: Rect2 in landmarks.footprints:
			if parcel.intersects(reserved):
				printerr("Camp parcel overlaps a reserved GLB site: ",id," ",parcel," vs ",reserved)
				ok = false
	var count := 0
	for id in details.part_bounds:
		count += details.batches[id]
		for box: AABB in details.part_bounds[id]:
			if not box.position.is_finite() or (box.position.x < 6.4 and box.end.x > -6.4):
				printerr("Camp part encroaches opening strip: ",id,": ",box)
				ok = false
			for point in [box.position,box.end,Vector3(box.position.x,0,box.end.z),Vector3(box.end.x,0,box.position.z)]:
				if river.distance_to_center(point) < 2.75:
					printerr("Camp part in river: ",id,": ",point)
					ok = false
			for route: Path3D in fronts:
				for p in route.curve.get_baked_points():
					if Rect2(box.position.x,box.position.z,box.size.x,box.size.z).grow(2.25).has_point(Vector2(p.x,p.z)):
						printerr("Camp part near route: ",id,": ",p)
						ok = false
	ok = ok and count==505 and details.find_children("*","CollisionObject3D",true,false).is_empty()
	ok = ok and settlement.build("lanterns") and details.get_node("RainwaterShelter").visible and details.dust_burst_count==1
	ok = ok and not settlement.build("lanterns") and details.dust_burst_count==1
	for wave in range(1,6):
		settlement.state.record_clear(wave)
	ok = ok and settlement.build("stoop") and details.get_node("DryingRack").visible and landmarks.get_node("PottedBonsai").visible and landmarks.get_node("FloweringBonsai").visible and landmarks.get_node("GardenBonsai").visible
	ok = ok and details.dust_burst_count==2
	details.dust_enabled = false
	ok = ok and settlement.build("shack") and details.get_node("StorehouseFinish").visible and details.get_node("BridgekeeperStation").visible
	ok = ok and details.dust_burst_count==2 and settlement.state.materials()==0
	# Rebinding persisted projects is idempotent and never replays a dust burst.
	var path := "user://camp_art_state.json"
	var stored := State.new()
	stored.open(path)
	stored.record_clear(5)
	for id in ["lanterns","stoop","shack"]:
		ok = ok and stored.build(id)
	var restored := State.new()
	restored.open(path)
	details.sync(restored)
	ok = ok and details.get_node("BridgekeeperStation").visible and details.dust_burst_count==2
	# Lanterns actually follow the authoritative minute-long visual fade; no
	# additional point lights/shadows during daylight.
	var lamps := details.find_children("*","OmniLight3D",true,false)
	ok = ok and lamps.size()==3
	for lamp: OmniLight3D in lamps:
		ok = ok and not lamp.visible and lamp.light_energy==0.0 and not lamp.shadow_enabled
	run.set_physics_process(false)
	sky.set_process(false)
	ok = ok and run.begin_defense(9)
	sky.advance_atmosphere(30)
	details._refresh_weather()
	for lamp: OmniLight3D in lamps:
		ok = ok and lamp.visible and lamp.light_energy>0.25 and lamp.light_energy<0.4
	sky.advance_atmosphere(30)
	details._refresh_weather()
	for lamp: OmniLight3D in lamps:
		ok = ok and lamp.visible and lamp.light_energy>0.55 and lamp.light_energy<0.72
	# Three ink-marked and three unmarked cloth sheets use the same shader.
	var cloths := details.find_children("*","MeshInstance3D",true,false)
	ok = ok and cloths.size()==6
	var ink_count := 0
	for sheet: MeshInstance3D in cloths:
		ok = ok and sheet.material_override is ShaderMaterial and not sheet.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].is_empty()
		ink_count += int(sheet.material_override.get_shader_parameter("ink_mark"))
		ok = ok and is_equal_approx(float(sheet.material_override.get_shader_parameter("wind_time")),float(sky.visual_elapsed))
	ok = ok and ink_count==3
	# Dust is a small bounded single-shot, not an economy or gameplay effect.
	var dust := details.get_node("ConstructionDust") as CPUParticles3D
	ok = ok and dust.one_shot and dust.amount==14 and is_equal_approx(dust.lifetime,0.7)
	run.set_simulation_paused(true)
	details._process(0)
	ok = ok and dust.speed_scale==0.0
	scene.free()
	if not ok:
		printerr("SURVIVOR CAMP FAIL: progression, geometry, lights, dust or persistence")
		quit(1)
		return
	print("SURVIVOR CAMP PASS: ",count," batched decorative parts, 6 cloth sheets, 3 faded lights, 3 licensed bonsai unlocks; safe routes, water, persistent upgrades and one-time dust.")
	quit()
