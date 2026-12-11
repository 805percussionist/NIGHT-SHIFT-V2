extends SceneTree
## Diagnostic export of actual authored part transforms for offline Blender review.
## This is not a Godot screenshot or a release asset.
const Boot := preload("res://scenes/bootstrap.tscn")
class Preview extends "res://scripts/world/survivor_camp_details.gd":
	var export_parts: Array = []
	func _flush(parent: Node3D) -> void:
		for key in _groups:
			var split := str(key).split("_")
			var mat: Material = _materials[StringName(split[0])]
			for pose: Transform3D in _groups[key]:
				var t := parent.transform * pose
				var c := Color("#ffffff")
				if mat is StandardMaterial3D:
					c = mat.albedo_color
				export_parts.append({"parcel":str(parent.name),"shape":split[1],"mat":split[0],"col":[c.r,c.g,c.b],"pose":[vec(t.basis.x),vec(t.basis.y),vec(t.basis.z),vec(t.origin)]})
		super._flush(parent)
	func _cloth(parent: Node3D, at: Vector3, width: float, height: float, col: Color, mark: bool) -> void:
		super._cloth(parent,at,width,height,col,mark)
		var pose := Transform3D(Basis.IDENTITY.scaled(Vector3(width,height,0.01)),parent.position+at-Vector3.UP*height*0.5)
		export_parts.append({"parcel":str(parent.name),"shape":"Box","mat":"Cloth","col":[col.r,col.g,col.b],"pose":[vec(pose.basis.x),vec(pose.basis.y),vec(pose.basis.z),vec(pose.origin)]})
	func vec(v: Vector3) -> Array:
		return [v.x,v.y,v.z]
func _initialize() -> void:
	_go.call_deferred()
func _go() -> void:
	var scene := Boot.instantiate()
	root.add_child(scene)
	var p := Preview.new()
	p.name="QAExport"
	scene.add_child(p)
	for part in scene.get_node("SettlementGrowth/TimberShack").get_children():
		if part is MeshInstance3D:
			var t: Transform3D = part.global_transform
			t.basis=t.basis.scaled_local((part.mesh as BoxMesh).size)
			var col: Color = part.material_override.albedo_color
			p.export_parts.append({"parcel":"StorehouseFinish","shape":"Box","mat":"Shack","col":[col.r,col.g,col.b],"pose":[p.vec(t.basis.x),p.vec(t.basis.y),p.vec(t.basis.z),p.vec(t.origin)]})
	var args := OS.get_cmdline_user_args()
	if args.size()!=1:
		printerr("Usage: godot --headless --path . --script tools/export_survivor_camp_review.gd -- <output.json>")
		scene.free()
		quit(1)
		return
	var f := FileAccess.open(args[0],FileAccess.WRITE)
	if f==null:
		printerr("Unable to write geometry review JSON")
		scene.free()
		quit(1)
		return
	f.store_string(JSON.stringify(p.export_parts))
	f.close()
	scene.free()
	quit()
