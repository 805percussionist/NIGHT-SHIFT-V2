extends RefCounted
## Presentation layer, with no responsibility for combat state or movement.
const SKIN := preload("res://assets/characters/infected/zombie-woman.glb")
const HOLLOW := preload("res://assets/characters/infected/hollow-walker.glb")
const MAX_ACTIVE := 8
const CONTACT := preload("res://scripts/world/walker_contact.gdshader")
const MOON_RIM := preload("res://scripts/world/walker_moon_rim.gdshader")

static func readability_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = MOON_RIM
	return material

static var _infected_materials: Dictionary = {}

# Share non-destructive material variants across stock infected instances.
static func _harmonize_stock(mesh: MeshInstance3D) -> void:
	if mesh.material_override != null:
		return
	for i in range(mesh.mesh.get_surface_count()):
		var original := mesh.get_active_material(i) as StandardMaterial3D
		if original == null or original.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			continue
		if not _infected_materials.has(original):
			var variant := original.duplicate() as StandardMaterial3D
			var c := variant.albedo_color
			var gray := c.get_luminance()
			var muted := c.lerp(Color(gray, gray, gray, c.a), 0.12)
			variant.albedo_color = Color(muted.r * 0.94, muted.g * 0.95, muted.b * 0.91, c.a)
			variant.roughness = maxf(variant.roughness, 0.48)
			_infected_materials[original] = variant
		mesh.set_surface_override_material(i, _infected_materials[original])

static var _contact_mesh: PlaneMesh
static var _contact_material: ShaderMaterial

static func mount(follower: PathFollow3D, visual_id: int, try_hollow: bool = false, readability: ShaderMaterial = null) -> Node3D:
	var rig := _mount_skin(follower, visual_id, HOLLOW, true, readability) if try_hollow else null
	return rig if rig != null else _mount_skin(follower, visual_id, SKIN, false, readability)

static func _mount_skin(follower: PathFollow3D, visual_id: int, skin: PackedScene, hollow: bool, readability: ShaderMaterial) -> Node3D:
	var rig := skin.instantiate() as Node3D
	if rig == null:
		return null
	rig.name = "WalkerRig"
	follower.add_child(rig)
	var players := rig.find_children("*","AnimationPlayer",true,false)
	if players.size() != 1 or not players[0].has_animation(&"Walk"):
		rig.free()
		return null
	var player := players[0] as AnimationPlayer
	var walk := player.get_animation(&"Walk")
	if walk == null or walk.length <= 0.0:
		rig.free()
		return null
	var to_local := rig.global_transform.affine_inverse()
	var bounds := AABB()
	var mesh_count := 0
	for node in rig.find_children("*","MeshInstance3D",true,false):
		var skinned := node as MeshInstance3D
		if skinned.mesh == null:
			continue
		mesh_count += 1
		var box := to_local * skinned.global_transform * skinned.get_aabb()
		bounds = bounds.merge(box) if bounds.has_volume() else box
		skinned.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		skinned.lod_bias = 0.75
		skinned.material_overlay = readability
		if not hollow:
			_harmonize_stock(skinned)
	if mesh_count == 0 or not bounds.has_volume() or bounds.size.y < 0.01:
		rig.free()
		return null
	var factor := 1.72/bounds.size.y
	rig.scale *= factor
	var center := bounds.get_center()
	rig.position = -Vector3(center.x,bounds.position.y,center.z)*factor
	walk.loop_mode = Animation.LOOP_LINEAR
	player.play(&"Walk")
	player.seek(float(visual_id%7)/7.0*walk.length,true)
	rig.set_meta(&"walk_player",player)
	rig.set_meta(&"hollow_pilot",hollow)
	_mount_contact(follower)
	update_heading(follower,rig,1.0)
	return rig

static func update_heading(follower: PathFollow3D, rig: Node3D, speed: float) -> void:
	var route := follower.get_parent() as Path3D
	if route == null or route.curve == null or not is_instance_valid(rig):
		return
	var at := follower.progress
	var ahead := route.curve.sample_baked(at+0.37)-route.curve.sample_baked(maxf(0,at-0.08))
	if ahead.length_squared() > 0.001:
		# Imported figure faces +Z; rotate only its visual root toward the path.
		rig.rotation.y = atan2(ahead.x,ahead.z)
	var player := rig.get_meta(&"walk_player", null) as AnimationPlayer
	if not is_instance_valid(player):
		return
	player.speed_scale = maxf(0.0, speed) * (1.45 if rig.get_meta(&"hollow_pilot",false) else 1.0)

static func _mount_contact(follower: PathFollow3D) -> void:
	if _contact_mesh == null:
		_contact_mesh = PlaneMesh.new()
		_contact_mesh.size = Vector2(1.26,1.15)
		_contact_material = ShaderMaterial.new()
		_contact_material.shader = CONTACT
	var shadow := MeshInstance3D.new()
	shadow.name = "WalkerContact"
	shadow.mesh = _contact_mesh
	shadow.material_override = _contact_material
	shadow.position.y = 0.035
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	follower.add_child(shadow)
