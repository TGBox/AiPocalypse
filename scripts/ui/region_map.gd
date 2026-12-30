class_name RegionMap
extends TravelMap

## The country around Ulm. Unknown squares are black until somebody has been close to them.

const SQUARE: int = 44
const GRID: Vector2i = Vector2i(20, 15)


func _init(state: GameState, start: Vector2) -> void:
	super(state, "region", start)
	_moved()


static func square_at(at: Vector2) -> Vector2i:
	return Vector2i((at - PAPER.position) / SQUARE)


## Lifts the fog around the marker. Hidden places nearby become known.
func _moved() -> void:
	var here: Vector2i = square_at(_position)
	if _state.explored.has(_key(here)):
		return
	_state.explored[_key(here)] = true
	for place: String in _plan["places"]:
		var offset: Vector2i = (square_at(place_position(place)) - here).abs()
		if maxi(offset.x, offset.y) <= 1 and not place in places():
			_state.apply("place:" + place)
			AudioManager.play("level")
			refresh_places()


static func _key(square: Vector2i) -> String:
	return "%d,%d" % [square.x, square.y]


## 0 unknown, 1 seen from the next square, 2 visited.
func knowledge(square: Vector2i) -> int:
	if _state.explored.has(_key(square)):
		return 2
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			if _state.explored.has(_key(square + Vector2i(x, y))):
				return 1
	return 0


func terrain() -> String:
	for wood: Array in _plan["woods"]:
		if _position.distance_to(Vector2(float(wood[0]), float(wood[1]))) < float(wood[2]):
			return "wald"
	return "strasse"


func _click_land(at: Vector2) -> void:
	_target = ""
	_point = at


