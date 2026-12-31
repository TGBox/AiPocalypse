class_name WallSight
extends RefCounted

## Decides whether high walls are cut down to their foundations, so that corners can be seen.
## The choice belongs to the player and not to a save game.

const SETTINGS_FILE: String = "user://settings.cfg"
const NEAR: String = "near"
const HOLD: String = "hold"
const ALWAYS: String = "always"
const MODES: Dictionary = {
	NEAR: {"name": "Stehen lassen", "text": "Nur die Wand direkt vor dir wird durchsichtig."},
	HOLD: {"name": "Mit {key:reveal}", "text": "Wände sind flach, solange du {key:reveal} hältst."},
	ALWAYS: {"name": "Immer flach", "text": "Von jedem Haus bleibt der Grundriss. Wie damals."},
}

static var mode: String = HOLD
## Where the key for the walls returns to.
static var _before: String = HOLD


static func is_flat(key_held: bool) -> bool:
	return mode == ALWAYS or mode == HOLD and key_held


static func choose(id: String) -> void:
	if not MODES.has(id):
		return
	if id != ALWAYS:
		_before = id
	mode = id


## Switches between always flat and the choice before.
static func toggle() -> void:
	choose(_before if mode == ALWAYS else ALWAYS)


## Other settings live in the same file and stay as they are.
static func save_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	file.set_value("view", "walls", mode)
	file.save(SETTINGS_FILE)


static func load_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		choose(str(file.get_value("view", "walls", HOLD)))
