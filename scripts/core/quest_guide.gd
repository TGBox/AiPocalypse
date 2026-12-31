class_name QuestGuide
extends RefCounted

## Works out what to do next for a quest and which way leads there.
## The steps come from data/quests.json, the ways from the exits of the maps.

const CITY: String = "city"
## These finish every earlier step of a quest at once, whether anybody did it or not.
const OVERTAKEN: Array[String] = ["knoten_da", "finale", "spatz_tot"]
## The two plans to travel on. Both contain places, and each one leads to the other.
const PLANS: Array[String] = [CITY, "region"]


# --- Leads --------------------------------------------------------------------

## The ways to the goal of a quest the hero has heard of, as {"id", "title", "text", "closed"}.
## A closed one was open until something the hero did made it impossible.
static func leads(state: GameState, quest: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw: Dictionary in Content.quest(quest).get("leads", []):
		if not state.check_all(raw.get("if", [])):
			continue
		var closed: bool = raw.has("closed") and state.check(str(raw["closed"]))
		out.append({"id": raw["id"], "title": raw["title"], "text": str(raw["closed_text"] if closed else raw["text"]), "closed": closed})
	return out


## Whether it no longer matters which way was taken, because the hero has arrived.
static func leads_over(state: GameState, quest: String) -> bool:
	var data: Dictionary = Content.quest(quest)
	return not data.has("leads") or state.quest_state(quest) == "done" or state.check(str(data["leads_over"]))


## The lead that is followed: the chosen one, or the first that is still open.
static func lead_of(state: GameState, quest: String) -> String:
	var first: String = ""
	for entry: Dictionary in leads(state, quest):
		if entry["closed"]:
			continue
		if entry["id"] == state.lead:
			return state.lead
		if first == "":
			first = entry["id"]
	return first


## Whether a step or chapter belongs to the way that is followed. On arrival only what was really done counts.
static func _on_the_way(state: GameState, quest: String, entry: Dictionary, lead: String) -> bool:
	return not entry.has("lead") or entry["lead"] == lead and (not leads_over(state, quest) or _earned(state, str(entry.get("done", entry.get("until", "")))))


## Whether a condition holds because of what the hero did, and not only because everything is over.
static func _earned(state: GameState, condition: String) -> bool:
	return Array(condition.split("|")).any(func(part: String) -> bool: return not part in OVERTAKEN and state.check(part))


## The steps finished so far and the next one, as {"text", "done", "at", "sub"}.
## Without a lead the one that is followed counts.
static func steps(state: GameState, quest: String, lead: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var way: String = lead if lead != "" else lead_of(state, quest)
	for raw: Variant in Content.quest(quest).get("steps", []):
		var step: Dictionary = raw as Dictionary
		var reached: bool = state.check(step["done"])
		if not _on_the_way(state, quest, step, way):
			continue
		var done: bool = state.quest_state(quest) == "done" or reached
		if not done and not state.check_all(step.get("if", [])) or done and step.has("if"):
			continue
		step = Fate.version(state, step)
		out.append({"text": _fill(state, step["text"]), "done": done, "at": Routine.where(state, step.get("at", {})), "sub": step.get("sub", "")})
		if not done:
			break
	return out


# --- Steps --------------------------------------------------------------------

## What to do now, or an empty dictionary. A step may hand over to a quest of its own.
static func next_step(state: GameState, quest: String, lead: String = "") -> Dictionary:
	if state.quest_state(quest) != "active":
		return {}
	var known: Array[Dictionary] = steps(state, quest, lead)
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
	var way: String = lead_of(state, quest)
	var all: int = (Content.quest(quest).get("steps", []) as Array).filter(func(step: Dictionary) -> bool:
		return not step.has("if") and _on_the_way(state, quest, step, way)).size()
	var done: int = steps(state, quest).filter(func(step: Dictionary) -> bool: return step["done"]).size()
	return Vector2i(done, maxi(all, 1))


## Name of the place where a quest goes on, or an empty text.
static func place_of(state: GameState, quest: String) -> String:
	var at: Dictionary = next_step(state, quest).get("at", {})
	return str(Content.map(at["map"])["name"]) if at.has("map") else ""


## Where the person of the next step is at this hour, if that is not where everybody would look.
static func whereabouts(state: GameState, quest: String) -> String:
	return Routine.note(state, next_step(state, quest).get("at", {}))


## The chapters on the way that is followed, each with its "page" in the whole story.
static func chapters(state: GameState, quest: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var all: Array = Content.quest(quest).get("chapters", [])
	var way: String = lead_of(state, quest)
	for index: int in all.size():
		var entry: Dictionary = all[index]
		if entry.has("not_lead") and (way == entry["not_lead"] or leads_over(state, quest)) or not _on_the_way(state, quest, entry, way):
			continue
		out.append(entry.merged({"page": index + 1}))
	return out


## The chapter a long quest has reached, as {"number", "count", "page", "title", "text"}. Empty for short quests.
static func chapter(state: GameState, quest: String) -> Dictionary:
	var known: Array[Dictionary] = chapters(state, quest)
	for index: int in known.size():
		var entry: Dictionary = known[index]
		if index == known.size() - 1 or not state.check(str(entry["until"])):
			return {"number": index + 1, "count": known.size(), "page": entry["page"], "title": entry["title"], "text": entry["text"]}
	return {}


static func _fill(state: GameState, text: String) -> String:
	return KeyMap.fill(text).format({"lore": mini(8, state.documents_known()), "ahn": state.ancestor.get("name", "")})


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
