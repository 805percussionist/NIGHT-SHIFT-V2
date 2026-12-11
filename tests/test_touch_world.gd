extends SceneTree

const Boot = preload("res://scenes/bootstrap.tscn")
const Run = preload("res://scripts/run_controller.gd")
const Placement = preload("res://scripts/placement_transaction.gd")

class TouchMenu extends Control:
	var events := 0
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch or event is InputEventScreenDrag:
			events += 1
			accept_event()

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(960,540)
	view.own_world_3d = true
	root.add_child(view)
	var opening := Boot.instantiate()
	view.add_child(opening)
	await process_frame
	var input_router := opening.get_node_or_null("BattlefieldTouch")
	if input_router == null:
		printerr("opening scene missing battlefield touch")
		quit(1)
		return
	var camera := view.get_camera_3d()
	var before := camera.global_position
	var zoom := camera.size
	var run := Run.new()
	var placement := Placement.new()
	view.add_child(run)
	view.add_child(placement)
	placement.configure(run, [&"test_pad"], {&"ballistic": 60}, 100)
	input_router.field_tapped.connect(func(_pos: Vector2) -> void: placement.select_pad(&"test_pad"))
	var menu := TouchMenu.new()
	menu.position = Vector2(20,20)
	menu.size = Vector2(200,120)
	view.add_child(menu)
	var a := Vector2(400,200)
	var b := Vector2(500,200)
	touch(view,0,true,Vector2(100,80))
	drag(view,0,Vector2(150,90))
	touch(view,0,false,Vector2(150,90))
	if menu.events < 2 or not camera.global_position.is_equal_approx(before):
		printerr("menu did not exclusively own its touch: ", menu.events)
		quit(1)
		return
	touch(view,0,true,a)
	drag(view,0,a+Vector2(85,20))
	touch(view,0,false,a+Vector2(85,20))
	if camera.global_position.is_equal_approx(before):
		printerr("field drag did not pan")
		quit(1)
		return
	touch(view,0,true,a)
	touch(view,1,true,b)
	drag(view,1,b+Vector2(70,0))
	touch(view,1,false,b+Vector2(70,0))
	touch(view,0,false,a)
	if camera.size >= zoom or placement.selected_pad != &"" or placement.credits != 100:
		printerr("pinch did not zoom or leaked into placement/economy")
		quit(1)
		return
	touch(view,2,true,a)
	touch(view,2,false,Vector2(100,80))
	await process_frame
	var after_release := camera.global_position
	drag(view,2,a+Vector2(90,0))
	if placement.selected_pad != &"" or not camera.global_position.is_equal_approx(after_release):
		printerr("release over GUI leaked a field tap")
		quit(1)
		return
	touch(view,3,true,a)
	input_router.set_suspended(true)
	var after_suspend := camera.global_position
	drag(view,3,b)
	input_router.set_suspended(false)
	drag(view,3,b)
	touch(view,3,false,b)
	if not camera.global_position.is_equal_approx(after_suspend) or placement.selected_pad != &"":
		printerr("suspending leaked a stale camera gesture")
		quit(1)
		return
	touch(view,0,true,b)
	touch(view,0,false,b)
	if placement.selected_pad != &"test_pad" or placement.credits != 100:
		printerr("a deliberate field tap did not emit intent, or spent credits")
		quit(1)
		return
	print("W04 PASS: real viewport GUI owns menu touches; field drag/pinch only move camera; deliberate tap emits selection intent without spending.")
	quit()

func touch(view: SubViewport, id: int, pressed: bool, at: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.pressed = pressed
	event.position = at
	view.push_input(event,true)

func drag(view: SubViewport, id: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = at
	view.push_input(event,true)