func _draw_land() -> void:
	draw_rect(PAPER, Color(0.47, 0.42, 0.24, 0.55))
	for i: int in 120:
		var hill: Vector2 = Vector2(40 + Painter.noise(Vector2i(i, 51)) * 560, 45 + Painter.noise(Vector2i(i, 52)) * 330)
		if hill.y < 390.0 - hill.x * 0.42:
			draw_arc(hill, 9.0 + Painter.noise(Vector2i(i, 53)) * 14.0, PI * 1.1, PI * 1.9, 9, Color(INK, 0.4), 1.5)
	for wood: Array in _plan["woods"]:
		var middle: Vector2 = Vector2(float(wood[0]), float(wood[1]))
		for i: int in int(float(wood[2]) * 0.9):
			var salt: Vector2i = Vector2i(i, int(wood[0]))
			var tree: Vector2 = middle + Vector2.from_angle(Painter.noise(salt, 1) * TAU) * sqrt(Painter.noise(salt, 2)) * float(wood[2])
			if PAPER.grow(-8).has_point(tree):
				draw_colored_polygon(PackedVector2Array([tree + Vector2(-5, 4), tree + Vector2(0, -9), tree + Vector2(5, 4)]), Color(0.17, 0.25, 0.13, 0.75))
	for river: Dictionary in _plan["rivers"]:
		var course: PackedVector2Array = _line(river["points"])
		draw_polyline(course, Color(0.24, 0.31, 0.32), float(river["width"]) + 3.0)
		draw_polyline(course, Color(0.30, 0.40, 0.41), float(river["width"]))
	for road: Array in _plan["roads"]:
		draw_polyline(_line(road), Color(0.68, 0.59, 0.41), 5.0)
		draw_dashed_line(_line(road)[0], _line(road)[1], Color(INK, 0.3), 1.0, 8.0)
	for note: Array in _plan["notes"]:
		draw_string(UiKit.body_font(), Vector2(float(note[0]), float(note[1])), str(note[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(INK, 0.8))
	for y: int in GRID.y:
		for x: int in GRID.x:
			var square: Rect2 = Rect2(PAPER.position + Vector2(x, y) * SQUARE, Vector2.ONE * SQUARE)
			match knowledge(Vector2i(x, y)):
				0:
					draw_rect(square, Color(0.05, 0.045, 0.035))
				1:
					draw_rect(square, Color(0.05, 0.04, 0.03, 0.45))
			draw_rect(square, Color(0.12, 0.09, 0.05, 0.45), false, 1.0)


func _line(points: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for point: Array in points:
		out.append(Vector2(float(point[0]), float(point[1])))
	return out


func _draw_landmark(place: String, at: Vector2) -> void:
	match place:
		"ulm":
			SlideArt.minster(self, at.x - 6, at.y + 14, 0.13, INK, _state.flags.has("turm_fertig"))
		"neu_ulm":
			draw_line(at + Vector2(-15, 12), at + Vector2(-15, -14), INK, 3.0)
			for i: int in 5:
				draw_line(at + Vector2(-13 + i * 6, -8 + i), at + Vector2(-9 + i * 6, -7 + i), Color(0.85, 0.12, 0.08) if i % 2 == 0 else Color(0.90, 0.88, 0.80), 5.0)
		"blautal":
			draw_circle(at, 13.0, Color(0.10, 0.36, 0.52))
			draw_circle(at, 8.0, Color(0.05, 0.22, 0.40))
			draw_arc(at, 13.0, 0, TAU, 20, INK, 2.0)
		"donautal":
			for i: int in 3:
				var tall: float = 10.0 + i * 5.0
				draw_rect(Rect2(at + Vector2(-15 + i * 10, 12 - tall), Vector2(8, tall)), INK)
			draw_line(at + Vector2(9, -3), at + Vector2(9, -16), INK, 2.0)
		"wiblingen":
			for x: float in [-11.0, 7.0]:
				draw_rect(Rect2(at + Vector2(x, -10), Vector2(5, 22)), INK)
				draw_circle(at + Vector2(x + 2.5, -11), 4.0, INK)
			draw_rect(Rect2(at + Vector2(-7, -2), Vector2(15, 14)), Color(INK, 0.8))
		"sender":
			draw_line(at + Vector2(-7, 12), at + Vector2(0, -20), INK, 2.0)
			draw_line(at + Vector2(7, 12), at + Vector2(0, -20), INK, 2.0)
			for i: int in 3:
				draw_line(at + Vector2(-5 + i * 1.6, 4 - i * 8), at + Vector2(5 - i * 1.6, 4 - i * 8), INK, 1.5)
				draw_arc(at + Vector2(0, -20), 6.0 + i * 5.0, -PI * 0.35, PI * 0.1, 6, Color(INK, 0.7), 1.5)
		"klinik":
			draw_rect(Rect2(at + Vector2(-13, -12), Vector2(26, 24)), Color(INK, 0.85))
			draw_rect(Rect2(at + Vector2(-2, -8), Vector2(4, 14)), Color(0.85, 0.8, 0.66))
			draw_rect(Rect2(at + Vector2(-7, -3), Vector2(14, 4)), Color(0.85, 0.8, 0.66))
		"tiergarten":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-16, 8), at + Vector2(-4, -6), at + Vector2(6, -3), at + Vector2(16, 6), at + Vector2(4, 11)]), INK)
			for i: int in 4:
				draw_line(at + Vector2(-14 + i * 9, -12), at + Vector2(-14 + i * 9, 13), Color(INK, 0.6), 1.5)
		"altheim":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-16, 12), at + Vector2(-16, 0), at + Vector2(-9, -9), at + Vector2(-2, 0), at + Vector2(-2, 12)]), INK)
			draw_rect(Rect2(at + Vector2(3, -6), Vector2(8, 18)), INK)
			draw_rect(Rect2(at + Vector2(5, -3), Vector2(4, 4)), Color(0.85, 0.72, 0.40))
			draw_polyline(PackedVector2Array([at + Vector2(11, 8), at + Vector2(15, 8), at + Vector2(15, -4), at + Vector2(12, -8)]), INK, 2.0)
		"betriebshof":
			draw_rect(Rect2(at + Vector2(-17, -4), Vector2(22, 14)), INK)
			draw_colored_polygon(PackedVector2Array([at + Vector2(6, 10), at + Vector2(6, 0), at + Vector2(12, 0), at + Vector2(17, 5), at + Vector2(17, 10)]), INK)
			draw_line(at + Vector2(-6, -2), at + Vector2(-6, 7), Color(0.85, 0.80, 0.66), 2.0)
			draw_line(at + Vector2(-9, 1), at + Vector2(-3, 1), Color(0.85, 0.80, 0.66), 2.0)
			for x: float in [-11.0, 11.0]:
				draw_circle(at + Vector2(x, 11), 3.5, INK)
		"hoehle":
			draw_colored_polygon(PackedVector2Array([at + Vector2(-17, 12), at + Vector2(-13, -7), at + Vector2(-2, -15), at + Vector2(11, -9), at + Vector2(17, 12)]), Color(INK, 0.75))
			draw_colored_polygon(PackedVector2Array([at + Vector2(-7, 12), at + Vector2(-5, 1), at + Vector2(1, -4), at + Vector2(7, 2), at + Vector2(8, 12)]), Color(0.85, 0.80, 0.66))
		"uni":
			draw_rect(Rect2(at + Vector2(-16, -4), Vector2(32, 16)), INK)
			for i: int in 3:
				draw_rect(Rect2(at + Vector2(-13 + i * 10, -12), Vector2(5, 9)), INK)
			draw_circle(at + Vector2(0, 4), 5.0, Color(0.85, 0.62, 0.60))
