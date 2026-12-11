extends RefCounted
## V2-only, versioned data. An invalid candidate never replaces a safe checkpoint.
const SCHEMA := 1
const PAD_UNLOCK := {"NorthWestForward":1,"NorthEastForward":1,
	"NorthWestRear":1,"NorthEastRear":1,"EastFlank":3,"WestFlank":3}
const ROLES := ["ballistic","precision","frost"]

var _path: String

func _init(path: String) -> void:
	_path = path

static func validate(raw: Variant) -> Dictionary:
	if not raw is Dictionary or raw.get("version") != SCHEMA:
		return {}
	var wave: Variant = raw.get("wave")
	var gate: Variant = raw.get("gate")
	var cash: Variant = raw.get("credits")
	var spent: Variant = raw.get("spent",0)
	var repaired: Variant = raw.get("repaired",0)
	if not _whole(wave,1,1000000) or not _whole(gate,1,100) or not _whole(cash,0,100000000) or not _whole(spent,0,100000000) or not _whole(repaired,0,100):
		return {}
	if repaired > spent:
		return {}
	var entries: Variant = raw.get("towers")
	if not entries is Array or entries.size() > PAD_UNLOCK.size():
		return {}
	var seen: Dictionary[String,bool] = {}
	var items: Array[Dictionary] = []
	for item in entries:
		if not item is Dictionary:
			return {}
		var pad: Variant = item.get("pad")
		var role: Variant = item.get("role")
		var tier: Variant = item.get("tier")
		if not pad is String or not PAD_UNLOCK.has(pad) or seen.has(pad) or wave < PAD_UNLOCK[pad]:
			return {}
		if not role is String or not role in ROLES or not _whole(tier,1,3):
			return {}
		seen[pad] = true
		items.append({"pad":pad,"role":role,"tier":int(tier)})
	return {"version":SCHEMA,"wave":int(wave),"gate":int(gate),"credits":int(cash),
		"spent":int(spent),"repaired":int(repaired),"towers":items}

static func _whole(value: Variant, minimum:int, maximum:int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value)) and value>=minimum and value<=maximum

func read() -> Dictionary:
	var primary := _read_file(_path)
	return _read_file(_path+".bak") if primary.is_empty() else primary

func write(raw: Dictionary) -> bool:
	var clean := validate(raw)
	if clean.is_empty() or _path.is_empty() or has_newer_primary():
		return false
	var tmp := _path+".stage"
	var file := FileAccess.open(tmp,FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(clean))
	file.flush()
	var ok := file.get_error()==OK
	file.close()
	if not ok or _read_file(tmp).is_empty():
		return false
	var absolute := ProjectSettings.globalize_path(_path)
	if not _read_file(_path).is_empty():
		var backup := absolute+".bak"
		if DirAccess.copy_absolute(absolute,backup+".stage")!=OK or DirAccess.rename_absolute(backup+".stage",backup)!=OK:
			return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),absolute)==OK

func has_newer_primary() -> bool:
	var raw: Variant = _raw_file(_path)
	return raw is Dictionary and _whole(raw.get("version"),SCHEMA+1,2147483647)

func _read_file(path: String) -> Dictionary:
	return validate(_raw_file(path))

func _raw_file(path: String) -> Variant:
	var file := FileAccess.open(path,FileAccess.READ)
	if file==null or file.get_length()>8192:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text())!=OK:
		return {}
	return json.data
