extends SceneTree
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene := load("res://scenes/bootstrap.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame
	game.clock.request_wave()
	game.clock._process(30.0)
	await process_frame
	if game.wave != 1 or game.groups.size() != 1:
		push_error("First wave did not launch")
		quit(1)
		return
	for i in range(9):
		game.clock.request_wave()
	await process_frame
	if game.wave != 10 or game.clock.active_waves != 10 or game.groups.size()+game.queued.size() != 10:
		push_error("Overlapping wave accounting failed")
		quit(1)
		return
	game.health = 0
	await process_frame
	if not game.retry_button.visible or not game.next_button.disabled or not game.upgrade.disabled:
		push_error("Defeat controls failed")
		quit(1)
		return
	print("PASS: ten wave requests, overlap accounting and defeat controls")
	quit(0)
