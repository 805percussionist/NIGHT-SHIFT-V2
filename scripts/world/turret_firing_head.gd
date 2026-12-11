extends Node3D
## Pure visual feedback. Hit timing, facing tests, and saves belong to FirstDefense.
var role: StringName
var _pivot: Node3D
var _head: MeshInstance3D
var _pulse: MeshInstance3D
var _remaining := 0
var _length := 1
var _kick := 0.0
var _tier := 1

func bind(kind: StringName) -> void:
	role = kind
	name = "FiringHead"
	_pivot = Node3D.new()
	_pivot.name = "Pivot"
	add_child(_pivot)
	_head = MeshInstance3D.new()
	_head.name = "Head"
	_pivot.add_child(_head)
	_pulse = MeshInstance3D.new()
	_pulse.name = "Pulse"
	_pulse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pivot.add_child(_pulse)
	var shell := StandardMaterial3D.new()
	shell.roughness = 0.48
	shell.metallic = 0.26
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match role:
		&"precision":
			var lance := BoxMesh.new()
			lance.size = Vector3(0.31,0.28,1.46)
			_head.mesh = lance
			shell.albedo_color = Color("#d9bf86")
			var line := BoxMesh.new()
			line.size = Vector3(0.09,0.09,1.23)
			_pulse.mesh = line
			_pulse.position.z = -1.30
			glow.albedo_color = Color("#fff0b5")
			_length = 4
			_kick = 0.32
		&"frost":
			var lens := SphereMesh.new()
			lens.radius = 0.46
			lens.height = 0.66
			lens.radial_segments = 12
			lens.rings = 7
			_head.mesh = lens
			shell.albedo_color = Color("#77b9d6")
			var ripple := TorusMesh.new()
			ripple.inner_radius = 0.35
			ripple.outer_radius = 0.51
			ripple.rings = 12
			ripple.ring_segments = 6
			_pulse.mesh = ripple
			glow.albedo_color = Color("#92eeff")
			_length = 5
			_kick = 0.09
		_:
			var drum := CylinderMesh.new()
			drum.top_radius = 0.23
			drum.bottom_radius = 0.31
			drum.height = 0.67
			drum.radial_segments = 10
			_head.mesh = drum
			_head.rotation.x = PI * 0.5
			shell.albedo_color = Color("#986347")
			var spark := PrismMesh.new()
			spark.size = Vector3(0.30,0.22,0.49)
			_pulse.mesh = spark
			_pulse.position.z = -0.58
			glow.albedo_color = Color("#ffb771")
			_length = 2
			_kick = 0.18
	_head.material_override = shell
	_pulse.material_override = glow
	set_tier(1)

func view_anchor() -> Node3D:
	return _pivot

func set_tier(value: int) -> void:
	_tier = clampi(value,1,3)
	position.y = [1.24,1.53,1.89][_tier-1]
	_head.scale = Vector3.ONE * (1.0 + float(_tier-1)*0.12)
	clear()

func fire(toward: Vector3) -> void:
	var direction := to_local(toward)
	if Vector2(direction.x,direction.z).length_squared() > 0.0001:
		_pivot.rotation.y = atan2(-direction.x,-direction.z)
	_remaining = _length
	_render_pose()

func step() -> void:
	if _remaining > 0:
		_remaining -= 1
		_render_pose()

func clear() -> void:
	_remaining = 0
	_render_pose()

func _render_pose() -> void:
	var strength := float(_remaining)/float(_length)
	_head.position = Vector3(0.0, strength*_kick if role==&"frost" else 0.0, 0.0 if role==&"frost" else strength*_kick)
	var tier_scale := 1.0+float(_tier-1)*0.15
	var pulse_scale := 0.60 + (1.0-strength)*1.25 if role==&"frost" else 0.65+strength*0.35
	_pulse.scale = Vector3.ONE*tier_scale*pulse_scale
	_pulse.visible = _remaining > 0
