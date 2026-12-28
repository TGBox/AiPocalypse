extends Node

## Recording of the performance, switched with F9 or in the menu. Writes a folder with four files:
## one line per second, one line per stutter, one line per event, and a report in plain words.

signal changed

const FOLDER: String = "user://protokolle"
## A frame that takes this long can be felt.
const STUTTER: float = 40.0
const FLUSH_TIME: float = 5.0
const REPORT_TIME: float = 30.0
const WORST_KEPT: int = 10
const PARTS: Dictionary = {
	"path": "Wege suchen", "decide": "Gegner überlegen", "refresh": "Anzeigen auffrischen", "hover": "Maus und Ziel",
	"idle": "Leute beschäftigen", "reveal": "Wände durchsichtig machen", "map": "Karte aufbauen", "turn": "Karte drehen",
	"figures": "Figuren zeichnen", "studio": "Figuren fotografieren", "props": "Häuser und Dinge zeichnen", "ground": "Boden zeichnen", "save": "Speichern", "weather": "Wetter",
}
const SECOND_COLUMNS: Array[String] = [
	"zeit_s", "bilder_pro_s", "bild_ms_mittel", "bild_ms_95", "bild_ms_max", "ruckler", "logik_ms", "zeichnen_ms", "grafik_ms", "gpu_ms", "warten_ms",
	"ort", "lage", "figuren", "gegner", "spielzeit", "wetter", "drehung", "waende_flach", "breite", "hoehe",
	"zeichenaufrufe", "knoten", "verwaiste_knoten", "speicher_mb", "grafikspeicher_mb",
]
const EVENT_COLUMNS: Array[String] = ["zeit_s", "art", "text", "ort", "spielzeit", "stufe", "leben", "erfahrung", "feld_x", "feld_y"]

var folder: String = ""
var seconds: float = 0.0
## Newest frame times for the graph on the screen.
var recent: PackedFloat32Array = PackedFloat32Array()
var last_second: Dictionary = {}

var _files: Dictionary = {}
var _all: FrameStats = null
var _second: FrameStats = null
var _by_place: Dictionary = {}
var _by_mode: Dictionary = {}
var _part_sums: Dictionary = {}
var _second_parts: Dictionary = {}
var _phase_sums: Dictionary = {}
var _second_phases: Dictionary = {}
var _stutters: int = 0
var _second_stutters: int = 0
var _worst: Array[Dictionary] = []
var _last_frame: int = 0
var _frame_start: int = 0
var _logic_end: int = 0
var _draw_start: int = 0
var _phases: Dictionary = {"logic": 0.0, "draw": 0.0, "render": 0.0}
var _second_time: float = 0.0
var _since_flush: float = 0.0
var _since_report: float = 0.0
var _overlay: CanvasLayer = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	set_process(false)


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F9:
		get_viewport().set_input_as_handled()
		toggle()


func _exit_tree() -> void:
	stop()


func recording() -> bool:
	return PerfProbe.on


func toggle() -> void:
	if recording():
		stop()
	else:
		start()


func start() -> void:
	if recording():
		return
	folder = "%s/%s" % [FOLDER, Time.get_datetime_string_from_system().replace("T", "_").replace(":", "-")]
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		return
	_files.clear()
	for name: String in ["sekunden", "ruckler", "ereignisse"]:
		_files[name] = FileAccess.open("%s/%s.csv" % [folder, name], FileAccess.WRITE)
		if _files[name] == null:
			return
		(_files[name] as FileAccess).store_8(0xEF) # Tells spreadsheets that umlauts follow.
		(_files[name] as FileAccess).store_8(0xBB)
		(_files[name] as FileAccess).store_8(0xBF)
	_reset()
	var part_columns: Array = PARTS.values().map(func(title: String) -> String: return title + " ms")
	_write("sekunden", SECOND_COLUMNS + part_columns)
	_write("ruckler", ["zeit_s", "bild_ms", "logik_ms", "zeichnen_ms", "grafik_ms", "ort", "lage", "figuren", "hauptursache", "ereignis"] + part_columns)
	_write("ereignisse", EVENT_COLUMNS)
	RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), true)
	get_tree().process_frame.connect(_on_frame_start)
	RenderingServer.frame_pre_draw.connect(_on_draw_start)
	RenderingServer.frame_post_draw.connect(_on_draw_end)
	PerfProbe.clear()
	PerfProbe.on = true
	PerfProbe.mark("Protokoll", "Aufzeichnung gestartet")
	_last_frame = Time.get_ticks_usec()
	set_process(true)
	_overlay = CanvasLayer.new()
	_overlay.layer = 50
	_overlay.add_child(PerfPanel.new())
	add_child(_overlay)
	changed.emit()


