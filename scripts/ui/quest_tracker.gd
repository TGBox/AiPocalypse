class_name QuestTracker
extends Control

## Always shows the followed quest with its next step, and an arrow to where it happens.
## News about quests and the chronicle light up below for a moment.

signal opened
signal switched

const WIDTH: float = 400.0
const NEWS_TIME: float = 6.0
const NEWS_LINES: int = 3
const MARGIN: float = 34.0

## Cell to point at. Negative while there is nothing to point at.
var goal: Vector2i = Vector2i(-1, -1)
## The arrow follows this person if there is one.
var goal_unit: Unit = null

var _view: WorldView = null
var _pointed: bool = false
var _panel: PanelContainer = UiKit.panel(UiKit.box(Color(0.04, 0.05, 0.03, 0.86), UiKit.METAL_LIGHT, 2, 9))
var _chapter: Label = UiKit.label("", 19, UiKit.GREEN)
var _title: Label = UiKit.headline("", 23)
var _step: Label = UiKit.wrapped("", 21, UiKit.PAPER)
var _whereabouts: Label = UiKit.wrapped("", 18, UiKit.WATER)
var _leads: Label = UiKit.wrapped("", 18, UiKit.GREEN)
var _switch: Button = null
var _news: PanelContainer = UiKit.panel(UiKit.box(Color(0.30, 0.20, 0.05, 0.94), UiKit.AMBER, 2, 8))
var _news_text: Label = UiKit.wrapped("", 21, Color(1.0, 0.93, 0.75))
var _news_left: float = 0.0
var _time: float = 0.0


func _init(world_view: WorldView) -> void:
	_view = world_view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = UiKit.column(6)
	column.position = Vector2(12, 12)
	column.custom_minimum_size.x = WIDTH
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	column.add_child(_panel)
	column.add_child(_news)
	var lines: VBoxContainer = UiKit.column(2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(lines)
	var head: HBoxContainer = UiKit.row(8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	head.add_child(_title)
	_switch = UiKit.button("", func() -> void: switched.emit())
	KeyMap.watch(_switch, func() -> void:
		_switch.text = KeyMap.name_of("track")
		_switch.tooltip_text = KeyMap.fill(Language.t("Andere Mission verfolgen ({key:track})")))
	head.add_child(_switch)
	lines.add_child(_chapter)
	lines.add_child(head)
	lines.add_child(_step)
	lines.add_child(_whereabouts)
	lines.add_child(_leads)
	KeyMap.watch(_panel, func() -> void: _panel.tooltip_text = KeyMap.fill(Language.t("Alle Missionen ansehen ({key:quests})")))
	_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			opened.emit())
	_news.add_child(_news_text)
	_news.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_news.hide()


func refresh(state: GameState) -> void:
	var step: Dictionary = QuestGuide.next_step(state, state.tracked)
	_panel.visible = state.quest_state(state.tracked) == "active"
	var chapter: Dictionary = QuestGuide.chapter(state, state.tracked)
	_chapter.visible = not chapter.is_empty()
	_chapter.text = Language.t("Hauptmission, Kapitel %d von %d") % [chapter.get("number", 0), chapter.get("count", 0)]
	_title.text = str(chapter.get("title", Content.quest(state.tracked).get("title", "")))
	_step.text = str(step.get("text", state.quest_note(state.tracked)))
	_whereabouts.text = QuestGuide.whereabouts(state, state.tracked)
	_whereabouts.visible = _whereabouts.text != ""
	_leads.text = _other_leads(state)
	_leads.visible = _leads.text != ""
	_switch.visible = state.active_quests().size() > 1


## One line about the way that is followed and how many others there are.
func _other_leads(state: GameState) -> String:
	if QuestGuide.leads_over(state, state.tracked) or not state.flags.has("stollen_frei"):
		return ""
	var known: Array[Dictionary] = QuestGuide.leads(state, state.tracked).filter(func(entry: Dictionary) -> bool: return not entry["closed"])
	if known.size() < 2:
		return Language.t("Es gibt sicher noch andere Wege. Hör dich um.")
	var way: String = QuestGuide.lead_of(state, state.tracked)
	var name: String = known.filter(func(entry: Dictionary) -> bool: return entry["id"] == way)[0]["title"]
	return KeyMap.fill(Language.t("Spur: %s. Andere Spuren: %d ({key:quests})")) % [name, known.size() - 1]


## Several messages in a row are shown together.
func tell(text: String) -> void:
	var lines: PackedStringArray = (_news_text.text + "\n" + text).split("\n") if _news_left > 0.0 else PackedStringArray([text])
	_news_text.text = "\n".join(lines.slice(maxi(0, lines.size() - NEWS_LINES)))
	_news_left = NEWS_TIME
	_news.show()


func _process(delta: float) -> void:
	_time += delta
	if _news_left > 0.0:
		_news_left -= delta
		_news.modulate.a = clampf(_news_left, 0.0, 1.0)
		_news.visible = _news_left > 0.0
	var points: bool = goal.x >= 0 or goal_unit != null
	if points or _pointed:
		queue_redraw()
	_pointed = points


func _draw() -> void:
	if goal.x < 0 and goal_unit == null:
		return
	var world_position: Vector2 = HexGrid.to_pixel(Vector2(goal_unit.cell if goal_unit != null else goal))
	var at: Vector2 = _view.to_screen(world_position)
	var area: Rect2 = Rect2(Vector2.ZERO, _view.size).grow(-MARGIN)
	var beat: float = sin(_time * 4.5) * 5.0
	if area.has_point(at):
		_draw_arrow(at + Vector2(0, -98.0 + beat if goal_unit != null else -46.0 + beat), Vector2.DOWN)
		return
	var middle: Vector2 = area.get_center()
	var direction: Vector2 = (at - middle).normalized()
	var reach: Vector2 = area.size / 2.0 / Vector2(maxf(absf(direction.x), 0.001), maxf(absf(direction.y), 0.001))
	_draw_arrow(middle + direction * (minf(reach.x, reach.y) - 12.0 + beat), direction)


func _draw_arrow(tip: Vector2, direction: Vector2) -> void:
	var side: Vector2 = direction.orthogonal()
	var shape: PackedVector2Array = PackedVector2Array([tip + direction * 20.0, tip - direction * 15.0 + side * 19.0, tip - direction * 6.0, tip - direction * 15.0 - side * 19.0])
	draw_colored_polygon(shape, UiKit.AMBER)
	shape.append(shape[0])
	draw_polyline(shape, Color(0.10, 0.06, 0.02), 3.0)
