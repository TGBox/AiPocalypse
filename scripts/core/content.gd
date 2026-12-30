class_name Content
extends RefCounted

## Loads the JSON files below res://data once and hands out typed lookups.

static var _cache: Dictionary = {}


static func load_file(path: String) -> Dictionary:
	if not _cache.has(path):
		var raw: String = FileAccess.get_file_as_string("res://data/%s.json" % path)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			_cache[path] = parsed if Language.current == Language.GERMAN else Language.translate(parsed)
		else:
			push_error("Inhalt fehlt oder ist kein JSON-Objekt: %s" % path)
			_cache[path] = {}
	return _cache[path]


## Needed after a change of the language.
static func forget() -> void:
	_cache.clear()


static func exists(path: String) -> bool:
	return FileAccess.file_exists("res://data/%s.json" % path)


static func texts() -> Dictionary:
	return load_file("texts")


static func item(id: String) -> Dictionary:
	return load_file("items").get(id, {})


static func unit(type: String) -> Dictionary:
	return load_file("units").get(type, {})


static func map(id: String) -> Dictionary:
	return load_file("maps/" + id)


static func dialog(id: String) -> Dictionary:
	return load_file("dialogs/" + id)


static func lore(id: String) -> Dictionary:
	return load_file("lore").get(id, {})


## A place from the city plan or from the country around it.
static func place(id: String) -> Dictionary:
	for plan: String in ["city", "region"]:
		if load_file(plan)["places"].has(id):
			return load_file(plan)["places"][id]
	return {}


static func faction(id: String) -> Dictionary:
	return load_file("factions")["factions"].get(id, {})


static func quest(id: String) -> Dictionary:
	if Ancestry.is_quest(id):
		return Ancestry.quest(id)
	return Jobs.quest(id) if Jobs.is_job(id) else load_file("quests").get(id, {})
