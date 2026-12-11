extends Node3D
## Scene-local art. The North Lane mesh, route and collision are untouched.
const PAVING := preload("res://assets/materials/road_paving.tres")
@export var road: MeshInstance3D
@export var sky: Node3D
const CURBS_PER_SIDE := 32
var _lamps: Array[OmniLight3D] = []
var _panes: StandardMaterial3D

func _ready() -> void:
	var damp := PAVING.duplicate() as StandardMaterial3D
	damp.albedo_color = Color("#8f8879")
	damp.roughness = 0.46
	damp.metallic_specular = 0.39
	damp.uv1_scale = Vector3(0.28,0.28,0.28)
	road.material_override = damp
	_curb()
	_gate_lanterns()
	sky.hour_changed.connect(_set_hour)
	_set_hour(sky.hour)

func _curb() -> void:
	var stone := PAVING.duplicate() as StandardMaterial3D
	stone.albedo_color = Color("#848883")
	stone.roughness = 0.88
	stone.uv1_scale = Vector3(0.55,0.55,0.55)
	stone.vertex_color_use_as_albedo = true
	var batch := MultiMesh.new()
	batch.mesh = BoxMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.instance_count = CURBS_PER_SIDE*2
	for i in range(batch.instance_count):
		var n := i%CURBS_PER_SIDE
		var tint := 0.74 if n == 9 or n == 21 else 0.88+0.12*sin(float(n)*2.39)
		batch.set_instance_transform(i,curb_pose(i))
		batch.set_instance_color(i,Color(tint,tint,tint))
	var node := MultiMeshInstance3D.new()
	node.name = "DressedStone"
	node.multimesh = batch
	node.material_override = stone
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func curb_pose(i: int) -> Transform3D:
	var side := -1.0 if i < CURBS_PER_SIDE else 1.0
	var n := i%CURBS_PER_SIDE
	var curb := Vector3(0.40,0.09 if n == 9 or n == 21 else 0.18,0.85)
	var p := Vector3(side*2.27,curb.y*0.5,-31.52+n*0.9)
	return Transform3D(Basis.IDENTITY.scaled(curb),p)

func _gate_lanterns() -> void:
	var foot := StandardMaterial3D.new()
	foot.albedo_color = Color("#53534d")
	foot.roughness = 0.94
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color("#43312a")
	trim.roughness = 0.86
	_panes = StandardMaterial3D.new()
	_panes.albedo_color = Color("#e9c886")
	_panes.emission_enabled = true
	_panes.emission = Color("#ecaa57")
	for side: float in [-1.0,1.0]:
		var origin := Vector3(side*2.78,0,-4.0)
		_block(origin+Vector3.UP*0.09,Vector3(0.55,0.18,0.55),foot)
		_block(origin+Vector3.UP*0.52,Vector3(0.23,0.83,0.23),foot)
		_block(origin+Vector3.UP*0.97,Vector3(0.48,0.14,0.48),trim)
		_block(origin+Vector3.UP*1.18,Vector3(0.35,0.31,0.35),_panes)
		_block(origin+Vector3.UP*1.39,Vector3(0.54,0.14,0.54),trim)
		var lamp := OmniLight3D.new()
		lamp.position = origin+Vector3(-side*0.29,1.38,-0.16)
		lamp.light_color = Color("#ffc482")
		lamp.omni_range = 3.8
		lamp.omni_attenuation = 1.75
		lamp.shadow_enabled = false
		add_child(lamp)
		_lamps.append(lamp)

func _block(at: Vector3,size: Vector3,material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = at
	mesh.material_override = material
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

func _set_hour(value: float) -> void:
	var elevation := sin((value-6.0)*TAU/24.0)
	var dusk := float(sky.night_feature_weight) if sky.is_transitioning() else 1.0-smoothstep(-0.04,0.33,elevation)
	_panes.emission_energy_multiplier = lerpf(0.08,0.86,dusk)
	for lamp in _lamps:
		# Dead-Shift main.gd lantern harmonics, gated by the V2 solar elevation.
		var t := float(sky.visual_elapsed)
		var flicker := (1.15 + 0.12*sin(t*7.0+lamp.position.x) + 0.06*sin(t*19.0))/1.15
		lamp.light_energy = 1.85*dusk*flicker
		lamp.visible = dusk > 0.01
