class_name TraitPicture
extends Control

## Small moving picture for every quirk a hero can start with, painted in a space of 240 by 130.

const SPACE: Vector2 = Vector2(240, 130)
const SKIN: Color = Color(0.85, 0.66, 0.51)
const BLOOD: Color = Color(0.52, 0.07, 0.05)
const BONE: Color = Color(0.90, 0.87, 0.76)
const WOOD: Color = Color(0.48, 0.32, 0.18)
const STEEL: Color = Color(0.68, 0.71, 0.74)
const INK: Color = Color(0.08, 0.07, 0.07)

var quirk: String = ""

var _time: float = 0.0


static func create(id: String, minimum: Vector2) -> TraitPicture:
	var out: TraitPicture = TraitPicture.new()
	out.quirk = id
	out.custom_minimum_size = minimum
	out.clip_contents = true
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), _sky())
	var zoom: float = maxf(size.x / SPACE.x, size.y / SPACE.y)
	draw_set_transform((size - SPACE * zoom) / 2.0, 0.0, Vector2(zoom, zoom))
	match quirk:
		"kehrwoche": _draw_broom()
		"bruddler": _draw_grumbler()
		"vereinsmeier": _draw_doctor()
		"flink": _draw_hurry()
		"kaltmamsell": _draw_hide()
		"abitur": _draw_studies()
		"gluecklos": _draw_lucky()
		"drastisch": _draw_mess()
		"vorbelastet": _draw_burglar()
	draw_set_transform(Vector2.ZERO)
	for y: int in range(0, int(size.y), 3):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0, 0, 0, 0.16), 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6), false, 2.0)


func _sky() -> Color:
	return {
		"kehrwoche": Color(0.30, 0.27, 0.22), "bruddler": Color(0.34, 0.20, 0.14), "vereinsmeier": Color(0.17, 0.30, 0.29), "flink": Color(0.55, 0.36, 0.17),
		"kaltmamsell": Color(0.24, 0.26, 0.33), "abitur": Color(0.19, 0.25, 0.22), "gluecklos": Color(0.60, 0.48, 0.26), "drastisch": Color(0.25, 0.05, 0.06),
		"vorbelastet": Color(0.10, 0.13, 0.22),
	}.get(quirk, Color(0.2, 0.2, 0.2))


func _shape(points: Array, color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, points.size(), 2):
		out.append(Vector2(float(points[i]), float(points[i + 1])))
	draw_colored_polygon(out, color)


