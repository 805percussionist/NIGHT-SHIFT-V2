extends SceneTree
const Controller = preload("res://scripts/run_controller.gd")
const ControllerScene = preload("res://scenes/run_controller.tscn")
var failures: Array[String] = []

func _initialize() -> void:
	_verify.call_deferred()

func _expect(ok: bool, why: String) -> void:
	if not ok:
		failures.append(why)

func _timeline() -> Array:
	var state := ControllerScene.instantiate() as Controller
	var events: Array = []
	state.fixed_tick.connect(func(seed: int, tick: int) -> void: events.append([seed, tick]))
	_expect(state.begin_defense(42), "valid deployment should start")
	_expect(not state.begin_defense(17), "duplicate deployment cannot reset the seed")
	_expect(state.advance_seconds(0.075) == 1, "one tick plus fractional debt")
	state.set_simulation_paused(true)
	_expect(state.advance_seconds(100.0) == 0 and state.encounter_tick == 1, "pause freezes clocks")
	_expect(not state.publish_wave_state(0, 0, 0), "no wave transition while paused")
	state.set_simulation_paused(false)
	_expect(state.advance_seconds(0.025) == 1, "fractional debt and order survive resume")
	_expect(state.publish_wave_state(0, 1, 100), "supplied counts accepted")
	_expect(state.phase == Controller.Phase.DEFENDING, "last live unit prevents report")
	_expect(state.publish_wave_state(0, 0, 100), "empty queue and roster resolves")
	_expect(state.phase == Controller.Phase.REPORT, "clear leads to report")
	_expect(state.advance_seconds(1.0) == 0, "report does not run defense ticks")
	_expect(state.begin_next_preparation() and state.wave == 2, "report advances one wave")
	_expect(not state.begin_next_preparation(), "duplicate advance rejected")
	state.free()
	return events

func _verify() -> void:
	var first := _timeline()
	_expect(first == _timeline() and first == [[42, 1], [42, 2]], "seeded tick order differs")
	var state := Controller.new()
	_expect(state.begin_defense(1), "deploy from prep")
	_expect(not state.publish_wave_state(0, 0, 100), "zero counts before the first tick cannot clear")
	_expect(state.advance_seconds(10.0) == Controller.MAX_STEPS, "catch-up must be bounded")
	_expect(state.timing_debt_dropped_seconds > 0.0, "discarded wall clock is observable")
	_expect(not state.publish_wave_state(-1, 0, 100), "negative counts rejected")
	_expect(state.publish_wave_state(0, 0, 0), "defeat observation accepted")
	_expect(state.phase == Controller.Phase.DEFEAT and not state.begin_next_preparation(), "defeat beats clear and does not continue")
	state.free()
	for failure in failures:
		printerr(failure)
	if failures.is_empty():
		print("C01 PASS: deterministic ticks, pause, bounded catch-up, report and defeat.")
	quit(int(not failures.is_empty()))
