class_name Ancestry
extends RefCounted

## Heroes who reached an ending are remembered outside of the saved games. A new game can start as a
## descendant of one of them, with an heirloom, a quirk that runs in the family and a grave to look for.
## The words are in data/heritage.json, the inherited quirks are the "heir" ones in data/perks.json.

const FLAG: String = "nachfahre"
const PREFIX: String = "erbe_"
const GRAVE: String = "grab_ahn"
const DEFAULT_END: String = "gewalt"
const DEFAULT_QUIRK: String = "erb_knie"
## More portraits than this do not fit over any sofa.
const MOST: int = 12
const AMMO: int = 30
## Weapons nobody can hand down.
const PLAIN: String = "besen"

## The tests write somewhere else.
static var file: String = "user://ahnen.json"


static func words() -> Dictionary:
	return Content.load_file("heritage")


# --- Remembering --------------------------------------------------------------

## What stays of a hero.
static func record(state: GameState) -> Dictionary:
	var end: String = DEFAULT_END
	for id: String in words()["graves"]:
		if state.flags.has("ende_" + id):
			end = id
	var weapon: String = str(state.hero.get("weapon", PLAIN))
	return {
		"id": "%d/%s" % [state.weather_seed, state.hero["name"]], "name": state.hero["name"], "look": (state.hero["look"] as Dictionary).duplicate(true),
		"level": state.level(), "end": end, "quirk": quirk_of(state), "karma": state.karma, "kills": state.killed(),
		"dead": GameState.RESIDENTS - state.residents, "weapon": PLAIN if Content.item(weapon).is_empty() or Content.item(weapon).get("natural", false) else weapon,
		"armor": str(state.hero.get("armor", "")), "places": state.known_places.duplicate(),
		"generation": int(state.ancestor.get("generation", 0)) + 1,
	}


## The quirk the children get, depending on what the hero did with their life.
static func quirk_of(state: GameState) -> String:
	var fitting: Array[String] = []
	var catalog: Dictionary = Content.load_file("perks")["traits"]
	for id: String in catalog:
		if catalog[id].has("heir") and not (catalog[id]["heir"] as Array).is_empty() and state.check_all(catalog[id]["heir"]):
			fitting.append(id)
	return fitting[absi(state.weather_seed) % fitting.size()] if not fitting.is_empty() else DEFAULT_QUIRK


static func remember(state: GameState) -> void:
	var entry: Dictionary = record(state)
	var known: Array = _read().filter(func(old: Dictionary) -> bool: return old["id"] != entry["id"])
	known.push_front(entry)
	var out: FileAccess = FileAccess.open(file, FileAccess.WRITE)
	if out != null:
		out.store_string(JSON.stringify({"ahnen": known.slice(0, MOST)}))


static func _read() -> Array:
	if not FileAccess.file_exists(file):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file))
	if not parsed is Dictionary:
		return []
	return ((parsed as Dictionary).get("ahnen", []) as Array).filter(func(entry: Variant) -> bool: return entry is Dictionary and entry.has_all(["id", "name", "look", "end", "quirk", "weapon"]) and words()["graves"].has(entry["end"]))


## Everybody who has something to leave, the latest first. Heroes who decided about SPATZ and
## live on in a saved game are not dead yet, but that has never kept a family from inheriting.
static func all() -> Array:
	var out: Array = _read()
	for slot: int in SaveStore.SLOTS:
		var state: GameState = SaveStore.read(slot)
		if state == null or not state.flags.has("finale"):
			continue
		var entry: Dictionary = record(state)
		if not out.any(func(old: Dictionary) -> bool: return old["id"] == entry["id"]):
			entry["alive"] = true
			out.append(entry)
	return out


# --- Inheriting ---------------------------------------------------------------

static func is_heir_quirk(id: String) -> bool:
	return (Content.load_file("perks")["traits"].get(id, {}) as Dictionary).has("heir")


