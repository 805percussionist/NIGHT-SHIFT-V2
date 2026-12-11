extends Node3D
## Decorative bridge on the village side, not a new combat path.
const WOOD := preload("res://assets/materials/timber.tres")
const STONE := preload("res://assets/materials/road_paving.tres")
const HALF_SPAN := 3.54

func _ready() -> void:
	var timber := _material(WOOD,Color("#80705d"),0.76)
	var lacquer := _material(WOOD,Color("#9b5946"),0.82)
	var stone := _material(STONE,Color("#7b7871"),0.93)
	var deck: Array[Transform3D] = []
	var frame: Array[Transform3D] = []
	var path: Array[Transform3D] = []
	for i in range(18):
		var z := lerpf(-HALF_SPAN,HALF_SPAN,float(i)/17.0)
		var a := maxf(-HALF_SPAN,z-0.13)
		var b := minf(HALF_SPAN,z+0.13)
		var pitch := -atan2(_deck_y(b)-_deck_y(a),b-a)
		deck.append(_box(Vector3(0,_deck_y(z),z),Vector3(2.5,0.13,0.405),pitch))
	for side: float in [-1.0,1.0]:
		for n in range(6):
			var z := lerpf(-HALF_SPAN,HALF_SPAN,float(n)/5.0)
			frame.append(_box(Vector3(side*1.12,_deck_y(z)+0.38,z),Vector3(0.16,0.86,0.16)))
			if n == 5:
				continue
			var end := lerpf(-HALF_SPAN,HALF_SPAN,float(n+1)/5.0)
			for h: float in [0.38,0.78]:
				var from := Vector3(side*1.12,_deck_y(z)+h,z)
				var to := Vector3(side*1.12,_deck_y(end)+h,end)
				frame.append(_bar(from,to,0.14,0.12))
		var landing := Marker3D.new()
		landing.name = "CampLanding" if side < 0.0 else "FarLanding"
		landing.position.z = side*(HALF_SPAN+0.58)
		add_child(landing)
		path.append(_box(Vector3(0,0.075,side*(HALF_SPAN+0.27)),Vector3(2.58,0.15,0.8)))
		for i in range(6):
			var z := side*(HALF_SPAN+0.83+float(i)*0.62)
			var x := 0.16*sin(float(i)*0.86+side)
			var yaw := 0.12*sin(float(i)*1.6+side)
			var pose := Basis(Vector3.UP,yaw).scaled_local(Vector3(1.43-0.05*i,0.075,0.48))
			path.append(Transform3D(pose,Vector3(x,0.03,z)))
	_put_batch("Deck",timber,deck)
	_put_batch("Rails",lacquer,frame)
	_put_batch("Footpath",stone,path)

func _deck_y(z: float) -> float:
	return 0.19+0.58*cos(z/HALF_SPAN*PI*0.5)

func _box(at: Vector3, size: Vector3, pitch := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT,pitch).scaled_local(size),at)

func _bar(a: Vector3, b: Vector3, width: float, height: float) -> Transform3D:
	var v := b-a
	return _box((a+b)*0.5,Vector3(width,height,v.length()+0.05),-atan2(v.y,v.z))

func _material(source: StandardMaterial3D,tint: Color,rough: float) -> StandardMaterial3D:
	var m := source.duplicate() as StandardMaterial3D
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.72,0.72,0.72)
	return m

func _put_batch(label: String, material: Material, parts: Array[Transform3D]) -> void:
	var batch := MultiMesh.new()
	batch.mesh = BoxMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.instance_count = parts.size()
	for i in range(parts.size()):
		batch.set_instance_transform(i,parts[i])
	var instance := MultiMeshInstance3D.new()
	instance.name = label
	instance.multimesh = batch
	instance.material_override = material
	add_child(instance)
