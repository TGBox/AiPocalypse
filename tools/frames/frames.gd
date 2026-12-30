extends Node

## Measures how much work a frame is on every map, to compare versions of the game with each other.
## Needs a window, because nothing is drawn without one:
##
##   godot --path . --disable-vsync res://tools/frames/frames.tscn -- maps=platz,burg frames=120
##
## Per map: building it, what the scripts and the drawing cost per frame, draw calls, the slowest frame,
## and what turning the picture costs. "parts=1" adds the parts of the frames and of the turn, in milliseconds.

const COLUMNS: String = "%-18s %8s %8s %8s %8s %8s %8s %8s"

var _frame_start: int = 0
var _logic_end: int = 0
var _logic: PackedFloat32Array = PackedFloat32Array()
var _draw_time: PackedFloat32Array = PackedFloat32Array()
var _busy: bool = false


func _ready() -> void:
	SaveStore.folder = "user://messung_"
	process_priority = 1000
	get_tree().process_frame.connect(func() -> void: _frame_start = Time.get_ticks_usec())
	RenderingServer.frame_pre_draw.connect(func() -> void:
		if _busy:
			_draw_time.append((Time.get_ticks_usec() - _logic_end) / 1000.0))
	_run.call_deferred()


func _process(_delta: float) -> void:
	_logic_end = Time.get_ticks_usec()
	if _busy:
		_logic.append((_logic_end - _frame_start) / 1000.0)


func _argument(key: String, otherwise: String) -> String:
	for text: String in OS.get_cmdline_user_args():
		if text.begins_with(key + "="):
			return text.get_slice("=", 1)
	return otherwise


func _run() -> void:
	var main: Control = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(main)
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.flags["probe_nein"] = true
	GameManager.start(state)
	main.call("play")
	await get_tree().process_frame
	var world: World = main.get("_screen") as World
	var maps: Array = Array(_argument("maps", "").split(",", false))
	if maps.is_empty():
		maps = Array(DirAccess.get_files_at("res://data/maps")).filter(func(name: String) -> bool: return name.ends_with(".json")).map(func(name: String) -> String: return name.get_basename())
	var frames: int = int(_argument("frames", "120"))
	print(COLUMNS % ["Karte", "Aufbau", "Logik", "Zeichnen", "Summe", "95 %", "Aufrufe", "Drehen"])
	var sums: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 0, 0, 0, 0])
	for id: String in maps:
		var row: Array[float] = await _measure(world, id, frames)
		print(COLUMNS % ([id] + row.map(func(value: float) -> String: return "%.2f" % value)))
		for index: int in row.size():
			sums[index] += row[index] / maps.size()
	print(COLUMNS % (["Mittel"] + Array(sums).map(func(value: float) -> String: return "%.2f" % value)))
	PerfProbe.on = false
	get_tree().quit()


func _measure(world: World, id: String, frames: int) -> Array[float]:
	var started: int = Time.get_ticks_usec()
	world.enter_map(id, world.entry_cell(id, Content.map(id)["entries"].keys()[0]))
	var built: float = (Time.get_ticks_usec() - started) / 1000.0
	for index: int in 400: # Until the photographer has finished with everybody.
		await get_tree().process_frame
	_logic.clear()
	_draw_time.clear()
	PerfProbe.clear()
	PerfProbe.on = _argument("parts", "") != ""
	_busy = true
	for index: int in frames:
		await get_tree().process_frame
	_busy = false
	_tell_parts("je Bild", frames)
	var calls: float = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	var both: Array[float] = []
	for index: int in mini(_logic.size(), _draw_time.size()):
		both.append(_logic[index] + _draw_time[index])
	var logic: float = _mean(_logic)
	var drawing: float = _mean(_draw_time)
	both.sort()
	started = Time.get_ticks_usec()
	world.view.rotate_view(1)
	await RenderingServer.frame_pre_draw
	var turned: float = (Time.get_ticks_usec() - started) / 1000.0
	_tell_parts("Drehen", 1)
	return [built, logic, drawing, logic + drawing, both[int(both.size() * 0.95)], calls, turned]


func _tell_parts(title: String, share: int) -> void:
	if PerfProbe.on:
		print("    %s: %s" % [title, ", ".join(PerfProbe.spent.keys().map(func(part: String) -> String: return "%s %.2f (%.1f)" % [part, PerfProbe.spent[part] / 1000.0 / share, float(PerfProbe.calls[part]) / share]))])
	PerfProbe.clear()


func _mean(values: PackedFloat32Array) -> float:
	var sum: float = 0.0
	for value: float in values:
		sum += value
	return sum / maxf(1.0, values.size())
