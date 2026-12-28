class_name Portrait
extends Control

## Talking head for dialogs, drawn from the same look data as the figure on the map.

var look: Dictionary = {}
var talking: float = 0.0

var _time: float = 0.0


func _init() -> void:
	clip_contents = true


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
	elif look.get("kind", "") in ["boar", "dog"]:
		_draw_animal()
	elif look.get("kind", "") == "nymph":
		_draw_nymph()
	elif look.get("kind", "") == "webbi":
		_draw_webbi()
	elif look.get("kind", "") == "android":
		_draw_android()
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
	PersonPortrait.draw(self, look, get_draw_transform_for(Vector2.ZERO), _time, _mouth_open())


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


## The friendliest screen in town: wide white head, laughing eyes, stethoscope.
func _draw_webbi() -> void:
	var shell: Color = _color("color", "#eef0f1")
	var teal: Color = Color(0.16, 0.50, 0.49)
	var glow: Color = Color(0.49, 0.80, 0.82)
	var nod: Vector2 = Vector2(sin(_time * 0.8) * 3.0, sin(_time * 1.5) * 2.0)
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(_bust(Vector2(65 * side, -20), Vector2(16, 40)), Painter.OUTLINE)
		draw_colored_polygon(_bust(Vector2(65 * side, -20), Vector2(14, 38)), shell.darkened(0.12))
		draw_rect(Rect2(65 * side - 14, -14, 28, 9), teal)
	draw_colored_polygon(_bust(Vector2(0, -14), Vector2(53, 56)), Painter.OUTLINE)
	draw_colored_polygon(_bust(Vector2(0, -14), Vector2(51, 54)), shell)
	draw_colored_polygon(_bust(Vector2(-39, -10), Vector2(11, 44)), shell.darkened(0.08))
	draw_rect(Rect2(-24, -76, 48, 14), teal)
	draw_line(Vector2(-24, -63), Vector2(24, -63), teal.darkened(0.4), 3.0)
	# The stethoscope hangs over the shoulders, its ends at different heights.
	var tube: Color = teal.darkened(0.15)
	draw_polyline(PackedVector2Array([Vector2(-22, -64), Vector2(-32, -52), Vector2(-37, -36), Vector2(-37, -20)]), tube, 4.0, true)
	draw_polyline(PackedVector2Array([Vector2(22, -64), Vector2(33, -50), Vector2(39, -34), Vector2(38, -22), Vector2(32, -8)]), tube, 4.0, true)
	draw_line(Vector2(38, -22), Vector2(45, -8), tube, 3.0)
	draw_circle(Vector2(32, -7), 3.5, Color(0.62, 0.65, 0.68))
	draw_circle(Vector2(45, -7), 3.5, Color(0.62, 0.65, 0.68))
	draw_circle(Vector2(-37, -14), 10.0, Color(0.50, 0.53, 0.56))
	draw_circle(Vector2(-37, -14), 7.0, Color(0.82, 0.84, 0.86))
	draw_circle(Vector2(0, -26), 17.0, teal)
	draw_rect(Rect2(-10, -29, 20, 6), Color.WHITE)
	draw_rect(Rect2(-3, -36, 6, 20), Color.WHITE)
	var head: Vector2 = nod + Vector2(0, -124)
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(CreatureArt.block(head + Vector2(69 * side, 2), Vector2(9, 22)), teal.darkened(0.25))
		draw_colored_polygon(CreatureArt.block(head + Vector2(71 * side, 2), Vector2(5, 16)), glow.darkened(0.15))
	draw_colored_polygon(CreatureArt.block(head, Vector2(68, 54)), Painter.OUTLINE)
	draw_colored_polygon(CreatureArt.block(head, Vector2(65, 51)), shell)
	draw_colored_polygon(_oval(head + Vector2(-18, -42), Vector2(24, 4)), Color.WHITE)
	draw_colored_polygon(CreatureArt.block(head + Vector2(0, 2), Vector2(53, 36)), Color(0.06, 0.07, 0.09))
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = head + Vector2(25 * side, 0)
		if _blink():
			draw_line(eye + Vector2(-10, -4), eye + Vector2(10, -4), glow, 4.0)
		else:
			draw_arc(eye, 11.0, PI + 0.15, TAU - 0.15, 14, glow, 5.0, true)
	var open: float = _mouth_open()
	draw_arc(head + Vector2(0, 8), 13.0, 0.3, PI - 0.3, 14, glow, 5.0 + open * 0.5, true)


