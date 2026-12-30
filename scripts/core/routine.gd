class_name Routine
extends RefCounted

## Where people are at which hour. Most of them work, go for a drink or a prayer and then to sleep.
## The stops are in data/routines.json. One without a map means the usual spot, and each one lasts
## until the next. Nobody is ever out of reach, because whoever sleeps can be woken.


static func _people() -> Dictionary:
	return Content.load_file("routines")["people"]


static func has(type: String) -> bool:
	return _people().has(type)


static func home_of(type: String) -> String:
	return _people()[type]["home"]


## Entry of a person on the map where they live, which also counts everywhere else.
static func _own_spec(type: String) -> Dictionary:
	for spec: Dictionary in Content.map(home_of(type))["units"]:
		if spec["type"] == type and not spec.has("if"):
			return spec
	return {}


static func _index(state: GameState, type: String) -> int:
	var stops: Array = _people()[type]["stops"]
	var hour: int = state.minutes / 60 % 24
	var best: int = -1
	var latest: int = -1
	for index: int in stops.size():
		var start: int = int(stops[index]["from"])
		if start <= hour and (best < 0 or start > int(stops[best]["from"])):
			best = index
		if latest < 0 or start > int(stops[latest]["from"]):
			latest = index
	return best if best >= 0 else latest


## What somebody is doing now: {"map", "at", "asleep", "usual", "barks"}.
static func now(state: GameState, type: String) -> Dictionary:
	var stop: Dictionary = _people()[type]["stops"][_index(state, type)]
	return {
		"map": stop.get("map", home_of(type)), "at": stop.get("at", _own_spec(type)["at"]),
		"asleep": stop.get("asleep", false), "usual": not stop.has("map"), "barks": stop.get("barks", []),
	}


## The hour at which somebody is back in the usual spot.
static func back_at(state: GameState, type: String) -> int:
	var stops: Array = _people()[type]["stops"]
	var hour: int = state.minutes / 60 % 24
	var best: int = 24
	for stop: Dictionary in stops:
		if not stop.has("map"):
			best = mini(best, posmod(int(stop["from"]) - hour - 1, 24))
	return (hour + 1 + best) % 24


static func id_of(type: String) -> String:
	return _own_spec(type)["id"]


## Puts everybody into the plan of a map who is there at this hour and takes out the others.
static func arrange(state: GameState, map_id: String, plan: Dictionary) -> void:
	for type: String in people_of(map_id):
		arrange_one(state, map_id, plan, type)


static func arrange_one(state: GameState, map_id: String, plan: Dictionary, type: String) -> void:
	var own: Dictionary = _own_spec(type)
	plan["units"] = (plan["units"] as Array).filter(func(spec: Dictionary) -> bool: return spec["id"] != own["id"] or spec["type"] != type)
	var stop: Dictionary = now(state, type)
	if stop["map"] == map_id:
		(plan["units"] as Array).append(own.merged({"at": stop["at"]}, true))


## The map that remembers what has become of a person, wherever they are at the moment.
static func memory_of(type: String, map_id: String) -> String:
	return home_of(type) if has(type) else map_id


static func _visits(type: String, map_id: String) -> bool:
	return (_people()[type]["stops"] as Array).any(func(stop: Dictionary) -> bool: return stop.get("map", "") == map_id)


## Everybody who lives on a map or comes by at some hour.
static func people_of(map_id: String) -> Array[String]:
	var out: Array[String] = []
	for type: String in _people():
		if home_of(type) == map_id or _visits(type, map_id):
			out.append(type)
	return out


## The target of a quest step where it is at this hour.
static func where(state: GameState, at: Dictionary) -> Dictionary:
	var type: String = at.get("unit", "")
	if not has(type) or home_of(type) != at["map"] or state.flags.has(type + "_tot") or state.companions.has(type):
		return at
	return at.merged({"map": now(state, type)["map"]}, true)


## A line for somebody who looks for a person at an unusual hour, or an empty text.
static func note(state: GameState, at: Dictionary) -> String:
	var type: String = at.get("unit", "")
	if not has(type) or state.flags.has(type + "_tot") or state.companions.has(type):
		return ""
	var stop: Dictionary = now(state, type)
	var name: String = str(Content.unit(type)["name"])
	if stop["asleep"]:
		return Language.t("%s schläft um diese Zeit. Man darf wecken, es wirkt nur ungefragt.") % name
	if stop["map"] == home_of(type):
		return ""
	return Language.t("%s ist um diese Zeit hier: %s. Wieder am gewohnten Platz ab %d Uhr.") % [name, Content.map(stop["map"])["name"], back_at(state, type)]


static func line(kind: String, rng: RandomNumberGenerator) -> String:
	var lines: Array = Content.load_file("routines")[kind]
	return str(lines[rng.randi_range(0, lines.size() - 1)])
