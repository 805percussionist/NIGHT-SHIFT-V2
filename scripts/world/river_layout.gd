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
