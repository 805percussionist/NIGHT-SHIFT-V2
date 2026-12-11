extends RefCounted
## Provisional game balance. These roles share the same confirmed purchase boundary.
const ORDER: Array[StringName] = [&"ballistic",&"precision",&"frost"]
const PRICES := {&"ballistic":60,&"precision":85,&"frost":65}

static func label(role: StringName) -> String:
	match role:
		&"precision": return "Precision"
		&"frost": return "Frost"
		_: return "Repeater"

static func hint(role: StringName) -> String:
	match role:
		&"precision": return "pierces armor"
		&"frost": return "slows; pair with damage"
		_: return "fires rapidly"

static func tint(role: StringName) -> Color:
	match role:
		&"precision": return Color("#ddb688")
		&"frost": return Color("#79c6de")
		_: return Color("#be9c62")

static func stats(role: StringName, tier: int) -> Dictionary:
	var level := clampi(tier,1,3)-1
	var damage := 20
	var range_m := 9.0
	var cooldown := 10
	var chill := 0
	match role:
		&"precision":
			damage = 46
			range_m = 12.0
			cooldown = 24
		&"frost":
			damage = 11
			range_m = 8.7
			cooldown = 14
			chill = 22+4*level
	var bonus := 0 if level==0 else (11 if level==1 else 24)
	return {"damage":damage+bonus,"radius":range_m+level,"cooldown":cooldown-level,"chill":chill}

static func damage_against(role: StringName, raw: int, armor: int) -> int:
	return maxi(1,raw - (0 if role==&"precision" else maxi(0,armor)))
