extends Node3D
## Every route owns its own sign and measured length. Visuals never change navigation.
@export var entry_name := "NORTH ENTRY"
@export var label_pixel_size := 0.020
var length_meters: float:
	get:
		return _length_meters

@onready var _route := get_parent() as Path3D
var _label: Label3D
var _arrow: MeshInstance3D
var _length_meters := 0.0
var _cinema := false
var _planned_count := -1

func _ready() -> void:
	_label = Label3D.new()
	_label.name = "EntryLabel"
	_label.position = Vector3(0, 2.12, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.pixel_size = label_pixel_size
	_label.font_size = 32
	_label.outline_size = 9
	_label.no_depth_test = true
	add_child(_label)
	_arrow = MeshInstance3D.new()
	_arrow.name = "DirectionArrow"
	_arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_arrow)
	_route.curve_changed.connect(_rebuild)
	_rebuild()

func set_cinematic(active: bool) -> void:
	_cinema = active
	visible = not active and _length_meters > 0.0

func _rebuild() -> void:
	_length_meters = 0.0
	var points := _route.curve.get_baked_points() if _route.curve != null else PackedVector3Array()
	if points.size() < 2:
		visible = false
		return
	for i in range(1,points.size()):
		_length_meters += _route.to_global(points[i-1]).distance_to(_route.to_global(points[i]))
	position = points[0]
	_sync_label()
	var ahead := _route.curve.sample_baked(minf(2.0, _route.curve.get_baked_length())) - points[0]
	var forward := Vector3(ahead.x,0,ahead.z).normalized()
	if forward.is_zero_approx():
		forward = Vector3.FORWARD
	var across := Vector3.UP.cross(forward)
	var surface := StandardMaterial3D.new()
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.albedo_color = Color("#f3d997")
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,surface)
	var lift := Vector3.UP*0.055
	var span := minf(1.0,_route.curve.get_baked_length()*0.23)
	for i in range(2):
		var tip := lift + forward * span * (0.92 + i)
		mesh.surface_add_vertex(tip)
		mesh.surface_add_vertex(tip - forward*span*0.65 + across*0.4)
		mesh.surface_add_vertex(tip - forward*span*0.65 - across*0.4)
	mesh.surface_end()
	_arrow.mesh = mesh
	set_cinematic(_cinema)


func set_preview_count(value: int) -> void:
	_planned_count = value
	_sync_label()

func _sync_label() -> void:
	var heading := entry_name if _planned_count<0 else "%s · %d inbound" % [entry_name,_planned_count]
	_label.text = "%s\n%d m to gate" % [heading,roundi(_length_meters)]
