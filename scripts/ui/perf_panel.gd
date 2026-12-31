class_name PerfPanel
extends Control

## Small live display while the performance is recorded: frame rate, shares and the newest frames as bars.

const FRAMES: int = 150
const AREA: Vector2 = Vector2(312, 104)
const TALLEST: float = 50.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 10
	offset_right = offset_left + AREA.x
	offset_bottom = -InterfaceBar.BAR_HEIGHT - 8
	offset_top = offset_bottom - AREA.y


func _process(_delta: float) -> void:
	visible = str(PerfProbe.situation().get("lage", "")) != "Fenster offen" # It would cover the buttons of the menu.
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, AREA), Color(0.03, 0.04, 0.03, 0.86))
	draw_rect(Rect2(Vector2.ZERO, AREA), UiKit.METAL_LIGHT, false, 2.0)
	var font: Font = UiKit.body_font()
	if fmod(PerfLog.seconds, 1.0) < 0.6:
		draw_circle(Vector2(14, 14), 5.0, UiKit.RED)
	var time: int = int(PerfLog.seconds)
	var newest: Dictionary = PerfLog.last_second
	draw_string(font, Vector2(26, 20), KeyMap.fill(Language.t("Protokoll %d:%02d   {key:log} beendet")) % [floori(time / 60.0), time % 60], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UiKit.AMBER)
	if not newest.is_empty():
		draw_string(font, Vector2(10, 39), Language.t("%.0f Bilder/s, längstes %.0f ms") % [newest["fps"], newest["worst"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UiKit.GREEN)
		draw_string(font, Vector2(10, 56), Language.t("Logik %.1f  Zeichnen %.1f  Grafik %.1f") % [newest["logic"], newest["draw"], newest["render"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, UiKit.PAPER)
	var floor_line: float = AREA.y - 6.0
	for index: int in PerfLog.recent.size():
		var frame: float = PerfLog.recent[index]
		var color: Color = UiKit.RED if frame >= 40.0 else UiKit.AMBER if frame > 18.0 else UiKit.GREEN_DIM
		draw_rect(Rect2(6.0 + index * 2.0, floor_line, 2.0, -minf(frame, TALLEST) / TALLEST * 36.0).abs(), color)