func _oval(center: Vector2, radius: Vector2, color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		out.append(center + Vector2.from_angle(TAU * i / 20.0) * radius)
	draw_colored_polygon(out, color)


func _limb(points: Array, width: float, color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, points.size(), 2):
		out.append(Vector2(float(points[i]), float(points[i + 1])))
	draw_polyline(out, color, width)
	draw_circle(out[0], width / 2.0, color)
	draw_circle(out[out.size() - 1], width / 2.0, color)


## A stairwell, a clean strip through something red, and what the broom has collected.
func _draw_broom() -> void:
	for i: int in 4:
		draw_rect(Rect2(150 + i * 24, 78 - i * 20, 120, 20), Color(0.40, 0.36, 0.30).darkened(i * 0.06))
		draw_line(Vector2(150 + i * 24, 78 - i * 20), Vector2(240, 78 - i * 20), Color(0.55, 0.50, 0.41), 2.0)
	draw_rect(Rect2(0, 98, 240, 32), Color(0.44, 0.40, 0.33))
	_oval(Vector2(92, 113), Vector2(76, 13), BLOOD)
	var push: float = sin(_time * 1.8) * 16.0
	_shape([20, 104, 112 + push, 104, 116 + push, 122, 20, 122], Color(0.58, 0.53, 0.44))
	for i: int in 3:
		draw_line(Vector2(24, 108 + i * 5), Vector2(108 + push, 108 + i * 5), Color(0.66, 0.61, 0.51), 1.0)
	var head: Vector2 = Vector2(118 + push, 110)
	draw_line(head, head + Vector2(-54, -92), WOOD.darkened(0.4), 7.0)
	draw_line(head, head + Vector2(-54, -92), WOOD.lightened(0.15), 4.0)
	_limb([head.x - 62, 20, head.x - 40, 44], 9.0, SKIN)
	_limb([head.x - 50, 0, head.x - 28, 64], 9.0, SKIN.darkened(0.1))
	_shape([head.x - 13, 106, head.x + 11, 100, head.x + 22, 123, head.x - 8, 125], Color(0.76, 0.62, 0.28))
	for i: int in 5:
		draw_line(head + Vector2(-9 + i * 5, -4 - i), head + Vector2(-6 + i * 6, 14), Color(0.52, 0.40, 0.16), 1.5)
	_oval(Vector2(162 + push * 0.6, 117), Vector2(22, 9), Color(0.26, 0.21, 0.17))
	_limb([160 + push * 0.6, 114, 164 + push * 0.6, 98], 5.0, BONE)
	for i: int in 4:
		draw_line(Vector2(164 + push * 0.6, 98), Vector2(157 + i * 5 + push * 0.6, 88 + absi(i - 1) * 2), BONE, 2.5)
	draw_circle(Vector2(176 + push * 0.6, 111), 7, BONE)
	draw_circle(Vector2(174 + push * 0.6, 110), 1.8, INK)
	draw_circle(Vector2(179 + push * 0.6, 110), 1.8, INK)
	for i: int in 5:
		draw_circle(Vector2(140 + i * 9 + push * 0.6, 98 - fmod(_time * 14.0 + i * 11.0, 26.0)), 2.0, Color(0.75, 0.70, 0.60, 0.35))


## A face like a rainy Monday, a raised finger and a speech balloon full of complaints.
func _draw_grumbler() -> void:
	var nod: float = sin(_time * 5.0) * 1.5
	_shape([10, 130, 24, 100, 104, 100, 120, 130], Color(0.34, 0.38, 0.30))
	_oval(Vector2(64, 72 + nod), Vector2(36, 42), SKIN)
	_oval(Vector2(64, 82 + nod), Vector2(9, 12), SKIN.darkened(0.12))
	_shape([26, 52 + nod, 34, 28 + nod, 64, 20 + nod, 94, 28 + nod, 102, 52 + nod, 84, 42 + nod, 44, 42 + nod], Color(0.24, 0.26, 0.22))
	for side: float in [-1.0, 1.0]:
		_oval(Vector2(64 + side * 15, 66 + nod), Vector2(7, 4), Color(0.93, 0.90, 0.82))
		draw_circle(Vector2(64 + side * 15 + 2, 67 + nod), 2.5, INK)
		draw_line(Vector2(64 + side * 4, 62 + nod), Vector2(64 + side * 26, 53 + nod), Color(0.52, 0.49, 0.45), 6.0)
		_limb([64 + side * 3, 92 + nod, 64 + side * 18, 95 + nod, 64 + side * 27, 104 + nod], 7.0, Color(0.58, 0.55, 0.50))
	draw_arc(Vector2(64, 115 + nod), 10, PI * 1.2, PI * 1.8, 8, Color(0.30, 0.10, 0.08), 3.0)
	_limb([112, 130, 118, 104, 122, 84 + nod * 3.0], 9.0, SKIN)
	_oval(Vector2(117, 108), Vector2(11, 9), SKIN.darkened(0.06))
	_shape([132, 14, 230, 10, 234, 74, 160, 78, 134, 92, 142, 74, 128, 70], Color(0.93, 0.90, 0.80))
	var shown: int = int(fmod(_time * 1.6, 5.0)) + 1
	for i: int in mini(shown, 4):
		var from: Vector2 = Vector2(140, 24 + i * 13)
		var line: PackedVector2Array = PackedVector2Array()
		for j: int in 13:
			line.append(from + Vector2(j * 6.4, sin(j * 2.1 + i) * 3.6))
		draw_polyline(line, Color(0.42, 0.10, 0.08), 2.0)
	draw_string(UiKit.head_font(), Vector2(190, 68), "!!", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.72, 0.12, 0.08))


