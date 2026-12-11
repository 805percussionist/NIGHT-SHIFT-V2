extends Node3D
## Use the native battlefield geometry to frame startup, not authored fixture points.
const Tactical := preload("res://scripts/camera/tactical_camera.gd")
const Run := preload("res://scripts/run_controller.gd")
const Targeting := preload("res://scripts/world/tower_targeting.gd")
var _opening_landmarks: PackedVector3Array
var _selected_halo: MeshInstance3D
var _selected_halo_material: StandardMaterial3D

func _ready() -> void:
	$SolarSky.bind_run($RunController)
	for id in [&"ProtectedHome",&"GateLeft",&"GateRight",&"WestScreen",&"EastScreen"]:
		Targeting.mount_blocker($RyokanObjective.get_node(NodePath(id)))
	var camera := $BootstrapCamera as Tactical
	var landmarks := PackedVector3Array()
	var route := $NorthLane/NorthRoute as Path3D
	for index in range(route.curve.point_count):
		landmarks.append(route.to_global(route.curve.get_point_position(index)))
	_append_bounds(landmarks, $NorthLane/Road)
	for pad: MeshInstance3D in $NorthLane/Pads.get_children():
		_append_bounds(landmarks, pad)
	for part: MeshInstance3D in $RyokanObjective.get_children():
		_append_bounds(landmarks, part)
	_opening_landmarks = landmarks.duplicate()
	if not camera.calibrate_home(landmarks, 16.0 / 9.0, 0.09):
		push_error("Opening battlefield camera could not calibrate; keeping startup fallback pose.")
	camera.make_current()
	if not $BattlefieldTouch.bind(camera):
		push_error("Opening camera touch controls could not bind.")
	if not $BattlefieldCinema.install(camera, $BattlefieldTouch):
		push_error("Opening cinematic controls could not bind.")
	$BattlefieldCinema.preview_changed.connect($NorthLane/NorthRoute/Ingress.set_cinematic)
	var routes: Dictionary[StringName, Path3D] = {&"north": route}
	routes.merge($ExpansionFronts.routes)
	$BattlefieldCinema.preview_changed.connect($ExpansionFronts.set_cinematic)
	$RunController.phase_changed.connect(_unlock_expansion)
	var pad_roots: Array[Node3D] = [$NorthLane/Pads,$ExpansionFronts.pads]
	_mount_pad_inlays(pad_roots)
	if not $EncounterDirector.bind($RunController, routes):
		push_error("Opening encounter director could not bind to North Lane.")
	if $FirstDefense.bind($RunController,$EncounterDirector,routes,pad_roots,camera):
		$BattlefieldTouch.field_tapped.connect($FirstDefense.pick_pad)
		_mount_selection_halo()
		$DefenseControls.install($FirstDefense)
		$FirstDefense.bind_walker_readability($SolarSky)
		$BattlefieldCinema.bind_tower_views($FirstDefense)
		$RunCheckpoint.bind($FirstDefense)
		$CheckpointChoice.bind($RunCheckpoint)
		$FirstDefense.preparation_restored.connect(func() -> void:
			_unlock_expansion(-1,Run.Phase.PREP)
			_refresh_front_signs(-1,Run.Phase.PREP))
		$BattlefieldCinema.preview_changed.connect($DefenseControls.set_cinematic)
	else:
		push_error("First defense loop could not bind.")
	$SettlementGrowth.bind($RunController,$CampDressing)
	$SettlementGrowth.changed.connect(_sync_neighborhood)
	$SettlementGrowth.project_built.connect($SurvivorCampDetails.on_project_built)
	_sync_neighborhood()
	$VillagePanel.bind($SettlementGrowth,$RunController)
	$BattlefieldCinema.preview_changed.connect($VillagePanel.set_cinematic)
	$RunController.phase_changed.connect(_refresh_front_signs)
	_refresh_front_signs(-1,Run.Phase.PREP)

