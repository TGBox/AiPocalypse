class_name SaveStore
extends RefCounted

## Reads and writes save slots in the user folder. Slot 0 is the automatic one.

const SLOTS: int = 6


static func path(slot: int) -> String:
	return "user://spielstand_%d.json" % slot


static func write(slot: int, state: GameState) -> bool:
	var file: FileAccess = FileAccess.open(path(slot), FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(state.to_dict()))
	return file.get_error() == OK


static func read(slot: int) -> GameState:
	if not FileAccess.file_exists(path(slot)):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path(slot)))
	return GameState.from_dict(parsed) if parsed is Dictionary else null


## Short description for the slot list, empty if the slot holds nothing readable.
static func describe(slot: int) -> String:
	var state: GameState = read(slot)
	if state == null:
		return ""
	var places: Dictionary = Content.load_file("city")["places"]
	var place_name: String = str((places.get(state.place, {}) as Dictionary).get("name", "Unterwegs"))
	return "%s, Stufe %d, %s, %s" % [state.hero["name"], state.level(), place_name, state.clock_text()]


## Most recently written slot or -1.
static func latest() -> int:
	var best: int = -1
	var newest: int = 0
	for slot: int in SLOTS:
		if FileAccess.file_exists(path(slot)) and read(slot) != null:
			var written: int = FileAccess.get_modified_time(path(slot))
			if best < 0 or written > newest:
				newest = written
				best = slot
	return best
