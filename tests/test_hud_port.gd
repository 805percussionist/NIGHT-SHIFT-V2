extends SceneTree
const Port = preload("res://scripts/hud_port.gd")
var failed := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failed += 1
		printerr(message)

func _initialize() -> void:
	var port := Port.new()
	var display: Array[int] = []
	var requests: Array = []
	port.display_changed.connect(func(revision: int) -> void: display.append(revision))
	port.command_requested.connect(func(command: int, target: StringName, quoted_revision: int) -> void:
		requests.append([command, target, quoted_revision]))
	var data := Port.Snapshot.new()
	data.phase = 1
	data.wave = 2
	data.credits = 150
	data.queued = 10
	data.living = 2
	data.vitality = 75
	data.quote = Port.Quote.new()
	data.quote.pad = &"road_1"
	data.quote.role = &"ballistic"
	data.quote.price = 60
	data.quote.revision = 7
	data.report = Port.Report.new()
	data.report.earned = 22
	check(port.publish(data), "valid authoritative display was rejected")
	data.credits = -999
	data.quote.price = 0
	var read := port.read_snapshot()
	check(read.credits == 150 and read.quote.price == 60 and read.queued == 10 and read.living == 2, "publisher alias corrupted HUD state")
	read.quote.price = 99
	read.report.earned = 999
	check(port.read_snapshot().quote.price == 60 and port.read_snapshot().report.earned == 22, "receiver alias corrupted the stored display")
	check(display == [1], "one display signal per accepted update")
	check(not port.publish(data) and display == [1], "bad snapshot changes the display")
	check(not port.request(999) and not port.request(Port.Action.CONFIRM, &"road_1"), "invalid commands must not emit")
	check(port.request(Port.Action.CONFIRM, &"road_1", 7), "confirmation did not route")
	check(port.request(Port.Action.DEPLOY), "deploy did not route")
	check(requests == [[Port.Action.CONFIRM, &"road_1", 7], [Port.Action.DEPLOY, &"", -1]], "command payloads differ")
	check(port.read_snapshot().credits == 150, "HUD intent must not spend credits")
	port.free()
	if failed == 0:
		print("U01 PASS: typed snapshot, isolated copies, and named command routing.")
	quit(int(failed > 0))
