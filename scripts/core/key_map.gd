class_name KeyMap
extends RefCounted

## Which key does what. Every action has one key that the player can change, some have a second one
## that keeps working as long as nothing else wants it. Texts name a key as "{key:walls}".

const SETTINGS_FILE: String = "user://settings.cfg"
const SECTION: String = "keys"
## Everything that shows a key is in this group and carries a function that writes it again.
const GROUP: StringName = &"shows_keys"
const SHOW: StringName = &"show_keys"

const GROUPS: Dictionary = {
	"Unterwegs": ["reveal", "run", "walls", "sneak", "turn_left", "turn_right", "center", "up", "down", "left", "right"],
	"Kampf": ["weapon", "mode", "aim", "next_enemy", "swap", "reload", "end_turn", "combat"],
	"Fenster": ["inventory", "character", "registry", "quests", "track", "help", "quicksave", "quickload", "feedback", "log", "fullscreen"],
}
const NAMES: Dictionary = {
	"reveal": "Alles benennen (halten)", "run": "Rennen und schneller schieben (halten)", "walls": "Wände flach legen", "sneak": "Schleichen",
	"turn_left": "Kamera nach links drehen", "turn_right": "Kamera nach rechts drehen", "center": "Kamera zurück zu dir",
	"up": "Karte nach oben", "down": "Karte nach unten", "left": "Karte nach links", "right": "Karte nach rechts",
	"weapon": "Zielen", "mode": "Angriffsart wechseln", "aim": "Körperteil anvisieren", "next_enemy": "Nächster Gegner", "swap": "Waffe tauschen",
	"reload": "Nachladen", "end_turn": "Zug beenden", "combat": "Kampf beginnen",
	"inventory": "Rucksack", "character": "Werte", "registry": "Notizbuch", "quests": "Missionen", "track": "Nächste Mission verfolgen", "help": "Hilfe",
	"quicksave": "Schnell speichern", "quickload": "Schnell laden", "feedback": "Feedback geben", "log": "Leistung protokollieren", "fullscreen": "Vollbild",
}
const DEFAULTS: Dictionary = {
	"reveal": KEY_ALT, "run": KEY_SHIFT, "walls": KEY_W, "sneak": KEY_S, "turn_left": KEY_Y, "turn_right": KEY_X, "center": KEY_H,
	"up": KEY_UP, "down": KEY_DOWN, "left": KEY_LEFT, "right": KEY_RIGHT,
	"weapon": KEY_SPACE, "mode": KEY_F, "aim": KEY_V, "next_enemy": KEY_TAB, "swap": KEY_Q, "reload": KEY_L, "end_turn": KEY_ENTER, "combat": KEY_A,
	"inventory": KEY_I, "character": KEY_C, "registry": KEY_R, "quests": KEY_M, "track": KEY_T, "help": KEY_F1,
	"quicksave": KEY_F6, "quickload": KEY_F7, "feedback": KEY_F8, "log": KEY_F9, "fullscreen": KEY_F11,
}
const SECOND: Dictionary = {"end_turn": KEY_KP_ENTER, "center": KEY_HOME}
## These always mean the same: the way out and the answers in a conversation.
const RESERVED: Array[Key] = [KEY_ESCAPE, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_META, KEY_NONE, KEY_UNKNOWN]
## Names as they are printed on a keyboard. Godot only knows the English ones.
const PRINTED: Array[Array] = [
	[KEY_ESCAPE, "Esc"], [KEY_SPACE, "Leertaste"], [KEY_ENTER, "Eingabe"], [KEY_KP_ENTER, "Eingabe (Ziffernblock)"], [KEY_SHIFT, "Umschalt"], [KEY_CTRL, "Strg"], [KEY_ALT, "Alt"],
	[KEY_TAB, "Tab"], [KEY_HOME, "Pos1"], [KEY_END, "Ende"], [KEY_PAGEUP, "Bild auf"], [KEY_PAGEDOWN, "Bild ab"], [KEY_INSERT, "Einfg"], [KEY_DELETE, "Entf"],
	[KEY_BACKSPACE, "Rücktaste"], [KEY_CAPSLOCK, "Feststelltaste"], [KEY_UP, "Pfeil hoch"], [KEY_DOWN, "Pfeil runter"], [KEY_LEFT, "Pfeil links"], [KEY_RIGHT, "Pfeil rechts"],
]

