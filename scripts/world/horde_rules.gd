extends RefCounted
## Selective port: Nightfall's 6+2n roster and between-pack pacing,
## plus Day Shift's staged runner/brute roster and staggered front ranks.
const LATE_ROSTER_CAP := 768
const LATE_ACTIVE_CAP := 96

static func wave_plan(number: int) -> Dictionary:
	var wave := maxi(1,number)
	if wave == 1:
		return {"roles":{&"walker":8},"total":8,"cap":12,"spacing":12,"pack":0,"breath":0}
	if wave == 2:
		return {"roles":{&"walker":9,&"runner":1},"total":10,"cap":12,"spacing":12,"pack":0,"breath":0}
	var developed := mini(wave,500)
	var total := mini(LATE_ROSTER_CAP,6+developed*2)
	var roles: Dictionary[StringName,int] = {}
	for slot in range(total):
		var role := role_for_slot(wave,slot)
		roles[role] = roles.get(role,0)+1
	var seconds_per_tick := 0.05
	var spacing := roundi(maxf(0.24,0.52-0.006*developed)/seconds_per_tick)
	var breath := roundi(maxf(1.28,2.35-0.037*developed)/seconds_per_tick)
	# Late fronts keep their staged intake but increase the size of a reinforcing pack.
	var pack := mini(28,3+floori(float(developed-2)/9.0))
	var cap := mini(LATE_ACTIVE_CAP,12+floori(float(developed)*0.20))
	var plan := {"roles": roles, "total":total, "cap":cap, "spacing":spacing, "pack":pack, "breath":breath}
	# Preserve the first two tutorial rosters and late stress fixture. Vary the
	# actual pack rhythm on the authored playtest fronts rather than adding units.
	match wave:
		3, 4:
			plan.cadence = "Staggered packs"
		5, 6:
			plan.merge({"pack":4,"spacing":9,"breath":34,"cadence":"Tight packs"},true)
		7, 8:
			plan.merge({"pack":2,"spacing":9,"breath":25,"cadence":"Quick pairs"},true)
		9, 10:
			plan.merge({"pack":5,"spacing":8,"breath":31,"cadence":"Massed packs"},true)
	if wave == 10:
		plan.closing_role = &"brute"
	return plan


static func role_for_slot(wave: int, slot: int) -> StringName:
	if wave >= 4 and slot % (7 if wave >= 28 else 11) == 5:
		return &"brute"
	if wave >= 3 and slot % (4 if wave >= 20 else 8) == 3:
		return &"runner"
	return &"walker"

static func enemy_profile(role: StringName) -> Dictionary:
	match role:
		&"runner":
			return {"hp":28,"speed":4.6,"breach":20,"scale":Vector3(0.82,0.95,0.82)}
		&"brute":
			return {"hp":72,"speed":1.9,"breach":28,"scale":Vector3(1.36,1.26,1.36)}
		_:
			return {"hp":40,"speed":2.8,"breach":20,"scale":Vector3.ONE}

static func lateral_offset(wave: int, actor_id: int) -> float:
	if wave <= 2:
		return 0.0
	# Native lane is 4 m wide; even the heavy fallback stays inside the road.
	var n := maxi(0,actor_id-1)
	@warning_ignore("integer_division")
	var row := n / 5
	return (float(n%5)-2.0)*0.56 + (-0.08 if row%2==0 else 0.08)

static func counterplay_hint(roles: Dictionary) -> String:
	if int(roles.get(&"brute",0)) > 0:
		return "Precision pierces brute armor."
	if int(roles.get(&"runner",0)) > 0:
		return "Frost slows fast runners."
	return "Repeaters fire rapidly."
