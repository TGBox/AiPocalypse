class_name Language
extends RefCounted

## The texts are written in German, in the code and in res://data. For every other language there
## is a folder like res://data/en with tables from the German text to its translation.
## A text that has two meanings carries a note behind a bar: "Laden|Waffe".

const SETTINGS_FILE: String = "user://settings.cfg"
const GERMAN: String = "de"
const ENGLISH: String = "en"
const NAMES: Dictionary = {GERMAN: "Deutsch", ENGLISH: "English"}
## Effects of a dialog that show their text to the player.
const SPOKEN: Array[String] = ["say:", "hint:", "bark:"]
## Below these keys stand links and conditions. Some of them look like a word, "leer" or "nie".
const LINKS: Array[String] = ["to", "if", "done", "until"]

static var current: String = GERMAN
static var _table: Dictionary = {}


## The text in the chosen language. German comes out where a translation is missing.
static func t(german: String) -> String:
	return _table.get(german, german.get_slice("|", 0))


static func choose(id: String) -> void:
	if not NAMES.has(id) or id == current:
		return
	current = id
	_table = read_tables(id)
	Content.forget()


## All tables of one language as a single one, empty for German.
static func read_tables(id: String) -> Dictionary:
	var out: Dictionary = {}
	if id == GERMAN:
		return out
	var folder: String = "res://data/%s" % id
	for file: String in DirAccess.get_files_at(folder):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join(file)))
		if parsed is Dictionary:
			out.merge(parsed)
		else:
			push_error("Übersetzung ist kein JSON-Objekt: %s" % file)
	return out


## A copy of the content in which every text that has a translation is replaced by it.
static func translate(value: Variant) -> Variant:
	if value is Dictionary:
		var out: Dictionary = {}
		for key: Variant in value:
			out[key] = value[key] if LINKS.has(key) else translate(value[key])
		return out
	if value is Array:
		return (value as Array).map(translate)
	if value is String:
		for effect: String in SPOKEN:
			if (value as String).begins_with(effect):
				return effect + t((value as String).trim_prefix(effect))
		return _table.get(value, value)
	return value


## German numbers have a comma where English ones have a point.
static func decimal(text: String) -> String:
	return text.replace(".", ",") if current == GERMAN else text


## Other settings live in the same file and stay as they are.
static func save_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	file.set_value("game", "language", current)
	file.save(SETTINGS_FILE)


## Before the first choice the computer decides: German stays German, all others read English.
static func load_choice() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	choose(str(file.get_value("game", "language", GERMAN if OS.get_locale_language() == GERMAN else ENGLISH)))
