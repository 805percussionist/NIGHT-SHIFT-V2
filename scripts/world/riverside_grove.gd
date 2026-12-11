extends Node3D
## Small grove on the far bank. Reuse the licensed meshes already mounted by
## VillageLandmarks rather than adding another set of textures to Android.
const SakuraFinish := preload("res://scripts/world/sakura_ground_finish.gd")
const MAPLE := preload("res://assets/environment/mint/japanese-maple-tree.glb")
const SAKURA := preload("res://assets/environment/mint/pink-cherry-blossom-tree.glb")
const TREES := [
	[MAPLE,Vector3(-23.0,0,23.1),5.7,0.4],
	[MAPLE,Vector3(-15.5,0,21.0),6.3,2.5],
	[SAKURA,Vector3(-8.0,0,18.0),5.1,1.3],
	[MAPLE,Vector3(12.0,0,22.0),6.2,3.0],
	[MAPLE,Vector3(26.0,0,29.0),6.9,0.7],
]

func _ready() -> void:
	for spec in TREES:
		var tree := (spec[0] as PackedScene).instantiate() as Node3D
		add_child(tree)
		if spec[0] == SAKURA:
			SakuraFinish.apply(tree)
		var local_from_world := tree.global_transform.affine_inverse()
		var bounds := AABB()
		for child in tree.find_children("*","MeshInstance3D",true,false):
			var mesh := child as MeshInstance3D
			var box := local_from_world * mesh.global_transform * mesh.get_aabb()
			bounds = bounds.merge(box) if bounds.has_volume() else box
			mesh.lod_bias = 0.65
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not bounds.has_volume():
			push_error("Riverside tree has no mesh bounds.")
			tree.queue_free()
			continue
		var height: float = spec[2]
		var fit := minf(height/bounds.size.y,5.8/maxf(bounds.size.x,bounds.size.z))
		var yaw: float = spec[3]
		var center := bounds.get_center()
		var ground_center := Vector3(center.x,bounds.position.y,center.z)
		var basis := Basis(Vector3.UP,yaw).scaled_local(Vector3.ONE*fit)
		var origin: Vector3 = spec[1]
		tree.transform = Transform3D(basis,origin-basis*ground_center)
