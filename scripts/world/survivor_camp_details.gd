extends Node3D
## Art-only, reference-led camp parcels. Existing settlement IDs and save
## schema own visibility; no additional costs, routes, or colliders.
const WOOD := preload("res://assets/materials/timber.tres")
const STONE := preload("res://assets/materials/road_paving.tres")
const CLOTH := preload("res://scripts/world/survivor_cloth.gdshader")
const Run := preload("res://scripts/run_controller.gd")
const State := preload("res://scripts/world/settlement_state.gd")
const RAIN := Vector3(8.25,0,0.8)
const SHACK := Vector3(-9.1,0,-6.0)
const BRIDGE := Vector3(-17.6,0,8.1)
var _materials: Dictionary[StringName,Material] = {}
var _meshes: Dictionary[StringName,Mesh] = {}
var _groups: Dictionary[StringName,Array] = {}
var _cloths: Array[ShaderMaterial] = []
var _lamps: Array[OmniLight3D] = []
var _sky: Node3D
var _glow: StandardMaterial3D
var footprints: Dictionary[StringName,Rect2] = {}
var batches: Dictionary[StringName,int] = {}
var part_bounds: Dictionary[StringName,Array] = {}
var dust_enabled := true
var dust_burst_count := 0
var _dust: CPUParticles3D
var _run: Node

func _ready() -> void:
	_sky = get_node("../SolarSky")
	_run = get_node("../RunController")
	_prepare_materials()
	_prepare_meshes()
	var base := _section("WaterAndSupplies", RAIN)
	_barrel(Vector3(-0.66,0,0.38),0.43)
	_barrel(Vector3(0.62,0,-0.38),0.40)
	_box(&"Stone",Vector3(0,0.045,0),Vector3(2.85,0.09,2.25))
	_box(&"Timber",Vector3(0.66,0.12,0.58),Vector3(0.82,0.15,0.58))
	_crate(Vector3(0.66,0.25,0.58))
	_flush(base)
	footprints[&"WaterAndSupplies"] = Rect2(RAIN.x-1.425,RAIN.z-1.125,2.85,2.25)
	var shelter := _section("RainwaterShelter", RAIN)
	_frame(2.50,1.86,2.0)
	_tiled_roof(2.85,2.25,2.18)
	_gutter(Vector3(0,2.13,1.16),2.72)
	_bar(Vector3(1.12,2.13,1.16),Vector3(1.12,0.86,0.38),0.075,&"Metal")
	_glass_lantern(shelter,Vector3(-1.02,1.72,0.92))
	_cloth(shelter,Vector3(-0.78,1.88,-0.88),0.67,0.82,Color("#b5a18a"),false)
	_flush(shelter)
	footprints[&"RainwaterShelter"] = Rect2(RAIN.x-1.50,RAIN.z-1.23,3.0,2.46)
	var drying := _section("DryingRack",Vector3(8.0,0,4.5))
	for x in [-0.92,0.92]:
		_box(&"Timber",Vector3(x,0.84,0),Vector3(0.12,1.68,0.12))
		_box(&"Stone",Vector3(x,0.07,0),Vector3(0.36,0.14,0.34))
	_bar(Vector3(-0.92,1.63,0),Vector3(0.92,1.63,0),0.03,&"Rope")
	_cloth(drying,Vector3(-0.58,1.61,0),0.57,0.80,Color("#8c8176"),false)
	_cloth(drying,Vector3(0.09,1.61,0),0.55,0.55,Color("#a48a56"),true)
	_cloth(drying,Vector3(0.67,1.61,0),0.43,0.66,Color("#586a6b"),false)
	_flush(drying)
	footprints[&"DryingRack"] = Rect2(6.85,4.25,2.30,0.50)
	var store := _section("StorehouseFinish",SHACK)
	# Refine the existing persistent shack without replacing its gameplay node.
	for z in [-0.88,-0.45,0.0,0.45,0.88]:
		for x in [-1.40,1.40]:
			_box(&"Timber",Vector3(x,1.06,z),Vector3(0.09,1.78,0.055))
	for x in [-1.45,-0.92,0.92,1.45]:
		_box(&"Timber",Vector3(x,1.05,1.08),Vector3(0.075,1.76,0.08))
	_tile_courses(3.32,2.84,2.40,0.36)
	for i in range(3):
		_sack(Vector3(-1.66,0.14+i*0.23,-0.56+0.04*i),Vector3(0.54,0.28,0.72))
	_crate(Vector3(1.68,0.02,0.48))
	_glass_lantern(store,Vector3(1.20,1.78,1.06))
	_cloth(store,Vector3(-0.57,1.78,1.11),0.44,0.62,Color("#a78d60"),true)
	_flush(store)
	footprints[&"StorehouseFinish"] = Rect2(SHACK.x-2.0,SHACK.z-1.26,4.0,2.70)
	var bridge := _section("BridgekeeperStation",BRIDGE)
	# Small shelter on dry bank, facing the existing bridge landing.
	_box(&"Stone",Vector3(0,0.09,0),Vector3(3.48,0.18,2.93))
	for i in range(12):
		_box(&"Timber",Vector3(-1.49+0.27*i,0.25,0.0),Vector3(0.25,0.14,2.72))
	_frame(2.70,2.20,2.10)
	_tiled_roof(3.38,2.96,2.48)
	for i in range(13):
		var x := -1.32+0.22*i
		_box(&"Timber",Vector3(x,1.20,-1.10),Vector3(0.20,1.75,0.11))
	for side in [-1.0,1.0]:
		for i in range(7):
			_box(&"Timber",Vector3(side*1.36,0.70,-0.93+0.31*i),Vector3(0.13,0.86,0.28))
	_box(&"Timber",Vector3(-0.80,0.93,0.48),Vector3(0.94,0.12,0.64))
	_box(&"Timber",Vector3(-0.80,0.57,0.48),Vector3(0.72,0.65,0.47))
	_crate(Vector3(0.90,0.34,-0.52))
	_sack(Vector3(-0.73,1.10,0.48),Vector3(0.65,0.31,0.45))
	_glass_lantern(bridge,Vector3(1.12,1.91,1.10))
	_cloth(bridge,Vector3(-0.75,2.12,1.13),0.66,0.75,Color("#676f73"),true)
	_flush(bridge)
	footprints[&"BridgekeeperStation"] = Rect2(BRIDGE.x-1.75,BRIDGE.z-1.51,3.50,3.02)
	_mount_dust()
	sync(State.new())
	_refresh_weather()

