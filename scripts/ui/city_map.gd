class_name CityMap
extends Control

## Hand-drawn city plan. The marker walks to the chosen place and may be stopped on the way.

signal arrived(place: String)
signal interrupted(encounter: Dictionary)

const SPEED: float = 95.0

var _state: GameState = null
var _city: Dictionary = {}
var _position: Vector2 = Vector2.ZERO
var _target: String = ""
var _walked: float = 0.0
var _minutes: float = 0.0
var _trail: PackedVector2Array = PackedVector2Array()
var _info: Label = null
var _hover: String = ""
var _durations: Dictionary = {}
var _step: Dictionary = {}
var _goal: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(state: GameState, start: Vector2) -> void:
	_state = state
	_city = Content.load_file("city")
	_position = start
	_step = QuestGuide.next_step(state, state.tracked)
	if _step.get("at", {}).has("map"):
		_goal = QuestGuide.next_place(state, _step["at"]["map"])
	_rng.randomize()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var side: PanelContainer = UiKit.panel(UiKit.screen_box(16))
	side.position = Vector2(930, 40)
	side.size = Vector2(320, 640)
	add_child(side)
	var column: VBoxContainer = UiKit.column(8)
	side.add_child(column)
	column.add_child(UiKit.headline("Stadtplan Ulm", 32))
	_info = UiKit.wrapped("", 24)
	_info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_info)
	for id: Variant in _state.known_places:
		var place: String = str(id)
		var button: Button = UiKit.key_button(str(_city["places"][place]["name"]), "", func() -> void: go_to(place))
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
		column.add_child(button)


static func place_position(place: String) -> Vector2:
	var at: Array = Content.load_file("city")["places"][place]["at"]
	return Vector2(float(at[0]), float(at[1]))


func go_to(place: String) -> void:
	_target = place


func target() -> String:
	return _target


func marker() -> Vector2:
	return _position


## "3 Std." until the place is reached, or "hier" when standing on it.
func duration_text(place: String) -> String:
	var minutes: float = _position.distance_to(place_position(place)) * float(_city["minutes_per_pixel"]) * (1.0 - _state.bonus("travel") / 100.0)
	return "hier" if minutes < 5.0 else "%d Min." % roundi(minutes) if minutes < 60.0 else "%.1f Std." % (minutes / 60.0)


func _process(delta: float) -> void:
	for place: String in _durations:
		(_durations[place] as Label).text = duration_text(place)
	var text: String = "%s\nWasser: %s\n\n" % [_state.clock_text(), "fließt" if _state.flags.has("wasser_fliesst") else "%d Tage" % _state.water_days_left()]
	if _hover != "":
		text += "%s\n%s\n\nWeg: %s" % [_city["places"][_hover]["name"], _city["places"][_hover]["text"], duration_text(_hover)]
	elif _target != "":
		text += "Unterwegs nach: %s" % _city["places"][_target]["name"]
	else:
		text += "Klicke auf einen Ort, um hinzugehen. Jeder Weg kostet Stunden, man muss um so viele herumsteigen. Unterwegs bist du nie allein. Manche davon bewegen sich."
	if not _step.is_empty():
		text += "\n\nDein Ziel:\n%s" % _step["text"]
	_info.text = text
	if _target != "":
		_walk(delta)
	queue_redraw()


func _walk(delta: float) -> void:
	var goal: Vector2 = place_position(_target)
	var step: float = minf(SPEED * delta, _position.distance_to(goal))
	_position = _position.move_toward(goal, step)
	if _trail.is_empty() or _trail[_trail.size() - 1].distance_to(_position) > 9.0:
		_trail.append(_position)
	_minutes += step * float(_city["minutes_per_pixel"]) * (1.0 - _state.bonus("travel") / 100.0)
	if _minutes >= 1.0:
		_state.minutes += int(_minutes)
		_minutes -= floorf(_minutes)
	_walked += step
	if _walked >= float(_city["encounter_step"]):
		_walked = 0.0
		var encounter: Dictionary = roll_encounter()
		if not encounter.is_empty():
			set_process(false)
			interrupted.emit(encounter)
			return
	if _position.distance_to(goal) < 1.0:
		set_process(false)
		arrived.emit(_target)


