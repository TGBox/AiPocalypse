extends RefCounted

## Both languages have to say everything. A new German text without its translation fails here
## and is printed, together with the file it comes from.

## Values below these keys are notes, plans and conditions that no player reads.
const NOT_TEXT: Array[String] = ["chords", "notes", "rows"]
const FOLDERS: Array[String] = ["res://data", "res://data/maps", "res://data/dialogs"]


func _complain(problems: PackedStringArray) -> bool:
	for problem: String in problems:
		print("  ", problem)
	return problems.is_empty()


## Ids are written in small ASCII letters, everything else is something to read.
func _is_id(text: String) -> bool:
	var id: RegEx = RegEx.create_from_string("^[a-z0-9_:+\\-.#, ><=!|{}]*$")
	return id.search(text) != null


func _collect(value: Variant, key: String, into: Dictionary) -> void:
	if value is Dictionary:
		for inner: Variant in value:
			_collect(value[inner], str(inner), into)
	elif value is Array:
		for inner: Variant in value:
			_collect(inner, key, into)
	elif value is String and not NOT_TEXT.has(key) and not Language.LINKS.has(key):
		var text: String = value
		for effect: String in Language.SPOKEN:
			text = text.trim_prefix(effect)
		into[text] = true


func _data_strings(path: String) -> Dictionary:
	var out: Dictionary = {}
	_collect(JSON.parse_string(FileAccess.get_file_as_string(path)), "", out)
	return out


func _data_files() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for folder: String in FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			if file.ends_with(".json"):
				out.append(folder.path_join(file))
	return out


func _scripts(folder: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			out.append(folder.path_join(file))
	for inner: String in DirAccess.get_directories_at(folder):
		out.append_array(_scripts(folder.path_join(inner)))
	return out


func test_every_text_in_the_data_is_translated() -> bool:
	var table: Dictionary = Language.read_tables(Language.ENGLISH)
	var problems: PackedStringArray = PackedStringArray()
	for path: String in _data_files():
		for text: String in _data_strings(path):
			if text.length() > 1 and not table.has(text) and not _is_id(text) and not text.begins_with("call:"):
				problems.append("%s: %s" % [path.get_file(), text.left(80)])
	return _complain(problems)


func test_every_text_in_the_code_is_translated() -> bool:
	var table: Dictionary = Language.read_tables(Language.ENGLISH)
	var problems: PackedStringArray = PackedStringArray()
	var call: RegEx = RegEx.create_from_string("Language\\.t\\(\"((?:[^\"\\\\]|\\\\.)*)\"")
	for path: String in _scripts("res://scripts"):
		for found: RegExMatch in call.search_all(FileAccess.get_file_as_string(path)):
			var text: String = found.get_string(1).c_unescape()
			if not table.has(text):
				problems.append("%s: %s" % [path.get_file(), text.left(80)])
	return _complain(problems)


## Constants stay German and are translated where they are shown.
func test_every_text_in_a_constant_is_translated() -> bool:
	var table: Dictionary = Language.read_tables(Language.ENGLISH)
	var problems: PackedStringArray = PackedStringArray()
	var words: RegEx = RegEx.create_from_string("[äöüÄÖÜß„]|[a-z]{2,} [A-Za-z]{2,}")
	for path: String in _scripts("res://scripts"):
		if path.get_file().begins_with("perf_"):
			continue # The recordings stay German.
		var strings: Dictionary = {}
		_collect((load(path) as GDScript).get_script_constant_map(), "", strings)
		for text: String in strings:
			if words.search(text) != null and not table.has(text):
				problems.append("%s: %s" % [path.get_file(), text.left(80)])
	return _complain(problems)


## An id that is also a text would be replaced and then found by nobody.
func test_no_id_is_ever_translated() -> bool:
	var table: Dictionary = Language.read_tables(Language.ENGLISH)
	var problems: PackedStringArray = PackedStringArray()
	for path: String in _data_files():
		if path.ends_with("weather.json"):
			continue # The only names in small letters: "klar", "bedeckt".
		for text: String in _data_strings(path):
			if _is_id(text) and table.has(text) and text.is_valid_ascii_identifier():
				problems.append("%s: %s" % [path.get_file(), text])
	return _complain(problems)


func test_translations_keep_placeholders_and_paragraphs() -> bool:
	var table: Dictionary = Language.read_tables(Language.ENGLISH)
	var problems: PackedStringArray = PackedStringArray()
	var hole: RegEx = RegEx.create_from_string("\\{\\w+\\}|%[-+]?[\\d.]*[dsf%]")
	for german: String in table:
		var english: String = table[german]
		var holes: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
		for i: int in 2:
			for found: RegExMatch in hole.search_all([german, english][i]):
				holes[i].append(found.get_string())
		# Names in braces may change places, the ones with a percent sign are filled in order.
		if german.contains("{"):
			holes[0].sort()
			holes[1].sort()
		if holes[0] != holes[1] or german.count("\n") != english.count("\n") or english.strip_edges() == "":
			problems.append(german.left(80))
	return _complain(problems)


func test_the_same_text_has_one_translation() -> bool:
	var seen: Dictionary = {}
	var problems: PackedStringArray = PackedStringArray()
	for file: String in DirAccess.get_files_at("res://data/en"):
		var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/en".path_join(file)))
		for german: String in table:
			if seen.get(german, table[german]) != table[german]:
				problems.append("%s: %s" % [file, german.left(80)])
			seen[german] = table[german]
	return _complain(problems)


func test_choosing_a_language_changes_texts_and_leaves_ids() -> bool:
	var german: Dictionary = Content.dialog("spatz").duplicate(true)
	Language.choose(Language.ENGLISH)
	var english: Dictionary = Content.dialog("spatz").duplicate(true)
	var button: String = Language.t("Zurück")
	var number: String = Language.decimal("1.5")
	Language.choose("klingonisch")
	var stayed: bool = Language.current == Language.ENGLISH
	Language.choose(Language.GERMAN)
	return stayed and german.keys() == english.keys() and german["_start"] == english["_start"] and german != english \
			and button != "Zurück" and number == "1.5" and Language.decimal("1.5") == "1,5" \
			and Content.dialog("spatz") == german and Language.t("Zurück") == "Zurück"


## A word with two meanings carries a note that nobody gets to read.
func test_notes_behind_a_text_stay_hidden() -> bool:
	return Language.t("Laden|Waffe") == "Laden" and Language.read_tables(Language.ENGLISH).has("Laden|Waffe")
