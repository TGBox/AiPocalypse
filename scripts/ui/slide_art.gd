class_name SlideArt
extends RefCounted

## Sepia silhouettes for the slides and the title screen.

const SKY_TOP: Color = Color(0.20, 0.13, 0.09)
const SKY_LOW: Color = Color(0.72, 0.42, 0.17)
const FAR: Color = Color(0.34, 0.20, 0.12)
const NEAR: Color = Color(0.11, 0.08, 0.06)


static func draw(item: CanvasItem, area: Rect2, art: String, time: float) -> void:
	item.draw_set_transform(area.position, 0.0, area.size / Vector2(800, 450))
	match art:
		"office", "ledger", "plug":
			_room(item, area, art, time)
		_:
			_sky(item, time)
			_scene(item, art, time)
	item.draw_set_transform(Vector2.ZERO)


static func _sky(item: CanvasItem, time: float) -> void:
	for i: int in 30:
		item.draw_rect(Rect2(0, i * 15, 800, 16), SKY_TOP.lerp(SKY_LOW, pow(i / 30.0, 1.6)))
	item.draw_circle(Vector2(560, 250), 58, Color(0.92, 0.66, 0.30, 0.55))
	item.draw_circle(Vector2(560, 250), 46, Color(0.98, 0.80, 0.45, 0.6))
	for i: int in 7:
		var x: float = fmod(i * 170.0 + time * (3.0 + i), 1000.0) - 120.0
		item.draw_rect(Rect2(x, 60 + i * 31, 160 + i * 14, 5 + i % 3 * 3), Color(0.25, 0.15, 0.10, 0.35))


static func minster(item: CanvasItem, x: float, base: float, scale: float, color: Color, complete: bool) -> void:
	var points: PackedVector2Array = PackedVector2Array([
		Vector2(-120, 0), Vector2(-120, -90), Vector2(-60, -118), Vector2(-34, -118), Vector2(-34, -210),
		Vector2(-26, -216), Vector2(-24, -262), Vector2(-14, -268),
	])
	if complete:
		points.append(Vector2(0, -372))
	else:
		points.append_array([Vector2(-9, -312), Vector2(-3, -300), Vector2(3, -318), Vector2(8, -296)])
	points.append_array([Vector2(14, -268), Vector2(24, -262), Vector2(26, -216), Vector2(34, -210), Vector2(34, -100), Vector2(200, -100), Vector2(214, -70), Vector2(214, 0)])
	var out: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		out.append(Vector2(x, base) + point * scale)
	item.draw_colored_polygon(out, color)
	for i: int in 6:
		var left: float = x + (52 + i * 26) * scale
		item.draw_colored_polygon(PackedVector2Array([Vector2(left, base), Vector2(left, base - 60 * scale), Vector2(left + 5 * scale, base - 72 * scale), Vector2(left + 10 * scale, base - 60 * scale), Vector2(left + 10 * scale, base)]), color.lightened(0.14))
	for i: int in 3:
		item.draw_line(Vector2(x - (14 - i * 14) * scale, base - 130 * scale), Vector2(x - (14 - i * 14) * scale, base - 200 * scale), color.lightened(0.16), 4.0 * scale)


static func _houses(item: CanvasItem, base: float, color: Color, salt: int, height: float) -> void:
	var x: float = -10.0
	var i: int = 0
	while x < 800.0:
		var width: float = 42.0 + Painter.noise(Vector2i(i, salt)) * 44.0
		var top: float = base - height * (0.5 + Painter.noise(Vector2i(i, salt + 1)) * 0.6)
		var broken: bool = Painter.noise(Vector2i(i, salt + 2)) > 0.55
		var roof: PackedVector2Array = PackedVector2Array([Vector2(x, 450), Vector2(x, top)])
		if broken:
			roof.append_array([Vector2(x + width * 0.2, top - 16), Vector2(x + width * 0.35, top + 9), Vector2(x + width * 0.6, top - 5), Vector2(x + width * 0.8, top + 14)])
		else:
			roof.append(Vector2(x + width * 0.5, top - width * 0.6))
		roof.append_array([Vector2(x + width, top + (8.0 if broken else 0.0)), Vector2(x + width, 450)])
		item.draw_colored_polygon(roof, color)
		for w: int in 2:
			if Painter.noise(Vector2i(i, salt + 5 + w)) > 0.45:
				item.draw_rect(Rect2(x + width * (0.22 + w * 0.35), top + 18, 7, 11), Color(0.95, 0.70, 0.30, 0.5) if Painter.noise(Vector2i(i, salt + 9 + w)) > 0.75 else color.darkened(0.45))
		x += width + 2.0
		i += 1


