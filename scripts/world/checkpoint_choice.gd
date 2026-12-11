extends CanvasLayer
const Runtime := preload("res://scripts/world/run_checkpoint.gd")
var _runtime: Runtime
var _overlay: ColorRect
var _status: Label
var _continue: Button

func bind(runtime: Runtime) -> void:
	_runtime = runtime
	_overlay = ColorRect.new()
	_overlay.name = "Overlay"
	_overlay.color = Color(0.025,0.035,0.055,0.82)
	add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.name = "Card"
	_overlay.add_child(card)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.offset_left = -178
	card.offset_right = 178
	card.offset_top = -114
	card.offset_bottom = 114
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(rows)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_status)
	_continue = _button(rows,"Continue","Continue saved preparation",func() -> void:
		if not _runtime.continue_saved():
			_status.text = "Couldn't restore this checkpoint.")
	_button(rows,"NewRun","Start a new run",_runtime.start_new)
	_runtime.availability_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	_overlay.visible = _runtime.choice_pending()
	if not _overlay.visible:
		return
	var row := _runtime.saved_summary()
	_status.text = "Wave %d · gate %d/100 · %d credits" % [row.wave,row.gate,row.credits]
	_continue.grab_focus()

func _button(rows: VBoxContainer, id: String, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.name = id
	button.text = caption
	button.custom_minimum_size.y = 48
	rows.add_child(button)
	button.pressed.connect(callback)
	return button