## Soft block that ends at the lower edge of the picture.
func _bust(middle: Vector2, radius: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = CreatureArt.block(middle, radius)
	for i: int in out.size():
		out[i].y = minf(out[i].y, 0.0)
	return out


## Smooth head, dark glass, and a face that means it.
func _draw_android() -> void:
	var shell: Color = _color("color", "#dfe3e6")
	var glass: Color = Color(0.07, 0.09, 0.11)
	var friendly: bool = look.has("badge")
	var glow: Color = Color(0.45, 1.0, 0.70) if friendly else Color(1.0, 0.35, 0.22)
	var nod: Vector2 = Vector2(sin(_time * 0.8) * 3.0, sin(_time * 1.5) * 2.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-78, 0), Vector2(-66, -40), Vector2(-30, -58), Vector2(30, -58), Vector2(66, -40), Vector2(78, 0)]), shell.darkened(0.08))
	draw_colored_polygon(PackedVector2Array([Vector2(-78, 0), Vector2(-66, -40), Vector2(-40, -54), Vector2(-44, 0)]), shell.darkened(0.3))
	draw_line(Vector2(0, -50), Vector2(0, 0), glass, 2.0)
	draw_rect(Rect2(-11, -76, 22, 24), glass)
	draw_colored_polygon(_oval(nod + Vector2(0, -114), Vector2(42, 50)), Painter.OUTLINE)
	draw_colored_polygon(_oval(nod + Vector2(0, -114), Vector2(39, 47)), shell)
	draw_colored_polygon(_oval(nod + Vector2(-14, -140), Vector2(14, 12)), shell.lightened(0.6))
	draw_colored_polygon(_oval(nod + Vector2(0, -110), Vector2(32, 36)), glass)
	for side: float in [-1.0, 1.0]:
		var eye: Vector2 = nod + Vector2(13 * side, -118)
		if _blink():
			draw_line(eye + Vector2(-6, 0), eye + Vector2(6, 0), glow, 3.0)
		elif friendly:
			draw_arc(eye + Vector2(0, 4), 7.0, PI + 0.2, TAU - 0.2, 10, glow, 4.0)
		else:
			draw_line(eye + Vector2(-7, -4 * side), eye + Vector2(7, 4 * side), glow, 5.0)
	var mouth: float = _mouth_open()
	if friendly:
		draw_arc(nod + Vector2(0, -104), 12.0, 0.3, PI - 0.3, 12, glow, 3.0 + mouth * 0.4)
	else:
		draw_line(nod + Vector2(-10, -93), nod + Vector2(10, -93), glow, 3.0 + mouth * 0.4)
	if friendly:
		draw_rect(Rect2(22, -40, 44, 24), Color(0.95, 0.95, 0.92))
		draw_string(UiKit.body_font(), Vector2(24, -22), str(look["badge"]), HORIZONTAL_ALIGNMENT_CENTER, 40, 17 if str(look["badge"]).length() < 6 else 13, Color(0.12, 0.16, 0.2))
		draw_rect(Rect2(-50, -36, 22, 6), Color(0.80, 0.14, 0.12))
		draw_rect(Rect2(-42, -44, 6, 22), Color(0.80, 0.14, 0.12))
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(18, -44), Vector2(70, -48), Vector2(72, -14), Vector2(20, -10)]), Color(0.95, 0.80, 0.18))
		draw_string(UiKit.body_font(), Vector2(22, -21), "19,90", HORIZONTAL_ALIGNMENT_CENTER, 48, 21, Color(0.70, 0.10, 0.08))