func stop() -> void:
	if not recording():
		return
	PerfProbe.mark("Protokoll", "Aufzeichnung beendet")
	_write_events()
	if _second.count > 0:
		_close_second()
	_write_report()
	PerfProbe.on = false
	PerfProbe.clear()
	set_process(false)
	for file: FileAccess in _files.values():
		file.close()
	_files.clear()
	get_tree().process_frame.disconnect(_on_frame_start)
	RenderingServer.frame_pre_draw.disconnect(_on_draw_start)
	RenderingServer.frame_post_draw.disconnect(_on_draw_end)
	RenderingServer.viewport_set_measure_render_time(get_tree().root.get_viewport_rid(), false)
	_overlay.queue_free()
	changed.emit()


## Shows the newest recording, or all of them, in the file manager.
func open_folder() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	OS.shell_open(ProjectSettings.globalize_path(folder if folder != "" else FOLDER))


func _reset() -> void:
	seconds = 0.0
	recent.clear()
	last_second.clear()
	_all = FrameStats.new()
	_second = FrameStats.new()
	for sums: Dictionary in [_by_place, _by_mode, _part_sums, _second_parts, _phase_sums, _second_phases]:
		sums.clear()
	_worst.clear()
	_stutters = 0
	_second_stutters = 0
	_second_time = 0.0
	_since_flush = 0.0
	_since_report = 0.0
	_frame_start = 0


# --- Every frame --------------------------------------------------------------

func _on_frame_start() -> void:
	_frame_start = Time.get_ticks_usec()


func _on_draw_start() -> void:
	_draw_start = Time.get_ticks_usec()
	if _logic_end > 0:
		_phases["draw"] = (_draw_start - _logic_end) / 1000.0


func _on_draw_end() -> void:
	_phases["render"] = (Time.get_ticks_usec() - _draw_start) / 1000.0


## Runs after all other nodes. What was measured since the last call belongs to one frame.
func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_usec()
	var frame: float = (now - _last_frame) / 1000.0
	_last_frame = now
	_phases["logic"] = (now - _frame_start) / 1000.0 if _frame_start > 0 else 0.0
	_logic_end = now
	seconds += frame / 1000.0
	_second_time += frame / 1000.0
	_all.add(frame)
	_second.add(frame)
	recent.append(frame)
	if recent.size() > PerfPanel.FRAMES:
		recent.remove_at(0)
	var situation: Dictionary = PerfProbe.situation()
	_stats(_by_place, str(situation.get("ort", "Menü"))).add(frame)
	_stats(_by_mode, str(situation.get("lage", "Menü"))).add(frame)
	for part: String in PerfProbe.spent:
		var cost: float = PerfProbe.spent[part] / 1000.0
		_part_sums[part] = float(_part_sums.get(part, 0.0)) + cost
		_second_parts[part] = float(_second_parts.get(part, 0.0)) + cost
	for phase: String in _phases:
		_phase_sums[phase] = float(_phase_sums.get(phase, 0.0)) + _phases[phase]
		_second_phases[phase] = float(_second_phases.get(phase, 0.0)) + _phases[phase]
	if frame >= STUTTER:
		_note_stutter(frame, situation)
	_write_events()
	PerfProbe.clear()
	if _second_time >= 1.0:
		_close_second()
	# Writing the files is no part of the game.
	_last_frame += Time.get_ticks_usec() - now


func _stats(from: Dictionary, key: String) -> FrameStats:
	if not from.has(key):
		from[key] = FrameStats.new()
	return from[key]


