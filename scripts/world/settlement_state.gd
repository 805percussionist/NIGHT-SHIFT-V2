extends RefCounted
## Long-lived village restoration lives apart from credits spent defending a run.
const FORMAT := 1
const PROJECTS := {
	"lanterns": {"label":"Lantern path","cost":1,"wave":0},
	"stoop": {"label":"Stone stoop","cost":2,"wave":2},
	"shack": {"label":"Timber shack","cost":3,"wave":5}
}
var _path := ""
var _record: Dictionary = {"format":FORMAT,"highest":0,"projects":[]}

func open(path: String) -> void:
	_path = path
	_record = {"format":FORMAT,"highest":0,"projects":[]}
	if _path.is_empty():
		return
	var saved := _read(_path)
	if saved.is_empty():
		saved = _read(_path+".bak")
	if not saved.is_empty():
		_record = saved

func highest_cleared() -> int: return int(_record.highest)

func owns(id: String) -> bool:
	return id in _record.projects

func materials() -> int:
	return 1 + highest_cleared() - _spend(_record.projects)

func residents() -> Array[String]:
	var names: Array[String] = ["Innkeeper"]
	if owns("lanterns") or owns("shack"):
		names.append("Carpenter")
	if owns("shack"):
		names.append("Mender")
	return names

func can_build(id: String) -> bool:
	return PROJECTS.has(id) and not owns(id) and highest_cleared() >= int(PROJECTS[id].wave) and materials() >= int(PROJECTS[id].cost)

func build(id: String) -> bool:
	if not can_build(id):
		return false
	var candidate := _record.duplicate(true)
	candidate.projects.append(id)
	return _commit(candidate)

func record_clear(wave: int) -> bool:
	if wave <= highest_cleared() or wave > 1000000:
		return false
	var candidate := _record.duplicate(true)
	candidate.highest = wave
	return _commit(candidate)

func _spend(ids: Array) -> int:
	var cost := 0
	for id in ids:
		cost += int(PROJECTS[id].cost)
	return cost

func _raw(path: String) -> Variant:
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length() > 4096:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return {}
	return json.data

func _read(path: String) -> Dictionary:
	var raw: Variant = _raw(path)
	if not raw is Dictionary or raw.get("format") != FORMAT or not raw.get("projects") is Array:
		return {}
	var wave: Variant = raw.get("highest")
	if not (wave is int or wave is float) or not is_finite(float(wave)) or float(wave)!=floorf(float(wave)) or wave<0 or wave>1000000:
		return {}
	var ids: Array = []
	for id in raw.projects:
		if not id is String or not PROJECTS.has(id) or id in ids or PROJECTS[id].wave>wave:
			return {}
		ids.append(id)
	if _spend(ids)>1+int(wave):
		return {}
	return {"format":FORMAT,"highest":int(wave),"projects":ids}

func _has_newer_primary() -> bool:
	var raw: Variant = _raw(_path)
	if not raw is Dictionary:
		return false
	var version: Variant = raw.get("format")
	return (version is int or version is float) and is_finite(float(version)) and float(version) == floorf(float(version)) and version > FORMAT

func _commit(candidate: Dictionary) -> bool:
	if _path.is_empty():
		_record = candidate
		return true
	# A supported backup may be readable even when the primary is from a newer build.
	if _has_newer_primary():
		return false
	var tmp := _path + ".stage"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(candidate))
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	if not ok or _read(tmp).is_empty():
		return false
	var primary := ProjectSettings.globalize_path(_path)
	if not _read(_path).is_empty():
		var backup := primary + ".bak"
		if DirAccess.copy_absolute(primary,backup+".stage") != OK or DirAccess.rename_absolute(backup+".stage",backup) != OK:
			return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),primary) != OK:
		return false
	_record = candidate
	return true
