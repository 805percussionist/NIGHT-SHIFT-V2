extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
const Horde := preload("res://scripts/world/horde_rules.gd")
const Run := preload("res://scripts/run_controller.gd")
func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var defense := scene.get_node("FirstDefense")
	var label := scene.get_node_or_null("DefenseControls/Bar/Row/Forecast") as Label
	if label == null or not defense.has_method("wave_forecast"):
		printerr("prep screen has no wave forecast")
		quit(1)
		return
	var preview: Dictionary = defense.wave_forecast()
	if preview.total!=8 or preview.fronts!=[&"north"] or not label.text.contains("8 Walkers") or not label.text.contains("North") or not label.text.contains("Repeaters"):
		quit(1)
		return
	if not Horde.counterplay_hint(Horde.wave_plan(2).roles).contains("Frost") or not Horde.counterplay_hint(Horde.wave_plan(4).roles).contains("Precision"):
		printerr("counterplay hints do not match the actual roster")
		quit(1)
		return
	preview.roles[&"walker"] = 0
	if defense.wave_forecast().roles[&"walker"]!=8 or not defense.deploy() or label.visible or defense.inbound_count()!=8:
		printerr("forecast can mutate live roster or stays visible during combat")
		quit(1)
		return
	print("FORECAST PASS: visible, seeded data stays read-only and matches actual deployment.")
	quit()
