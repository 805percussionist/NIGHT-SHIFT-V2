extends CanvasLayer
## Plain prototype controls. No new UI art, skins, or asset pack.
const Defense := preload("res://scripts/world/first_defense.gd")
const Run := preload("res://scripts/run_controller.gd")
const Roles := preload("res://scripts/world/tower_roles.gd")
const Horde := preload("res://scripts/world/horde_rules.gd")
var _game: Defense
var _stats: Label
var _message: Label
var _forecast: Label
var _build: Button
var _role: OptionButton
var _buy: Button
var _cancel: Button
var _deploy: Button
var _back_to_build: Button
var _empty_warning := false
var _next: Button
var _restart: Button
var _repair: Button
var _last_recap: Button
var _recap_open := false
var _latest := ""

var _bar: PanelContainer
var _active_layout := false
var guide_path: String = "user://first_play_guide.cfg"
var _guide_seen := false
var _skip_guide: Button
var _guide_row: HBoxContainer

func install(game: Defense) -> void:
	_game = game
	var guide := ConfigFile.new()
	if guide.load(guide_path) == OK:
		_guide_seen = bool(guide.get_value("first_play","dismissed",false))
	_bar = PanelContainer.new()
	_bar.name = "Bar"
	_bar.anchor_left = 0.62
	_bar.anchor_right = 1.0
	_bar.offset_right = -14.0
	_bar.anchor_top = 1
	_bar.anchor_bottom = 1
	_bar.offset_top = -166
	_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_bar.offset_bottom = -12
	add_child(_bar)
	var rows := VBoxContainer.new()
	rows.name = "Row"
	rows.alignment = BoxContainer.ALIGNMENT_CENTER
	_bar.add_child(rows)
	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_stats)
	_forecast = Label.new()
	_forecast.name = "Forecast"
	_forecast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_forecast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_forecast)
	_message = Label.new()
	_message.name = "PlacementMessage"
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(_message)
	var line := HBoxContainer.new()
	line.name = "Actions"
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_child(line)
	_role = OptionButton.new()
	_role.name = "Role"
	_role.custom_minimum_size = Vector2(130,48)
	for role in Roles.ORDER:
		_role.add_item("%s · %d" % [Roles.label(role),Roles.PRICES[role]])
	line.add_child(_role)
	_role.item_selected.connect(func(index: int) -> void:
		game.select_role(Roles.ORDER[index]))
	_build = _action(line,"Build","Preview",game.preview_purchase)
	_buy = _action(line,"Confirm","Confirm",game.confirm_purchase)
	_cancel = _action(line,"Cancel","Cancel",game.cancel_purchase)
	_deploy = _action(line,"Deploy","Start wave",_request_deploy)
	_back_to_build = _action(line,"BackToBuild","Back to build",func() -> void:
		_empty_warning = false
		_refresh())
	_repair = _action(line,"Repair","Repair",game.repair_gate)
	_next = _action(line,"Next","Next preparation",game.next_wave)
	_restart = _action(line,"Restart","Restart run",func() -> void:
		get_tree().reload_current_scene())
	_guide_row = HBoxContainer.new()
	_guide_row.name = "FirstPlayHelp"
	_guide_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_child(_guide_row)
	_skip_guide = _action(_guide_row,"Skip","Hide tips",_dismiss_guide)
	var recap_line := HBoxContainer.new()
	recap_line.name = "RecapActions"
	recap_line.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_child(recap_line)
	_last_recap = _action(recap_line,"LastRecap","Last wave report",func() -> void:
		_recap_open = not _recap_open
		_refresh())
	game.changed.connect(_refresh)
	game.feedback.connect(func(text: String) -> void:
		_latest = text
		if text == "Pad selected":
			_empty_warning = false
		_refresh())
	_refresh()

func set_cinematic(value: bool) -> void:
	_bar.visible = not value
	if value and (_empty_warning or _recap_open):
		_empty_warning = false
		_recap_open = false
		_refresh()

func _request_deploy() -> void:
	if _game.run.phase != Run.Phase.PREP or _recap_open:
		return
	if _game.tower_count() == 0 and not _empty_warning:
		_empty_warning = true
		_refresh()
		return
	_empty_warning = false
	if _game.deploy():
		_dismiss_guide()
	else:
		_refresh()

func _dismiss_guide() -> void:
	if not _guide_seen:
		_guide_seen = true
		var guide := ConfigFile.new()
		guide.set_value("first_play","dismissed",true)
		var result := guide.save(guide_path)
		if result != OK:
			push_warning("First-play tips preference could not be saved.")
	_refresh()

func _action(row: HBoxContainer, id: String, title: String, handler: Callable) -> Button:
	var button := Button.new()
	button.name = id
	button.text = title
	button.custom_minimum_size = Vector2(86,48)
	row.add_child(button)
	button.pressed.connect(handler)
	return button

