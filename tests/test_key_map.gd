extends RefCounted

## Every action can be moved to another key, and no two share one.


func _apart() -> bool:
	var used: Dictionary = {}
	for action: String in KeyMap.DEFAULTS:
		used[KeyMap.key_of(action)] = true
	return used.size() == KeyMap.DEFAULTS.size()


func test_every_action_has_a_name_and_a_place() -> bool:
	var listed: Array = []
	for group: String in KeyMap.GROUPS:
		listed.append_array(KeyMap.GROUPS[group])
	return _apart() and listed.size() == KeyMap.DEFAULTS.size() and listed.all(func(action: String) -> bool: return KeyMap.NAMES.has(action) and KeyMap.DEFAULTS.has(action))


## WASD for the map pushes out walls, fighting and sneaking.
func test_keys_are_swapped_and_never_lost() -> bool:
	KeyMap.reset()
	var others: Array[String] = []
	for wish: Array in [["up", KEY_W], ["left", KEY_A], ["down", KEY_S], ["right", KEY_D]]:
		others.append(KeyMap.assign(wish[0], wish[1]))
	var swapped: bool = ",".join(others) == "walls,combat,sneak," and KeyMap.key_of("walls") == KEY_UP and KeyMap.action_of(KEY_W) == "up"
	var apart: bool = _apart()
	KeyMap.reset()
	return swapped and apart and not KeyMap.is_changed()


func test_the_way_out_stays_where_it_is() -> bool:
	KeyMap.reset()
	KeyMap.assign("walls", KEY_ESCAPE)
	KeyMap.assign("walls", KEY_3)
	return not KeyMap.is_changed()


func test_a_second_key_gives_way() -> bool:
	KeyMap.reset()
	var before: bool = KeyMap.action_of(KEY_HOME) == "center"
	KeyMap.assign("walls", KEY_HOME)
	var after: bool = KeyMap.action_of(KEY_HOME) == "walls" and KeyMap.action_of(KEY_H) == "center"
	KeyMap.reset()
	return before and after


## A settings file from another version or another mind.
func test_nonsense_in_the_settings_is_ignored() -> bool:
	KeyMap.take({"walls": KEY_B, "fly": KEY_U, "sneak": "S"})
	var some: bool = KeyMap.key_of("walls") == KEY_B and KeyMap.key_of("sneak") == KEY_S
	KeyMap.take({"walls": KEY_B, "sneak": KEY_B})
	var none: bool = not KeyMap.is_changed()
	KeyMap.reset()
	return some and none


func test_texts_name_the_current_key() -> bool:
	KeyMap.reset()
	KeyMap.assign("walls", KEY_B)
	var text: String = KeyMap.fill("{key:walls}, {key:sneak} und {name}")
	KeyMap.reset()
	return text == "B, S und {name}"


## No text may promise a key for something that does not exist.
func test_every_named_key_exists() -> bool:
	var named: RegEx = RegEx.create_from_string("\\{key:([^}]*)\\}")
	var paths: PackedStringArray = ["res://data/lessons.json", "res://data/quests.json", "res://data/en/quests.json", "res://data/en/lessons.json", "res://data/en/code.json"]
	return Array(paths).all(func(path: String) -> bool: return named.search_all(FileAccess.get_file_as_string(path)).all(func(found: RegExMatch) -> bool: return KeyMap.DEFAULTS.has(found.get_string(1))))


func test_a_new_key_is_asked_for_and_taken() -> bool:
	var path: String = KeyMap.SETTINGS_FILE
	var before: PackedByteArray = FileAccess.get_file_as_bytes(path)
	KeyMap.reset()
	var window: ComfortWindow = ComfortWindow.new()
	window.ask("sneak")
	window.choose(KEY_B)
	var stored: ConfigFile = ConfigFile.new()
	stored.load(path)
	var taken: bool = KeyMap.key_of("sneak") == KEY_B and int(stored.get_value(KeyMap.SECTION, "sneak", 0)) == KEY_B and not window.is_waiting()
	window.free()
	KeyMap.reset()
	KeyMap.save_choice()
	if before.is_empty():
		DirAccess.remove_absolute(path)
	return taken
