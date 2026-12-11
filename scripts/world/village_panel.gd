extends CanvasLayer
## A small prep view, not a replacement for the final art-led menus.
const Growth := preload("res://scripts/world/settlement_growth.gd")
const State := preload("res://scripts/world/settlement_state.gd")
const Run := preload("res://scripts/run_controller.gd")
var _camp: Growth
var _run: Run
var _toggle: Button
var _projects: PanelContainer
var _caption: Label
var _status: Label
var _buttons: Dictionary[String,Button] = {}
var _cinema := false

func bind(camp: Growth, run: Run) -> void:
	_camp = camp
	_run = run
	_toggle = Button.new()
	_toggle.name = "Village"
	_toggle.text = "Village"
	_toggle.position = Vector2(14,14)
	_toggle.custom_minimum_size = Vector2(104,48)
	add_child(_toggle)
	_projects = PanelContainer.new()
	_projects.name = "Projects"
	_projects.position = Vector2(14,70)
	_projects.custom_minimum_size.x = 320
	_projects.hide()
	add_child(_projects)
	var rows := VBoxContainer.new()
	rows.name = "Rows"
	_projects.add_child(rows)
	_caption = Label.new()
	rows.add_child(_caption)
	_status = Label.new()
	rows.add_child(_status)
	for id: String in ["lanterns","stoop","shack"]:
		var btn := Button.new()
		btn.name = id
		btn.custom_minimum_size.y = 42
		rows.add_child(btn)
		_buttons[id] = btn
		btn.pressed.connect(func() -> void: _camp.build(id))
	_toggle.pressed.connect(func() -> void: _projects.visible = not _projects.visible)
	_camp.changed.connect(_refresh)
	_refresh()

func set_cinematic(value: bool) -> void:
	_cinema = value
	_refresh()

func _refresh() -> void:
	var prep := not _cinema and _run.phase == Run.Phase.PREP
	_toggle.visible = prep
	if not prep:
		_projects.hide()
	_caption.text = "%s · %d materials" % ["Timber camp" if _camp.state.owns("shack") else "Tent camp",_camp.state.materials()]
	_status.text = "Residents: "+", ".join(_camp.state.residents())
	for id in _buttons:
		var project: Dictionary = State.PROJECTS[id]
		var cost := "%d materials" % int(project.cost)
		if _camp.state.owns(id):
			cost = "Built"
		elif _camp.state.highest_cleared() < int(project.wave):
			cost = "Clear wave %d" % int(project.wave)
		_buttons[id].text = "%s · %s" % [project.label,cost]
		_buttons[id].disabled = not _camp.can_build(id)
