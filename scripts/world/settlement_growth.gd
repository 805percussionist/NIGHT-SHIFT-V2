extends Node3D
## Mounted camp upgrades are visual and persist outside any one defense.
const State := preload("res://scripts/world/settlement_state.gd")
const Run := preload("res://scripts/run_controller.gd")
const Timber := preload("res://assets/materials/timber.tres")
const Paving := preload("res://assets/materials/paving.tres")
const SAVE_PATH := "user://night_shift_v2_settlement_v1.json"
signal changed
signal project_built(id: String)
var state := State.new()
var _run: Run
var _camp: Node3D
var _lights: Node3D
var _shack: Node3D
var _stoop: Node3D

func bind(phase: Run, camp: Node3D) -> void:
	_run = phase
	_camp = camp
	_author_projects()
	_run.phase_changed.connect(_on_phase)
	_sync_world()
	_try_load_real_launch.call_deferred()

func _try_load_real_launch() -> void:
	if get_tree().current_scene == get_parent():
		state.open(SAVE_PATH)
		_sync_world()

func can_build(id: String) -> bool:
	return _run.phase == Run.Phase.PREP and not _run.simulation_paused and state.can_build(id)

func build(id: String) -> bool:
	if not can_build(id) or not state.build(id):
		return false
	_sync_world()
	project_built.emit(id)
	return true

func _on_phase(_before: int, after: int) -> void:
	if after == Run.Phase.REPORT:
		state.record_clear(_run.wave)
	changed.emit()

func _sync_world() -> void:
	_lights.visible = state.owns("lanterns")
	_stoop.visible = state.owns("stoop")
	_shack.visible = state.owns("shack")
	_camp.set_west_canvas_hidden(_shack.visible)
	changed.emit()

func _author_projects() -> void:
	_lights = _section("LanternPath")
	_stoop = _section("StoneStoop")
	_shack = _section("TimberShack")
	var amber := StandardMaterial3D.new()
	amber.albedo_color = Color("#ecc384")
	amber.emission_enabled = true
	amber.emission = Color("#e7a665")
	amber.emission_energy_multiplier = 0.48
	for side in [-1.0,1.0]:
		var pole := Vector3(side*7.1,0,-7.5)
		_box(_lights,"LanternPost",pole+Vector3.UP*0.56,Vector3(0.14,1.1,0.14),Timber)
		_box(_lights,"LanternGlass",pole+Vector3.UP*1.25,Vector3(0.34,0.36,0.34),amber)
		var lamp := OmniLight3D.new()
		lamp.position = pole+Vector3.UP*1.25
		lamp.omni_range = 3.7
		lamp.light_color = Color("#ecbd78")
		lamp.light_energy = 0.55
		_lights.add_child(lamp)
	var stoop := Vector3(9.1,0,-3.88)
	_box(_stoop,"Paving",stoop+Vector3.UP*0.08,Vector3(2.7,0.15,1.4),Paving)
	_box(_stoop,"Step",stoop+Vector3(0,0.05,0.84),Vector3(2.2,0.10,0.38),Paving)
	for dx in [-1.1,1.1]:
		_box(_stoop,"Rail",stoop+Vector3(dx,0.43,-0.21),Vector3(0.11,0.60,0.78),Timber)
	var hut := Vector3(-9.1,0,-6)
	_box(_shack,"BackWall",hut+Vector3(0,1.03,-1.0),Vector3(2.78,1.83,0.12),Timber)
	for dx in [-1.32,1.32]:
		_box(_shack,"SideWall",hut+Vector3(dx,1.03,0),Vector3(0.13,1.83,2.0),Timber)
		_box(_shack,"FrontWall",hut+Vector3(dx*0.72,1.03,1.0),Vector3(0.63,1.83,0.12),Timber)
		_box(_shack,"RoofPanel",hut+Vector3(0,2.16,dx*0.45),Vector3(3.32,0.15,1.44),Timber,signf(dx)*0.36)
	_box(_shack,"OccupiedWindow",hut+Vector3(-0.95,1.24,1.08),Vector3(0.46,0.51,0.06),amber)

func _section(id: String) -> Node3D:
	var section := Node3D.new()
	section.name = id
	add_child(section)
	return section

func _box(group: Node3D, id: String, pos: Vector3, size: Vector3, mat: Material, pitch: float = 0.0) -> void:
	var body := MeshInstance3D.new()
	body.name = id
	body.position = pos
	body.rotation.x = pitch
	var box := BoxMesh.new()
	box.size = size
	body.mesh = box
	body.material_override = mat
	group.add_child(body,true)
