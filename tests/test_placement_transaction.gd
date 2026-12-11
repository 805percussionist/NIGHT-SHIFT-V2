extends SceneTree
const Run = preload("res://scripts/run_controller.gd")
const Placement = preload("res://scripts/placement_transaction.gd")
var fail_count := 0

func _initialize() -> void:
	_test.call_deferred()

func check(value: bool, error: String) -> void:
	if not value:
		printerr(error)
		fail_count += 1

func _test() -> void:
	var run := Run.new()
	var store := Placement.new()
	root.add_child(run)
	root.add_child(store)
	var charges: Array[int] = []
	store.purchase_committed.connect(func(_pad: StringName, _role: StringName, paid: int) -> void: charges.append(paid))
	var pads: Array[StringName] = [&"pad_a", &"pad_b"]
	var prices: Dictionary[StringName, int] = {&"ballistic": 60, &"precision": 90}
	check(store.configure(run, pads, prices, 100), "fixture setup failed")
	check(not store.select_pad(&"road") and store.preview(&"ballistic") == null, "non-pad accepted")
	check(store.select_pad(&"pad_a"), "valid pad rejected")
	var stale := store.preview(&"ballistic")
	check(stale != null and stale.price == 60 and store.credits == 100, "preview debited or quoted incorrectly")
	check(store.select_pad(&"pad_b") and not store.confirm(&"pad_a", stale.revision), "pad change kept a stale quote")
	var cancelled := store.preview(&"ballistic")
	store.cancel_quote()
	check(not store.confirm(&"pad_b", cancelled.revision) and store.credits == 100, "cancelled quote charged")
	var repriced := store.preview(&"ballistic")
	check(store.set_price(&"ballistic", 65) and not store.confirm(&"pad_b", repriced.revision), "old price charged after refresh")
	var valid := store.preview(&"ballistic")
	valid.price = 1
	check(store.confirm(&"pad_b", valid.revision) and store.credits == 35, "confirmed price was not authoritative")
	check(not store.confirm(&"pad_b", valid.revision) and charges == [65], "duplicate confirmation charged")
	check(store.role_at(&"pad_b") == &"ballistic" and store.preview(&"ballistic") == null, "occupied pad reopened")
	check(store.select_pad(&"pad_a"), "second valid pad rejected")
	var too_expensive := store.preview(&"precision")
	check(too_expensive != null and not store.confirm(&"pad_a", too_expensive.revision) and store.credits == 35, "unaffordable quote charged")
	check(run.begin_defense(42) and store.read_quote() == null and not store.confirm(&"pad_a", too_expensive.revision), "deploy did not clear the quote")
	check(store.role_at(&"pad_a") == &"" and charges == [65], "invalid activity occupied a pad")
	if fail_count == 0:
		print("C02 fixture PASS: valid purchase debits exactly once; stale, cancelled, invalid and unaffordable commands do not debit or occupy a pad.")
	quit(int(fail_count > 0))