## Survival skill and luck make trouble less likely.
func roll_encounter() -> Dictionary:
	var chance: int = 34 - floori(_state.skill("survival") / 6.0)
	if _rng.randi_range(1, 100) > maxi(8, chance):
		return {}
	var pool: Array[Dictionary] = []
	for raw: Variant in _city["encounters"]:
		var entry: Dictionary = raw as Dictionary
		if entry.get("once", false) and _state.flags.has("traf_" + str(entry["id"])):
			continue
		if _state.check_all(entry.get("if", [])):
			for i: int in int(entry["weight"]):
				pool.append(entry)
	return pool[_rng.randi_range(0, pool.size() - 1)] if not pool.is_empty() else {}


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover = ""
		for id: Variant in _state.known_places:
			if place_position(str(id)).distance_to(event.position) < 34.0:
				_hover = str(id)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _hover != "":
		AudioManager.play("click")
		go_to(_hover)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.13, 0.10, 0.07))
	var paper: Rect2 = Rect2(30, 30, 880, 660)
	draw_rect(paper, Color(0.55, 0.46, 0.31))
	for i: int in 90:
		var spot: Vector2 = paper.position + Vector2(Painter.noise(Vector2i(i, 31)) * 860, Painter.noise(Vector2i(i, 32)) * 640)
		draw_circle(spot, 4.0 + Painter.noise(Vector2i(i, 33)) * 26.0, Color(0.36, 0.26, 0.15, 0.07))
	var ink: Color = Color(0.24, 0.17, 0.10)
	var danube: PackedVector2Array = PackedVector2Array([Vector2(30, 610), Vector2(170, 575), Vector2(330, 545), Vector2(470, 540), Vector2(610, 520), Vector2(760, 440), Vector2(910, 380)])
	draw_polyline(danube, Color(0.30, 0.38, 0.38), 34.0)
	draw_polyline(danube, Color(0.24, 0.31, 0.32), 22.0)
	draw_polyline(PackedVector2Array([Vector2(30, 330), Vector2(150, 390), Vector2(290, 440), Vector2(400, 500), Vector2(450, 540)]), Color(0.30, 0.38, 0.38), 9.0)
	for i: int in 170:
		var block: Vector2 = Vector2(290 + Painter.noise(Vector2i(i, 41)) * 430, 180 + Painter.noise(Vector2i(i, 42)) * 310)
		if block.distance_to(Vector2(520, 320)) < 250.0 and block.y < 500.0 - (block.x - 460.0) * 0.18:
			var house: Vector2 = Vector2(8 + Painter.noise(Vector2i(i, 43)) * 17, 7 + Painter.noise(Vector2i(i, 44)) * 12)
			draw_rect(Rect2(block, house), Color(ink, 0.32), Painter.noise(Vector2i(i, 45)) > 0.4, -1.0 if Painter.noise(Vector2i(i, 45)) > 0.4 else 1.0)
	for street: PackedVector2Array in [
		PackedVector2Array([Vector2(395, 70), Vector2(430, 150), Vector2(500, 230), Vector2(520, 300), Vector2(640, 385)]),
		PackedVector2Array([Vector2(240, 270), Vector2(380, 290), Vector2(520, 300), Vector2(700, 290)]),
		PackedVector2Array([Vector2(520, 300), Vector2(480, 390), Vector2(455, 470)]),
	]:
		draw_polyline(street, Color(0.66, 0.57, 0.40), 7.0)
	draw_string(UiKit.body_font(), Vector2(640, 565), "Neu-Ulm (Ausland)", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(ink, 0.7))
	draw_string(UiKit.body_font(), Vector2(60, 650), "Donautal: Betreten nur einmal möglich", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(ink, 0.7))
	for i: int in _trail.size():
		draw_circle(_trail[i], 2.5, Color(0.62, 0.12, 0.08))
	for id: Variant in _state.known_places:
		var place: String = str(id)
		var at: Vector2 = place_position(place)
		var pulse: float = 24.0 + (4.0 if place == _hover else 0.0)
		draw_circle(at, pulse, Color(0.30, 0.75, 0.35, 0.28))
		draw_arc(at, pulse, 0, TAU, 28, Color(0.12, 0.42, 0.16), 3.0)
		_draw_landmark(place, at, ink)
		draw_string_outline(UiKit.head_font(), at + Vector2(-90, 46), str(_city["places"][place]["name"]), HORIZONTAL_ALIGNMENT_CENTER, 180, 21, 6, Color(0.60, 0.51, 0.35))
		draw_string(UiKit.head_font(), at + Vector2(-90, 46), str(_city["places"][place]["name"]), HORIZONTAL_ALIGNMENT_CENTER, 180, 21, ink)
	if _goal != "":
		_draw_goal(place_position(_goal))
	var beat: float = 7.0 + sin(Time.get_ticks_msec() / 160.0) * 2.0
	draw_circle(_position, beat, Color(0.80, 0.12, 0.06))
	draw_line(_position - Vector2(12, 0), _position + Vector2(12, 0), Color(0.80, 0.12, 0.06), 2.0)
	draw_line(_position - Vector2(0, 12), _position + Vector2(0, 12), Color(0.80, 0.12, 0.06), 2.0)


## Bobbing arrow above the place where the followed quest goes on.
func _draw_goal(at: Vector2) -> void:
	var tip: Vector2 = at + Vector2(0, -32.0 + sin(Time.get_ticks_msec() / 220.0) * 5.0)
	var shape: PackedVector2Array = PackedVector2Array([tip, tip + Vector2(-15, -24), tip + Vector2(0, -17), tip + Vector2(15, -24), tip])
	draw_colored_polygon(shape.slice(0, 4), Color(0.86, 0.36, 0.08))
	draw_polyline(shape, Color(0.20, 0.08, 0.02), 2.5)
	draw_arc(at, 30.0, 0, TAU, 28, Color(0.86, 0.36, 0.08), 3.0)


func _draw_landmark(place: String, at: Vector2, ink: Color) -> void:
	match place:
		"platz":
			SlideArt.minster(self, at.x - 6, at.y + 14, 0.13, ink, _state.flags.has("turm_fertig"))
		"burg":
			draw_rect(Rect2(at + Vector2(-16, -6), Vector2(32, 16)), ink)
			for i: int in 3:
				draw_rect(Rect2(at + Vector2(-16 + i * 12, -13), Vector2(8, 8)), ink)
		"rathaus":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-13, 12), at + Vector2(-13, -4), at + Vector2(0, -17), at + Vector2(13, -4), at + Vector2(13, 12)]), ink)
			draw_circle(at + Vector2(0, -1), 5, Color(0.85, 0.72, 0.40))
		"bahnhof":
			draw_rect(Rect2(at + Vector2(-17, -4), Vector2(34, 15)), ink)
			draw_circle(at + Vector2(0, -6), 9, ink)
			draw_circle(at + Vector2(0, -6), 6, Color(0.85, 0.72, 0.40))
			draw_line(at + Vector2(0, -6), at + Vector2(0, -11), ink, 2.0)
		"fischer":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-9, 13), at + Vector2(-5, -10), at + Vector2(4, -18), at + Vector2(11, -7), at + Vector2(9, 13)]), ink)