static func _figure(item: CanvasItem, at: Vector2, scale: float, color: Color) -> void:
	item.draw_circle(at + Vector2(0, -62) * scale, 8 * scale, color)
	item.draw_colored_polygon(PackedVector2Array([at + Vector2(-13, -52) * scale, at + Vector2(13, -52) * scale, at + Vector2(9, -22) * scale, at + Vector2(-9, -22) * scale]), color)
	item.draw_line(at + Vector2(-5, -24) * scale, at + Vector2(-8, 0) * scale, color, 7 * scale)
	item.draw_line(at + Vector2(5, -24) * scale, at + Vector2(9, 0) * scale, color, 7 * scale)
	item.draw_line(at + Vector2(12, -48) * scale, at + Vector2(20, -24) * scale, color, 5 * scale)
	item.draw_line(at + Vector2(22, 2) * scale, at + Vector2(16, -72) * scale, color, 3 * scale)
	item.draw_rect(Rect2(at + Vector2(-19, -52) * scale, Vector2(9, 24) * scale), color)


static func _scene(item: CanvasItem, art: String, time: float) -> void:
	match art:
		"fort":
			item.draw_colored_polygon(PackedVector2Array([Vector2(0, 450), Vector2(0, 330), Vector2(250, 240), Vector2(560, 235), Vector2(800, 320), Vector2(800, 450)]), FAR)
			item.draw_rect(Rect2(230, 170, 350, 80), NEAR.lightened(0.06))
			for i: int in 9:
				item.draw_rect(Rect2(230 + i * 40, 156, 24, 16), NEAR.lightened(0.06))
				item.draw_rect(Rect2(248 + i * 36, 196, 8, 16), Color(0.95, 0.70, 0.30, 0.7) if i % 3 == 1 else NEAR)
			item.draw_colored_polygon(PackedVector2Array([Vector2(0, 450), Vector2(0, 400), Vector2(420, 360), Vector2(800, 410), Vector2(800, 450)]), NEAR)
		"river":
			_houses(item, 300, FAR, 4, 130)
			item.draw_colored_polygon(PackedVector2Array([Vector2(560, 330), Vector2(572, 120), Vector2(620, 112), Vector2(632, 330)]), NEAR.lightened(0.05))
			item.draw_colored_polygon(PackedVector2Array([Vector2(562, 122), Vector2(602, 60), Vector2(632, 112)]), NEAR.lightened(0.08))
			item.draw_rect(Rect2(0, 320, 800, 130), Color(0.16, 0.13, 0.10))
			for i: int in 16:
				var x: float = fmod(i * 97.0 + time * 12.0, 860.0) - 40.0
				item.draw_line(Vector2(x, 336 + i * 7), Vector2(x + 40, 336 + i * 7), Color(0.72, 0.45, 0.20, 0.5), 2.0)
		"glider":
			_houses(item, 400, FAR, 8, 90)
			item.draw_rect(Rect2(0, 390, 800, 60), Color(0.16, 0.13, 0.10))
			var at: Vector2 = Vector2(330 + sin(time * 0.5) * 60.0, 170 + sin(time * 0.9) * 18.0)
			item.draw_colored_polygon(PackedVector2Array([at, at + Vector2(-120, -34), at + Vector2(-92, 6), at + Vector2(-60, -4), at + Vector2(-30, 14)]), NEAR)
			item.draw_colored_polygon(PackedVector2Array([at, at + Vector2(120, -34), at + Vector2(92, 6), at + Vector2(60, -4), at + Vector2(30, 14)]), NEAR)
			item.draw_line(at, at + Vector2(-8, 40), NEAR, 9.0)
			item.draw_circle(at + Vector2(3, -8), 8, NEAR)
		"sparrow":
			item.draw_rect(Rect2(0, 340, 800, 110), Color(0.20, 0.18, 0.14))
			for i: int in 12:
				item.draw_line(Vector2(fmod(i * 120.0 + time * 9.0, 900.0) - 60, 352 + i * 8), Vector2(fmod(i * 120.0 + time * 9.0, 900.0), 352 + i * 8), Color(0.85, 0.58, 0.28, 0.5), 2.0)
			var bird: Vector2 = Vector2(300, 170 + sin(time) * 10.0)
			var wing: float = sin(time * 2.2) * 46.0
			item.draw_colored_polygon(PackedVector2Array([bird + Vector2(-10, 0), bird + Vector2(-130, -50 + wing), bird + Vector2(-30, 24)]), Color(0.62, 0.45, 0.14))
			item.draw_colored_polygon(PackedVector2Array([bird + Vector2(10, 0), bird + Vector2(130, -50 + wing), bird + Vector2(30, 24)]), Color(0.70, 0.52, 0.17))
			item.draw_circle(bird + Vector2(0, 12), 34, Color(0.78, 0.58, 0.20))
			item.draw_circle(bird + Vector2(36, -14), 19, Color(0.82, 0.62, 0.22))
			item.draw_line(bird + Vector2(56, -36), bird + Vector2(60, 12), Color(0.45, 0.32, 0.12), 4.0)
		"dog":
			_houses(item, 380, FAR, 12, 110)
			item.draw_rect(Rect2(0, 380, 800, 70), NEAR)
			_figure(item, Vector2(330, 390), 2.0, Color(0.05, 0.04, 0.03))
			item.draw_rect(Rect2(450, 350, 90, 24), Color(0.05, 0.04, 0.03))
			for x: float in [456.0, 470.0, 516.0, 530.0]:
				item.draw_line(Vector2(x, 372), Vector2(x, 392), Color(0.05, 0.04, 0.03), 7.0)
			item.draw_circle(Vector2(556, 336 + sin(time * 4.0) * 6.0), 18, Color(0.05, 0.04, 0.03))
			item.draw_rect(Rect2(560, 336 + sin(time * 4.0) * 6.0, 34, 11), Color(0.05, 0.04, 0.03))
		"hero":
			minster(item, 200, 390, 0.75, FAR, false)
			_houses(item, 390, FAR.darkened(0.25), 3, 80)
			item.draw_colored_polygon(PackedVector2Array([Vector2(0, 450), Vector2(0, 410), Vector2(500, 372), Vector2(800, 392), Vector2(800, 450)]), NEAR)
			_figure(item, Vector2(520, 384), 2.1, Color(0.05, 0.04, 0.03))
		_:
			minster(item, 330, 400, 1.0, FAR.darkened(0.15), art == "tower")
			_houses(item, 400, FAR.darkened(0.3), 6, 120)
			_houses(item, 450, NEAR, 17, 90)


