class_name FloatLayer
extends Control

## Words above heads: barks, damage numbers and the hint at the mouse.

const LIFE: float = 3.6

var view: WorldView = null
var hint: String = ""
var hint_color: Color = UiKit.AMBER

var _texts: Array[Dictionary] = []


func _init(world_view: WorldView) -> void:
	view = world_view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func add(unit: Unit, text: String, color: Color = Color(0.95, 0.90, 0.72), life: float = LIFE) -> void:
	for entry: Dictionary in _texts:
		if entry["unit"] == unit and str(entry["text"]) == text:
			return
	_texts.append({"unit": unit, "text": text, "color": color, "life": life, "rise": 0.0})


func clear() -> void:
	_texts.clear()


func _process(delta: float) -> void:
	for entry: Dictionary in _texts:
		entry["life"] = float(entry["life"]) - delta
		entry["rise"] = float(entry["rise"]) + delta * 9.0
	_texts = _texts.filter(func(entry: Dictionary) -> bool: return float(entry["life"]) > 0.0)
	queue_redraw()


func _draw() -> void:
	var font: Font = UiKit.body_font()
	var used: Array[Rect2] = []
	for entry: Dictionary in _texts:
		var unit_view: UnitView = view.view_of(entry["unit"])
		if unit_view == null:
			continue
		var top: Vector2 = view.to_screen(unit_view.position + Vector2(0, -50)) - Vector2(0, float(entry["rise"]))
		var size: Vector2 = font.get_multiline_string_size(str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, 260, 21)
		var area: Rect2 = Rect2(top - Vector2(130, size.y), Vector2(260, size.y))
		area.position.x = clampf(area.position.x, 4, 1016)
		for other: Rect2 in used:
			if area.intersects(other):
				area.position.y = other.position.y - size.y
		used.append(area)
		var color: Color = entry["color"]
		color.a = clampf(float(entry["life"]), 0.0, 1.0)
		var at: Vector2 = area.position + Vector2(0, 17)
		draw_multiline_string_outline(font, at, str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, 260, 21, -1, 5, Color(0, 0, 0, color.a))
		draw_multiline_string(font, at, str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, 260, 21, -1, color)
	if hint != "":
		var mouse: Vector2 = get_local_mouse_position() + Vector2(20, 28)
		var width: float = font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		mouse.x = minf(mouse.x, 1270 - width)
		draw_string_outline(font, mouse, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 6, Color.BLACK)
		draw_string(font, mouse, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, hint_color)
