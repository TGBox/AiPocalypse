class_name SaveStore
extends RefCounted

## Reads and writes save slots in the user folder. Slot 0 is the automatic one.

const SLOTS: int = 6

## Tools that play on their own keep their games somewhere else.
static var folder: String = "user://"


static func path(slot: int) -> String:
	return folder + "spielstand_%d.json" % slot


## The old file stays until the new one is complete, so that a crash or a power cut costs nothing.
static func write(slot: int, state: GameState) -> bool:
	var started: int = PerfProbe.begin()
	var fresh: String = path(slot) + ".neu"
	var file: FileAccess = FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(state.to_dict()))
	var worked: bool = file.get_error() == OK
	file.close()
	if worked:
		worked = DirAccess.rename_absolute(fresh, path(slot)) == OK
	PerfProbe.end("save", started)
	return worked


static func read(slot: int) -> GameState:
	return parse(FileAccess.get_file_as_string(path(slot))) if FileAccess.file_exists(path(slot)) else null


## Null for anything that is not a complete game.
static func parse(text: String) -> GameState:
	var json: JSON = JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return null
	return GameState.from_dict(json.data)


## Short description for the slot list, empty if the slot holds nothing readable.
static func describe(slot: int) -> String:
	var state: GameState = read(slot)
	if state == null:
		return ""
	var place_name: String = str(Content.place(state.place).get("name", Language.t("Unterwegs")))
	return Language.t("%s, Stufe %d, %s, %s") % [state.hero["name"], state.level(), place_name, state.clock_text()]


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
