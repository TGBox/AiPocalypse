class_name Portrait
extends Control

## Talking head for dialogs, drawn from the same look data as the figure on the map.

var look: Dictionary = {}
var talking: float = 0.0

var _time: float = 0.0


func show_look(new_look: Dictionary) -> void:
	look = new_look
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	talking = maxf(0.0, talking - delta)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.11, 0.09))
	for i: int in 9:
		draw_rect(Rect2(0, i * size.y / 9.0, size.x, size.y / 18.0), Color(0.13, 0.13, 0.10))
	var scale_factor: float = size.y / 200.0
	draw_set_transform(Vector2(size.x / 2.0, size.y), 0.0, Vector2(scale_factor, scale_factor))
	if look.get("kind", "") == "person":
		_draw_person()
	elif look.has("kind"):
		_draw_machine()
	else:
		_draw_object()
	draw_set_transform(Vector2.ZERO)
	for y: int in range(0, int(size.y), 4):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0, 0, 0, 0.22), 1.0)
	var sweep: float = fmod(_time * 60.0, size.y)
	draw_rect(Rect2(0, sweep, size.x, 10), Color(0.6, 1.0, 0.7, 0.04))


func _mouth_open() -> float:
	return absf(sin(_time * 14.0)) * 9.0 if talking > 0.0 else 0.0


func _blink() -> bool:
	return fmod(_time, 3.7) < 0.13


func _color(key: String, fallback: String) -> Color:
	var text: String = str(look.get(key, ""))
	return Color(text if text != "" else fallback)


func _draw_person() -> void:
	var skin: Color = _color("skin", "#d8a982")
	var hair: Color = _color("hair", "#4a3826")
	var coat: Color = _color("coat", "#6b6455")
	var sway: Vector2 = Vector2(sin(_time * 0.9) * 2.0, sin(_time * 1.3) * 1.5)
	draw_colored_polygon(PackedVector2Array([Vector2(-85, 0), Vector2(-66, -45), Vector2(-24, -62), Vector2(24, -62), Vector2(66, -45), Vector2(85, 0)]), coat)
	draw_colored_polygon(PackedVector2Array([Vector2(-85, 0), Vector2(-66, -45), Vector2(-40, -54), Vector2(-46, 0)]), coat.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(-22, -62), Vector2(0, -30), Vector2(22, -62)]), coat.darkened(0.5))
	draw_rect(Rect2(-15, -78, 30, 26), skin.darkened(0.25))
	draw_set_transform_matrix(get_draw_transform_for(sway))
	if not look.get("robe", false):
		draw_circle(Vector2(0, -122), 46, hair)
	draw_colored_polygon(_oval(Vector2(0, -112), Vector2(35, 45)), skin)
	draw_colored_polygon(PackedVector2Array([Vector2(-35, -112), Vector2(-32, -90), Vector2(-16, -70), Vector2(-20, -112), Vector2(-24, -140)]), skin.darkened(0.18))
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(35 * side, -110), 7, skin.darkened(0.1))
		if _blink():
			draw_line(Vector2(14 * side - 7, -116), Vector2(14 * side + 7, -116), skin.darkened(0.5), 2.0)
		else:
			draw_colored_polygon(_oval(Vector2(14 * side, -116), Vector2(8, 5)), Color(0.92, 0.90, 0.84))
			draw_circle(Vector2(14 * side + sin(_time * 0.7) * 2.0, -116), 3.2, Color(0.15, 0.13, 0.12))
		draw_line(Vector2(14 * side - 9, -127 + side), Vector2(14 * side + 9, -127 - side), hair.darkened(0.3), 3.0)
		draw_line(Vector2(14 * side - 6, -107), Vector2(14 * side + 6, -107), skin.darkened(0.25), 1.0)
	draw_polyline(PackedVector2Array([Vector2(1, -116), Vector2(-6, -98), Vector2(3, -96)]), skin.darkened(0.35), 2.0)
	if look.get("beard", false):
		draw_colored_polygon(PackedVector2Array([Vector2(-31, -98), Vector2(-20, -92), Vector2(0, -95), Vector2(20, -92), Vector2(31, -98), Vector2(24, -70), Vector2(0, -56), Vector2(-24, -70)]), hair)
	var gap: float = _mouth_open()
	draw_colored_polygon(_oval(Vector2(0, -83), Vector2(12, 2.0 + gap * 0.6)), Color(0.32, 0.10, 0.09))
	if gap > 4.0:
		draw_line(Vector2(-7, -86), Vector2(7, -86), Color(0.88, 0.85, 0.75), 2.0)
	if not look.get("robe", false):
		draw_colored_polygon(PackedVector2Array([Vector2(-37, -118), Vector2(-34, -148), Vector2(-10, -164), Vector2(18, -162), Vector2(36, -146), Vector2(37, -120), Vector2(28, -140), Vector2(-14, -146), Vector2(-29, -138)]), hair)
	if look.get("glasses", false):
		for side: float in [-1.0, 1.0]:
			draw_arc(Vector2(14 * side, -115), 11, 0, TAU, 20, Color(0.20, 0.18, 0.15), 2.5)
		draw_line(Vector2(-3, -116), Vector2(3, -116), Color(0.20, 0.18, 0.15), 2.5)
	if look.get("goggles", false):
		for side: float in [-1.0, 1.0]:
			draw_circle(Vector2(15 * side, -143), 13, Color(0.55, 0.38, 0.14))
			draw_circle(Vector2(15 * side, -143), 9, Color(0.35, 0.50, 0.52))
	var hat: String = str(look.get("hat", ""))
	if look.get("robe", false):
		var hood: Color = Color(hat if hat != "" else "#2c263d")
		draw_colored_polygon(PackedVector2Array([Vector2(-50, -60), Vector2(-48, -140), Vector2(0, -176), Vector2(48, -140), Vector2(50, -60), Vector2(35, -64), Vector2(35, -128), Vector2(0, -152), Vector2(-35, -128), Vector2(-35, -64)]), hood)
	elif hat != "":
		draw_colored_polygon(PackedVector2Array([Vector2(-36, -144), Vector2(-28, -172), Vector2(28, -172), Vector2(36, -144)]), Color(hat))
		draw_line(Vector2(-48, -143), Vector2(48, -143), Color(hat).darkened(0.35), 7.0)