## A first draft of the descendant: the face runs in the family, the taste in clothes does not.
static func child_of(ancestor: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var look: Dictionary = Appearance.default_look().merged(ancestor["look"], true)
	var fresh: Dictionary = Appearance.random_look(rng)
	for key: String in ["hairdo", "beard", "wear", "coat", "trousers", "scarf"]:
		look[key] = fresh[key]
	var first: Array = words()["first_names"]
	var family: String = str(ancestor["name"]).get_slice(" ", str(ancestor["name"]).get_slice_count(" ") - 1)
	var attributes: Dictionary = {}
	for id: String in Rules.ATTRIBUTES:
		attributes[id] = Rules.ATTRIBUTE_BASE
	return {
		"name": ("%s %s" % [first[rng.randi() % first.size()], family]).left(24), "attributes": attributes, "tags": [],
		"traits": [ancestor["quirk"]], "look": look, "ancestor": ancestor, "heirloom": "waffe",
	}


## Called for a new game after everything else is set up.
static func inherit(state: GameState, choice: Dictionary) -> void:
	var ancestor: Dictionary = (choice["ancestor"] as Dictionary).duplicate(true)
	state.ancestor = ancestor
	state.flags[FLAG] = true
	match str(choice.get("heirloom", "")):
		"waffe":
			var weapon: Dictionary = Content.item(ancestor["weapon"])
			state.add_item(ancestor["weapon"], 1)
			if weapon.has("ammo"):
				state.add_item(str(weapon["ammo"]), AMMO)
		"gebiss":
			state.add_item("erbgebiss", 1)
		"karte":
			state.add_item("erbkarte", 1)
			for place: String in ancestor.get("places", []):
				if not place in state.known_places and not Content.place(place).is_empty():
					state.known_places.append(place)
		"strumpf":
			state.add_item("erbstrumpf", 1)
			state.add_item("pfandbon", 250)
	var place: String = str(Content.map(_grave(state)["map"]).get("place", _grave(state)["map"]))
	if not place in state.known_places and not Content.place(place).is_empty():
		state.known_places.append(place)
	state.set_quest(PREFIX + str(ancestor["end"]), "active")


static func heirlooms(ancestor: Dictionary) -> Array:
	return (words()["heirlooms"] as Array).map(func(entry: Dictionary) -> Dictionary:
		var item: String = str(entry["item"]) if entry["item"] != "" else str(ancestor["weapon"])
		return {"id": entry["id"], "item": item, "name": str(entry["name"]).format({"item": Content.item(item)["name"]}), "text": str(entry["text"]).format({"ahn": ancestor["name"]})})


# --- The grave ----------------------------------------------------------------

static func _grave(state: GameState) -> Dictionary:
	return words()["graves"][state.ancestor["end"]]


static func is_quest(id: String) -> bool:
	return id.begins_with(PREFIX)


## The search as an entry for the quest log. There is one for every way to end up somewhere.
static func quest(id: String) -> Dictionary:
	var grave: Dictionary = words()["graves"][id.trim_prefix(PREFIX)]
	var text: Dictionary = words()["quest"]
	return {
		"title": text["title"],
		"notes": [{"text": text["note"]}],
		"steps": [{"text": str(text["step"]).replace("{hint}", str(grave["hint"])), "done": "ahn_gefunden", "at": {"map": grave["map"], "object": GRAVE}}],
		"outcomes": [],
	}


## Puts the gravestone on its map.
static func furnish(state: GameState, map_id: String, plan: Dictionary) -> void:
	if state.ancestor.is_empty() or _grave(state)["map"] != map_id:
		return
	(plan["objects"] as Array).append({
		"id": GRAVE, "at": Jobs.free_cells(plan, map_id, HexMap.to_cell(_grave(state)["at"]), 1)[0], "prop": "grave",
		"name": str(words()["stone"]["name"]).format({"ahn": state.ancestor["name"]}), "text": words()["stone"]["text"],
		"dialog": GRAVE, "look": {"scene": GRAVE + "_" + str(state.ancestor["end"])},
	})


## The deed the family still talks about.
static func deed(ancestor: Dictionary) -> String:
	for entry: Dictionary in words()["deeds"]:
		if int(ancestor.get(entry["of"], 0)) * int(entry["sign"]) >= int(entry["from"]):
			return entry["text"]
	return ""


static func _fill(state: GameState, text: String) -> String:
	var ancestor: Dictionary = state.ancestor
	return text.format({"ahn": ancestor["name"], "kills": int(ancestor.get("kills", 0)), "tote": int(ancestor.get("dead", 0)), "stufe": int(ancestor.get("level", 1)), "item": Content.item(gear(ancestor))["name"]})


## What the ancestor took along: the armor, or the weapon if there was none.
static func gear(ancestor: Dictionary) -> String:
	var armor: String = str(ancestor.get("armor", ""))
	return armor if armor != "" and not Content.item(armor).is_empty() else str(ancestor["weapon"])


## The grave as a conversation.
static func grave(state: GameState) -> Dictionary:
	var pages: Dictionary = (words()["grave"] as Dictionary).duplicate(true)
	for id: String in pages:
		if id == "_start":
			continue
		var node: Dictionary = pages[id]
		if id == "start":
			node["text"] = "%s\n\n%s\n\n%s" % [node["text"], _grave(state)["epitaph"], deed(state.ancestor)]
		node["text"] = _fill(state, node["text"])
		for option: Dictionary in node["options"]:
			option["text"] = _fill(state, option["text"])
		var effects: Array = node.get("do", [])
		if effects.has("quest:erbe:done"):
			effects[effects.find("quest:erbe:done")] = "quest:%s%s:done" % [PREFIX, state.ancestor["end"]]
		if effects.has("item:erbe"):
			effects[effects.find("item:erbe")] = "item:" + gear(state.ancestor)
	return pages
