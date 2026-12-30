class_name FloatLayer
extends Control

## Words above heads: barks, damage numbers, life in fights, names of things and the hint at the mouse.

const LIFE: float = 3.6
const WORDS_WIDTH: float = 260.0

var view: WorldView = null
var hint: String = ""
var hint_color: Color = UiKit.AMBER

## Everyone whose life is shown above the head.
var wounded: Array[Unit] = []
## True while the player holds the key that names everything in sight.
var names: bool = false

var _texts: Array[Dictionary] = []
var _was_busy: bool = false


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
	var busy: bool = not _texts.is_empty() or not wounded.is_empty() or names or hint != ""
	if busy or _was_busy: # Once more after the last word, to wipe it away.
		queue_redraw()
	_was_busy = busy


func _draw_life(unit: Unit) -> void:
	var unit_view: UnitView = view.view_of(unit)
	if unit_view == null or not unit.alive():
		return
	var top: Vector2 = view.to_screen(unit_view.position + Vector2(0, -unit_view.click_area().size.y)) + Vector2(-23, -4)
	var share: float = clampf(float(unit.hp) / unit.max_hp, 0.0, 1.0)
	draw_rect(Rect2(top, Vector2(46, 7)), Color(0, 0, 0, 0.8))
	draw_rect(Rect2(top + Vector2(1, 1), Vector2(maxf(1.0, 44.0 * share), 5)), UiKit.RED if unit.side == Unit.Team.HOSTILE else UiKit.GREEN)


## Labels for all things and people in the picture. Lower ones move down if they would overlap.
func _draw_names(font: Font) -> void:
	var letters: int = TextSize.caption(19)
	var entries: Array[Dictionary] = []
	for object: Dictionary in view.map.objects:
		entries.append({"text": str(object.get("name", "")), "at": HexGrid.to_pixel(Vector2(HexMap.to_cell(object["at"]))) + Vector2(0, -14), "color": UiKit.AMBER})
	for unit: Unit in view.units():
		if not unit.is_hero:
			entries.append({"text": unit.name, "at": view.view_of(unit).position + Vector2(0, -24), "color": UiKit.PAPER if unit.alive() else Color(0.75, 0.45, 0.38)})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)
	var used: Array[Rect2] = []
	for entry: Dictionary in entries:
		var at: Vector2 = view.to_screen(entry["at"])
		if entry["text"] == "" or not Rect2(Vector2.ZERO, view.size).has_point(at):
			continue
		var width: float = font.get_string_size(entry["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x + 10.0
		var plate: Rect2 = Rect2(at - Vector2(width / 2.0, 11), Vector2(width, letters + 2))
		for other: Rect2 in used:
			if plate.intersects(other):
				plate.position.y = other.end.y + 1.0
		used.append(plate)
		draw_rect(plate, Color(0.03, 0.03, 0.02, 0.82))
		draw_string(font, plate.position + Vector2(5, letters - 3), entry["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, letters, entry["color"])


func _draw() -> void:
	var font: Font = UiKit.body_font()
	var letters: int = TextSize.text(21)
	var width: float = WORDS_WIDTH * TextSize.factor()
	for unit: Unit in wounded:
		_draw_life(unit)
	if names and view.map != null:
		_draw_names(font)
	var used: Array[Rect2] = []
	for entry: Dictionary in _texts:
		var unit_view: UnitView = view.view_of(entry["unit"])
		if unit_view == null:
			continue
		var top: Vector2 = view.to_screen(unit_view.position + Vector2(0, -50)) - Vector2(0, float(entry["rise"]))
		var words: Vector2 = font.get_multiline_string_size(str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, width, letters)
		var area: Rect2 = Rect2(top - Vector2(width / 2.0, words.y), Vector2(width, words.y))
		area.position.x = clampf(area.position.x, 4, view.size.x - width - 4.0)
		for other: Rect2 in used:
			if area.intersects(other):
				area.position.y = other.position.y - words.y
		used.append(area)
		var color: Color = entry["color"]
		color.a = clampf(float(entry["life"]), 0.0, 1.0)
		var at: Vector2 = area.position + Vector2(0, letters - 4)
		draw_multiline_string_outline(font, at, str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, width, letters, -1, 5, Color(0, 0, 0, color.a))
		draw_multiline_string(font, at, str(entry["text"]), HORIZONTAL_ALIGNMENT_CENTER, width, letters, -1, color)
	if hint != "":
		var mouse: Vector2 = get_local_mouse_position() + Vector2(20, 28)
		var hint_width: float = font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, letters).x
		mouse.x = minf(mouse.x, size.x - 10.0 - hint_width)
		draw_string_outline(font, mouse, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, 6, Color.BLACK)
		draw_string(font, mouse, hint, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, hint_color)
