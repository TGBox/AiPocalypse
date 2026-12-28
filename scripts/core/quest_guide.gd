class_name QuestGuide
extends RefCounted

## Works out what to do next for a quest and which way leads there.
## The steps come from data/quests.json, the ways from the exits of the maps.

const CITY: String = "city"
## The two plans to travel on. Both contain places, and each one leads to the other.
const PLANS: Array[String] = [CITY, "region"]


## The steps finished so far and the next one, as {"text", "done", "at"}.
static func steps(state: GameState, quest: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw: Variant in Content.quest(quest).get("steps", []):
		var step: Dictionary = raw as Dictionary
		var done: bool = state.quest_state(quest) == "done" or state.check(step["done"])
		if not done and not state.check_all(step.get("if", [])) or done and step.has("if"):
			continue
		step = Fate.version(state, step)
		out.append({"text": _fill(state, step["text"]), "done": done, "at": step.get("at", {}), "sub": step.get("sub", "")})
		if not done:
			break
	return out


## What to do now, or an empty dictionary. A step may hand over to a quest of its own.
static func next_step(state: GameState, quest: String) -> Dictionary:
	if state.quest_state(quest) != "active":
		return {}
	var known: Array[Dictionary] = steps(state, quest)
	if known.is_empty() or known.back()["done"]:
		return {}
	var step: Dictionary = known.back()
	if step["sub"] != "":
		var inner: Dictionary = next_step(state, step["sub"])
		if not inner.is_empty():
			return inner
	return step


## Steps finished and steps in all. Detours that not everybody has to take do not count.
static func progress(state: GameState, quest: String) -> Vector2i:
	var all: int = (Content.quest(quest).get("steps", []) as Array).filter(func(step: Dictionary) -> bool: return not step.has("if")).size()
	var done: int = steps(state, quest).filter(func(step: Dictionary) -> bool: return step["done"]).size()
	return Vector2i(done, maxi(all, 1))


## Name of the place where a quest goes on, or an empty text.
static func place_of(state: GameState, quest: String) -> String:
	var at: Dictionary = next_step(state, quest).get("at", {})
	return str(Content.map(at["map"])["name"]) if at.has("map") else ""


## The chapter a long quest has reached, as {"number", "count", "title", "text"}. Empty for short quests.
static func chapter(state: GameState, quest: String) -> Dictionary:
	var chapters: Array = Content.quest(quest).get("chapters", [])
	for index: int in chapters.size():
		var entry: Dictionary = chapters[index] as Dictionary
		if index == chapters.size() - 1 or not state.check(str(entry["until"])):
			return {"number": index + 1, "count": chapters.size(), "title": entry["title"], "text": entry["text"]}
	return {}


static func _fill(state: GameState, text: String) -> String:
	return text.format({"lore": mini(8, state.documents_known())})


## The next leg of the way: {"to": map or place, "rect": cells of the exit}. Empty if there is no way.
static func next_leg(state: GameState, from: String, target_map: String) -> Dictionary:
	var first: Dictionary = {from: {}}
	var queue: Array[String] = [from]
	while not queue.is_empty():
		var here: String = queue.pop_front()
		if here == target_map:
			return first[here]
		for leg: Dictionary in _legs(state, here):
			if not first.has(leg["to"]):
				first[leg["to"]] = leg if here == from else first[here]
				queue.append(leg["to"])
	return {}


## The place to walk to on a plan, or an empty text.
static func next_place(state: GameState, target_map: String, plan: String = CITY) -> String:
	return next_leg(state, plan, target_map).get("place", "")


## Places of a plan the hero knows about.
static func places_on(state: GameState, plan: String) -> Array[String]:
	var out: Array[String] = []
	var places: Dictionary = Content.load_file(plan)["places"]
	for place: String in places:
		if place in state.known_places or places[place].get("open", false):
			out.append(place)
	return out


static func _legs(state: GameState, here: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if here in PLANS:
		for place: String in places_on(state, here):
			var data: Dictionary = Content.place(place)
			out.append({"to": data.get("map", data.get("to", "")), "place": place})
		return out
	var def: Dictionary = Content.map(here)
	for zone: Dictionary in def.get("exits", []):
		var area: Array = zone["rect"]
		out.append({"to": zone.get("map", zone.get("to", CITY)), "rect": Rect2i(int(area[0]), int(area[1]), int(area[2]), int(area[3]))})
	for object: Dictionary in def.get("objects", []):
		var way: Dictionary = object.get("exit", object.get("way", {}))
		if not way.is_empty() and state.check_all(way.get("if", [])):
			out.append({"to": way.get("map", way.get("to", CITY)), "rect": Rect2i(HexMap.to_cell(object["at"]), Vector2i.ONE)})
	return out
