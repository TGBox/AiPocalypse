class_name Lessons
extends RefCounted

## What the third predecessor of the hero has to say about staying alive. Every lesson comes up once
## per game, at the moment it is needed. The words are in data/lessons.json.

const SETTINGS_FILE: String = "user://settings.cfg"
const PREFIX: String = "rat_"

## The choice belongs to the player and not to a saved game.
static var on: bool = true


static func all() -> Dictionary:
	return Content.load_file("lessons")["lessons"]


static func is_due(state: GameState, id: String) -> bool:
	return on and all().has(id) and not state.flags.has(PREFIX + id)


static func remember(state: GameState, id: String) -> void:
	state.flags[PREFIX + id] = true


## Lessons that only wait for a condition. Whatever happens for a moment, such as the start of a fight,
## is called by its name instead.
static func waiting(state: GameState) -> Array[String]:
	var out: Array[String] = []
	for id: String in all():
		if all()[id].has("if") and is_due(state, id) and state.check_all(all()[id]["if"]):
			out.append(id)
	return out


static func choose(wanted: bool) -> void:
	on = wanted
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	file.set_value("game", "lessons", on)
	file.save(SETTINGS_FILE)


static func load_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		on = bool(file.get_value("game", "lessons", true))
