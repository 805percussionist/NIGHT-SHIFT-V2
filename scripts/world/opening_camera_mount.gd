extends Node3D
## Use the native battlefield geometry to frame startup, not authored fixture points.
const Tactical := preload("res://scripts/camera/tactical_camera.gd")

func _ready() -> void:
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
	if not camera.calibrate_home(landmarks, 16.0 / 9.0, 0.09):
		push_error("Opening battlefield camera could not calibrate; keeping startup fallback pose.")
	camera.make_current()
	if not $BattlefieldTouch.bind(camera):
		push_error("Opening camera touch controls could not bind.")
	if not $BattlefieldCinema.install(camera, $BattlefieldTouch):
		push_error("Opening cinematic controls could not bind.")
	$BattlefieldCinema.preview_changed.connect($NorthLane/NorthRoute/Ingress.set_cinematic)
	var routes: Dictionary[StringName, Path3D] = {&"north": route}
	if not $EncounterDirector.bind($RunController, routes):
		push_error("Opening encounter director could not bind to North Lane.")
	if $FirstDefense.bind($RunController,$EncounterDirector,route,$NorthLane/Pads,camera):
		$BattlefieldTouch.field_tapped.connect($FirstDefense.pick_pad)
		$DefenseControls.install($FirstDefense)
		$BattlefieldCinema.preview_changed.connect($DefenseControls.set_cinematic)
	else:
		push_error("First defense loop could not bind.")

func _append_bounds(landmarks: PackedVector3Array, mesh: MeshInstance3D) -> void:
	var bounds := mesh.get_aabb()
	for corner in range(8):
		landmarks.append(mesh.to_global(bounds.get_endpoint(corner)))
