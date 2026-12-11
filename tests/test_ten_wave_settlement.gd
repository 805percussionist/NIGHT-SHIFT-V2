extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var first := await play(false)
	var mixed := await play(true)
	if not first or not mixed:
		quit(1)
		return
	print("TEN-WAVE PASS: two different openings, all three camp projects, unique residents, and both runs clear wave ten.")
	quit()

func play(mixed: bool) -> bool:
	var opening := Boot.instantiate()
	root.add_child(opening)
	var run := opening.get_node("RunController") as Run
	var defense := opening.get_node("FirstDefense")
	var camp := opening.get_node("SettlementGrowth")
	var forecast := opening.get_node("DefenseControls/Bar/Row/Forecast") as Label
	run.set_physics_process(false)
	var plan := "precision/frost" if mixed else "two repeaters"
	var entries: Array[StringName] = []
	var cast: Array[StringName] = []
	opening.get_node("EncounterDirector").actor_spawned.connect(func(_wave:int,_id:int,role:StringName,lane:StringName,_where:Vector3)->void:
		entries.append(lane)
		cast.append(role))
	var ok: bool = camp.build("lanterns")
	ok = ok and buy(opening,defense,"NorthLane/Pads/NorthWestForward",&"precision" if mixed else &"ballistic")
	ok = ok and buy(opening,defense,"NorthLane/Pads/NorthEastRear",&"frost" if mixed else &"ballistic")
	if not ok:
		printerr(plan," could not place its opening")
		opening.free()
		return false
	for wave in range(1,11):
		defense.repair_gate()
		if wave==3:
			ok = ok and camp.build("stoop")
		if wave==6:
			ok = ok and camp.build("shack")
		if wave>=3:
			var purchases:= [
				["NorthLane/Pads/NorthEastForward",&"precision"],
				["NorthLane/Pads/NorthWestRear",&"frost"],
				["ExpansionFronts/Pads/WestFlank",&"ballistic"],
				["ExpansionFronts/Pads/EastFlank",&"ballistic"],
			]
			for pair in purchases:
				var n := opening.get_node(pair[0])
				if defense.tower_tier(n.name)==0:
					buy(opening,defense,pair[0],pair[1])
			if defense.tower_count()==6:
				upgrade(opening,defense,"NorthLane/Pads/NorthWestForward")
		entries.clear()
		cast.clear()
		var before: Dictionary = defense.wave_forecast()
		if wave == 7:
			ok = ok and forecast.text.contains("Quick pairs")
		if wave == 10:
			ok = ok and forecast.text.contains("Brute enters last")
		if not defense.deploy():
			printerr(plan," could not deploy ",wave)
			opening.free()
			return false
		var first_action := 0.0
		for _i in range(2200):
			if run.phase != Run.Phase.DEFENDING:
				break
			run.advance_seconds(0.1)
			if first_action==0.0 and defense.killed()+defense.breached()>0:
				first_action = run.encounter_tick*0.05
		if wave>=3:
			var entry_set := {}
			for id in entries.slice(0,3):
				entry_set[id] = true
			ok = ok and not entries.is_empty() and entries[0]==&"north" and entry_set.size()==3 and first_action<8.0
		if wave == 10:
			ok = ok and before.get("closing_role",&"") == &"brute" and cast.size() == before.total
			ok = ok and not cast.is_empty() and cast.back() == &"brute"
			for role in before.roles:
				ok = ok and cast.count(role) == before.roles[role]
		if run.phase != Run.Phase.REPORT:
			printerr(plan," could not clear wave ",wave," (gate ",defense.home_health(),")")
			opening.free()
			return false
		print("%s W%d: %.1fs, first action %.1fs, gate %d, credits %d, %d towers, %d residents" %[plan,wave,run.encounter_tick*0.05,first_action,defense.home_health(),defense.credits(),defense.tower_count(),camp.state.residents().size()])
		if wave<10 and not defense.next_wave():
			opening.free()
			return false
		await process_frame
	ok = ok and camp.state.highest_cleared()==10 and camp.state.residents().size()==3 and camp.state.owns("shack")
	opening.free()
	return ok

func buy(opening: Node, defense: Node, path: String, role: StringName) -> bool:
	var pad := opening.get_node(path) as Node3D
	var camera := root.get_camera_3d()
	if not defense.select_role(role) or not defense.pick_pad(camera.unproject_position(pad.global_position)) or not defense.pad_can_build():
		return false
	return defense.preview_purchase() and defense.confirm_purchase()

func upgrade(opening:Node, defense:Node, path:String) -> void:
	var pad := opening.get_node(path) as Node3D
	var camera := root.get_camera_3d()
	if defense.pick_pad(camera.unproject_position(pad.global_position)) and defense.next_upgrade_price()>0 and defense.credits()>=defense.next_upgrade_price():
		defense.preview_purchase()
		defense.confirm_purchase()