func sync(state: State) -> void:
	$WaterAndSupplies.show()
	$RainwaterShelter.visible = state.owns("lanterns")
	$DryingRack.visible = state.owns("stoop")
	$StorehouseFinish.visible = state.owns("shack")
	$BridgekeeperStation.visible = state.owns("shack")

func _process(_delta: float) -> void:
	_refresh_weather()
	if is_instance_valid(_dust):
		_dust.speed_scale = 0.0 if _run.simulation_paused or _run.phase == Run.Phase.DEFEAT else 1.0

func _mount_dust() -> void:
	_dust = CPUParticles3D.new()
	_dust.name = "ConstructionDust"
	_dust.emitting = false
	_dust.one_shot = true
	_dust.amount = 14
	_dust.lifetime = 0.7
	_dust.explosiveness = 0.9
	_dust.local_coords = true
	_dust.direction = Vector3.UP
	_dust.spread = 55.0
	_dust.gravity = Vector3(0,0.18,0)
	_dust.initial_velocity_min = 0.24
	_dust.initial_velocity_max = 0.67
	_dust.scale_amount_min = 0.32
	_dust.scale_amount_max = 0.80
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.36,0.36)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var soft := GradientTexture2D.new()
	soft.width=32
	soft.height=32
	soft.fill=GradientTexture2D.FILL_RADIAL
	soft.fill_from=Vector2(0.5,0.5)
	soft.fill_to=Vector2(1.0,0.5)
	var radial := Gradient.new()
	radial.colors=PackedColorArray([Color(0.72,0.60,0.44,0.52),Color(0.68,0.57,0.42,0.0)])
	soft.gradient=radial
	mat.albedo_texture=soft
	mesh.material=mat
	_dust.mesh=mesh
	var fade := Gradient.new()
	fade.colors=PackedColorArray([Color(1,1,1,0.75),Color(1,1,1,0)])
	_dust.color_ramp=fade
	_dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dust)

