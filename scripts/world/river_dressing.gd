extends Node3D
## Scenic river adapted from the experimental valley. The main scene owns the
## terrain, all defense paths, and lighting; the river adds no collisions.
const WATER_SHADER := preload("res://scripts/world/river_water.gdshader")
const FOREST_FLOOR := preload("res://assets/materials/valley_forest_floor.webp")
const PAVING := preload("res://assets/materials/road_paving.tres")
const CURVE: Array[Vector2] = [
	Vector2(-80,27),Vector2(-58,24),Vector2(-40,19),Vector2(-24,15),
	Vector2(-12,13.4),Vector2(-4,10.8),Vector2(5,11.5),Vector2(13,15.8),
	Vector2(24,20),Vector2(39,22.3),Vector2(58,27),Vector2(80,30)
]
var _water: ShaderMaterial
var _sky: Node
var _spine := PackedVector3Array()
var _offset := PackedVector3Array()
var _length := PackedFloat32Array()

func _ready() -> void:
	var path := Curve3D.new()
	path.bake_interval = 1.35
	for i in range(CURVE.size()):
		var point := _on_ground(CURVE[i])
		var tangent := (_on_ground(CURVE[mini(i+1,CURVE.size()-1)])-_on_ground(CURVE[maxi(0,i-1)]))*0.15
		path.add_point(point,-tangent,tangent)
	_spine = path.get_baked_points()
	var running := 0.0
	for i in range(_spine.size()):
		if i > 0:
			running += _spine[i].distance_to(_spine[i-1])
		_length.append(running)
		var along := _spine[mini(i+1,_spine.size()-1)]-_spine[maxi(0,i-1)]
		_offset.append(along.cross(Vector3.UP).normalized()*(1.65+0.40*sin(running*0.19)+0.23*sin(running*0.63)))
	_sky = get_node_or_null("../SolarSky")
	_water = ShaderMaterial.new()
	_water.shader = WATER_SHADER
	_water.set_shader_parameter("flow_time",0.0)
	_water.set_shader_parameter("night_mix",0.0)
	_strip("Water",-1.0,1.0,0.075,0.075,_water)
	var bank := StandardMaterial3D.new()
	bank.albedo_texture = FOREST_FLOOR
	bank.albedo_color = Color("#9d9489")
	bank.uv1_scale = Vector3(2.2,2.2,1.0)
	bank.roughness = 0.95
	_strip("NearBank",-1.53,-0.95,0.025,0.093,bank)
	_strip("FarBank",0.95,1.53,0.093,0.025,bank)
	var stones := PAVING.duplicate() as StandardMaterial3D
	stones.albedo_color = Color("#6c6758")
	stones.roughness = 0.94
	_boulders(stones)

func _process(_delta: float) -> void:
	if is_instance_valid(_sky):
		_water.set_shader_parameter("flow_time",fmod(_sky.visual_elapsed,7200.0))
		_water.set_shader_parameter("night_mix",_sky.night_feature_weight)

func _on_ground(p: Vector2) -> Vector3:
	return Vector3(p.x,0,p.y)

func distance_to_center(p: Vector3) -> float:
	var closest := INF
	for i in range(1,_spine.size()):
		var q := Geometry3D.get_closest_point_to_segment(Vector3(p.x,0,p.z),_spine[i-1],_spine[i])
		closest = minf(closest,Vector2(p.x-q.x,p.z-q.z).length())
	return closest

func _strip(label: String, a: float, b: float, low: float, high: float, material: Material) -> void:
	var geo := SurfaceTool.new()
	geo.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,_spine.size()):
		for j in [Vector2i(i-1,0),Vector2i(i,0),Vector2i(i-1,1),Vector2i(i,0),Vector2i(i,1),Vector2i(i-1,1)]:
			var side: bool = j.y == 0
			geo.set_uv(Vector2(float(j.y),_length[j.x]*0.26))
			geo.add_vertex(_spine[j.x]+_offset[j.x]*(a if side else b)+Vector3.UP*(low if side else high))
	geo.index()
	geo.generate_normals()
	geo.generate_tangents()
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = geo.commit()
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func _boulders(material: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8173
	var stone := SphereMesh.new()
	stone.radial_segments = 8
	stone.rings = 5
	var batch := MultiMesh.new()
	batch.mesh = stone
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.instance_count = 44
	for i in range(batch.instance_count):
		var index := clampi(roundi((i+0.5)*(_spine.size()-1)/float(batch.instance_count)),1,_spine.size()-2)
		var sign_side := -1.0 if i%2 == 0 else 1.0
		var p := _spine[index]+_offset[index]*sign_side*rng.randf_range(1.17,1.43)+Vector3.UP*0.09
		var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled_local(Vector3(rng.randf_range(0.42,0.9),rng.randf_range(0.28,0.55),rng.randf_range(0.33,0.76)))
		batch.set_instance_transform(i,Transform3D(basis,p))
	var instance := MultiMeshInstance3D.new()
	instance.name = "RiverStones"
	instance.multimesh = batch
	instance.material_override = material
	add_child(instance)
