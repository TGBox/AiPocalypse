class_name CreatureArt
extends RefCounted

## Pictures of the figures that live outside the city: boars, mowers, divers and the lady of the lake.

const KINDS: Array[String] = ["boar", "mower", "diver", "nymph", "mortar"]
const TUSK: Color = Color(0.90, 0.86, 0.72)


static func draw(view: UnitView, kind: String, color: Color, time: float) -> void:
	match kind:
		"boar": _draw_boar(view, color, time)
		"mower": _draw_mower(view, color, time)
		"diver": _draw_diver(view, color, time)
		"nymph": _draw_nymph(view, color, time)
		"mortar": _draw_mortar(view, color, time)


static func _draw_boar(view: UnitView, color: Color, time: float) -> void:
	var size: float = float(view.unit.look.get("size", 1.0))
	view.draw_set_transform(Vector2.ZERO, 0.0, Vector2(view.side() * size, size))
	var stride: float = sin(time * 12.0) * 4.0 if view.walking else 0.0
	for x: float in [-10.0, -6.0, 6.0, 10.0]:
		var swing: float = stride if x in [-10.0, 6.0] else -stride
		Painter.limb(view, Vector2(x, -8), Vector2(x + swing, 0), 3.0, color.darkened(0.4))
	view.draw_colored_polygon(_oval(Vector2(-1, -15), Vector2(17, 11)), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(Vector2(-1, -15), Vector2(16, 10)), color)
	view.draw_colored_polygon(_oval(Vector2(-3, -12), Vector2(11, 6)), color.darkened(0.18))
	for i: int in 9:
		var root: Vector2 = Vector2(-13 + i * 3, -21 - sin(PI * i / 8.0) * 4.0)
		view.draw_line(root, root + Vector2(-2, -5 - (i % 2) * 2), color.darkened(0.45), 1.0)
	var head: Vector2 = Vector2(15 + view.strike * 6.0, -13 + sin(time * 2.0))
	view.draw_circle(head, 8, Painter.OUTLINE)
	view.draw_circle(head, 7, color.lightened(0.05))
	Painter.limb(view, head + Vector2(3, 1), head + Vector2(10, 4), 5.0, color.lightened(0.1))
	view.draw_circle(head + Vector2(12, 4), 2.5, Color(0.72, 0.45, 0.42))
	view.draw_line(head + Vector2(7, 5), head + Vector2(10, -3), TUSK, 2.0)
	view.draw_colored_polygon(PackedVector2Array([head + Vector2(-4, -5), head + Vector2(-1, -13), head + Vector2(2, -5)]), color.darkened(0.25))
	view.draw_line(Vector2(-17, -17), Vector2(-21, -12 + sin(time * 6.0) * 2.0), color.darkened(0.3), 1.0)
	view.eye(head + Vector2(3, -2), 1.0)
	view.draw_set_transform(Vector2.ZERO)


static func _draw_mower(view: UnitView, color: Color, time: float) -> void:
	var shake: float = sin(time * 30.0) * 0.5
	Painter.box(view, Vector2(0, 2 + shake), Vector2(1.1, 0.9), 5, Color(0.16, 0.17, 0.16))
	Painter.box(view, Vector2(0, -3 + shake), Vector2(0.85, 0.7), 8, color)
	view.draw_line(Vector2(-7, -13 + shake), Vector2(5, -9 + shake), color.lightened(0.35), 2.0)
	var blade: float = 10.0 + view.strike * 7.0
	var spin: Vector2 = Vector2.from_angle(time * 25.0) * Vector2(blade, blade * 0.4)
	var hub: Vector2 = Vector2(9 * view.side(), 2)
	view.draw_line(hub - spin, hub + spin, Color(0.85, 0.88, 0.90, 0.8), 1.0)
	view.draw_circle(hub, 2, UnitView.DARK_METAL)
	view.draw_line(Vector2(-6, -10), Vector2(-9, -20), UnitView.DARK_METAL, 1.0)
	view.draw_circle(Vector2(-9, -21), 2, Color(1.0, 0.6, 0.1) if fmod(time, 0.8) < 0.4 else Color(0.35, 0.18, 0.04))
	view.eye(Vector2(5 * view.side(), -11), 2.0)