func on_project_built(id: String) -> void:
	if not dust_enabled or not is_instance_valid(_dust):
		return
	match id:
		"lanterns": _dust.position = RAIN+Vector3(0,0.1,0.85)
		"stoop": _dust.position = Vector3(9.1,0.18,-3.08)
		"shack": _dust.position = SHACK+Vector3(0,0.14,1.34)
		_: return
	_dust.restart()
	_dust.emitting = true
	dust_burst_count += 1

func _refresh_weather() -> void:
	if not is_instance_valid(_sky):
		return
	var night: float = _sky.night_feature_weight
	var t: float = _sky.visual_elapsed
	var wind: float = _sky.wind_strength()
	for material in _cloths:
		material.set_shader_parameter("wind_time",t)
		material.set_shader_parameter("wind_strength",wind)
	_glow.emission_energy_multiplier = lerpf(0.04,0.84,night)
	for lamp in _lamps:
		lamp.light_energy = night*0.65*(1.0+0.055*sin(t*7.0+lamp.global_position.x))
		lamp.visible = night>0.02

func _section(id: String, origin: Vector3) -> Node3D:
	var section := Node3D.new()
	section.name = id
	section.position = origin
	add_child(section)
	return section

func _prepare_materials() -> void:
	var wood := WOOD.duplicate() as StandardMaterial3D
	wood.albedo_color = Color("#947b62")
	wood.uv1_triplanar = true
	wood.uv1_world_triplanar = true
	wood.uv1_scale=Vector3.ONE*0.78
	wood.vertex_color_use_as_albedo = true
	_materials[&"Timber"] = wood
	var stone := STONE.duplicate() as StandardMaterial3D
	stone.vertex_color_use_as_albedo = true
	_materials[&"Stone"] = stone
	for pair in [[&"Roof","#414f54"],[&"Metal","#45494a"],[&"Rope","#796248"],[&"Sack","#c3a47a"],[&"Water","#4b7e7c"]]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(pair[1])
		mat.roughness = 0.26 if pair[0]==&"Water" else 0.91
		mat.vertex_color_use_as_albedo = pair[0] in [&"Roof",&"Sack"]
		if pair[0]==&"Roof":
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		_materials[pair[0]] = mat
	_glow = StandardMaterial3D.new()
	_glow.albedo_color = Color("#e9bd79")
	_glow.emission_enabled = true
	_glow.emission = Color("#efaa54")
	_materials[&"Glass"] = _glow

func _prepare_meshes() -> void:
	_meshes[&"Box"] = BoxMesh.new()
	var cyl := CylinderMesh.new()
	cyl.height = 1.0
	cyl.radial_segments = 16
	cyl.rings = 1
	_meshes[&"Cylinder"] = cyl
	var band := cyl.duplicate() as CylinderMesh
	band.cap_top = false
	band.cap_bottom = false
	_meshes[&"Band"] = band
	var sack := SphereMesh.new()
	sack.radial_segments = 12
	sack.rings = 6
	_meshes[&"Sphere"] = sack
	# Rounded kawara profile: actual half-cylinder surface, not a ridged box.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(6):
		var a := PI*float(i)/6.0
		var b := PI*float(i+1)/6.0
		var p := Vector3(cos(a)*0.5,sin(a)*0.5,-0.5)
		var q := Vector3(cos(b)*0.5,sin(b)*0.5,-0.5)
		var r := p+Vector3.BACK
		var t := q+Vector3.BACK
		for v in [p,q,r,q,t,r]:
			st.add_vertex(v)
	st.index()
	st.generate_normals()
	_meshes[&"Tile"] = st.commit()