## Operating lamp, a saw, a patient who has changed his mind, and a doubtful diploma.
func _draw_doctor() -> void:
	_shape([120, 10, 186, 10, 224, 130, 82, 130], Color(1.0, 0.97, 0.75, 0.13))
	_oval(Vector2(153, 9), Vector2(36, 9), Color(0.62, 0.66, 0.64))
	_oval(Vector2(153, 12), Vector2(26, 5), Color(1.0, 0.96, 0.72))
	draw_rect(Rect2(20, 12, 52, 38), WOOD)
	draw_rect(Rect2(24, 16, 44, 30), Color(0.92, 0.88, 0.74))
	draw_string(UiKit.head_font(), Vector2(30, 35), "DR.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)
	draw_line(Vector2(28, 40), Vector2(56, 40), Color(0.55, 0.12, 0.10), 2.0)
	draw_circle(Vector2(61, 40), 4, Color(0.72, 0.14, 0.10))
	draw_rect(Rect2(96, 108, 140, 8), Color(0.48, 0.52, 0.52))
	_shape([98, 108, 112, 92, 150, 86, 196, 90, 214, 108], Color(0.80, 0.86, 0.82))
	_oval(Vector2(160, 92), Vector2(13, 6), BLOOD)
	_oval(Vector2(222, 100), Vector2(12, 11), SKIN.lerp(Color(0.6, 0.7, 0.6), 0.3))
	for x: float in [217.0, 226.0]:
		draw_circle(Vector2(x, 97), 3.4, Color.WHITE)
		draw_circle(Vector2(x - 1, 97), 1.4, INK)
	_oval(Vector2(220, 106), Vector2(4, 3), INK)
	for i: int in 2:
		_oval(Vector2(100, 98 - i * 3), Vector2(5, 8), SKIN)
	draw_line(Vector2(97, 100), Vector2(86, 114), Color(0.85, 0.80, 0.60), 1.5)
	draw_rect(Rect2(76, 112, 16, 10), Color(0.92, 0.86, 0.62))
	var saw: float = sin(_time * 6.0) * 9.0
	_shape([50, 130, 60, 76, 74, 66, 98, 66, 112, 78, 116, 130], Color(0.86, 0.88, 0.85))
	draw_circle(Vector2(86, 48), 20, SKIN)
	_shape([67, 50, 105, 50, 102, 66, 86, 71, 70, 66], Color(0.56, 0.76, 0.74))
	_shape([65, 42, 70, 26, 102, 26, 107, 42], Color(0.56, 0.76, 0.74).darkened(0.15))
	draw_circle(Vector2(86, 32), 7, STEEL)
	draw_circle(Vector2(86, 32), 4, Color(1.0, 0.95, 0.70))
	for x: float in [79.0, 94.0]:
		draw_circle(Vector2(x, 46), 2.4, INK)
	_limb([104, 80, 126, 94, 138 + saw, 80], 9.0, Color(0.86, 0.88, 0.85))
	draw_circle(Vector2(140 + saw, 79), 5, SKIN)
	_shape([140 + saw, 74, 186 + saw, 84, 184 + saw, 91, 142 + saw, 84], STEEL)
	for i: int in 8:
		_shape([146 + saw + i * 5, 85 + i, 151 + saw + i * 5, 86 + i, 147 + saw + i * 5, 90 + i], STEEL.darkened(0.2))


## Too many legs for one person, breakfast in both hands.
func _draw_hurry() -> void:
	draw_rect(Rect2(0, 106, 240, 24), Color(0.30, 0.24, 0.18))
	for i: int in 9:
		var y: float = 14.0 + i * 11.0
		var x: float = fmod(300.0 - _time * 260.0 + i * 67.0, 300.0)
		x = x + 300.0 if x < 0.0 else x
		draw_line(Vector2(x - 60, y), Vector2(x, y), Color(1.0, 0.90, 0.66, 0.30), 2.0)
	for i: int in 6:
		var turn: float = _time * 15.0 + i * TAU / 6.0
		var foot: Vector2 = Vector2(118 + cos(turn) * 32.0, 100 + minf(0.0, sin(turn) * 22.0))
		_limb([112, 74, (112 + foot.x) / 2.0 + 9, (74 + foot.y) / 2.0 - 4, foot.x, foot.y], 9.0, Color(0.23, 0.27, 0.34, 0.35 + 0.11 * i))
		_oval(foot + Vector2(5, 2), Vector2(9, 4), Color(INK, 0.35 + 0.11 * i))
	_shape([98, 78, 106, 38, 132, 34, 128, 78], Color(0.66, 0.22, 0.16))
	_limb([110, 46, 84, 56, 66, 44], 8.0, Color(0.56, 0.18, 0.14))
	_limb([128, 44, 150, 56, 160, 36], 8.0, Color(0.72, 0.26, 0.18))
	_oval(Vector2(132, 22), Vector2(14, 16), SKIN)
	_shape([118, 26, 106, 20, 115, 16, 102, 9, 117, 9, 113, 1, 127, 5, 135, 0, 147, 9, 130, 13], Color(0.35, 0.20, 0.12))
	draw_circle(Vector2(138, 19), 4, Color.WHITE)
	draw_circle(Vector2(139, 19), 1.6, INK)
	_oval(Vector2(141, 29), Vector2(5, 4), INK)
	_shape([146, 24, 170, 20, 176, 28, 170, 36, 148, 33], Color(0.80, 0.58, 0.28))
	draw_line(Vector2(150, 29), Vector2(172, 28), Color(0.62, 0.20, 0.16), 3.0)
	draw_rect(Rect2(54, 30, 15, 15), Color(0.90, 0.88, 0.80))
	draw_arc(Vector2(54, 38), 5, PI * 0.5, PI * 1.5, 8, Color(0.90, 0.88, 0.80), 2.5)
	for i: int in 5:
		var fall: float = fmod(_time * 1.3 + i * 0.2, 1.0)
		draw_circle(Vector2(58 - fall * 44.0, 30 - sin(fall * PI) * 15.0 + fall * 24.0), 2.5, Color(0.28, 0.16, 0.08))
		draw_circle(Vector2(96 - fall * 70.0, 68 + fall * 38.0), 2.6, BLOOD)


## Bullets fall off a grey chest. The handbag next to it shows where this is going.
func _draw_hide() -> void:
	var hide: Color = Color(0.52, 0.53, 0.55)
	_shape([14, 130, 18, 68, 40, 46, 108, 46, 132, 68, 136, 130], hide)
	_shape([14, 130, 18, 68, 40, 46, 52, 46, 44, 130], hide.darkened(0.2))
	_oval(Vector2(74, 24), Vector2(21, 25), hide.lightened(0.06))
	for side: float in [-1.0, 1.0]:
		_oval(Vector2(74 + side * 24, 24), Vector2(8, 12), hide.darkened(0.1))
		draw_circle(Vector2(74 + side * 8, 20), 2.6, INK)
		draw_line(Vector2(74 + side * 3, 13), Vector2(74 + side * 14, 14), hide.darkened(0.5), 2.0)
	draw_line(Vector2(66, 38), Vector2(82, 36), hide.darkened(0.55), 2.5)
	for i: int in 15:
		var from: Vector2 = Vector2(28 + Painter.noise(Vector2i(i, 61)) * 88.0, 58 + Painter.noise(Vector2i(i, 62)) * 66.0)
		draw_polyline(PackedVector2Array([from, from + Vector2(7, 3), from + Vector2(12, -1), from + Vector2(18, 3)]), hide.darkened(0.32), 1.5)
	for i: int in 4:
		var t: float = fmod(_time * 0.9 + i * 0.25, 1.0)
		var at: Vector2 = Vector2(240, 60 + i * 13)
		if t < 0.45:
			at.x = lerpf(240.0, 126.0, t / 0.45)
			draw_line(at, at + Vector2(24, 0), Color(1.0, 0.85, 0.5, 0.4), 2.0)
		else:
			var fall: float = (t - 0.45) / 0.55
			at = Vector2(126 + fall * 26.0, 60 + i * 13 - sin(fall * PI) * 14.0 + fall * (66.0 - i * 13.0))
		_oval(at, Vector2(5, 3), Color(0.86, 0.66, 0.30))
	_shape([170, 72, 224, 72, 232, 118, 162, 118], hide.darkened(0.08))
	_shape([170, 72, 224, 72, 220, 90, 174, 90], hide.lightened(0.08))
	draw_arc(Vector2(197, 73), 20, PI, TAU, 16, hide.darkened(0.35), 4.0)
	draw_rect(Rect2(192, 86, 10, 8), Color(0.86, 0.70, 0.32))
	for i: int in 3:
		draw_polyline(PackedVector2Array([Vector2(172 + i * 18, 102), Vector2(178 + i * 18, 105), Vector2(184 + i * 18, 101)]), hide.darkened(0.35), 1.5)
	draw_line(Vector2(212, 74), Vector2(212, 54), BONE, 1.5)
	_shape([192, 32, 224, 32, 224, 54, 192, 54], Color(0.93, 0.88, 0.70))
	draw_string(UiKit.head_font(), Vector2(195, 50), "49,-", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)


## Two terms of medicine. The practical part winks.
func _draw_studies() -> void:
	for i: int in 3:
		draw_rect(Rect2(8, 10 + i * 26, 68, 4), WOOD)
		for j: int in 6:
			var tall: float = 14.0 + Painter.noise(Vector2i(i, j + 70)) * 7.0
			draw_rect(Rect2(10 + j * 11, 10 + i * 26 - tall, 8, tall), [Color(0.55, 0.20, 0.16), Color(0.26, 0.36, 0.48), Color(0.58, 0.48, 0.24)][(i + j) % 3])
	draw_rect(Rect2(70, 94, 170, 9), STEEL.darkened(0.2))
	draw_rect(Rect2(92, 103, 7, 27), STEEL.darkened(0.4))
	draw_rect(Rect2(208, 103, 7, 27), STEEL.darkened(0.4))
	var pale: Color = Color(0.68, 0.76, 0.64)
	_shape([122, 94, 130, 76, 176, 70, 240, 76, 240, 94], Color(0.86, 0.90, 0.88))
	_oval(Vector2(104, 80), Vector2(20, 16), pale)
	_shape([86, 74, 88, 64, 104, 61, 120, 66, 122, 74, 104, 69], Color(0.22, 0.20, 0.18))
	draw_line(Vector2(92, 79), Vector2(101, 79), INK, 2.0)
	var wink: bool = fmod(_time, 2.6) > 0.5
	if wink:
		_oval(Vector2(113, 79), Vector2(6, 5), Color.WHITE)
		draw_circle(Vector2(114, 79), 2.4, INK)
	else:
		draw_line(Vector2(108, 79), Vector2(118, 79), INK, 2.0)
	draw_arc(Vector2(104, 84), 7, 0.3, PI - 0.3, 8, Color(0.35, 0.14, 0.12), 2.0)
	_limb([170, 76, 166, 50, 156, 40 + sin(_time * 4.0) * 4.0], 7.0, pale)
	for i: int in 4:
		draw_line(Vector2(156, 40 + sin(_time * 4.0) * 4.0), Vector2(148 + i * 5, 30 + sin(_time * 4.0) * 4.0), pale, 2.5)
	var cap: Vector2 = Vector2(202, 46)
	_shape([cap.x - 15, cap.y, cap.x + 15, cap.y, cap.x + 13, cap.y + 14, cap.x - 13, cap.y + 14], INK)
	_shape([cap.x - 32, cap.y - 2, cap.x, cap.y - 14, cap.x + 32, cap.y - 2, cap.x, cap.y + 9], Color(0.16, 0.16, 0.19))
	draw_polyline(PackedVector2Array([cap + Vector2(0, -3), cap + Vector2(26, 4), cap + Vector2(26, 18)]), Color(0.86, 0.68, 0.26), 2.0)
	draw_polyline(PackedVector2Array([cap + Vector2(-7, -12), cap + Vector2(-2, -4), cap + Vector2(-9, 0), cap + Vector2(-3, 8)]), _sky().lightened(0.1), 3.0)
	_shape([20, 118, 44, 112, 68, 118, 68, 130, 44, 124, 20, 130], BONE)


## Everybody else on this picture is dead. The one who whistles has noticed nothing.
func _draw_lucky() -> void:
	draw_circle(Vector2(34, 32), 18, Color(1.0, 0.86, 0.42))
	for i: int in 10:
		var ray: Vector2 = Vector2.from_angle(TAU * i / 10.0 + _time * 0.3)
		draw_line(Vector2(34, 32) + ray * 23.0, Vector2(34, 32) + ray * 31.0, Color(1.0, 0.86, 0.42), 3.0)
	_shape([0, 96, 70, 88, 150, 92, 240, 86, 240, 130, 0, 130], Color(0.28, 0.36, 0.18))
	for stone: Vector2 in [Vector2(20, 92), Vector2(56, 88), Vector2(204, 86)]:
		draw_rect(Rect2(stone + Vector2(-10, -16), Vector2(20, 22)), Color(0.55, 0.55, 0.53))
		draw_circle(stone + Vector2(0, -16), 10, Color(0.55, 0.55, 0.53))
		draw_line(stone + Vector2(0, -20), stone + Vector2(0, -6), Color(0.32, 0.32, 0.31), 2.0)
		draw_line(stone + Vector2(-5, -15), stone + Vector2(5, -15), Color(0.32, 0.32, 0.31), 2.0)
	_oval(Vector2(178, 114), Vector2(30, 9), Color(0.14, 0.11, 0.08))
	var step: float = sin(_time * 5.0)
	_limb([112, 84, 112 + step * 8.0, 112], 6.0, Color(0.26, 0.28, 0.36))
	_limb([112, 84, 112 - step * 8.0, 112], 6.0, Color(0.26, 0.28, 0.36))
	_shape([103, 86, 105, 58, 121, 58, 122, 86], Color(0.76, 0.58, 0.22))
	_limb([106, 63, 98, 82], 5.0, Color(0.66, 0.48, 0.18))
	_oval(Vector2(114, 46), Vector2(11, 12), SKIN)
	_shape([102, 42, 104, 33, 124, 33, 126, 42], Color(0.36, 0.20, 0.12))
	draw_line(Vector2(115, 45), Vector2(119, 45), INK, 1.5)
	draw_circle(Vector2(125, 51), 1.8, INK)
	for i: int in 2:
		var note: Vector2 = Vector2(134 + i * 13 + sin(_time * 2.0 + i) * 2.0, 40 - i * 9)
		draw_circle(note, 3, INK)
		draw_line(note + Vector2(2.5, 0), note + Vector2(2.5, -11), INK, 1.5)
	var drop: float = fmod(_time * 0.7, 1.0)
	var safe: Vector2 = Vector2(76, -34 + minf(1.0, drop * 1.6) * 122.0)
	draw_rect(Rect2(safe, Vector2(24, 26)), STEEL.darkened(0.4))
	draw_rect(Rect2(safe + Vector2(3, 3), Vector2(18, 20)), STEEL.darkened(0.2))
	draw_circle(safe + Vector2(12, 13), 4, INK)
	if drop > 0.62:
		for i: int in 5:
			draw_circle(Vector2(68 + i * 10, 114 - (drop - 0.62) * 20.0), 5, Color(0.72, 0.64, 0.46, 1.0 - drop))
	for i: int in 4:
		draw_circle(Vector2(150, 104) + Vector2.from_angle(TAU * i / 4.0 + 0.8) * 4.0, 4, Color(0.42, 0.72, 0.30))
	draw_line(Vector2(150, 104), Vector2(152, 114), Color(0.32, 0.55, 0.22), 2.0)


## Death as a stage play. The front rows were told to bring an umbrella.
func _draw_mess() -> void:
	_shape([60, 130, 96, 8, 144, 8, 180, 130], Color(1.0, 0.85, 0.65, 0.12))
	draw_rect(Rect2(0, 104, 240, 26), Color(0.36, 0.22, 0.13))
	_oval(Vector2(120, 112), Vector2(56, 8), BLOOD)
	var beat: float = fmod(_time * 0.55, 1.0)
	var burst: float = sqrt(beat)
	for i: int in 13:
		var way: Vector2 = Vector2.from_angle(-PI * (0.06 + i * 0.073))
		var reach: float = (46.0 + Painter.noise(Vector2i(i, 81)) * 52.0) * burst
		var at: Vector2 = Vector2(120, 98) + way * reach + Vector2(0, beat * beat * 46.0)
		var turn: Vector2 = Vector2.from_angle(beat * 9.0 + i)
		match i % 5:
			0:
				draw_line(at - turn * 11.0, at + turn * 11.0, BONE, 4.5)
				draw_circle(at - turn * 11.0, 4, BONE)
				draw_circle(at + turn * 11.0, 4, BONE)
			1:
				draw_line(at, at + turn * 15.0, SKIN, 7.0)
				draw_circle(at + turn * 17.0, 5, SKIN.lightened(0.08))
				draw_circle(at, 4, BLOOD.lightened(0.15))
			2:
				draw_circle(at, 6, Color.WHITE)
				draw_circle(at + turn * 2.0, 2.6, INK)
			_:
				draw_circle(at, 5.0 - (i % 3), BLOOD.lightened(0.2))
				draw_line(at, at - way * 13.0, Color(BLOOD.lightened(0.1), 0.6), 3.0)
	for side: float in [-1.0, 1.0]:
		for i: int in 3:
			var x: float = 120.0 + side * (116.0 - i * 15.0)
			_shape([x - 9, 0, x + 9, 0, x + 8 - side * 3.0, 112, x - 8 - side * 3.0, 112], Color(0.60, 0.09, 0.09).darkened(0.16 * i))
	for i: int in 8:
		draw_circle(Vector2(8 + i * 32, 4), 17, Color(0.68, 0.11, 0.10))
	draw_line(Vector2(0, 2), Vector2(240, 2), Color(0.86, 0.68, 0.28), 5.0)
	for i: int in 6:
		draw_circle(Vector2(20 + i * 40, 132), 12, INK)
	_shape([64, 120, 82, 104, 100, 104, 118, 120], Color(0.20, 0.26, 0.40))
	draw_line(Vector2(91, 104), Vector2(91, 130), INK, 2.0)


## A coffin at night. Somebody works on the lock from outside, somebody else helps from inside.
func _draw_burglar() -> void:
	draw_circle(Vector2(202, 26), 15, Color(0.93, 0.90, 0.74))
	draw_circle(Vector2(196, 22), 13, Color(0.10, 0.13, 0.22))
	draw_rect(Rect2(0, 108, 240, 22), Color(0.13, 0.17, 0.12))
	_shape([92, 112, 80, 62, 100, 40, 212, 40, 226, 62, 214, 112], WOOD.darkened(0.25))
	_shape([98, 106, 88, 64, 104, 47, 208, 47, 218, 64, 208, 106], WOOD)
	for i: int in 3:
		draw_line(Vector2(96, 60 + i * 15), Vector2(212, 60 + i * 15), WOOD.darkened(0.2), 1.5)
	draw_line(Vector2(160, 51), Vector2(160, 80), WOOD.darkened(0.55), 5.0)
	draw_line(Vector2(149, 60), Vector2(171, 60), WOOD.darkened(0.55), 5.0)
	draw_rect(Rect2(92, 74, 22, 24), Color(0.68, 0.52, 0.24))
	draw_circle(Vector2(103, 83), 4, INK)
	_shape([101, 84, 105, 84, 107, 94, 99, 94], INK)
	var work: float = sin(_time * 5.0)
	var peek: float = clampf(sin(_time * 0.9) * 3.0, 0.0, 1.0)
	for i: int in 4:
		_limb([182 + i * 8, 48, 182 + i * 8, 48 - 13.0 * peek], 6.0, BONE)
	_limb([20, 116, 34, 84, 58, 76], 22.0, INK)
	draw_circle(Vector2(42, 56), 17, SKIN)
	_shape([24, 52, 60, 52, 60, 62, 24, 62], INK)
	_shape([23, 48, 28, 34, 54, 32, 61, 46], Color(0.22, 0.24, 0.30))
	draw_circle(Vector2(49, 57), 3.4, Color.WHITE)
	draw_circle(Vector2(50 + peek, 57 - peek * 1.5), 1.7, INK)
	_limb([48, 82, 70, 92 + work, 84, 87 + work * 2.0], 9.0, Color(0.16, 0.17, 0.22))
	draw_circle(Vector2(85, 87 + work * 2.0), 5.5, SKIN)
	draw_line(Vector2(87, 86 + work * 2.0), Vector2(103, 86), STEEL, 2.5)
