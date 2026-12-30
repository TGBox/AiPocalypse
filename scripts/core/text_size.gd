class_name TextSize
extends RefCounted

## How large the texts are. What is read in whole sentences grows fully, the words on buttons and
## next to numbers only half as much, or they would not fit any more.
## The choice belongs to the player and not to a saved game.

const SETTINGS_FILE: String = "user://settings.cfg"
const NORMAL: String = "normal"
const STEPS: Dictionary = {
	NORMAL: {"name": "Normal", "factor": 1.0},
	"large": {"name": "Groß", "factor": 1.15},
	"huge": {"name": "Sehr groß", "factor": 1.3},
}

static var step: String = NORMAL


static func factor() -> float:
	return float(STEPS[step]["factor"])


## For texts that are read.
static func text(size: int) -> int:
	return roundi(size * factor())


## For captions, numbers and buttons.
static func caption(size: int) -> int:
	return roundi(size * (1.0 + factor()) / 2.0)


static func choose(id: String) -> void:
	if STEPS.has(id):
		step = id


## Other settings live in the same file and stay as they are.
static func save_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	file.set_value("view", "text", step)
	file.save(SETTINGS_FILE)


static func load_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		choose(str(file.get_value("view", "text", NORMAL)))
