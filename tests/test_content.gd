extends RefCounted

## Checks the data files against each other, so that a typo in a dialog
## does not wait for a player to find it.

const WORLD_EFFECTS: Array[String] = ["say", "bark", "time", "rest", "fight", "trade", "join", "leave", "remove", "removeobj", "goto", "ending", "slides", "ambush", "hint", "wave", "appear", "law", "search"]
const STATE_EFFECTS: Array[String] = ["job", "flag", "unflag", "xp", "item", "karma", "quest", "place", "heal", "hurt", "rewind", "skillup", "lore", "rep", "add", "water", "bond", "residents", "call", "track", "gone"]


func _ids(folder: String) -> Array[String]:
	var out: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/" + folder):
		out.append(file.get_basename())
	return out


func _complain(problems: PackedStringArray) -> bool:
	for problem: String in problems:
		print("  ", problem)
	return problems.is_empty()


func test_dialog_links_and_effects_exist() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for id: String in _ids("dialogs"):
		var dialog: Dictionary = Content.dialog(id)
		for node_id: String in dialog:
			if node_id == "_start":
				for entry: Variant in dialog["_start"]:
					if not dialog.has(entry["to"]):
						problems.append("%s: start %s" % [id, entry["to"]])
				continue
			var node: Dictionary = dialog[node_id]
			if node.has("speaker") and Content.unit(node["speaker"]).is_empty():
				problems.append("%s#%s: speaker %s" % [id, node_id, node["speaker"]])
			_check_effects(node.get("do", []), "%s#%s" % [id, node_id], problems)
			if (node["options"] as Array).is_empty():
				problems.append("%s#%s: no way out" % [id, node_id])
			for option: Variant in node["options"]:
				if option.has("to") and not dialog.has(option["to"]):
					problems.append("%s#%s: link %s" % [id, node_id, option["to"]])
				for twist: Dictionary in option.get("twists", []):
					if twist.has("to") and not dialog.has(twist["to"]):
						problems.append("%s#%s: twist %s" % [id, node_id, twist["to"]])
					_check_effects(twist.get("do", []), "%s#%s" % [id, node_id], problems)
				if option.has("skill") and not Rules.SKILLS.has(option["skill"]):
					problems.append("%s#%s: skill %s" % [id, node_id, option["skill"]])
				_check_effects(option.get("do", []), "%s#%s" % [id, node_id], problems)
	return _complain(problems)


func test_effects_of_interludes_and_finds_exist() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for entry: Dictionary in Content.load_file("interludes")["interludes"]:
		for node: Dictionary in (entry["nodes"] as Dictionary).values():
			_check_effects(node.get("do", []), entry["id"], problems)
			for option: Dictionary in node["options"]:
				_check_effects(option.get("do", []), entry["id"], problems)
	for find: Dictionary in Content.load_file("finds")["finds"]:
		_check_effects(find.get("do", []), find["id"], problems)
		for option: Dictionary in Finds.page(find, "x")["options"]:
			_check_effects(option["do"], find["id"], problems)
			if str(option.get("skill", "")) in ["speech", "office", "barter"]:
				problems.append("%s: nobody talks to a cupboard" % find["id"])
	return _complain(problems)


## Nobody can be talked into anything by a cupboard. The tower is an exception, a monk listens there.
func test_things_are_never_talked_to() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for map_id: String in _ids("maps"):
		for object: Dictionary in Content.map(map_id).get("objects", []):
			if not object.has("dialog") or object["dialog"] == "turm":
				continue
			var dialog: Dictionary = Content.dialog(object["dialog"])
			for node_id: String in dialog:
				if node_id == "_start":
					continue
				for option: Dictionary in dialog[node_id]["options"]:
					if str(option.get("skill", "")) in ["speech", "office", "barter"]:
						problems.append("%s#%s: %s" % [object["dialog"], node_id, option["text"]])
	return _complain(problems)


