extends Node3D
## Licensed scenery on the actual battlefield. Normalize authored GLB scale and
## keep the original collision/route ownership; environment art is visual only.
const SakuraFinish := preload("res://scripts/world/sakura_ground_finish.gd")
const PLAN := [
	["Machiya","kyoto-machiya-townhouse",Vector3(-16.2,0,-6.2),Vector3(5.0,5.2,5.4)],
	["Residence","japanese-suburban-house",Vector3(16.8,0,-6.4),Vector3(5.1,4.7,5.2)],
	["RamenShop","japanese-ramen-shop",Vector3(14.8,0,2.6),Vector3(5.0,3.9,4.7)],
	["TeaHouse","japanese-tea-house",Vector3(-15.3,0,2.7),Vector3(5.1,4.1,5.0)],
	["ZenGarden","japanese-zen-garden",Vector3(17.2,0,9.0),Vector3(6.1,2.1,5.8)],
	["Onsen","japanese-onsen-hot-spring",Vector3(-32.0,0,-22.4),Vector3(7.3,4.7,6.9)],
	["School","japanese-school-building",Vector3(32.0,0,-23.8),Vector3(7.5,5.2,6.7)],
	["JapaneseMaple","japanese-maple-tree",Vector3(-11.2,0,-0.2),Vector3(3.8,5.1,3.8)],
	["RamenDining","ramen-shop-interior",Vector3(21.0,0,3.8),Vector3(5.0,3.6,3.8)],
	["Sakura","pink-cherry-blossom-tree",Vector3(-10.8,0,5.0),Vector3(4.4,5.4,4.3)],
	["PottedBonsai","bonsai-tree-in-pot",Vector3(11.8,0,-1.4),Vector3(1.15,1.9,1.16)],
	["FloweringBonsai","cherry-blossom-bonsai",Vector3(13.0,0,6.1),Vector3(1.45,1.65,1.46)],
	["GardenBonsai","bonsai-tree",Vector3(10.1,0,4.8),Vector3(1.7,2.2,1.7)],
]
const Paving := preload("res://assets/materials/road_paving.tres")
var footprints: Array[Rect2] = []
var _preview_all := false

func show_progress(shack_owned: bool, stoop_owned: bool = false) -> void:
	for model: Node3D in get_children():
		match model.name:
			&"JapaneseMaple", &"Sakura":
				model.show()
			&"Residence":
				model.visible = _preview_all or shack_owned
			&"PottedBonsai", &"FloweringBonsai", &"GardenBonsai":
				model.visible = _preview_all or stoop_owned
			_:
				model.visible = _preview_all

func previews_all() -> bool:
	return _preview_all

func _ready() -> void:
	_preview_all = OS.is_debug_build() and "--preview-village" in OS.get_cmdline_user_args()
	for layout: Array in PLAN:
		var name_hint: String = layout[0]
		var path := "res://assets/environment/mint/%s.glb" % layout[1]
		var prefab := load(path) as PackedScene
		if prefab == null:
			push_error("Missing environment model: "+name_hint)
			continue
		var model := prefab.instantiate() as Node3D
		model.name = name_hint
		add_child(model)
		if name_hint == "Sakura":
			SakuraFinish.apply(model)
		var bounds := _scan(model,model.global_transform.affine_inverse())
		if not bounds.has_volume():
			model.queue_free()
			push_error("Invalid environment model bounds: "+name_hint)
			continue
		var limit: Vector3 = layout[3]
		var fit := minf(limit.x/bounds.size.x,minf(limit.y/bounds.size.y,limit.z/bounds.size.z))
		var origin: Vector3 = layout[2]
		model.scale = Vector3.ONE*fit
		var center := bounds.get_center()
		model.position = origin-Vector3(center.x,bounds.position.y,center.z)*fit
		var span := Vector2(bounds.size.x,bounds.size.z)*fit
		footprints.append(Rect2(Vector2(origin.x,origin.z)-span*0.5,span))
	_mount_streets()
	show_progress(false)


func _mount_streets() -> void:
	var streets := Node3D.new()
	streets.name = "VillageFootpaths"
	add_child(streets)
	var stone := Paving.duplicate() as StandardMaterial3D
	stone.albedo_color = Color("#6b6656")
	for side: float in [-1.0,1.0]:
		_street(streets,Vector2(side*15.6,-8.0),Vector2(side*15.6,8.2),stone)
		_street(streets,Vector2(side*15.6,-8.0),Vector2(side*29.8,-10.0),stone)
		_street(streets,Vector2(side*29.8,-10.0),Vector2(side*29.8,-32.4),stone)


func _street(parent: Node3D, start: Vector2, end: Vector2, surface: Material) -> void:
	var path := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(1.22,0.025,start.distance_to(end)+0.1)
	path.mesh = slab
	path.material_override = surface
	var mid := (start+end)*0.5
	path.position = Vector3(mid.x,0.012,mid.y)
	path.rotation.y = atan2(end.x-start.x,end.y-start.y)
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(path)


func _scan(node: Node3D, into_model: Transform3D) -> AABB:
	var found := AABB()
	if node is MeshInstance3D:
		found = into_model * node.global_transform * node.get_aabb()
	for child in node.get_children():
		if child is Node3D:
			var piece := _scan(child,into_model)
			if piece.has_volume():
				found = found.merge(piece) if found.has_volume() else piece
	return found
