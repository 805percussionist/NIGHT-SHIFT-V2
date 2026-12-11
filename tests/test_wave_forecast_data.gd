extends SceneTree
const Boot := preload("res://scenes/bootstrap.tscn")
func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var defense := scene.get_node("FirstDefense")
	var preview: Dictionary = defense.wave_forecast()
	if preview.total!=8 or preview.fronts!=[&"north"] or preview.roles[&"walker"]!=8:
		quit(1)
		return
	preview.roles[&"walker"] = 0
	preview.fronts.clear()
	var fresh: Dictionary = defense.wave_forecast()
	if fresh.roles[&"walker"]!=8 or fresh.fronts.size()!=1 or not defense.deploy() or defense.inbound_count()!=8:
		printerr("the forecast mutated the roster or differed from the actual deployment")
		quit(1)
		return
	print("FORECAST DATA PASS: shared plan and read-only view match deployed queue.")
	quit()