func _part(material: StringName, shape: StringName, pose: Transform3D) -> void:
	var key := StringName(str(material)+"_"+str(shape))
	if not _groups.has(key):
		_groups[key] = []
	_groups[key].append(pose)

func _box(mat: StringName, at: Vector3, size: Vector3, pitch: float = 0.0, yaw: float = 0.0) -> void:
	var b := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)
	_part(mat,&"Box",Transform3D(b.scaled_local(size),at))

func _cylinder(mat: StringName, at: Vector3, radius: float, height: float) -> void:
	_part(mat,&"Cylinder",Transform3D(Basis.IDENTITY.scaled(Vector3(radius*2.0,height,radius*2.0)),at))

func _sack(at: Vector3, size: Vector3) -> void:
	_part(&"Sack",&"Sphere",Transform3D(Basis(Vector3.UP,0.21*sin(at.y*6.0)).scaled_local(size),at))

func _bar(a: Vector3, b: Vector3, width: float, mat: StringName) -> void:
	var direction := b-a
	var basis := Basis.looking_at(direction,Vector3.UP if absf(direction.normalized().dot(Vector3.UP))<0.96 else Vector3.RIGHT)
	_part(mat,&"Box",Transform3D(basis.scaled_local(Vector3(width,width,direction.length())),(a+b)*0.5))

func _frame(width: float, depth: float, height: float) -> void:
	for x in [-width*0.5,width*0.5]:
		for z in [-depth*0.5,depth*0.5]:
			_box(&"Stone",Vector3(x,0.14,z),Vector3(0.32,0.28,0.32))
			_box(&"Timber",Vector3(x,height*0.5+0.08,z),Vector3(0.15,height,0.15))
			_bar(Vector3(x,height-0.44,z),Vector3(x*0.72,height,z),0.10,&"Timber")
		_bar(Vector3(x,height,-depth*0.5-0.12),Vector3(x,height,depth*0.5+0.12),0.15,&"Timber")
	for z in [-depth*0.5,depth*0.5]:
		_bar(Vector3(-width*0.55,height,z),Vector3(width*0.55,height,z),0.15,&"Timber")

func _tiled_roof(width: float, depth: float, ridge_y: float) -> void:
	for side in [-1.0,1.0]:
		var z: float = side*depth*0.25
		_box(&"Roof",Vector3(0,ridge_y-absf(z)*tan(0.30)-0.005,z),Vector3(width,0.12,depth*0.54),side*0.30)
		_box(&"Timber",Vector3(0,ridge_y-0.27,side*depth*0.49),Vector3(width,0.10,0.09))
	_tile_courses(width,depth,ridge_y,0.30)

func _tile_courses(width: float, depth: float, ridge_y: float, pitch: float) -> void:
	var columns := ceili(width/0.22)
	var tile_width := width/float(columns)
	for side in [-1.0,1.0]:
		for row in range(3):
			var z: float = side*depth*(0.10+0.17*row)
			var y := ridge_y - absf(z)*tan(pitch)+0.055
			for i in range(columns):
				var x := -width*0.5+(float(i)+0.5)*tile_width
				var basis := Basis(Vector3.RIGHT,side*pitch)
				var pose := Transform3D(basis.scaled_local(Vector3(tile_width*0.94,0.145,depth*0.20)),Vector3(x,y,z))
				_part(&"Roof",&"Tile",pose)
	# Curved ridge caps over both banks, slightly overlapping like real tiles.
	for i in range(columns):
		var x := -width*0.5+(float(i)+0.5)*tile_width
		var pose := Transform3D(Basis(Vector3.UP,PI*0.5).scaled_local(Vector3(0.36,0.26,tile_width*1.05)),Vector3(x,ridge_y+0.08,0))
		_part(&"Roof",&"Tile",pose)