func _refresh() -> void:
	var phase := _game.run.phase
	_apply_combat_layout(phase == Run.Phase.DEFENDING)
	var quote := _game.quote()
	if phase != Run.Phase.PREP or quote != null or _empty_warning:
		_recap_open = false
	var guide_active := not _guide_seen and phase == Run.Phase.PREP and _game.run.wave == 1 and not _empty_warning and not _recap_open
	_guide_row.visible = guide_active and quote == null
	_last_recap.visible = phase == Run.Phase.PREP and quote == null and not _empty_warning and not _game.last_report().is_empty()
	_last_recap.get_parent().visible = _last_recap.visible
	_last_recap.text = "Back to prep" if _recap_open else "Last wave report"
	_forecast.visible = phase == Run.Phase.PREP and not _recap_open
	if _forecast.visible:
		var incoming := _game.wave_forecast()
		_forecast.text = _forecast_line(incoming)
		if quote == null:
			var hint := "Pair Frost with a damage tower." if _game.only_support_towers() else Horde.counterplay_hint(incoming.roles)
			_forecast.text += " · " + hint
	_stats.text = "WAVE %d   •   %d CREDITS   •   GATE %d / 100" % [_game.run.wave,_game.credits(),_game.home_health()]
	if phase != Run.Phase.PREP or quote != null or _game.tower_count() > 0:
		_empty_warning = false
	_deploy.visible = phase == Run.Phase.PREP and quote == null and not _recap_open
	_build.visible = _deploy.visible and not _empty_warning
	_back_to_build.visible = _empty_warning
	_deploy.text = "Start undefended" if _empty_warning else "Start wave"
	_buy.visible = quote != null
	_cancel.visible = quote != null
	_next.visible = phase == Run.Phase.REPORT
	_restart.visible = phase == Run.Phase.DEFEAT
	_repair.visible = _build.visible and _game.home_health() < 100
	var repair := _game.repair_offer()
	_repair.disabled = repair <= 0
	_repair.text = "Repair +%d (%d)" % [repair,repair]
	var current_tier := _game.tower_tier(_game.selected_pad())
	var upgrade_price := _game.next_upgrade_price()
	_role.visible = _build.visible and current_tier == 0
	_role.select(Roles.ORDER.find(_game.build_role()))
	_build.text = "Preview" if current_tier == 0 else ("Preview upgrade" if upgrade_price > 0 else "Maximum tier")
	_build.disabled = (not _game.pad_can_build()) if current_tier == 0 else (upgrade_price <= 0)
	_buy.disabled = quote != null and _game.credits() < quote.price
	_buy.text = "Confirm · %d" % quote.price if quote != null else "Confirm"
	if quote != null:
		var funds := _game.credits()-quote.price
		var title := Roles.label(quote.role) if quote.target_tier == 1 else "%s · Tier %d" % [Roles.label(quote.role),quote.target_tier]
		var wallet := "%d credits left after confirming" % funds if funds >= 0 else "Need %d more credits" % -funds
		_message.text = "%s · %s\n%s" % [_pad_label(quote.pad),title,wallet]
	elif _empty_warning:
		_message.text = "No towers placed. Tap Back to build, or start undefended."
	elif phase == Run.Phase.DEFENDING:
		_message.text = "%d inbound   •   %d on the field   •   %d stopped" % [_game.inbound_count(),_game.active_count(),_game.killed()]
	elif phase == Run.Phase.REPORT or phase == Run.Phase.DEFEAT or _recap_open:
		_message.text = _report_text(_game.last_report())
	else:
		var selected := _game.selected_pad()
		var detail := Roles.hint(_game.build_role()) if current_tier == 0 else "Tier %d installed" % current_tier
		if _latest.begins_with("Gate repaired"):
			detail = _latest
		_message.text = "Tap a blue pad beside the road to build." if selected.is_empty() else "%s selected · %s" % [_pad_label(selected),detail]
		if guide_active:
			if _game.tower_count() > 0:
				_message.text = "Tower ready. Tap Start wave when you're ready."
			elif selected.is_empty():
				_message.text = "Tap a blue pad beside the road. Start with a Repeater."
			elif _game.pad_can_build():
				_message.text = "%s selected. Tap Preview to see the price." % _pad_label(selected)



func _report_text(report: Dictionary) -> String:
	if report.is_empty():
		return ""
	var outcome := "clear" if report.cleared else "lost"
	var gate := "Gate −%d HP" % report.gate_loss if report.gate_loss > 0 else "No gate damage"
	var body := "Wave %d %s · %.1fs\n%d stopped · %d breached · %d tower damage\n%s · +%d earned · %d spent (%+d net)" % [
		report.wave,outcome,report.seconds,report.stopped,report.breached,report.damage,
		gate,report.earned,report.spent,report.net]
	if report.repaired > 0:
		body += "\n%d gate HP repaired in prep" % report.repaired
	if report.unresolved > 0:
		body += "\n%d infected unresolved" % report.unresolved
	return body


func _pad_label(id: StringName) -> String:
	match id:
		&"NorthWestForward": return "West Forward"
		&"NorthEastForward": return "East Forward"
		&"NorthWestRear": return "West Rear"
		&"NorthEastRear": return "East Rear"
		&"WestFlank": return "West Flank"
		&"EastFlank": return "East Flank"
		_: return "Selected Pad"

func _apply_combat_layout(active: bool) -> void:
	if _active_layout == active:
		return
	_active_layout = active
	if active:
		_bar.anchor_left = 0.5
		_bar.anchor_right = 0.5
		_bar.offset_left = -213.0
		_bar.offset_right = 213.0
		_bar.offset_top = -75.0
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		_bar.anchor_left = 0.62
		_bar.anchor_right = 1.0
		_bar.offset_left = 0.0
		_bar.offset_right = -14.0
		_bar.offset_top = -166.0
		_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_bar.offset_bottom = -12.0

func _forecast_line(plan: Dictionary) -> String:
	var groups := PackedStringArray()
	for kind: StringName in [&"walker",&"runner",&"brute"]:
		var number := int(plan.roles.get(kind,0))
		if number > 0:
			groups.append("%d %s%s" % [number,String(kind).capitalize(),"s" if number!=1 else ""])
	var fronts := PackedStringArray()
	for front in plan.fronts:
		fronts.append(String(front).capitalize())
	var beat: String = plan.get("cadence","")
	if plan.get("closing_role",&"") == &"brute":
		beat = "Brute enters last"
	var route_line := "/".join(fronts)
	return ", ".join(groups) + "\n" + route_line + (" · "+beat if not beat.is_empty() else "")
