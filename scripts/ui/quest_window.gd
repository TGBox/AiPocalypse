class_name QuestWindow
extends GameWindow

## All missions the hero has heard of: how far they are, what is next and which one is followed.

signal tracked

const FILTERS: Dictionary = {"": "Alle", "active": "Offen", "done": "Erledigt", "failed": "Zu spät"}
const COLORS: Dictionary = {"active": UiKit.AMBER, "done": UiKit.GREEN_DIM, "failed": UiKit.RED}
const STATES: Dictionary = {"active": "Offen", "done": "Erledigt", "failed": "Zu spät. Das wird nichts mehr."}

var _state: GameState = null
var _filter: String = ""
var _selected: String = ""
var _entries: Dictionary = {}
var _tabs: HBoxContainer = UiKit.row(8)
var _list: VBoxContainer = null
var _detail: VBoxContainer = null
var _follow: Button = null


func _init(state: GameState) -> void:
	super(Language.t("Missionen"), Vector2(1200, 670))
	_state = state
	content.add_child(_tabs)
	var columns: HBoxContainer = UiKit.row(10)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_list = add_monitor(columns, 1.0)
	_list.add_theme_constant_override("separation", 6)
	_detail = add_monitor(columns, 1.5)
	var footer: HBoxContainer = UiKit.row(12)
	content.add_child(footer)
	footer.add_child(UiKit.wrapped(Language.t("Der Pfeil im Spiel zeigt immer zur verfolgten Mission. Doppelklick in der Liste geht auch."), 20, UiKit.PAPER))
	_follow = UiKit.button("", func() -> void: follow(_selected))
	_follow.custom_minimum_size.x = 260
	footer.add_child(_follow)
	_selected = state.tracked
	show_filter("")


## Missions in the given state, open ones first and the main one above all.
func missions(wanted: String = "") -> Array[String]:
	var out: Array[String] = []
	for group: String in STATES:
		if wanted != "" and wanted != group:
			continue
		if group == "active":
			out.append_array(_state.active_quests())
			continue
		for id: String in _state.quests:
			if _state.quest_state(id) == group:
				out.append(id)
	return out


func show_filter(wanted: String) -> void:
	_filter = wanted
	UiKit.clear(_tabs)
	for id: String in FILTERS:
		var tab: Button = UiKit.button("%s (%d)" % [Language.t(FILTERS[id]), missions(id).size()], show_filter.bind(id))
		tab.custom_minimum_size.x = 140
		UiKit.light_up(tab, id == wanted)
		_tabs.add_child(tab)
	var found: Array[String] = missions(wanted)
	if not _selected in found:
		_selected = found[0] if not found.is_empty() else ""
	_fill_list(found)
	select(_selected)


func select(id: String) -> void:
	_selected = id
	for key: String in _entries:
		(_entries[key] as Entry).refresh(_state, key == id)
	_show_mission(id)


func follow(id: String) -> void:
	if _state.quest_state(id) != "active":
		return
	_state.tracked = id
	tracked.emit()
	select(id)


# --- List ---------------------------------------------------------------------

func _fill_list(found: Array[String]) -> void:
	UiKit.clear(_list)
	_entries.clear()
	if found.is_empty():
		_list.add_child(UiKit.wrapped(Language.t("Noch nichts. Geduld, in Ulm geht immer etwas schief."), 22))
	for id: String in found:
		var entry: Entry = Entry.new(id)
		entry.pressed.connect(select.bind(id))
		entry.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
				follow(id))
		_entries[id] = entry
		_list.add_child(entry)
	var unknown: int = Content.load_file("quests").size() - _state.quests.keys().filter(func(id: String) -> bool: return not Jobs.is_job(id) and not Ancestry.is_quest(id)).size()
	if _filter == "" and unknown > 0:
		_list.add_child(UiKit.wrapped(Language.t("%d weitere hat dir noch niemand aufgehalst.") % unknown, 19, UiKit.GREEN_DIM))


# --- One mission --------------------------------------------------------------