func _draw_animal() -> void:
	var fur: Color = _color("color", "#6b4a34")
	var boar: bool = look["kind"] == "boar"
	var nod: Vector2 = Vector2(0, sin(_time * 1.6) * 3.0)
	draw_colored_polygon(_oval(Vector2(0, -10), Vector2(78, 52)), fur.darkened(0.3))
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([nod + Vector2(28 * side, -134), nod + Vector2(56 * side, -172 if boar else -118), nod + Vector2(50 * side, -110 if boar else -66)]), fur.darkened(0.25))
	draw_colored_polygon(_oval(nod + Vector2(0, -104), Vector2(50, 52)), fur)
	draw_colored_polygon(_oval(nod + Vector2(0, -76), Vector2(28, 26)), fur.lightened(0.15))
	draw_colored_polygon(_oval(nod + Vector2(0, -80), Vector2(17, 11) if boar else Vector2(11, 8)), Color(0.72, 0.45, 0.42) if boar else Color(0.08, 0.07, 0.07))
	for side: float in [-1.0, 1.0]:
		if boar:
			draw_line(nod + Vector2(20 * side, -62), nod + Vector2(32 * side, -92), Color(0.90, 0.86, 0.72), 7.0)
			draw_circle(nod + Vector2(6 * side, -80), 3, Color(0.25, 0.10, 0.10))
		if _blink():
			draw_line(nod + Vector2(16 * side, -118), nod + Vector2(28 * side, -118), Painter.OUTLINE, 3.0)
		else:
			draw_circle(nod + Vector2(22 * side, -118), 6, Painter.OUTLINE)
			draw_circle(nod + Vector2(23 * side, -120), 2, Color.WHITE)
	draw_line(nod + Vector2(-10, -58 + _mouth_open() * 0.5), nod + Vector2(10, -58 + _mouth_open() * 0.5), Color(0.25, 0.08, 0.08), 4.0 + _mouth_open() * 0.6)


## The lady of the lake: wet hair, green light and too many teeth.
func _draw_nymph() -> void:
	var water: Color = _color("color", "#3f8f9a")
	var sway: float = sin(_time * 0.8) * 4.0
	for i: int in 9:
		var x: float = -48.0 + i * 12.0
		draw_line(Vector2(x * 0.7 + sway, -158), Vector2(x * 1.3 + sin(_time + i) * 5.0, -20), water.darkened(0.45 + 0.08 * (i % 3)), 13.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-52, 0), Vector2(-34, -52), Vector2(34, -52), Vector2(52, 0)]), water.darkened(0.2))
	draw_colored_polygon(_oval(Vector2(sway, -106), Vector2(33, 44)), water.lightened(0.42))
	draw_colored_polygon(PackedVector2Array([Vector2(-34 + sway, -110), Vector2(-20 + sway, -152), Vector2(22 + sway, -152), Vector2(34 + sway, -112), Vector2(14 + sway, -138), Vector2(-12 + sway, -140)]), water.darkened(0.5))
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(14 * side + sway, -110), 9, Color(0.03, 0.08, 0.09))
		if not _blink():
			draw_circle(Vector2(14 * side + sway, -110), 4, Color(0.70, 1.0, 0.85))
	draw_colored_polygon(_oval(Vector2(sway, -80), Vector2(15, 4.0 + _mouth_open() * 0.7)), Color(0.04, 0.12, 0.13))
	for i: int in 6:
		draw_line(Vector2(-10 + i * 4 + sway, -83), Vector2(-10 + i * 4 + sway, -79), Color(0.95, 0.95, 0.88), 2.0)
	for i: int in 4:
		var drop: float = fmod(_time * 22.0 + i * 31.0, 120.0)
		draw_circle(Vector2(-50 + i * 34, -140 + drop), 2.5, Color(0.70, 0.90, 0.95, 0.7))


func _draw_object() -> void:
	draw_rect(Rect2(-50, -128, 100, 84), Color(0.17, 0.17, 0.14))
	draw_rect(Rect2(-44, -122, 88, 72), Color(0.05, 0.10, 0.06))
	draw_set_transform_matrix(get_draw_transform_for(Vector2.ZERO))
	for i: int in 5:
		draw_line(Vector2(-36, -112 + i * 13), Vector2(-36 + 30 + 40 * Painter.noise(Vector2i(i, 7)), -112 + i * 13), UiKit.GREEN_DIM, 3.0)
	if fmod(_time, 1.0) < 0.5:
		draw_rect(Rect2(28, -62, 7, 9), UiKit.GREEN)