func get_draw_transform_for(offset: Vector2) -> Transform2D:
	var factor: float = size.y / 200.0
	return Transform2D(0.0, Vector2(factor, factor), 0.0, Vector2(size.x / 2.0, size.y) + offset * factor)


func _oval(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		out.append(center + Vector2.from_angle(TAU * i / 24.0) * radius)
	return out


func _draw_machine() -> void:
	var color: Color = _color("color", "#6d7f8c")
	var glow: Color = Color(0.45, 1.0, 0.65)
	var kind: String = str(look["kind"])
	var jitter: float = sin(_time * 30.0) * 0.8 if talking > 0.0 else 0.0
	if kind == "sparrow":
		draw_circle(Vector2(0, -20), 90, color.darkened(0.25))
		draw_circle(Vector2(0, -115), 58, color)
		draw_circle(Vector2(-14, -126), 34, color.lightened(0.12))
		draw_colored_polygon(PackedVector2Array([Vector2(-14, -106), Vector2(14, -106), Vector2(0, -72 + _mouth_open())]), Color(0.45, 0.32, 0.13))
		draw_line(Vector2(-86, -84), Vector2(86, -98), Color(0.62, 0.48, 0.18), 6.0)
		for side: float in [-1.0, 1.0]:
			draw_rect(Rect2(26 * side - 15, -140, 30, 24), Color(0.04, 0.08, 0.05))
			for i: int in 4:
				draw_line(Vector2(26 * side - 12, -136 + i * 5), Vector2(26 * side - 12 + fmod(_time * 30.0 + i * 9.0, 24.0), -136 + i * 5), glow, 2.0)
		return
	draw_colored_polygon(PackedVector2Array([Vector2(-60, 0), Vector2(-46, -58), Vector2(46, -58), Vector2(60, 0)]), color.darkened(0.35))
	draw_rect(Rect2(-9, -76, 18, 22), Color(0.25, 0.26, 0.28))
	draw_rect(Rect2(-62 + jitter, -168, 124, 96), color.darkened(0.4))
	draw_rect(Rect2(-57 + jitter, -163, 114, 86), color)
	draw_rect(Rect2(-48 + jitter, -154, 96, 68), Color(0.04, 0.09, 0.08))
	var tall: float = 2.0 if _blink() else 13.0
	for side: float in [-1.0, 1.0]:
		draw_rect(Rect2(20 * side - 5 + jitter, -142, 10, tall), glow)
	var smile: int = 9 if kind == "desk" else 7
	for i: int in smile:
		var x: float = (i - (smile - 1) / 2.0) * 8.0
		var lift: float = absf(i - (smile - 1) / 2.0) * -3.0 if kind in ["desk", "kiosk", "delegate"] else 0.0
		draw_rect(Rect2(x - 3 + jitter, -106 + lift - _mouth_open() * 0.4 * float(i % 2), 6, 4 + _mouth_open() * 0.5), glow)
	if kind == "kiosk":
		for i: int in 15:
			var angle: float = PI + i * PI / 14.0
			draw_line(Vector2(0, -160) + Vector2.from_angle(angle) * Vector2(56, 8), Vector2(0, -160) + Vector2.from_angle(angle) * Vector2(80, 34 + sin(_time * 4.0 + i) * 4.0), Color(0.92, 0.92, 0.95), 5.0)
		draw_rect(Rect2(-7, -102, 14, 22), Color(0.80, 0.30, 0.32))
	elif kind == "clerk":
		draw_rect(Rect2(-66, -178, 132, 14), Color(0.20, 0.36, 0.22))
	elif kind == "sweeper":
		draw_circle(Vector2(0, -176), 9, Color(1.0, 0.65, 0.15) if fmod(_time, 1.0) < 0.5 else Color(0.4, 0.22, 0.05))


func _draw_object() -> void:
	draw_rect(Rect2(-50, -128, 100, 84), Color(0.17, 0.17, 0.14))
	draw_rect(Rect2(-44, -122, 88, 72), Color(0.05, 0.10, 0.06))
	draw_set_transform_matrix(get_draw_transform_for(Vector2.ZERO))
	for i: int in 5:
		draw_line(Vector2(-36, -112 + i * 13), Vector2(-36 + 30 + 40 * Painter.noise(Vector2i(i, 7)), -112 + i * 13), UiKit.GREEN_DIM, 3.0)
	if fmod(_time, 1.0) < 0.5:
		draw_rect(Rect2(28, -62, 7, 9), UiKit.GREEN)
