extends Node3D
@export var solar: Node3D
@export var lanterns: Array[OmniLight3D] = []
var moon: DirectionalLight3D
var elapsed := 0.0
func _ready() -> void:
	moon = DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-38.0, 115.0, 0.0)
	moon.light_color = Color("#a9bde9")
	moon.light_energy = 0.0
	moon.shadow_enabled = false
	add_child(moon)
func _process(delta: float) -> void:
	if not is_instance_valid(solar):
		return
	elapsed += delta
	var hour: float = float(solar.get("hour"))
	var elevation := sin((hour - 6.0) * TAU / 24.0)
	var darkness := 1.0 - smoothstep(-0.18, 0.12, elevation)
	moon.light_energy = darkness * 0.32
	for i in range(lanterns.size()):
		var lamp := lanterns[i]
		if not is_instance_valid(lamp):
			continue
		var offset := float(i % 7) * 0.025
		var gain := smoothstep(offset, 0.65 + offset, darkness)
		var flicker := 0.97 + 0.02 * sin(elapsed * 3.1 + i) + 0.01 * sin(elapsed * 7.3 + i * 2.0)
		lamp.light_color = Color("#ffc17b")
		lamp.light_energy = gain * flicker * 1.2
		lamp.visible = gain > 0.005