func _gutter(at: Vector3,width: float) -> void:
	_box(&"Metal",at,Vector3(width,0.055,0.15))
	for z in [-0.065,0.065]:
		_box(&"Metal",at+Vector3(0,0.04,z),Vector3(width,0.08,0.025))

func _barrel(at: Vector3, radius: float) -> void:
	_cylinder(&"Timber",at+Vector3.UP*0.35,radius,0.70)
	for i in range(18):
		var a := TAU*float(i)/18.0
		var center := at+Vector3(cos(a)*radius,0.36,sin(a)*radius)
		_box(&"Timber",center,Vector3(0.05,0.70,TAU*radius/18.0),0,-a)
	for y in [0.16,0.55,0.72]:
		_part(&"Metal",&"Band",Transform3D(Basis.IDENTITY.scaled(Vector3((radius+0.025)*2.0,0.05,(radius+0.025)*2.0)),at+Vector3.UP*y))
	_cylinder(&"Water",at+Vector3.UP*0.716,radius-0.04,0.015)

func _crate(at: Vector3) -> void:
	_box(&"Timber",at+Vector3.UP*0.20,Vector3(0.60,0.40,0.50))
	for x in [-0.24,0.24]:
		_box(&"Timber",at+Vector3(x,0.20,0.26),Vector3(0.07,0.42,0.04))
	_box(&"Timber",at+Vector3(0,0.35,0.26),Vector3(0.61,0.06,0.04))

func _glass_lantern(parent: Node3D, at: Vector3) -> void:
	_box(&"Metal",at+Vector3.UP*0.17,Vector3(0.24,0.07,0.25))
	_box(&"Metal",at-Vector3.UP*0.17,Vector3(0.24,0.07,0.25))
	_box(&"Glass",at,Vector3(0.18,0.30,0.18))
	for x in [-0.10,0.10]:
		for z in [-0.10,0.10]:
			_box(&"Metal",at+Vector3(x,0,z),Vector3(0.035,0.33,0.035))
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = Color("#ffc589")
	lamp.omni_range = 2.6
	lamp.shadow_enabled = false
	parent.add_child(lamp)
	_lamps.append(lamp)

func _cloth(parent: Node3D, at: Vector3, width: float, height: float, col: Color, mark: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(8):
		for j in range(8):
			for p in [Vector2(i,j),Vector2(i+1,j),Vector2(i,j+1),Vector2(i+1,j),Vector2(i+1,j+1),Vector2(i,j+1)]:
				var uv: Vector2 = p/8.0
				st.set_uv(uv)
				st.add_vertex(Vector3((uv.x-0.5)*width,-uv.y*height,0.015*sin(uv.x*19.0)*uv.y))
	st.index()
	st.generate_normals()
	var cloth := MeshInstance3D.new()
	cloth.position = at
	cloth.mesh = st.commit()
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = CLOTH
	mat.set_shader_parameter("fabric",col)
	mat.set_shader_parameter("ink_mark",mark)
	cloth.material_override = mat
	parent.add_child(cloth)
	_cloths.append(mat)

func _flush(parent: Node3D) -> void:
	var count := 0
	var boxes: Array[AABB] = []
	for key in _groups:
		var parts: Array = _groups[key]
		var split := str(key).split("_")
		var batch := MultiMesh.new()
		batch.mesh = _meshes[StringName(split[1])]
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.instance_count = parts.size()
		for i in range(parts.size()):
			batch.set_instance_transform(i,parts[i])
			var tint := 0.94+0.10*sin(float(i)*2.399+float(parent.name.length()))
			batch.set_instance_color(i,Color(tint,tint,tint))
			boxes.append(parent.transform * parts[i] * batch.mesh.get_aabb())
		var node := MultiMeshInstance3D.new()
		node.name = key
		node.multimesh = batch
		node.material_override = _materials[StringName(split[0])]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
		count += parts.size()
	batches[parent.name] = count
	part_bounds[parent.name] = boxes
	_groups.clear()