## Only what differs from the defaults.
static var _changed: Dictionary = {}
static var _placeholder: RegEx = RegEx.create_from_string("\\{key:([a-z_]+)\\}")


static func key_of(action: String) -> Key:
	return _changed.get(action, DEFAULTS[action]) as Key


## Empty if the key does nothing.
static func action_of(code: Key) -> String:
	for action: String in DEFAULTS:
		if key_of(action) == code:
			return action
	for action: String in SECOND:
		if SECOND[action] == code:
			return action
	return ""


## Whether an event is the first press of the key for this action.
static func pressed(event: InputEvent, action: String) -> bool:
	var key: InputEventKey = event as InputEventKey
	return key != null and key.pressed and not key.echo and action_of(key.keycode) == action


static func held(action: String) -> bool:
	return Input.is_key_pressed(key_of(action))


## Where the four keys for the map point to.
static func direction() -> Vector2:
	return Vector2(float(held("right")) - float(held("left")), float(held("down")) - float(held("up")))


## Whoever had the key before gets the one that becomes free. Returns that action, or "" if there is none.
static func assign(action: String, code: Key) -> String:
	if RESERVED.has(code):
		return ""
	var before: Key = key_of(action)
	var other: String = ""
	for candidate: String in DEFAULTS:
		if candidate != action and key_of(candidate) == code:
			other = candidate
	_set_key(action, code)
	if other != "":
		_set_key(other, before)
	return other


static func _set_key(action: String, code: Key) -> void:
	if DEFAULTS[action] == code:
		_changed.erase(action)
	else:
		_changed[action] = code


static func reset() -> void:
	_changed.clear()


static func is_changed() -> bool:
	return not _changed.is_empty()


static func label(code: Key) -> String:
	for entry: Array in PRINTED:
		if entry[0] == code:
			return Language.t(entry[1])
	return OS.get_keycode_string(code)


static func name_of(action: String) -> String:
	return label(key_of(action))


## Puts the current keys into a text.
static func fill(text: String) -> String:
	for found: RegExMatch in _placeholder.search_all(text):
		text = text.replace(found.get_string(), name_of(found.get_string(1)))
	return text


## Runs now and again whenever a key has changed.
static func watch(node: Node, show: Callable) -> void:
	node.set_meta(SHOW, show)
	node.add_to_group(GROUP)
	show.call()


static func show_again(tree: SceneTree) -> void:
	for node: Node in tree.get_nodes_in_group(GROUP):
		(node.get_meta(SHOW) as Callable).call()


## Other settings live in the same file and stay as they are.
static func save_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	if file.has_section(SECTION):
		file.erase_section(SECTION)
	for action: String in _changed:
		file.set_value(SECTION, action, int(_changed[action]))
	file.save(SETTINGS_FILE)


static func load_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK and file.has_section(SECTION):
		var found: Dictionary = {}
		for action: String in file.get_section_keys(SECTION):
			found[action] = file.get_value(SECTION, action)
		take(found)


## Only a set in which every action has a key of its own is of any use.
static func take(found: Dictionary) -> void:
	_changed.clear()
	for action: String in found:
		if DEFAULTS.has(action) and found[action] is int and not RESERVED.has(found[action] as Key):
			_set_key(action, found[action] as Key)
	var used: Dictionary = {}
	for action: String in DEFAULTS:
		used[key_of(action)] = true
	if used.size() < DEFAULTS.size():
		_changed.clear()
