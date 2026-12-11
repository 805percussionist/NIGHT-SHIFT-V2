extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Run := preload("res://scripts/run_controller.gd")
var failures := 0

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var battle := scene.get_node("FirstDefense")
	var run := scene.get_node("RunController") as Run
	var director := scene.get_node("EncounterDirector")
	if not battle.has_method("repair_gate"):
		printerr("no mounted repair action")
		quit(1)
		return
	run.set_physics_process(false)
	check(not battle.repair_gate() and battle.credits()==150,"healthy gate charged for repairs")
	var mix: Dictionary[StringName,int] = {&"walker":1}
	check(director.deploy(15,mix,1,1),"could not start breach fixture")
	check(not battle.repair_gate(),"can repair in active defense")
	step(run)
	check(run.phase==Run.Phase.REPORT and battle.home_health()==80,"one live breach did not cause expected damage")
	var opening_report: Dictionary = battle.last_report()
	check(opening_report.earned==35 and opening_report.spent==0 and opening_report.breached==1,"breach report totals wrong")
	check(not battle.repair_gate() and battle.next_wave(),"should repair only in prep")
	var ctrl := scene.get_node("DefenseControls/Bar/Row/Actions/Repair") as Button
	check(ctrl.visible and not ctrl.disabled,"repair not visible in actual damaged prep screen")
	ctrl.pressed.emit()
	check(battle.home_health()==100 and battle.credits()==165 and not battle.repair_gate(),"repair did not cost exactly the restored HP or charged twice")
	var pad := scene.get_node("NorthLane/Pads/NorthWestForward") as Node3D
	check(battle.pick_pad(root.get_camera_3d().unproject_position(pad.global_position)) and battle.preview_purchase() and battle.confirm_purchase(),"did not book next preparation tower purchase")
	check(battle.deploy(),"could not deploy after repair")
	step(run)
	var report: Dictionary = battle.last_report()
	check(run.phase==Run.Phase.REPORT and report.spent==80 and report.repaired==20 and report.earned==35 and report.stopped+report.breached==10,"repair and build spend not represented in clear recap")
	report.spent=0
	check(battle.last_report().spent==80,"outside mutation changed the game ledger")
	if failures==0:
		print("REPAIR LEDGER PASS: native breach, safe prep repair, exact debit, once-only payout and copied recap.")
	quit(int(failures>0))

func step(run:Run) -> void:
	for _i in range(1800):
		if run.phase != Run.Phase.DEFENDING:
			break
		run.advance_seconds(0.05)

func check(ok:bool,why:String)->void:
	if not ok:
		failures+=1
		printerr(why)
