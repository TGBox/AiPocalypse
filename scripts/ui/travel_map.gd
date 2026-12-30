class_name TravelMap
extends Control

## A plan on paper with a marker that walks to the chosen spot and may be stopped on the way.
## The places and encounters come from one data file per plan.

signal arrived(place: String)
signal interrupted(encounter: Dictionary)

const SPEED: float = 95.0
const PAPER: Rect2 = Rect2(30, 30, 880, 660)
## The table below the plan reaches this far to both sides on wide screens.
const TABLE: float = 2000.0
const INK: Color = Color(0.24, 0.17, 0.10)
const LABEL_WIDTH: float = 280.0
## Below the text about a place, the list of all places scrolls.
const INFO_HEIGHT: float = 330.0
const NIGHT_CHANCE: int = 8
const NOWHERE: Vector2 = Vector2(-1, -1)

var area: String = ""

var _state: GameState = null
var _plan: Dictionary = {}
var _position: Vector2 = Vector2.ZERO
var _target: String = ""
var _point: Vector2 = NOWHERE
var _walked: float = 0.0
var _minutes: float = 0.0
var _trail: PackedVector2Array = PackedVector2Array()
var _info: Label = null
var _list: VBoxContainer = UiKit.column(8)
var _hover: String = ""
var _durations: Dictionary = {}
var _step: Dictionary = {}
var _goal: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(state: GameState, plan_name: String, start: Vector2) -> void:
	_state = state
	area = plan_name
	_plan = Content.load_file(plan_name)
	_position = start
	_step = QuestGuide.next_step(state, state.tracked)
	_rng.randomize()
	UiKit.center(self, WideLayout.BASE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var side: PanelContainer = UiKit.panel(UiKit.screen_box(16))
	side.position = Vector2(930, 40)
	side.size = Vector2(320, 640)
	add_child(side)
	var column: VBoxContainer = UiKit.column(8)
	side.add_child(column)
	column.add_child(UiKit.headline(str(_plan["title"]), 32))
	_info = UiKit.wrapped("", 22)
	var words: ScrollContainer = UiKit.scroll(_info)
	words.custom_minimum_size.y = INFO_HEIGHT
	words.size_flags_vertical = Control.SIZE_FILL
	column.add_child(words)
	column.add_child(UiKit.scroll(_list))
	refresh_places()


## Rebuilds the list, for example after something new has come into sight.
func refresh_places() -> void:
	UiKit.clear(_list)
	_durations.clear()
	for place: String in places():
		var button: Button = UiKit.key_button(str(_plan["places"][place]["name"]), "", func() -> void: go_to(place))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.mouse_entered.connect(func() -> void: _hover = place)
		button.mouse_exited.connect(func() -> void: _hover = "")
		var note: Label = UiKit.label("", 19, UiKit.AMBER)
		note.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		note.offset_right = -8
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(note)
		_durations[place] = note
		_list.add_child(button)
	if _step.get("at", {}).has("map"):
		_goal = QuestGuide.next_place(_state, _step["at"]["map"], area)


func places() -> Array[String]:
	return QuestGuide.places_on(_state, area)


static func place_position(place: String) -> Vector2:
	var at: Array = Content.place(place)["at"]
	return Vector2(float(at[0]), float(at[1]))


func go_to(place: String) -> void:
	_target = place
	_point = place_position(place)


func target() -> String:
	return _target


func marker() -> Vector2:
	return _position


## "3 Std." until the place is reached, or "hier" when standing on it.
func duration_text(place: String) -> String:
	var minutes: float = _position.distance_to(place_position(place)) * _pace()
	return Language.t("hier") if minutes < 5.0 else Language.t("%d Min.") % roundi(minutes) if minutes < 60.0 else Language.t("%.1f Std.") % (minutes / 60.0)


func _pace() -> float:
	return float(_plan["minutes_per_pixel"]) * (1.0 - _state.bonus("travel") / 100.0)


func _process(delta: float) -> void:
	for place: String in _durations:
		(_durations[place] as Label).text = duration_text(place)
	var text: String = Language.t("%s, %s\nWasser: %s\n\n") % [_state.clock_text(), Atmosphere.describe(_state), Language.t("fließt") if _state.flags.has("wasser_fliesst") else Language.t("%d Tage") % _state.water_days_left()]
	if _hover != "":
		text += Language.t("%s\n%s\n\nWeg: %s") % [_plan["places"][_hover]["name"], _plan["places"][_hover]["text"], duration_text(_hover)]
	elif _target != "":
		text += Language.t("Unterwegs nach: %s") % _plan["places"][_target]["name"]
	else:
		text += "%s%s" % ["" if _step.is_empty() else Language.t("Dein Ziel:\n%s\n\n") % _step["text"], _plan["hint"]]
	_info.text = text
	if _point != NOWHERE:
		_walk(delta)
	queue_redraw()


func _walk(delta: float) -> void:
	var step: float = minf(SPEED * delta, _position.distance_to(_point))
	_position = _position.move_toward(_point, step)
	if _trail.is_empty() or _trail[_trail.size() - 1].distance_to(_position) > 9.0:
		_trail.append(_position)
	_minutes += step * _pace()
	if _minutes >= 1.0:
		_state.minutes += int(_minutes)
		_minutes -= floorf(_minutes)
	_moved()
	_walked += step
	if _walked >= float(_plan["encounter_step"]):
		_walked = 0.0
		var encounter: Dictionary = roll_encounter()
		if not encounter.is_empty():
			set_process(false)
			interrupted.emit(encounter)
			return
	if _position.distance_to(_point) < 1.0:
		_point = NOWHERE
		if _target != "":
			set_process(false)
			arrived.emit(_target)


## Called after every step on the plan.
func _moved() -> void:
	pass


## What the ground looks like here. Encounters may be bound to it.
func terrain() -> String:
	return ""


## Survival skill makes trouble less likely, darkness more likely.
func encounter_chance() -> int:
	var night: int = NIGHT_CHANCE if _state.is_night() else 0
	return maxi(8, int(_plan["encounter_chance"]) + night + int(Atmosphere.data(Atmosphere.weather(_state))["encounter"]) - floori(_state.skill("survival") / 6.0))


func roll_encounter() -> Dictionary:
	if _rng.randi_range(1, 100) > encounter_chance():
		return {}
	var pool: Array[Dictionary] = []
	for entry: Dictionary in possible_encounters():
		for i: int in int(entry["weight"]):
			pool.append(entry)
	return pool[_rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else {}


func possible_encounters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in _plan["encounters"]:
		if entry.get("once", false) and _state.flags.has("traf_" + str(entry["id"])):
			continue
		if entry.get("terrain", terrain()) == terrain() and _state.check_all(entry.get("if", [])):
			out.append(entry)
	return out


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover = ""
		for id: String in places():
			if place_position(id).distance_to(event.position) < 34.0:
				_hover = id
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _hover != "":
			AudioManager.play("click")
			go_to(_hover)
		elif PAPER.has_point(event.position):
			_click_land(event.position)


func _click_land(_at: Vector2) -> void:
	pass


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size).grow_individual(TABLE, 0, TABLE, 0), Color(0.13, 0.10, 0.07))
	draw_rect(PAPER, Color(0.55, 0.46, 0.31))
	for i: int in 90:
		var spot: Vector2 = PAPER.position + Vector2(Painter.noise(Vector2i(i, 31)) * 860, Painter.noise(Vector2i(i, 32)) * 640)
		draw_circle(spot, 4.0 + Painter.noise(Vector2i(i, 33)) * 26.0, Color(0.36, 0.26, 0.15, 0.07))
	_draw_land()
	draw_rect(PAPER, Color(0.05, 0.07, 0.20, 0.40 * (1.0 - Atmosphere.daylight(_state.minutes))))
	for i: int in _trail.size():
		draw_circle(_trail[i], 2.5, Color(0.62, 0.12, 0.08))
	for place: String in places():
		var at: Vector2 = place_position(place)
		var pulse: float = 24.0 + (4.0 if place == _hover else 0.0)
		draw_circle(at, pulse, Color(0.30, 0.75, 0.35, 0.28))
		draw_arc(at, pulse, 0, TAU, 28, Color(0.12, 0.42, 0.16), 3.0)
		_draw_landmark(place, at)
		draw_string_outline(UiKit.head_font(), at + Vector2(-LABEL_WIDTH / 2.0, 46), str(_plan["places"][place]["name"]), HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, 21, 6, Color(0.60, 0.51, 0.35))
		draw_string(UiKit.head_font(), at + Vector2(-LABEL_WIDTH / 2.0, 46), str(_plan["places"][place]["name"]), HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, 21, INK)
	if _goal != "":
		_draw_goal(place_position(_goal))
	if _point != NOWHERE and _target == "":
		draw_arc(_point, 7.0, 0, TAU, 16, Color(0.62, 0.12, 0.08), 2.0)
	var beat: float = 7.0 + sin(Time.get_ticks_msec() / 160.0) * 2.0
	draw_circle(_position, beat, Color(0.80, 0.12, 0.06))
	draw_line(_position - Vector2(12, 0), _position + Vector2(12, 0), Color(0.80, 0.12, 0.06), 2.0)
	draw_line(_position - Vector2(0, 12), _position + Vector2(0, 12), Color(0.80, 0.12, 0.06), 2.0)


func _draw_land() -> void:
	pass


func _draw_landmark(_place: String, _at: Vector2) -> void:
	pass


## Bobbing arrow above the place where the followed quest goes on.
func _draw_goal(at: Vector2) -> void:
	var tip: Vector2 = at + Vector2(0, -32.0 + sin(Time.get_ticks_msec() / 220.0) * 5.0)
	var shape: PackedVector2Array = PackedVector2Array([tip, tip + Vector2(-15, -24), tip + Vector2(0, -17), tip + Vector2(15, -24), tip])
	draw_colored_polygon(shape.slice(0, 4), Color(0.86, 0.36, 0.08))
	draw_polyline(shape, Color(0.20, 0.08, 0.02), 2.5)
	draw_arc(at, 30.0, 0, TAU, 28, Color(0.86, 0.36, 0.08), 3.0)