func _check_effects(effects: Array, where: String, problems: PackedStringArray) -> void:
	for raw: Variant in effects:
		var part: PackedStringArray = str(raw).split(":")
		if not part[0] in WORLD_EFFECTS and not part[0] in STATE_EFFECTS:
			problems.append("%s: effect %s" % [where, raw])
		elif part[0] == "item" and Content.item(part[1]).is_empty() or part[0] == "quest" and Content.quest(part[1]).is_empty() or part[0] == "lore" and Content.lore(part[1]).is_empty():
			problems.append("%s: unknown %s" % [where, raw])


## A hero without any skill, money or item must never be stuck in a conversation.
func test_nobody_gets_trapped_in_a_dialog() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for id: String in _ids("dialogs"):
		var dialog: Dictionary = Content.dialog(id)
		for node_id: String in dialog:
			if node_id == "_start":
				continue
			var free_options: Array = (dialog[node_id]["options"] as Array).filter(func(option: Dictionary) -> bool:
				return not option.has("skill") and not option.has("price"))
			if free_options.is_empty():
				problems.append("%s#%s" % [id, node_id])
	return _complain(problems)


func test_maps_only_use_known_things() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	var dialogs: Array[String] = _ids("dialogs")
	for id: String in _ids("maps"):
		var map: HexMap = HexMap.new(id, Content.map(id))
		for entry: String in map.def["entries"]:
			if map.blocked(HexMap.to_cell(map.def["entries"][entry])):
				problems.append("%s: entry %s is blocked" % [id, entry])
		for spec: Variant in map.def.get("units", []):
			if Content.unit(spec["type"]).is_empty():
				problems.append("%s: unit %s" % [id, spec["type"]])
			elif not Monster.can_enter(map, Unit.from_type(spec["type"]), HexMap.to_cell(spec["at"])):
				problems.append("%s: %s stands in a wall" % [id, spec["type"]])
		for zone: Variant in map.def.get("exits", []):
			if zone.has("map") and not (Content.map(zone["map"])["entries"] as Dictionary).has(zone["entry"]):
				problems.append("%s: way to %s" % [id, zone["map"]])
		for object: Dictionary in map.objects:
			if object.has("lore") and Content.lore(object["lore"]).is_empty():
				problems.append("%s: lore %s" % [id, object["lore"]])
			if object.has("dialog") and not object["dialog"] in dialogs:
				problems.append("%s: dialog %s" % [id, object["dialog"]])
			for item: String in object.get("loot", {}):
				if Content.item(item).is_empty():
					problems.append("%s: item %s" % [id, item])
			var exit: Dictionary = object.get("exit", {})
			if exit.has("map") and not (Content.map(exit["map"])["entries"] as Dictionary).has(exit["entry"]):
				problems.append("%s: exit %s" % [id, object["id"]])
	return _complain(problems)


func test_shops_and_units_carry_known_items() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	var stocks: Array[Dictionary] = []
	for shop: Dictionary in Content.load_file("shops").values():
		stocks.append(shop["stock"])
	for unit: Dictionary in Content.load_file("units").values():
		stocks.append(unit.get("loot", {}))
		if Content.item(str(unit["weapon"])).is_empty():
			problems.append("weapon %s" % unit["weapon"])
	for stock: Dictionary in stocks:
		for item: String in stock:
			if Content.item(item).is_empty():
				problems.append("item %s" % item)
	return _complain(problems)


func test_everybody_you_can_talk_to_is_in_the_notebook() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for id: String in _ids("maps"):
		for spec: Dictionary in Content.map(id).get("units", []):
			var dialog: String = str(Content.unit(spec["type"]).get("dialog", ""))
			if dialog != "" and Content.lore("p_" + dialog).is_empty():
				problems.append("%s: %s" % [id, dialog])
	return _complain(problems)


## A document nobody can find would keep the chronicle incomplete forever.
func test_every_document_can_be_found() -> bool:
	var sources: PackedStringArray = PackedStringArray()
	for id: String in _ids("dialogs"):
		sources.append(JSON.stringify(Content.dialog(id)))
	var text: String = "\n".join(sources)
	var placed: Array = []
	for id: String in _ids("maps"):
		for object: Dictionary in Content.map(id)["objects"]:
			placed.append(object.get("lore", ""))
	var problems: PackedStringArray = PackedStringArray()
	for id: String in Content.load_file("lore"):
		if Content.lore(id)["group"] != "leute" and not id in placed and not ("\"lore:%s\"" % id) in text:
			problems.append(id)
	return _complain(problems)


