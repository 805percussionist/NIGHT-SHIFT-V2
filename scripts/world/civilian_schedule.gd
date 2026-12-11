extends Node
signal phase_changed(phase: int)
signal civilian_activity_changed(id: int, activity: int)
enum Phase { DAWN, DAY, ALARM, NIGHT, RECOVERY }
enum Activity { HOME, WALK, SHOP, WORK, FARM, SOCIAL, EVACUATE, SHELTER, REPAIR }
var phase: int = Phase.DAWN
var civilians: Dictionary = {}
func register_civilian(id: int, home: Vector3, workplace: Vector3, routine: int) -> void:
	if civilians.has(id):
		return
	civilians[id] = {"home":home,"workplace":workplace,"routine":routine,"activity":Activity.HOME,"destination":home}
	_assign(id)
func set_phase(next: int) -> void:
	if next == phase or next < Phase.DAWN or next > Phase.RECOVERY:
		return
	phase = next
	for id in civilians.keys():
		_assign(id)
	phase_changed.emit(phase)
func alarm() -> void:
	set_phase(Phase.ALARM)
func all_clear() -> void:
	set_phase(Phase.RECOVERY)
func _assign(id: int) -> void:
	var c: Dictionary = civilians[id]
	match phase:
		Phase.DAWN:
			c.activity = Activity.WALK
			c.destination = c.workplace
		Phase.DAY:
			c.activity = c.routine
			c.destination = c.workplace
		Phase.ALARM, Phase.NIGHT:
			if c.activity != Activity.SHELTER:
				c.activity = Activity.EVACUATE
			c.destination = c.home
		Phase.RECOVERY:
			c.activity = Activity.REPAIR
			c.destination = c.workplace
	civilian_activity_changed.emit(id,c.activity)
func arrived(id: int) -> void:
	if not civilians.has(id):
		return
	var c: Dictionary = civilians[id]
	if c.activity == Activity.EVACUATE:
		c.activity = Activity.SHELTER
	elif c.activity == Activity.WALK:
		c.activity = c.routine
	civilian_activity_changed.emit(id,c.activity)
