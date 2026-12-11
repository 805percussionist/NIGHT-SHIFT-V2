extends SceneTree
const Horde := preload("res://scripts/world/horde_rules.gd")
func _initialize() -> void:
	var waves := range(3,11)
	var packs := [3,3,4,4,2,2,5,5]
	var ok := true
	for i in range(waves.size()):
		var wave: int = waves[i]
		var plan := Horde.wave_plan(wave)
		ok = ok and plan.pack == packs[i] and plan.breath > plan.spacing
		ok = ok and plan.total == 6+2*wave and plan.get("cadence","") != ""
	if not ok:
		printerr("Opening slice cadence does not match intended packet sizes.")
		quit(1)
		return
	print("CADENCE PASS: first ten roster sizes unchanged, with distinct pack sizes and breathing room.")
	quit()
