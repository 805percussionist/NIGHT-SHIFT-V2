extends Node3D
## Use the native battlefield geometry to frame startup, not authored fixture points.
const Tactical := preload("res://scripts/camera/tactical_camera.gd")
const Run := preload("res://scripts/run_controller.gd")
const Targeting := preload("res://scripts/world/tower_targeting.gd")
var _opening_landmarks: PackedVector3Array

func _ready() -> void:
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
		$DefenseControls.install($FirstDefense)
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
	$VillageLandmarks.show_progress($SettlementGrowth.state.owns("shack"))
	$VillageOutskirts.visible = $VillageLandmarks.previews_all()
