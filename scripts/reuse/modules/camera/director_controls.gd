extends HBoxContainer
class_name NightShiftReuseDirectorControls
@export var director: NightShiftReuseDirector
@export var gameplay_hud: Control
var presets: OptionButton
func _ready() -> void:
	if not is_instance_valid(director):
		return
	for item in [["Tactical", 0], ["Cinema", 1], ["Director", 2]]:
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(100, 48)
		var mode_id: int = item[1]
		button.pressed.connect(func(): director.set_mode(mode_id))
		add_child(button)
	presets = OptionButton.new()
	presets.custom_minimum_size = Vector2(140, 48)
	for title in ["Overview", "Shoulder", "Horde", "Rooftop", "Hero", "Drone"]:
		presets.add_item(title)
	presets.item_selected.connect(director.select_preset)
	add_child(presets)
	director.shot_changed.connect(func(value: int): presets.select(value))
	director.hud_visibility_requested.connect(_set_hud)
func _set_hud(value: bool) -> void:
	if is_instance_valid(gameplay_hud) and not gameplay_hud.is_ancestor_of(self) and gameplay_hud != self:
		gameplay_hud.visible = value