func _note_stutter(frame: float, situation: Dictionary) -> void:
	_stutters += 1
	_second_stutters += 1
	var cause: String = ""
	var most: float = 0.0
	for part: String in PerfProbe.spent:
		if PerfProbe.spent[part] / 1000.0 > most:
			most = PerfProbe.spent[part] / 1000.0
			cause = PARTS.get(part, part)
	if most < frame * 0.25:
		cause = {"logic": "sonstige Logik", "draw": "sonstiges Zeichnen", "render": "Grafik"}[_slowest_phase()] if _phases[_slowest_phase()] > frame * 0.25 else "außerhalb des Spiels"
	var happened: String = ", ".join(PerfProbe.events.map(func(event: Dictionary) -> String: return "%s: %s" % [event["kind"], event["text"]]))
	var place: String = situation.get("ort", "Menü")
	_write("ruckler", [seconds, frame, _phases["logic"], _phases["draw"], _phases["render"], place, situation.get("lage", "Menü"), situation.get("figuren", 0), cause, happened] + _part_values(PerfProbe.spent, 1000.0))
	_worst.append({"ms": frame, "at": seconds, "place": place, "cause": cause, "event": happened})
	_worst.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["ms"] > b["ms"])
	if _worst.size() > WORST_KEPT:
		_worst.pop_back()


func _slowest_phase() -> String:
	var best: String = "logic"
	for phase: String in _phases:
		if _phases[phase] > _phases[best]:
			best = phase
	return best


func _part_values(from: Dictionary, divisor: float) -> Array:
	return PARTS.keys().map(func(part: String) -> float: return float(from.get(part, 0.0)) / divisor)


# --- Files --------------------------------------------------------------------

func _close_second() -> void:
	var frames: float = _second.count
	var situation: Dictionary = PerfProbe.situation()
	var logic: float = float(_second_phases.get("logic", 0.0)) / frames
	var draw: float = float(_second_phases.get("draw", 0.0)) / frames
	var render: float = float(_second_phases.get("render", 0.0)) / frames
	var root: RID = get_tree().root.get_viewport_rid()
	var picture: Vector2i = get_window().size
	last_second = {"fps": _second.fps(), "average": _second.average(), "worst": _second.worst, "logic": logic, "draw": draw, "render": render}
	_write("sekunden", [
		seconds, _second.fps(), _second.average(), _second.percentile(0.95), _second.worst, _second_stutters, logic, draw, render,
		RenderingServer.viewport_get_measured_render_time_gpu(root), maxf(0.0, _second.average() - logic - draw - render),
		situation.get("ort", "Menü"), situation.get("lage", "Menü"), situation.get("figuren", 0), situation.get("gegner", 0),
		situation.get("spielzeit", ""), situation.get("wetter", ""), situation.get("drehung", 0), situation.get("waende_flach", 0), picture.x, picture.y,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
	] + _part_values(_second_parts, frames))
	_since_flush += _second_time
	_since_report += _second_time
	_second = FrameStats.new()
	_second_time = 0.0
	_second_stutters = 0
	_second_parts.clear()
	_second_phases.clear()
	if _since_flush >= FLUSH_TIME:
		_since_flush = 0.0
		for file: FileAccess in _files.values():
			file.flush()
	if _since_report >= REPORT_TIME:
		_since_report = 0.0
		_write_report()


func _write_events() -> void:
	if PerfProbe.events.is_empty():
		return
	var now: Dictionary = PerfProbe.situation()
	for event: Dictionary in PerfProbe.events:
		_write("ereignisse", [seconds, event["kind"], event["text"], now.get("ort", "Menü"), now.get("spielzeit", ""), now.get("stufe", 0), now.get("leben", 0), now.get("erfahrung", 0), now.get("feld_x", 0), now.get("feld_y", 0)])


## Semicolons and decimal commas, so that a German spreadsheet opens the file with a double click.
func _write(name: String, values: Array) -> void:
	(_files[name] as FileAccess).store_line(";".join(values.map(cell_text)))


static func cell_text(value: Variant) -> String:
	if value is float:
		return ("%.2f" % value).replace(".", ",")
	return str(value).replace(";", ",").replace("\n", " ").replace("\r", "")


# --- Report -------------------------------------------------------------------

func _write_report() -> void:
	var file: FileAccess = FileAccess.open("%s/bericht.txt" % folder, FileAccess.WRITE)
	if file != null:
		file.store_string("\r\n".join(report()) + "\r\n")


