extends RefCounted
## Tactical targeting reads authored blockers; visual dressing is never a hitbox.
const BLOCKER_MASK := 1 << 6

static func reachable(space: PhysicsDirectSpaceState3D, origin: Vector3, target: Vector3, radius: float) -> bool:
	var horizontal := Vector2(origin.x - target.x, origin.z - target.z)
	if radius <= 0.0 or horizontal.length_squared() > radius * radius:
		return false
	if horizontal.length_squared() < 0.0001:
		return true
	var ray := PhysicsRayQueryParameters3D.create(origin + Vector3.UP * 1.05,target + Vector3.UP * 0.8,BLOCKER_MASK)
	ray.hit_from_inside = true
	return space.intersect_ray(ray).is_empty()

static func prefers(distance: float, id: int, best_distance: float, best_id: int) -> bool:
	if is_equal_approx(distance,best_distance):
		return id < best_id
	return distance < best_distance

static func mount_blocker(part: MeshInstance3D) -> void:
	var bounds := part.get_aabb()
	if not bounds.has_volume():
		return
	var body := StaticBody3D.new()
	body.name = "TowerLineBlocker"
	body.collision_layer = BLOCKER_MASK
	body.collision_mask = 0
	part.add_child(body)
	var volume := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = bounds.size
	volume.shape = box
	volume.position = bounds.get_center()
	body.add_child(volume)
