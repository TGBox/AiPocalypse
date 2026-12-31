class_name Feedback
extends RefCounted

## Packs what a tester wants to say into one file: the note, a picture of the moment, the game as it
## stands and what the computer is. Nothing is sent anywhere. Whoever gets the file can drop it onto
## the window of the game and is in the same place.

const KINDS: Array[String] = ["Fehler", "Zu schwer", "Zu leicht", "Gefällt mir", "Idee"]
const NOTE: String = "notiz.txt"
const GAME: String = "spielstand.json"
const PICTURE: String = "bild.png"
const LINES: String = "meldungen.txt"

static var folder: String = "user://feedback"


## Writes the file and returns its path, or an empty text if that did not work.
## "situation" is what the performance log would write down, "lines" the last lines of the message monitor.
static func pack(kind: String, words: String, picture: Image, state: GameState, situation: Dictionary = {}, lines: String = "") -> String:
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return ""
	var stamp: String = Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")
	var path: String = "%s/feedback_%s_%s.zip" % [folder, version(), stamp]
	var zip: ZIPPacker = ZIPPacker.new()
	if zip.open(path) != OK:
		return ""
	var parts: Dictionary = {NOTE: note(kind, words, situation).to_utf8_buffer()}
	if picture != null:
		parts[PICTURE] = picture.save_png_to_buffer()
	if state != null:
		parts[GAME] = JSON.stringify(state.to_dict()).to_utf8_buffer()
	if lines != "":
		parts[LINES] = lines.to_utf8_buffer()
	var worked: bool = true
	for name: String in parts:
		worked = zip.start_file(name) == OK and zip.write_file(parts[name]) == OK and zip.close_file() == OK and worked
	return path if zip.close() == OK and worked else ""


static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version"))


## The page a person reads first. It names the machine but not whom it belongs to.
static func note(kind: String, words: String, situation: Dictionary) -> String:
	var out: PackedStringArray = [
		"A(I)Pocalypse %s, %s" % [version(), Time.get_datetime_string_from_system().replace("T", " ")],
		"Art: %s" % kind, "", words if words.strip_edges() != "" else "(ohne Worte)", "",
	]
	for key: String in situation:
		out.append("%s: %s" % [key, situation[key]])
	out.append_array([
		"system: %s %s" % [OS.get_name(), OS.get_version()],
		"prozessor: %s, %d Kerne" % [OS.get_processor_name(), OS.get_processor_count()],
		"grafik: %s, %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_method()],
		"fenster: %s" % DisplayServer.window_get_size(),
		"bilder_pro_sekunde: %d" % Engine.get_frames_per_second(),
		"sprache: %s" % Language.current, "",
	])
	return "\n".join(out)


## The game inside such a file, or null if there is none that this version understands.
static func unpack(path: String) -> GameState:
	var zip: ZIPReader = ZIPReader.new()
	if zip.open(path) != OK:
		return null
	var text: String = zip.read_file(GAME).get_string_from_utf8() if zip.file_exists(GAME) else ""
	zip.close()
	return SaveStore.parse(text)


## Shows the files in the file manager.
static func open_folder() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	OS.shell_open(ProjectSettings.globalize_path(folder))
