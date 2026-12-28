class_name CreatureArt
extends RefCounted

## Pictures of the figures that live outside the city: boars, mowers, divers the lady of the lake,
## the robots every company once hired, and what is left of the zoo.

const KINDS: Array[String] = ["boar", "mower", "diver", "nymph", "mortar", "android", "webbi", "penguin", "croc", "silverfish"]
const TUSK: Color = Color(0.90, 0.86, 0.72)


static func draw(view: UnitView, kind: String, color: Color, time: float) -> void:
	match kind:
		"boar": _draw_boar(view, color, time)
		"mower": _draw_mower(view, color, time)
		"diver": _draw_diver(view, color, time)
		"nymph": _draw_nymph(view, color, time)
		"mortar": _draw_mortar(view, color, time)
		"android": _draw_android(view, color, time)
		"webbi": _draw_webbi(view, color, time)
		"penguin": _draw_penguin(view, time)
		"croc": _draw_croc(view, color, time)
		"silverfish": _draw_silverfish(view, color, time)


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


## Slim robot with a dark glass face. "badge" is the name on its tag and a red cross, the others still wear the price.
static func _draw_android(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	var friendly: bool = view.unit.look.has("badge")
	var dark: Color = Color(0.13, 0.14, 0.16)
	var stride: float = sin(time * 9.0) * 4.0 if view.walking else 0.0
	for foot: float in [-1.0, 1.0]:
		var knee: Vector2 = Vector2(3.5 * foot + stride * foot * 0.6, -9)
		Painter.limb(view, Vector2(3.5 * foot, -18), knee, 4.0, color)
		Painter.limb(view, knee, Vector2(3.5 * foot + stride * foot, 0), 3.0, dark)
	var wave: float = sin(time * 5.0) * 4.0 if friendly and fmod(time, 9.0) < 1.6 else 0.0
	Painter.limb(view, Vector2(-7 * side, -32), Vector2(-10 * side, -20 - stride), 3.0, color.darkened(0.12))
	view.draw_colored_polygon(PackedVector2Array([Vector2(-8, -36), Vector2(8, -36), Vector2(6, -17), Vector2(-6, -17)]), Painter.OUTLINE)
	view.draw_colored_polygon(PackedVector2Array([Vector2(-7, -35), Vector2(7, -35), Vector2(5, -18), Vector2(-5, -18)]), color)
	view.draw_colored_polygon(PackedVector2Array([Vector2(-7, -35), Vector2(-2, -35), Vector2(-2, -18), Vector2(-5, -18)]), color.lightened(0.25))
	view.draw_line(Vector2(-5, -22), Vector2(5, -22), dark, 1.0)
	var hand: Vector2 = Vector2((13.0 + view.strike * 7.0) * side, -26 - absf(wave) * 2.5)
	Painter.limb(view, Vector2(7 * side, -32), hand, 3.0, color.darkened(0.05))
	view.draw_circle(hand, 2.0, dark)
	var head: Vector2 = Vector2(0, -44 + sin(time * 1.7) * 0.5)
	view.draw_line(Vector2(0, -36), head, dark, 3.0)
	view.draw_colored_polygon(_oval(head, Vector2(7, 8)), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(head, Vector2(6, 7)), color)
	view.draw_colored_polygon(_oval(head + Vector2(1.5 * side, 0), Vector2(4.5, 6)), dark)
	view.eye(head + Vector2(3 * side, -1), 1.0)
	view.eye(head + Vector2(0, -1), 1.0)
	if friendly:
		view.draw_rect(Rect2(-6, -32, 6, 4), Color(0.95, 0.95, 0.92))
		view.draw_line(Vector2(-3, -31.5), Vector2(-3, -28.5), Color(0.80, 0.14, 0.12), 1.0)
		view.draw_line(Vector2(-4.5, -30), Vector2(-1.5, -30), Color(0.80, 0.14, 0.12), 1.0)
		view.draw_line(head + Vector2(0, 3), head + Vector2(3 * side, 3), Color(0.45, 0.95, 0.65), 1.0)
	else:
		view.draw_rect(Rect2(1, -31, 7, 5), Color(0.95, 0.80, 0.18))
		view.draw_line(Vector2(2, -27), Vector2(7, -30), Color(0.75, 0.12, 0.10), 1.0)


## Round and white, a big screen for a face and a stethoscope around the neck.
static func _draw_webbi(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	var teal: Color = Color(0.16, 0.54, 0.52)
	var shade: Color = color.darkened(0.16)
	var stride: float = sin(time * 9.0) * 3.0 if view.walking else 0.0
	for foot: float in [-1.0, 1.0]:
		var toe: Vector2 = Vector2(4.0 * foot + stride * foot, -1)
		Painter.limb(view, Vector2(4.0 * foot, -13), toe, 5.0, shade)
		view.draw_line(toe + Vector2(-2.5, 0), toe + Vector2(2.5 + side, 0), teal, 2.0)
	var wave: float = absf(sin(time * 5.0)) * 9.0 if fmod(time, 9.0) < 1.6 else 0.0
	_draw_webbi_arm(view, Vector2(-9 * side, -26), Vector2(-12 * side, -14 - stride * 0.6), shade, teal)
	view.draw_colored_polygon(block(Vector2(0, -20), Vector2(10, 11)), Painter.OUTLINE)
	view.draw_colored_polygon(block(Vector2(0, -20), Vector2(9, 10)), color)
	view.draw_colored_polygon(block(Vector2(-6 * side, -20), Vector2(3, 8)), shade)
	var hand: Vector2 = Vector2((12.0 + view.strike * 8.0) * side, -14 - view.strike * 9.0 - wave)
	_draw_webbi_arm(view, Vector2(9 * side, -26), hand, color, teal)
	view.draw_line(Vector2(-4, -29), Vector2(-5, -20), teal.darkened(0.2), 1.0)
	view.draw_line(Vector2(4, -29), Vector2(5, -18), teal.darkened(0.2), 1.0)
	view.draw_circle(Vector2(-5, -19), 1.6, Color(0.62, 0.65, 0.68))
	view.draw_circle(Vector2(0, -20), 4.6, teal)
	view.draw_rect(Rect2(-2.5, -20.5, 5, 1), Color.WHITE)
	view.draw_rect(Rect2(-0.5, -22.5, 1, 5), Color.WHITE)
	var head: Vector2 = Vector2(0, -41 + sin(time * 1.7) * 0.6)
	view.draw_line(Vector2(-4, -30), Vector2(4, -30), teal, 3.0)
	for ear: float in [-1.0, 1.0]:
		view.draw_rect(Rect2(head + Vector2(13.0 * ear - 1.5, -4), Vector2(3, 8)), teal)
	view.draw_colored_polygon(block(head, Vector2(13, 10.5)), Painter.OUTLINE)
	view.draw_colored_polygon(block(head, Vector2(12, 9.5)), color)
	view.draw_colored_polygon(block(head + Vector2(side, 0.5), Vector2(9.5, 6.5)), Color(0.07, 0.08, 0.10))
	var glow: Color = Color(0.50, 0.92, 0.92)
	for eye: float in [-1.0, 1.0]:
		var at: Vector2 = head + Vector2(4.0 * eye + side * 1.5, 0)
		if fmod(time, 4.0) < 0.15:
			view.draw_line(at + Vector2(-2, -1), at + Vector2(2, -1), glow, 1.2)
		else:
			view.draw_arc(at, 2.0, PI, TAU, 6, glow, 1.4)
	view.draw_arc(head + Vector2(side * 1.5, 1.5), 2.6, 0.3, PI - 0.3, 6, glow, 1.4)


static func _draw_webbi_arm(view: UnitView, shoulder: Vector2, hand: Vector2, shell: Color, teal: Color) -> void:
	Painter.limb(view, shoulder, hand, 4.0, shell)
	var wrist: Vector2 = shoulder.lerp(hand, 0.72)
	var across: Vector2 = (hand - shoulder).normalized().orthogonal() * 2.5
	view.draw_line(wrist - across, wrist + across, teal, 2.0)
	view.draw_circle(hand, 2.3, shell)


## Rectangle with very soft corners.
static func block(middle: Vector2, radius: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for i: int in 24:
		var ray: Vector2 = Vector2.from_angle(TAU * i / 24.0)
		out.append(middle + Vector2(signf(ray.x) * sqrt(absf(ray.x)), signf(ray.y) * sqrt(absf(ray.y))) * radius)
	return out


## Dressed for a funeral at any time.
static func _draw_penguin(view: UnitView, time: float) -> void:
	var side: float = view.side()
	var tilt: float = sin(time * 9.0) * 2.0 if view.walking else sin(time * 1.4) * 0.6
	var black: Color = Color(0.10, 0.11, 0.14)
	for foot: float in [-1.0, 1.0]:
		view.draw_line(Vector2(3 * foot - 2, 0), Vector2(3 * foot + 3, 0), Color(0.90, 0.55, 0.14), 2.0)
	view.draw_colored_polygon(_oval(Vector2(tilt * 0.4, -10), Vector2(8, 11)), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(Vector2(tilt * 0.4, -10), Vector2(7, 10)), black)
	view.draw_colored_polygon(_oval(Vector2(tilt * 0.4 + 2 * side, -9), Vector2(4.5, 8)), Color(0.90, 0.90, 0.86))
	view.draw_line(Vector2(-6 * side + tilt * 0.4, -15), Vector2(-9 * side, -7 - absf(tilt)), black, 3.0)
	var head: Vector2 = Vector2(tilt, -23)
	view.draw_circle(head, 5.0, black)
	view.draw_line(head + Vector2(4 * side, 0), head + Vector2(9 * side, 1), Color(0.92, 0.60, 0.16), 2.0)
	view.draw_circle(head + Vector2(2 * side, -1), 1.2, Color.WHITE)


static func _draw_croc(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	view.draw_set_transform(Vector2.ZERO, 0.0, Vector2(side, 1.0))
	var stride: float = sin(time * 10.0) * 3.0 if view.walking else 0.0
	for x: float in [-9.0, 7.0]:
		Painter.limb(view, Vector2(x, -5), Vector2(x + (stride if x > 0.0 else -stride), 1), 3.0, color.darkened(0.3))
	view.draw_colored_polygon(PackedVector2Array([Vector2(-12, -10), Vector2(-32, -4 + sin(time * 2.0) * 2.0), Vector2(-12, -3)]), color.darkened(0.12))
	view.draw_colored_polygon(_oval(Vector2(-2, -7), Vector2(15, 7)), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(Vector2(-2, -7), Vector2(14, 6)), color)
	for i: int in 7:
		var root: Vector2 = Vector2(-13 + i * 4, -12 - sin(PI * i / 6.0) * 1.5)
		view.draw_colored_polygon(PackedVector2Array([root + Vector2(-2, 1), root + Vector2(0, -3), root + Vector2(2, 1)]), color.darkened(0.35))
	var gape: float = 2.0 + view.strike * 7.0 + (1.5 if fmod(time, 5.0) < 0.5 else 0.0)
	view.draw_colored_polygon(PackedVector2Array([Vector2(10, -12), Vector2(18, -13 - gape * 0.4), Vector2(33, -8 - gape), Vector2(12, -6)]), color.lightened(0.06))
	view.draw_colored_polygon(PackedVector2Array([Vector2(10, -6), Vector2(32, -5 + gape * 0.3), Vector2(12, -2)]), color.darkened(0.15))
	for i: int in 5:
		view.draw_line(Vector2(16 + i * 3.4, -7 - gape * i * 0.2), Vector2(17 + i * 3.4, -5), Color(0.93, 0.90, 0.80), 1.0)
	view.eye(Vector2(16, -14), 1.5)
	view.draw_set_transform(Vector2.ZERO)


## Lives on paper. This one has read a whole library.
static func _draw_silverfish(view: UnitView, color: Color, time: float) -> void:
	var side: float = view.side()
	for i: int in range(7, -1, -1):
		var share: float = i / 7.0
		var middle: Vector2 = Vector2((12.0 - share * 26.0) * side, -7 + sin(time * 7.0 - i * 0.8) * 1.6)
		var radius: Vector2 = Vector2(5.0, 8.0 - share * 5.5)
		for leg: float in [-1.0, 1.0]:
			view.draw_line(middle, middle + Vector2((sin(time * 14.0 + i) * 3.0 - 2.0) * side, 7.0 * leg * 0.5 + 6.0), color.darkened(0.5), 1.0)
		view.draw_colored_polygon(_oval(middle, radius + Vector2.ONE), Painter.OUTLINE)
		view.draw_colored_polygon(_oval(middle, radius), color.darkened(0.10 * (i % 2)))
		view.draw_line(middle + Vector2(-2, -radius.y * 0.6), middle + Vector2(2, -radius.y * 0.6), color.lightened(0.4), 1.0)
	for feeler: float in [-1.0, 1.0]:
		view.draw_line(Vector2(15 * side, -9), Vector2((27 + view.strike * 4.0) * side, -12 + feeler * 6.0 + sin(time * 5.0) * 2.0), color.lightened(0.2), 1.0)
		view.draw_line(Vector2(-14 * side, -6), Vector2(-27 * side, -6 + feeler * 5.0), color.lightened(0.1), 1.0)
	view.eye(Vector2(15 * side, -10), 1.2)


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
