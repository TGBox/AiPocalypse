extends RefCounted

const FOLDER: String = "user://feedback_probe"


func _state() -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][1])
	state.add_item("besen", 1)
	state.minutes = 5000
	return state


func _pack(picture: Image, state: GameState) -> String:
	Feedback.folder = FOLDER
	var path: String = Feedback.pack("Idee", "Mehr Tauben, bitte. Üppig.", picture, state, {"ort": "Münsterplatz"}, "• Eine Taube.")
	Feedback.folder = "user://feedback"
	return path


func _clean(path: String) -> void:
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(FOLDER)


func test_a_report_holds_the_game_the_picture_and_the_note() -> bool:
	var path: String = _pack(Image.create(8, 8, false, Image.FORMAT_RGB8), _state())
	var zip: ZIPReader = ZIPReader.new()
	if zip.open(path) != OK:
		return false
	var names: PackedStringArray = zip.get_files()
	var words: String = zip.read_file(Feedback.NOTE).get_string_from_utf8()
	zip.close()
	var state: GameState = Feedback.unpack(path)
	_clean(path)
	return names.size() == 4 and "Üppig" in words and "Münsterplatz" in words and state != null and state.minutes == 5000 and state.count("besen") >= 1


## Nobody wants the name of their account in a file they pass on.
func test_a_report_does_not_name_the_account() -> bool:
	var words: String = Feedback.note("Fehler", "", {})
	var home: String = OS.get_environment("USERPROFILE") if OS.has_environment("USERPROFILE") else OS.get_environment("HOME")
	return home.get_file() == "" or not home in words and not ProjectSettings.globalize_path("user://") in words


func test_a_report_from_the_title_screen_has_no_game() -> bool:
	var path: String = _pack(null, null)
	var state: GameState = Feedback.unpack(path)
	_clean(path)
	return path != "" and state == null