static func _draw_diver(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	var stride: float = sin(time * 5.0) * 3.0 if view.walking else 0.0
	for foot: float in [-1.0, 1.0]:
		Painter.limb(view, Vector2(5 * foot, -16), Vector2(6 * foot + stride * foot, -1), 6.0, color.darkened(0.35))
		view.draw_rect(Rect2(6 * foot + stride * foot - 5, -3, 10, 4), UnitView.DARK_METAL)
	view.draw_colored_polygon(_oval(Vector2(0, -25), Vector2(13, 14)), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(Vector2(0, -25), Vector2(12, 13)), color)
	view.draw_colored_polygon(_oval(Vector2(-3, -28), Vector2(6, 8)), color.lightened(0.14))
	var helmet: Vector2 = Vector2(0, -43 + sin(time * 1.5) * 0.6)
	view.draw_circle(helmet, 10, Painter.OUTLINE)
	view.draw_circle(helmet, 9, Color(0.70, 0.48, 0.24))
	view.draw_circle(helmet + Vector2(3 * side, 0), 6, UnitView.DARK_METAL)
	view.draw_circle(helmet + Vector2(3 * side, 0), 5, Color(0.12, 0.28, 0.33))
	view.draw_line(helmet + Vector2(3 * side, -5), helmet + Vector2(3 * side, 5), Color(0.55, 0.38, 0.2), 1.0)
	view.eye(helmet + Vector2(4 * side, 1), 2.0)
	var hand: Vector2 = Vector2((16 - view.strike * 4.0) * side, -27)
	Painter.limb(view, Vector2(10 * side, -31), hand, 5.0, color.darkened(0.15))
	view.draw_line(hand, hand + Vector2((15 + view.strike * 8.0) * side, -1), Color(0.78, 0.80, 0.80), 2.0)
	view.draw_line(helmet + Vector2(-8 * side, -4), Vector2(-15 * side, -20), Color(0.18, 0.16, 0.14), 2.0)
	for i: int in 3:
		var rise: float = fmod(time * 14.0 + i * 11.0, 32.0)
		view.draw_arc(helmet + Vector2(-9 * side + sin(rise * 0.4) * 2.0, -rise), 1.5, 0.0, TAU, 8, Color(0.7, 0.9, 1.0, 1.0 - rise / 32.0), 1.0)


## Throws wreaths. The next one is already loaded.
static func _draw_mortar(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	Painter.box(view, Vector2(0, 2), Vector2(1.2, 1.0), 9, UnitView.DARK_METAL)
	for i: int in 3:
		view.draw_circle(Vector2(-13 + i * 9, 3 + i * 3), 4, Color(0.12, 0.12, 0.12))
		view.draw_circle(Vector2(-13 + i * 9, 3 + i * 3), 1.5, color.lightened(0.2))
	Painter.box(view, Vector2(0, -7), Vector2(0.8, 0.8), 14, color)
	var root: Vector2 = Vector2(0, -20)
	var mouth: Vector2 = root + Vector2((20 - view.strike * 7.0) * side, -13 + view.strike * 4.0)
	Painter.limb(view, root, mouth, 9.0, color.darkened(0.25))
	view.draw_arc(mouth, 7.0, 0.0, TAU, 14, Color(0.20, 0.42, 0.18), 3.0)
	for i: int in 5:
		view.draw_circle(mouth + Vector2.from_angle(TAU * i / 5.0 + time * 0.3) * 7.0, 1.2, Color(0.85, 0.25, 0.25) if i % 2 == 0 else Color(0.92, 0.90, 0.80))
	view.draw_line(mouth + Vector2(2, 6), mouth + Vector2(4, 15 + sin(time * 2.0) * 2.0), Color(0.88, 0.85, 0.95), 2.0)
	view.eye(Vector2(6 * side, -24), 2.5)


## A column of water that would like to be a woman.
static func _draw_nymph(view: UnitView, color: Color, time: float) -> void:
	for i: int in 3:
		view.draw_arc(Vector2.ZERO, 12.0 + fmod(time * 5.0 + i * 5.0, 15.0), 0.0, TAU, 20, Color(color.lightened(0.4), 0.25), 1.0)
	var left: PackedVector2Array = PackedVector2Array()
	var right: PackedVector2Array = PackedVector2Array()
	for i: int in 11:
		var height: float = i * 5.0
		var width: float = 11.0 - 6.0 * sin(PI * i / 13.0) + (3.0 if i in [6, 7] else 0.0)
		var sway: float = sin(time * 1.6 + i * 0.5) * 1.8
		left.append(Vector2(-width + sway, -height))
		right.insert(0, Vector2(width + sway, -height))
	left.append_array(right)
	view.draw_colored_polygon(left, Color(color, 0.72))
	view.draw_polyline(left, Color(color.lightened(0.5), 0.8), 1.0)
	var head: Vector2 = Vector2(sin(time * 1.6 + 5.5) * 1.8, -57)
	view.draw_circle(head, 8, Color(color.lightened(0.15), 0.85))
	for side: float in [-1.0, 1.0]:
		var hair: Vector2 = head + Vector2(7 * side, -3)
		view.draw_line(hair, hair + Vector2(4 * side + sin(time * 2.0 + side) * 2.0, 24), Color(0.25, 0.48, 0.30, 0.9), 2.0)
		view.draw_rect(Rect2(head + Vector2(3 * side - 1, -2), Vector2(2, 3)), Color(0.04, 0.12, 0.2))
	view.draw_arc(head + Vector2(0, 6), 3.0, PI + 0.4, TAU - 0.4, 6, Color(0.04, 0.12, 0.2), 1.0)
	for i: int in 5:
		var rise: float = fmod(time * 9.0 + i * 10.0, 48.0)
		view.draw_circle(Vector2(sin(i * 2.4) * 5.0, -rise), 1.0, Color(0.9, 1.0, 1.0, 0.7))


static func _oval(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 18:
		points.append(center + Vector2.from_angle(TAU * i / 18.0) * radius)
	return points