func report() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	out.append("A(I)POCALYPSE, LEISTUNGSPROTOKOLL")
	out.append("")
	out.append("Version %s, Godot %s, %s" % [ProjectSettings.get_setting("application/config/version", "?"), Engine.get_version_info()["string"], OS.get_name()])
	out.append("Prozessor: %s (%d Kerne)" % [OS.get_processor_name(), OS.get_processor_count()])
	out.append("Grafikkarte: %s" % RenderingServer.get_video_adapter_name())
	out.append("Fenster: %d x %d, Bildschirm mit %.0f Hz, V-Sync %s" % [get_window().size.x, get_window().size.y, DisplayServer.screen_get_refresh_rate(), "an" if DisplayServer.window_get_vsync_mode() != DisplayServer.VSYNC_DISABLED else "aus"])
	out.append("")
	out.append("GESAMT")
	out.append("%.0f Sekunden, %d Bilder, im Schnitt %.1f Bilder pro Sekunde" % [seconds, _all.count, _all.fps()])
	out.append("Ein Bild dauert im Schnitt %.1f ms, 95 von 100 bleiben unter %.1f ms, 99 unter %.1f ms, das längste %.1f ms" % [_all.average(), _all.percentile(0.95), _all.percentile(0.99), _all.worst])
	out.append("Ruckler ab %.0f ms: %d" % [STUTTER, _stutters])
	out.append("Einschätzung: %s" % verdict(_all.average(), _phase_average("logic"), _phase_average("draw"), _phase_average("render"), _stutters))
	out.append("")
	out.append("WOHIN DIE ZEIT GEHT (ms pro Bild)")
	out.append("Logik %.2f, Zeichnen vorbereiten %.2f, Grafik %.2f" % [_phase_average("logic"), _phase_average("draw"), _phase_average("render")])
	var parts: Array = _part_sums.keys()
	parts.sort_custom(func(a: String, b: String) -> bool: return _part_sums[a] > _part_sums[b])
	for part: String in parts:
		out.append("  %-28s %7.3f" % [PARTS.get(part, part), float(_part_sums[part]) / maxi(1, _all.count)])
	for table: Array in [["NACH ORT", _by_place], ["NACH LAGE", _by_mode]]:
		out.append("")
		out.append("%s (Bilder pro Sekunde, 95 %% unter ms, längstes Bild ms, Sekunden)" % table[0])
		var stats: Dictionary = table[1]
		var names: Array = stats.keys()
		names.sort_custom(func(a: String, b: String) -> bool: return stats[a].percentile(0.95) > stats[b].percentile(0.95))
		for name: String in names:
			var entry: FrameStats = stats[name]
			out.append("  %-36s %6.1f %7.1f %7.1f %7.0f" % [name, entry.fps(), entry.percentile(0.95), entry.worst, entry.total / 1000.0])
	out.append("")
	out.append("DIE SCHLIMMSTEN RUCKLER")
	for stutter: Dictionary in _worst:
		out.append("  bei %.1f s: %.0f ms in %s, Ursache: %s%s" % [stutter["at"], stutter["ms"], stutter["place"], stutter["cause"], "" if stutter["event"] == "" else " (%s)" % stutter["event"]])
	if _worst.is_empty():
		out.append("  Keine.")
	return out


func _phase_average(phase: String) -> float:
	return float(_phase_sums.get(phase, 0.0)) / maxi(1, _all.count)


## One plain sentence about what holds the game up.
static func verdict(frame: float, logic: float, draw: float, render: float, stutters: int) -> String:
	var work: float = logic + draw + render
	var end: String = " Einzelne Ruckler stehen in ruckler.csv." if stutters > 0 else ""
	if frame <= 17.5:
		return "Läuft flüssig. Die Rechenarbeit braucht %.0f %% der Zeit eines Bildes." % (100.0 * work / maxf(frame, 0.001)) + end
	if work < frame * 0.5:
		return "Zu langsam, aber das Spiel rechnet kaum. Dann bremst die Grafikkarte, V-Sync oder ein anderes Programm." + end
	if render >= maxf(logic, draw):
		return "Die Grafik bremst am meisten." + end
	return ("Die Logik bremst am meisten." if logic >= draw else "Das Vorbereiten der Zeichnungen bremst am meisten.") + end
