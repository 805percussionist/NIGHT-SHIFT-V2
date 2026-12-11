extends Control
signal destination_requested(destination: String)
const MenuTheme = preload("res://scripts/ui/shift_menu_theme.gd")
const DESTINATIONS := ["Continue","Battlefield","Village","Upgrades","Inventory","Statistics","Settings"]
func _ready() -> void:
	theme = MenuTheme.build()
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.add_theme_constant_override("separation",8)
	add_child(stack)
	for destination in DESTINATIONS:
		var button := Button.new()
		button.text = destination
		button.custom_minimum_size = Vector2(220,48)
		button.pressed.connect(_select.bind(destination.to_lower()))
		stack.add_child(button)
func _select(destination: String) -> void:
	destination_requested.emit(destination)