static func _room(item: CanvasItem, area: Rect2, art: String, time: float) -> void:
	item.draw_rect(Rect2(0, 0, 800, 450), Color(0.13, 0.10, 0.07))
	for i: int in 9:
		item.draw_rect(Rect2(i * 92, 0, 44, 450), Color(0.16, 0.12, 0.08))
	item.draw_colored_polygon(PackedVector2Array([Vector2(340, 0), Vector2(460, 0), Vector2(680, 450), Vector2(120, 450)]), Color(0.95, 0.70, 0.32, 0.10))
	match art:
		"office":
			for i: int in 5:
				var x: float = 40.0 + i * 150.0
				item.draw_rect(Rect2(x, 260, 120, 12), Color(0.36, 0.23, 0.13))
				item.draw_rect(Rect2(x + 10, 272, 8, 120), Color(0.28, 0.18, 0.10))
				item.draw_rect(Rect2(x + 100, 272, 8, 120), Color(0.28, 0.18, 0.10))
				item.draw_rect(Rect2(x + 34, 208, 54, 44), Color(0.30, 0.28, 0.22))
				var lit: float = 0.5 + 0.5 * sin(time * 2.0 + i * 1.7)
				item.draw_rect(Rect2(x + 39, 213, 44, 32), Color(0.25, 0.70, 0.35, 0.35 + lit * 0.5))
				item.draw_circle(Vector2(x + 52, 226), 3, Color(0.05, 0.12, 0.06))
				item.draw_circle(Vector2(x + 70, 226), 3, Color(0.05, 0.12, 0.06))
				item.draw_arc(Vector2(x + 61, 230), 8, 0.3, PI - 0.3, 10, Color(0.05, 0.12, 0.06), 2.0)
		"ledger":
			item.draw_colored_polygon(PackedVector2Array([Vector2(180, 110), Vector2(610, 90), Vector2(650, 390), Vector2(150, 400)]), Color(0.76, 0.66, 0.46))
			for i: int in 9:
				var y: float = 140.0 + i * 25.0
				item.draw_line(Vector2(200, y), Vector2(430 + Painter.noise(Vector2i(i, 5)) * 60, y - 3), Color(0.30, 0.22, 0.14), 3.0)
				item.draw_line(Vector2(530, y - 4), Vector2(590, y - 6), Color(0.30, 0.22, 0.14), 3.0)
			item.draw_set_transform(area.position + area.size * Vector2(0.5, 0.6), -0.18, Vector2.ONE)
			item.draw_rect(Rect2(-190, -36, 380, 72), Color(0.70, 0.12, 0.08), false, 6.0)
			item.draw_string(UiKit.head_font(), Vector2(-172, 22), Language.t("ABGESCHRIEBEN"), HORIZONTAL_ALIGNMENT_CENTER, 344, 54, Color(0.70, 0.12, 0.08))
		"plug":
			item.draw_rect(Rect2(270, 130, 260, 210), Color(0.70, 0.66, 0.56))
			item.draw_circle(Vector2(400, 235), 82, Color(0.55, 0.52, 0.44))
			item.draw_circle(Vector2(400, 235), 68, Color(0.10, 0.09, 0.08))
			for side: float in [-1.0, 1.0]:
				item.draw_circle(Vector2(400 + 28 * side, 235), 10, Color(0.02, 0.02, 0.02))
				if fmod(time, 2.4) < 0.2:
					item.draw_circle(Vector2(400 + 28 * side, 235), 5, Color(0.6, 0.8, 1.0))
			item.draw_line(Vector2(120, 430), Vector2(260, 380), Color(0.08, 0.07, 0.06), 26.0)
			item.draw_rect(Rect2(250, 345, 70, 54), Color(0.80, 0.76, 0.66))