func test_talks_happen_between_people_on_the_same_map() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for talk: Dictionary in Content.texts()["talks"]:
		var present: Array = (Content.map(talk["map"])["units"] as Array).map(func(spec: Dictionary) -> String: return spec["type"])
		if not talk["a"] in present or not talk["b"] in present:
			problems.append("%s: %s, %s" % [talk["map"], talk["a"], talk["b"]])
	return _complain(problems)


func test_every_ending_has_its_slide() -> bool:
	for ending: String in ["amt", "afa", "urlaub", "stecker", "gewalt", "stelle", "beschluss", "anruf", "retoure", "flaschen", "haelfte", "doktor"]:
		var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
		state.flags["ende_" + ending] = true
		var known: bool = false
		for entry: Dictionary in Content.texts()["endings"]:
			known = known or ("ende_" + ending) in entry["if"] and state.check_all(entry["if"])
		if not known:
			return false
	return true


func test_every_person_wears_something_that_can_be_drawn() -> bool:
	var known: Dictionary = {
		"hairdo": ["long", "braid", "bun", "bald", "curls", "mohawk", "tail", "bob", "slick", "buzz", "parted"],
		"hatkind": ["cap", "brim", "helmet", "cook", "kerchief", "baseball", "lion"],
		"wear": ["skirt", "coat", "uniform", "suspenders", "tie", "scarf", "rags", "zipper", "patient"],
	}
	var units: Dictionary = Content.load_file("units")
	for id: String in units:
		var look: Dictionary = units[id]["look"]
		for key: String in known:
			if look.has(key) and not look[key] in known[key]:
				push_error("%s: unknown %s %s" % [id, key, look[key]])
				return false
	return true


## A person who only appears later needs conditions the game can check.
func test_conditions_of_people_can_be_checked() -> bool:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	for id: String in _ids("maps"):
		for spec: Dictionary in Content.map(id).get("units", []):
			if not spec.get("if", []) is Array:
				return false
			state.check_all(spec.get("if", []))
	return true


## Called enemies and helpers have to exist, and a dialog may only call waves of its own map.
func test_waves_consist_of_known_units() -> bool:
	var problems: PackedStringArray = PackedStringArray()
	for id: String in _ids("maps"):
		var waves: Dictionary = Content.map(id).get("waves", {})
		for wave: String in waves:
			var types: Array = (waves[wave]["units"] as Array).duplicate()
			for help: Dictionary in waves[wave].get("friends", []):
				types.append_array(help["units"])
			for type: String in types:
				if Content.unit(type).is_empty():
					problems.append("%s/%s: %s" % [id, wave, type])
	return _complain(problems)


## A thing that can be emptied never reaches its one-time effect.
func test_one_time_things_are_not_containers() -> bool:
	for id: String in _map_ids():
		for object: Dictionary in Content.map(id)["objects"]:
			if object.has("once") and object.has("loot"):
				print("  ", id, " ", object["id"], " is emptied and never used")
				return false
	return true


func _map_ids() -> Array[String]:
	var ids: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/maps"):
		if file.ends_with(".json"):
			ids.append(file.get_basename())
	return ids


## Conditions of machines and guards are written like any other condition.
func test_calm_and_weak_conditions_can_be_reached() -> bool:
	var everything: String = ""
	for folder: String in ["res://data", "res://data/dialogs", "res://data/maps"]:
		for file: String in DirAccess.get_files_at(folder):
			everything += FileAccess.get_file_as_string(folder.path_join(file))
	for type: String in Content.load_file("units"):
		var unit: Dictionary = Content.unit(type)
		for condition: String in unit.get("calm_if", []) + unit.get("weak_if", []):
			if condition.begins_with("!") or ":" in condition or "|" in condition:
				continue
			if not "\"flag:%s\"" % condition in everything and not condition.ends_with("_tot"):
				print("  nothing ever sets ", condition, " for ", type)
				return false
	return true