func _show_mission(id: String) -> void:
	UiKit.clear(_detail)
	(_detail.get_parent() as ScrollContainer).scroll_vertical = 0
	var active: bool = _state.quest_state(id) == "active"
	_follow.text = Language.t("Wird verfolgt") if id == _state.tracked and active else Language.t("Diese Mission verfolgen")
	_follow.disabled = not active or id == _state.tracked
	if id == "":
		return
	var title: Label = UiKit.wrapped(str(Content.quest(id).get("title", id)), 30, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.head_font())
	_detail.add_child(title)
	_detail.add_child(_progress_row(id))
	var chapter: Dictionary = QuestGuide.chapter(_state, id)
	if not chapter.is_empty():
		_add_chapters(id, chapter)
	if not active:
		_add_steps(id, Language.t("So ist es gelaufen"))
		return
	_detail.add_child(UiKit.wrapped(_note(id), 22))
	var story: String = Meanwhile.latest_of(_state, id)
	if story != "":
		_detail.add_child(UiKit.wrapped(Language.t("Inzwischen: %s") % story, 21, UiKit.AMBER))
	_add_leads(id)
	var place: String = QuestGuide.place_of(_state, id)
	if place != "":
		_detail.add_child(UiKit.wrapped(Language.t("Weiter geht es hier: %s") % place, 21, UiKit.WATER))
	var whereabouts: String = QuestGuide.whereabouts(_state, id)
	if whereabouts != "":
		_detail.add_child(UiKit.wrapped(whereabouts, 21, UiKit.WATER))
	_add_steps(id, Language.t("Schritte"))


func _progress_row(id: String) -> HBoxContainer:
	var status: String = _state.quest_state(id)
	var line: HBoxContainer = UiKit.row(12)
	line.add_child(UiKit.label(Language.t(STATES[status]), 21, UiKit.GREEN if status == "done" else COLORS[status]))
	var progress: Vector2i = QuestGuide.progress(_state, id)
	var bar: Meter = Meter.create(Vector2(0, 14), progress.x, progress.y, COLORS[status])
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(bar)
	line.add_child(UiKit.label(Language.t("%d von %d Schritten") % [progress.x, progress.y], 21, UiKit.PAPER))
	return line


## The chapters of the main mission as a line of stations. Those to come stay secret.
func _add_chapters(id: String, chapter: Dictionary) -> void:
	var finished: bool = _state.quest_state(id) == "done"
	var path: ChapterPath = ChapterPath.new()
	path.current = chapter["number"]
	path.count = chapter["count"]
	path.finished = finished
	_detail.add_child(path)
	if not finished:
		_detail.add_child(UiKit.wrapped(Language.t("Kapitel %d von %d: %s") % [chapter["number"], chapter["count"], chapter["title"]], 23, UiKit.PAPER))
		_detail.add_child(UiKit.wrapped(str(chapter["text"]), 21))
	var past: Array = QuestGuide.chapters(_state, id).slice(0, chapter["count"] if finished else chapter["number"] - 1)
	for index: int in past.size():
		_detail.add_child(UiKit.wrapped(Language.t("Kapitel %d, geschafft: %s") % [index + 1, past[index]["title"]], 20, UiKit.GREEN_DIM.lightened(0.1)))
	_detail.add_child(UiKit.label("", 4))


## The notes of the main mission follow the papers. Whoever goes another way reads about that one.
func _note(id: String) -> String:
	if not QuestGuide.leads_over(_state, id):
		var way: String = QuestGuide.lead_of(_state, id)
		var known: Array[Dictionary] = QuestGuide.leads(_state, id)
		if not known.is_empty() and way != known[0]["id"]:
			return known.filter(func(entry: Dictionary) -> bool: return entry["id"] == way)[0]["text"]
	return _state.quest_note(id)


## Every known way to the goal. One click follows it, and the arrow turns with it.
func _add_leads(id: String) -> void:
	if QuestGuide.leads_over(_state, id):
		return
	_detail.add_child(UiKit.label("", 4))
	_detail.add_child(UiKit.headline(Language.t("Spuren, freie Wahl"), 21, UiKit.PAPER))
	var way: String = QuestGuide.lead_of(_state, id)
	for entry: Dictionary in QuestGuide.leads(_state, id):
		if entry["closed"]:
			_detail.add_child(UiKit.wrapped(Language.t("%s, verbaut: %s") % [entry["title"], entry["text"]], 19, UiKit.RED))
			continue
		var chosen: bool = entry["id"] == way
		_detail.add_child(UiKit.screen_button(("► " if chosen else "> ") + str(entry["title"]), _take_lead.bind(id, entry["id"]), UiKit.AMBER if chosen else UiKit.GREEN, 21))
		if not chosen:
			_detail.add_child(UiKit.wrapped(str(entry["text"]), 19, UiKit.GREEN_DIM.lightened(0.1)))
	_detail.add_child(UiKit.wrapped(Language.t("Wer sich umhört, findet weitere."), 19, UiKit.PAPER))


func _take_lead(id: String, lead: String) -> void:
	_state.lead = lead
	tracked.emit()
	select(id)


