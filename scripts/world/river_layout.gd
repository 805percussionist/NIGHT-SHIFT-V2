extends Node3D
const Water = preload("res://scripts/world/river_water.gdshader")
func _ready() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = Water
	var river := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(9.0,260.0)
	river.mesh = plane
	river.material_override = mat
	add_child(river)
	river.position = Vector3(76.0,0.12,18.0)
	var pool := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 9.0
	disc.bottom_radius = 9.0
	disc.height = 0.12
	pool.mesh = disc
	pool.material_override = mat
	add_child(pool)
	pool.position = Vector3(76.0,0.13,-106.0)
	var fall := MeshInstance3D.new()
	var sheet := QuadMesh.new()
	sheet.size = Vector2(7.0,12.0)
	fall.mesh = sheet
	var cascade := mat.duplicate() as ShaderMaterial
	cascade.set_shader_parameter("cascade",1.0)
	cascade.set_shader_parameter("speed",3.0)
	fall.material_override = cascade
	add_child(fall)
	fall.position = Vector3(76.0,6.0,-114.0)

	# Frame the cascade with a rocky escarpment and irregular river banks.
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#454a43")
	stone.roughness = 0.96
	var rng := RandomNumberGenerator.new()
	rng.seed = 8173
	var rock_mesh := SphereMesh.new()
	rock_mesh.radial_segments = 8
	rock_mesh.rings = 5
	for i in range(42):
		var rock := MeshInstance3D.new()
		rock.mesh = rock_mesh
		rock.material_override = stone
		add_child(rock)
		var side := -1.0 if i % 2 == 0 else 1.0
		rock.position = Vector3(76.0 + side * rng.randf_range(4.5, 7.0), 0.15, rng.randf_range(-100.0, 108.0))
		rock.scale = Vector3(rng.randf_range(0.8, 2.8), rng.randf_range(0.5, 1.5), rng.randf_range(1.0, 3.0))
		rock.rotation.y = rng.randf_range(0.0, TAU)
	for i in range(12):
		var cliff := MeshInstance3D.new()
		cliff.mesh = rock_mesh
		cliff.material_override = stone
		add_child(cliff)
		var side := -1.0 if i % 2 == 0 else 1.0
		cliff.position = Vector3(76.0 + side * rng.randf_range(5.0, 10.0), rng.randf_range(2.0, 7.0), -116.0 + rng.randf_range(-2.0, 1.0))
		cliff.scale = Vector3(rng.randf_range(3.0, 5.0), rng.randf_range(6.0, 12.0), rng.randf_range(3.0, 6.0))
