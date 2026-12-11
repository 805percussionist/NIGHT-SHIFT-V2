extends Node3D
## Continuous forested terrain beyond the playable valley. Three mountainside
## bands with deterministic seed, vertex colors, and two instanced cedar groves.
## No collisions, AI, gameplay blockers or new texture loads.
@export var world_seed: int = 731
@export var ridge_segments: int = 96
const INNER := [126.0, 255.0, 465.0]
const OUTER := [300.0, 520.0, 775.0]
const HEIGHTS := [68.0, 130.0, 205.0]
const ROWS := 12
const FOREST_COUNTS := [1200, 650, 0]
var _noise := FastNoiseLite.new()
# Keep the lightweight placement coordinates for deterministic validation;
# headless Godot's dummy renderer returns identity for MultiMesh transforms.
var forest_positions: Dictionary[StringName, PackedVector3Array] = {}

func _ready() -> void:
	build()

func _point(layer: int, a: float, t: float) -> Vector3:
	var radius := lerpf(INNER[layer], OUTER[layer], t)
	var x := cos(a)*radius
	var z := sin(a)*radius
	# Low gaps at the north/south valley mouths, asymmetrical folded ridges.
	var valley := 0.45+0.55*smoothstep(0.12,0.90,absf(cos(a+0.18+layer*0.11)))
	var peaks := 0.70+0.24*_noise.get_noise_2d(x,z)+0.18*sin(a*3.0+layer*1.1)+0.12*sin(a*7.0-layer)
	var ridge := pow(maxf(0.0,sin(PI*t)),0.82)
	var slope := (0.58+0.42*smoothstep(0.0,0.8,t))
	var base: float = -4.0 + HEIGHTS[layer]*0.05*t
	var h: float = base + ridge*HEIGHTS[layer]*valley*peaks*slope
	return Vector3(x,h,z)

func _tone(layer: int, p: Vector3, t: float) -> Color:
	var colors := [Color("#294c34"), Color("#49665b"), Color("#748c98")]
	var tint: Color = colors[layer]
	var folds := _noise.get_noise_2d(p.x*1.8,p.z*1.8)
	var coarse := _noise.get_noise_2d(p.x*7.0,p.z*7.0)
	var light := clampf(0.92+folds*0.46+coarse*0.14+0.13*t,0.62,1.3)
	return Color(tint.r*light,tint.g*light,tint.b*light)

func build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	forest_positions.clear()
	_noise.seed = world_seed
	_noise.frequency = 0.016
	_noise.fractal_octaves = 4
	var count := maxi(64,ridge_segments)
	for layer in range(3):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in range(ROWS):
			var t := float(row)/ROWS
			var u := float(row+1)/ROWS
			for i in range(count):
				var a := TAU*float(i)/count
				var b := TAU*float(i+1)/count
				var p := _point(layer,a,t)
				var q := _point(layer,b,t)
				var r := _point(layer,a,u)
				var s := _point(layer,b,u)
				for vertex in [p,r,q,q,r,s]:
					st.set_color(_tone(layer,vertex,t if vertex==p or vertex==q else u))
					st.add_vertex(vertex)
		st.index()
		st.generate_normals()
		var ridge := MeshInstance3D.new()
		ridge.name = ["CedarFoothills","ForestedMountain","DistantAlpineRidge"][layer]
		ridge.mesh = st.commit()
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		ridge.material_override = mat
		ridge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ridge)
		if FOREST_COUNTS[layer] > 0:
			_add_forest(ridge,layer)
		if layer == 0:
			_add_valley_flanks(ridge)

func _cedar_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A tapered, irregular five-tier Japanese cedar silhouette; branch skirts
	# overlap, and lighter tips contrast against the dark inner canopy.
	for tier in range(5):
		var y := 0.16+tier*0.15
		var radius := 0.20*(1.0-tier*0.15)
		var tip := Vector3(0,y+0.34,0)
		for i in range(6):
			var a := TAU*i/6.0
			var b := TAU*(i+1)/6.0
			var p := Vector3(cos(a)*radius*(0.88+0.12*sin(i*4.3+tier)),y,sin(a)*radius)
			var q := Vector3(cos(b)*radius*(0.88+0.12*sin((i+1)%6*4.3+tier)),y,sin(b)*radius)
			for v in [p,q,tip]:
				st.set_color(Color(0.48,0.62,0.50) if v==tip else Color(0.28,0.40,0.28))
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()

func _add_forest(ridge: MeshInstance3D, layer: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed+layer*97
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = _cedar_mesh()
	batch.instance_count = FOREST_COUNTS[layer]
	var placements := PackedVector3Array()
	for i in range(batch.instance_count):
		var a := rng.randf_range(0.0,TAU)
		var t := rng.randf_range(0.18,0.83)
		var p := _point(layer,a,t)
		# Deterministic patchy stands rather than a regular grid.
		if _noise.get_noise_2d(p.x*2.5,p.z*2.5) < -0.13:
			a += 0.18
			p = _point(layer,a,t)
		var h := rng.randf_range(5.0,10.5) if layer==0 else rng.randf_range(7.0,13.5)
		var width := h*rng.randf_range(0.8,1.2)
		var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled_local(Vector3(width,h,width))
		var origin := p-Vector3.UP*0.9
		placements.append(origin)
		batch.set_instance_transform(i,Transform3D(basis,origin))
		var green := rng.randf_range(0.74,1.0)
		batch.set_instance_color(i,Color(green*0.75,green,green*0.74))
	var forest := MultiMeshInstance3D.new()
	forest.name = "JapaneseCedarCanopy"
	forest_positions[StringName(str(ridge.name)+"/"+str(forest.name))] = placements
	forest.multimesh = batch
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	forest.material_override = mat
	forest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ridge.add_child(forest)


func _add_valley_flanks(ridge: MeshInstance3D) -> void:
	var ground := get_parent().get_node_or_null("ValleyTerrain")
	if not is_instance_valid(ground) or not ground.has_method("elevation"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed+511
	var batch := MultiMesh.new()
	batch.mesh = _cedar_mesh()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.instance_count = 420
	var placements := PackedVector3Array()
	for i in range(batch.instance_count):
		var side := -1.0 if i%2==0 else 1.0
		var x := side*rng.randf_range(85.0,126.0)
		var z := rng.randf_range(-138.0,138.0)
		var y: float = float(ground.elevation(x,z)) + ground.position.y
		var h := rng.randf_range(4.5,10.0)
		var width := h*rng.randf_range(0.85,1.2)
		var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled_local(Vector3(width,h,width))
		var origin := Vector3(x,y-0.65,z)
		placements.append(origin)
		batch.set_instance_transform(i,Transform3D(basis,origin))
		var green := rng.randf_range(0.82,1.0)
		batch.set_instance_color(i,Color(green*0.84,green,green*0.85))
	var forest := MultiMeshInstance3D.new()
	forest.name = "ValleyFlankCedars"
	forest_positions[StringName(str(ridge.name)+"/"+str(forest.name))] = placements
	forest.multimesh = batch
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	forest.material_override = mat
	forest.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ridge.add_child(forest)