func _append_bounds(landmarks: PackedVector3Array, mesh: MeshInstance3D) -> void:
	var bounds := mesh.get_aabb()
	for corner in range(8):
		landmarks.append(mesh.to_global(bounds.get_endpoint(corner)))


func _unlock_expansion(_before: int, after: int) -> void:
	if after != Run.Phase.PREP or $RunController.wave < 3 or $ExpansionFronts.visible:
		return
	$ExpansionFronts.show()
	var frame := _opening_landmarks.duplicate()
	for route: Path3D in $ExpansionFronts.routes.values():
		for p in route.curve.get_baked_points():
			frame.append(route.to_global(p))
	for pad: MeshInstance3D in $ExpansionFronts.pads.get_children():
		_append_bounds(frame,pad)
	var camera := $BootstrapCamera as Tactical
	if camera.calibrate_home(frame,16.0/9.0,0.1):
		$BattlefieldTouch.bind(camera)


func _refresh_front_signs(_before: int, after: int) -> void:
	var counts: Dictionary = {}
	if after == Run.Phase.PREP:
		counts = $FirstDefense.wave_forecast().front_totals
	$NorthLane/NorthRoute/Ingress.set_preview_count(counts.get(&"north",-1))
	for id in $ExpansionFronts.routes:
		$ExpansionFronts.routes[id].get_node("Ingress").set_preview_count(counts.get(id,-1))



func _mount_pad_inlays(roots: Array[Node3D]) -> void:
	var mark := TorusMesh.new()
	mark.inner_radius = 0.56
	mark.outer_radius = 0.66
	mark.rings = 16
	mark.ring_segments = 6
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#efd5a2")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for group in roots:
		for pad: MeshInstance3D in group.get_children():
			var inlay := MeshInstance3D.new()
			inlay.name = "BuildInlay"
			inlay.mesh = mark
			inlay.material_override = material
			inlay.scale = Vector3(1.0,0.20,1.0)
			inlay.position.y = pad.get_aabb().end.y + 0.02
			inlay.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pad.add_child(inlay)



func _sync_neighborhood() -> void:
	$VillageLandmarks.show_progress($SettlementGrowth.state.owns("shack"),$SettlementGrowth.state.owns("stoop"))
	$SurvivorCampDetails.sync($SettlementGrowth.state)
	$VillageOutskirts.visible = $VillageLandmarks.previews_all()

func _mount_selection_halo() -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 0.91
	ring.outer_radius = 1.08
	ring.rings = 24
	ring.ring_segments = 6
	_selected_halo_material = StandardMaterial3D.new()
	_selected_halo_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_selected_halo = MeshInstance3D.new()
	_selected_halo.name = "SelectedHalo"
	_selected_halo.mesh = ring
	_selected_halo.material_override = _selected_halo_material
	_selected_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_selected_halo.hide()
	add_child(_selected_halo)
	$FirstDefense.changed.connect(_refresh_selection_halo)
	$BattlefieldCinema.preview_changed.connect(func(_active: bool) -> void: _refresh_selection_halo())

func _refresh_selection_halo() -> void:
	var id: StringName = $FirstDefense.selected_pad()
	var prep: bool = $RunController.phase == Run.Phase.PREP
	if not prep or id.is_empty() or not $BootstrapCamera.is_current():
		_selected_halo.hide()
		return
	var path := NodePath(id)
	var pad := $NorthLane/Pads.get_node_or_null(path) as MeshInstance3D
	if pad == null:
		pad = $ExpansionFronts.pads.get_node_or_null(path) as MeshInstance3D
	if pad == null or not pad.is_visible_in_tree():
		_selected_halo.hide()
		return
	if _selected_halo.get_parent() != pad:
		_selected_halo.reparent(pad,false)
		_selected_halo.position = Vector3(0.0,pad.get_aabb().end.y+0.044,0.0)
		_selected_halo.scale = Vector3(1.0,0.18,1.0)
	_selected_halo_material.albedo_color = Color("#ffd492") if $FirstDefense.quote() != null else Color("#d3ffe4")
	_selected_halo.show()
