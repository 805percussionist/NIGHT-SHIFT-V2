extends Node3D
@export var extent: float = 180.0
@export var cells: int = 120
var noise := FastNoiseLite.new()
func elevation(x: float,z: float) -> float:
	var flank := smoothstep(82.0,165.0,absf(x))
	var ridge := smoothstep(110.0,175.0,-z)
	return maxf(flank,ridge)*(18.0+noise.get_noise_2d(x,z)*12.0)
func _ready() -> void:
	noise.seed = 731
	noise.frequency = 0.025
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := extent*2.0/float(cells)
	for i in range(cells):
		for j in range(cells):
			var x := -extent+i*step
			var z := -extent+j*step
			var a := Vector3(x,elevation(x,z),z)
			var b := Vector3(x+step,elevation(x+step,z),z)
			var c := Vector3(x,elevation(x,z+step),z+step)
			var d := Vector3(x+step,elevation(x+step,z+step),z+step)
			for p in [a,b,c,b,d,c]:
				st.set_uv(Vector2(p.x,p.z)/8.0)
				var broad := noise.get_noise_2d(p.x * 1.7, p.z * 1.7)
				var detail := noise.get_noise_2d(p.x * 13.0, p.z * 13.0)
				var tint := Color("#354336").lerp(Color("#72765a"), clampf(0.5 + broad * 0.65 + detail * 0.15, 0.0, 1.0))
				st.set_color(tint)
				st.add_vertex(p)
	st.generate_normals()
	var ground := MeshInstance3D.new()
	ground.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	ground.material_override = mat
	add_child(ground)
	ground.create_trimesh_collision()
