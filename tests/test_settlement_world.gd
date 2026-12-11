extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var camp := scene.get_node_or_null("SettlementGrowth")
	if camp == null:
		printerr("no mounted settlement")
		quit(1)
		return
	var run := scene.get_node("RunController") as Run
	var panel := scene.get_node("VillagePanel")
	panel.get_node("Village").pressed.emit()
	if not panel.get_node("Projects").visible:
		printerr("can't open village projects")
		quit(1)
		return
	panel.get_node("Projects/Rows/lanterns").pressed.emit()
	var lights := camp.get_node("LanternPath") as Node3D
	var shack := camp.get_node("TimberShack") as Node3D
	if not lights.visible or lights.get_children().filter(func(n):return n is OmniLight3D).size()!=2 or not "Carpenter" in camp.state.residents() or shack.visible:
		printerr("lantern asset or arrival did not appear")
		quit(1)
		return
	run.set_physics_process(false)
	run._wave = 5
	check_clear(scene,run)
	if not camp.state.highest_cleared()==5 or not run.begin_next_preparation():
		printerr("milestone did not inherit from mounted wave controller")
		quit(1)
		return
	if not camp.build("shack") or not shack.visible or not "Mender" in camp.state.residents() or not shack.has_node("OccupiedWindow"):
		printerr("wave five project or occupancy missing")
		quit(1)
		return
	for section in camp.get_children():
		for part in section.get_children():
			if part is MeshInstance3D:
				var region: AABB = part.global_transform * part.get_aabb()
				if region.position.x < 6.4 and region.end.x > -6.4:
					printerr("camp project encroaches on the battlefield strip")
					quit(1)
					return
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		panel.get_node("Village").pressed.emit()
		for _i in range(3):
			await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(args[0]) != OK:
			quit(1)
			return
	var credits: int = camp.state.materials()
	var mix: Dictionary[StringName,int] = {&"walker":8}
	if not scene.get_node("EncounterDirector").deploy(19,mix,12,1):
		quit(1)
		return
	for i in range(450):
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(0.05)
	if run.phase!=Run.Phase.DEFEAT or not lights.visible or not shack.visible or camp.state.materials()!=credits or camp.state.residents().size()!=3:
		printerr("defeat reverted the settlement")
		quit(1)
		return
	print("VILLAGE PASS: physical lights, milestone shack, three residents and defeat-safe settlement.")
	quit()

func check_clear(scene: Node, run: Run) -> void:
	var mix: Dictionary[StringName,int] = {&"walker":1}
	scene.get_node("EncounterDirector").deploy(17,mix,1,1)
	for i in range(450):
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(0.05)