## What to do now stands on top, the past below.
func _add_steps(id: String, caption: String) -> void:
	_detail.add_child(UiKit.label("", 4))
	_detail.add_child(UiKit.headline(caption, 21, UiKit.PAPER))
	var known: Array[Dictionary] = QuestGuide.steps(_state, id)
	known.reverse()
	for step: Dictionary in known:
		var done: bool = step["done"]
		var line: HBoxContainer = UiKit.row(8)
		var mark: CheckMark = CheckMark.new()
		mark.done = done
		line.add_child(mark)
		line.add_child(UiKit.wrapped(step["text"], 21, UiKit.GREEN_DIM.lightened(0.1) if done else UiKit.PAPER))
		_detail.add_child(line)
		var inner: String = step["sub"]
		if not done and inner != "" and _state.quest_state(inner) == "active":
			var jump: Button = UiKit.screen_button(Language.t("> Dazu gehört: %s") % Content.quest(inner)["title"], _open.bind(inner), UiKit.AMBER, 20)
			_detail.add_child(jump)


## Opens another mission, even if the current filter hides it.
func _open(id: String) -> void:
	if not _entries.has(id):
		_selected = id
		show_filter("")
		return
	select(id)


## One mission in the list: title, gauge and a sign if it is the followed one.
class Entry:
	extends Button

	var id: String = ""

	var _title: Label = UiKit.label("", 23)
	var _note: Label = UiKit.label("", 18, UiKit.PAPER)
	var _gauge: Meter = Meter.create(Vector2(0, 10), 0, 1, UiKit.AMBER)

	func _init(quest: String) -> void:
		id = quest
		focus_mode = Control.FOCUS_NONE
		custom_minimum_size.y = 70
		pressed.connect(func() -> void: AudioManager.play("click"))
		var lines: VBoxContainer = UiKit.column(2)
		lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lines)
		_title.clip_text = true
		_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lines.add_child(_title)
		lines.add_child(_note)
		lines.add_child(_gauge)

	func refresh(state: GameState, selected: bool) -> void:
		var status: String = state.quest_state(id)
		var followed: bool = id == state.tracked and status == "active"
		var progress: Vector2i = QuestGuide.progress(state, id)
		_title.text = ("► " if followed else "") + str(Content.quest(id).get("title", id))
		_title.add_theme_color_override("font_color", COLORS[status])
		var words: PackedStringArray = []
		if id == GameState.MAIN_QUEST:
			words.append(Language.t("Hauptmission"))
		if followed:
			words.append(Language.t("wird verfolgt"))
		words.append(Language.t("%d von %d") % [progress.x, progress.y] if status == "active" else Language.t(FILTERS[status]).to_lower())
		_note.text = ", ".join(words)
		_gauge.set_value(progress.x, progress.y, COLORS[status])
		var frame: Color = UiKit.AMBER if selected else UiKit.GREEN_DIM.darkened(0.4)
		add_theme_stylebox_override("normal", UiKit.box(Color(0.08, 0.20, 0.10) if selected else Color(0.03, 0.10, 0.05), frame, 1, 6))
		for style: String in ["hover", "pressed"]:
			add_theme_stylebox_override(style, UiKit.box(Color(0.10, 0.25, 0.12), UiKit.AMBER, 1, 6))


## Stations of the main mission from left to right.
class ChapterPath:
	extends Control

	var current: int = 1
	var count: int = 1
	var finished: bool = false

	func _init() -> void:
		custom_minimum_size.y = 44

	func _draw() -> void:
		var middle: float = size.y / 2.0
		var gap: float = (size.x - 40.0) / maxi(1, count - 1)
		for index: int in count:
			var at: Vector2 = Vector2(20.0 + index * gap, middle)
			var done: bool = finished or index + 1 < current
			var here: bool = not finished and index + 1 == current
			if index + 1 < count:
				draw_line(at, at + Vector2(gap, 0), UiKit.GREEN_DIM if done else UiKit.METAL, 3.0)
			draw_circle(at, 17.0 if here else 14.0, UiKit.AMBER if here else UiKit.GREEN_DIM if done else UiKit.METAL)
			draw_circle(at, 14.0 if here else 11.0, UiKit.SCREEN)
			var color: Color = UiKit.AMBER if here else UiKit.GREEN if done else UiKit.METAL_LIGHT
			draw_string(UiKit.head_font(), at + Vector2(-14, 7), str(index + 1), HORIZONTAL_ALIGNMENT_CENTER, 28, 20, color)


## Box in front of a step, ticked when done.
class CheckMark:
	extends Control

	var done: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(20, 24)

	func _draw() -> void:
		draw_rect(Rect2(2, 5, 15, 15), UiKit.GREEN_DIM if done else UiKit.AMBER, false, 2.0)
		if done:
			draw_polyline(PackedVector2Array([Vector2(5, 12), Vector2(9, 16), Vector2(18, 3)]), UiKit.GREEN, 3.0)
