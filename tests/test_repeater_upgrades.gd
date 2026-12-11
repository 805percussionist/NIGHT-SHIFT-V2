extends SceneTree
const Run := preload("res://scripts/run_controller.gd")
const Placement := preload("res://scripts/placement_transaction.gd")
const Boot := preload("res://scenes/bootstrap.tscn")
var failures := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var run := Run.new()
	var store := Placement.new()
	root.add_child(run)
	root.add_child(store)
	check(store.has_method("preview_upgrade"),"placement has no upgrade quote support")
	if failures>0:
		quit(1)
		return
	store.configure(run,[&"a",&"b"],{&"ballistic":60},300)
	store.select_pad(&"a")
	var base := store.preview(&"ballistic")
	check(store.confirm(&"a",base.revision) and store.tier_at(&"a")==1,"base tier mismatch")
	var then = store.preview_upgrade()
	check(then != null and then.price==70 and then.target_tier==2 and store.credits==240,"tier two preview or debit")
	store.select_pad(&"b")
	check(not store.confirm(&"a",then.revision) and store.credits==240,"stale upgrade spent money")
	store.select_pad(&"a")
	var cancelled = store.preview_upgrade()
	store.cancel_quote()
	check(not store.confirm(&"a",cancelled.revision) and store.credits==240,"cancelled upgrade spent money")
	then = store.preview_upgrade()
	check(store.confirm(&"a",then.revision) and not store.confirm(&"a",then.revision) and store.credits==170,"tier two debit not atomic")
	var third = store.preview_upgrade()
	check(third.target_tier==3 and third.price==115 and store.confirm(&"a",third.revision),"tier three confirmation failed")
	check(store.tier_at(&"a")==3 and store.credits==55 and store.preview_upgrade()==null,"max tier or cost incorrect")
	var scene := Boot.instantiate()
	root.add_child(scene)
	var defense = scene.get_node("FirstDefense")
	var controls = scene.get_node("DefenseControls")
	var camera: Camera3D = root.get_camera_3d()
	var pad := scene.get_node("NorthLane/Pads/NorthWestForward") as Node3D
	check(defense.pick_pad(camera.unproject_position(pad.global_position)) and defense.preview_purchase() and defense.confirm_purchase(),"could not build native tower")
	controls.get_node("Bar/Row/Actions/Build").pressed.emit()
	check(defense.quote()!=null and defense.quote().target_tier==2 and defense.credits()==90,"UI did not preview the next upgrade")
	controls.get_node("Bar/Row/Actions/Confirm").pressed.emit()
	check(defense.credits()==20 and defense.tower_count()==1 and defense.tower_tier(&"NorthWestForward")==2,"live upgrade made a second tower or charged wrong")
	check(scene.find_child("Fork-1",true,false)!=null,"tier two does not have a visible silhouette change")
	if failures==0:
		print("UPGRADE PASS: two positive tiers, stale/cancel safety, exact debits, and a visible native Tier II.")
	quit(int(failures>0))

func check(ok:bool,why:String) -> void:
	if not ok:
		failures +=1
		printerr(why)
