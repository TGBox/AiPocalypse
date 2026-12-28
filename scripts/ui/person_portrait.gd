class_name PersonPortrait
extends RefCounted

## Draws head and shoulders of a person from the look data. The origin is the middle of the
## lower edge. Everything is painted from back to front: hair behind the body, body, neck,
## clothes, face, hair in front, glasses, hat.

const GOLD: Color = Color(0.84, 0.70, 0.34)
const LEATHER: Color = Color(0.24, 0.17, 0.11)
const DARK: Color = Color(0.15, 0.13, 0.12)
const BONE: Color = Color(0.88, 0.85, 0.75)
const HEAD: Vector2 = Vector2(0, -112)
const EYE_LINE: float = -116.0
const HEAD_SIZES: Dictionary = {"": Vector2(35, 45), "round": Vector2(39, 42), "square": Vector2(36, 44), "narrow": Vector2(30, 47)}


static func draw(item: CanvasItem, look: Dictionary, base: Transform2D, time: float, mouth_open: float) -> void:
	var sway: Transform2D = base * Transform2D(0.0, Vector2(sin(time * 0.9) * 2.0, sin(time * 1.3) * 1.5))
	var skin: Color = _color(look, "skin", "#d8a982")
	var hair: Color = _color(look, "hair", "#4a3826")
	var coat: Color = _color(look, "coat", "#6b6455")
	var hairdo: String = look.get("hairdo", "")
	var robe: bool = look.get("robe", false)
	var covered: bool = Appearance.covers_hair(look)
	if not robe:
		item.draw_set_transform_matrix(sway)
		_draw_back_hair(item, hair, hairdo, covered)
	var wide: float = clampf(float(look.get("build", 1.0)), 0.85, 1.25)
	item.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(wide, 1.0), 0.0, Vector2.ZERO))
	_draw_body(item, look, coat, skin)
	item.draw_set_transform_matrix(sway)
	_draw_face(item, look, skin, hair, time, mouth_open)
	if not robe:
		_draw_front_hair(item, hair, hairdo, covered)
		_draw_front_braids(item, hair, hairdo)
	_draw_glasses(item, look)
	if robe:
		_draw_hood(item, _color(look, "hat", "#2c263d"))
	elif Appearance.wears_hat(look):
		_draw_hat(item, _color(look, "hat", "#3a3a30"), str(look.get("hatkind", "cap")))


static func _color(look: Dictionary, key: String, fallback: String) -> Color:
	var text: String = str(look.get(key, ""))
	return Color(text if text != "" else fallback)


static func _oval(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		out.append(center + Vector2.from_angle(TAU * i / 24.0) * radius)
	return out


static func _shape(points: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, points.size(), 2):
		out.append(Vector2(float(points[i]), float(points[i + 1])))
	return out


## The same points once more on the other side.
static func _mirrored(points: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		out.append(Vector2(-point.x, point.y))
	return out


static func _both(item: CanvasItem, points: Array, color: Color) -> void:
	var shape: PackedVector2Array = _shape(points)
	item.draw_colored_polygon(shape, color)
	item.draw_colored_polygon(_mirrored(shape), color)


# --- Body and clothes ---------------------------------------------------------

static func _draw_body(item: CanvasItem, look: Dictionary, coat: Color, skin: Color) -> void:
	item.draw_colored_polygon(_shape([-85, 0, -78, -34, -62, -47, -24, -62, 24, -62, 62, -47, 78, -34, 85, 0]), coat)
	item.draw_colored_polygon(_shape([-85, 0, -78, -34, -62, -47, -40, -55, -46, 0]), coat.darkened(0.3))
	item.draw_line(Vector2(56, 0), Vector2(52, -26), coat.darkened(0.3), 2.0)
	item.draw_colored_polygon(_shape([-22, -62, 0, -30, 22, -62]), coat.darkened(0.5))
	_draw_undershirt(item, look)
	item.draw_colored_polygon(_shape([-15, -80, 15, -80, 16, -60, 0, -50, -16, -60]), skin.darkened(0.25))
	_draw_clothes(item, look, coat)
	_draw_extra(item, str(look.get("extra", "")))


## Whatever fills the neckline, so that the neck ends on cloth.
static func _draw_undershirt(item: CanvasItem, look: Dictionary) -> void:
	match str(look.get("wear", "")):
		"tie":
			item.draw_colored_polygon(_shape([-24, -62, 24, -62, 0, -18]), Color(0.86, 0.84, 0.78))
		"labcoat":
			item.draw_colored_polygon(_shape([-26, -62, 26, -62, 12, 0, -12, 0]), _color(look, "scarf", "#5c7a4a"))
		"leather", "coat":
			item.draw_colored_polygon(_shape([-24, -62, 24, -62, 10, 0, -10, 0]), _color(look, "scarf", "#8a8478").darkened(0.25))
		"suspenders":
			item.draw_colored_polygon(_shape([-20, -62, 20, -62, 0, -38]), Color(0.70, 0.66, 0.56))


static func _draw_clothes(item: CanvasItem, look: Dictionary, coat: Color) -> void:
	var accent: Color = _color(look, "scarf", "#a0402c")
	match str(look.get("wear", "")):
		"tie":
			_both(item, [15, -66, 26, -60, 12, -44, 0, -54], Color(0.92, 0.90, 0.84))
			item.draw_colored_polygon(_shape([-6, -55, 6, -55, 4, -46, -4, -46]), Color(0.42, 0.08, 0.08))
			item.draw_colored_polygon(_shape([-4, -46, 4, -46, 9, 0, -9, 0]), Color(0.55, 0.12, 0.12))
		"uniform":
			_both(item, [12, -66, 25, -62, 21, -50, 3, -52], coat.lightened(0.16))
			for side: float in [-1.0, 1.0]:
				item.draw_line(Vector2(48 * side, -53), Vector2(74 * side, -40), GOLD, 8.0)
			for i: int in 3:
				item.draw_circle(Vector2(0, -38 + i * 14), 4, GOLD)
		"suspenders":
			_both(item, [12, -66, 24, -61, 17, -47, 0, -54], coat.lightened(0.14))
			for side: float in [-1.0, 1.0]:
				item.draw_line(Vector2(37 * side, -56), Vector2(30 * side, 0), LEATHER, 9.0)
				item.draw_rect(Rect2(33 * side - 5, -30, 10, 7), GOLD)
		"scarf":
			item.draw_colored_polygon(_shape([20, -60, 36, -56, 38, 0, 19, 0]), accent.darkened(0.22))
			for i: int in 3:
				item.draw_line(Vector2(20, -14 - i * 14), Vector2(37, -13 - i * 14), accent.lightened(0.2), 2.0)
			item.draw_colored_polygon(_shape([-33, -66, -22, -76, 0, -70, 22, -76, 33, -66, 35, -52, 14, -44, -14, -44, -35, -52]), accent)
			item.draw_line(Vector2(-31, -58), Vector2(31, -56), accent.darkened(0.25), 2.0)
		"rags":
			item.draw_line(Vector2(-60, -48), Vector2(40, 0), LEATHER, 9.0)
			item.draw_polyline(_shape([-24, -62, -16, -52, -9, -57, 0, -45, 8, -54, 15, -50, 24, -62]), coat.lightened(0.3), 3.0)
			for i: int in 3:
				item.draw_line(Vector2(38 + i * 9, -40 + i * 7), Vector2(46 + i * 9, -32 + i * 7), coat.lightened(0.35), 2.0)
		"skirt":
			_both(item, [13, -66, 32, -59, 24, -44, 0, -50], coat.lightened(0.45))
			for i: int in 2:
				item.draw_circle(Vector2(0, -34 + i * 16), 3, coat.lightened(0.45))
		"coat":
			_both(item, [12, -68, 32, -62, 45, -50, 26, -12, 8, -30], coat.lightened(0.12))
			for i: int in 2:
				item.draw_circle(Vector2(20, -10 + i * 14), 3.5, LEATHER)
		"leather":
			_both(item, [12, -70, 30, -62, 38, -46, 14, -34, 8, -50], coat.lightened(0.1))
			for side: float in [-1.0, 1.0]:
				item.draw_line(Vector2(11 * side, -34), Vector2(12 * side, 0), GOLD.lightened(0.2), 2.0)
				for i: int in 3:
					item.draw_circle(Vector2((52 + i * 7) * side, -47 + i * 5), 2.4, Color(0.80, 0.80, 0.78))
			item.draw_line(Vector2(-60, -28), Vector2(-28, -24), coat.lightened(0.3), 2.0)
		"hoodie":
			item.draw_colored_polygon(_shape([-40, -56, -32, -76, -17, -72, -13, -58, 0, -46, 13, -58, 17, -72, 32, -76, 40, -56, 20, -36, -20, -36]), coat.lightened(0.12))
			item.draw_polyline(_shape([-17, -70, -13, -57, 0, -45, 13, -57, 17, -70]), coat.darkened(0.35), 2.5)
			for side: float in [-1.0, 1.0]:
				item.draw_line(Vector2(9 * side, -46), Vector2(11 * side, -14), accent.lightened(0.4), 2.5)
				item.draw_circle(Vector2(11 * side, -12), 3, accent)
		"stripes":
			for i: int in 3:
				var y: float = -40.0 + i * 17.0
				var reach: float = 71.0 + i * 5.0
				item.draw_colored_polygon(_shape([-reach, y + 3, 0, y + 7, reach, y + 3, reach + 2, y + 10, 0, y + 15, -reach - 2, y + 10]), accent)
			item.draw_colored_polygon(_shape([-20, -68, 0, -60, 20, -68, 23, -56, 0, -44, -23, -56]), accent)
		"labcoat":
			_both(item, [12, -68, 28, -62, 40, -48, 14, -20, 10, -48], Color(0.95, 0.95, 0.92))
			_both(item, [26, -62, 62, -47, 78, -34, 85, 0, 13, 0, 14, -20, 40, -48], Color(0.86, 0.87, 0.85))
			item.draw_rect(Rect2(38, -26, 20, 20), Color(0.72, 0.74, 0.73), false, 2.0)
			item.draw_line(Vector2(44, -34), Vector2(44, -20), Color(0.25, 0.35, 0.60), 3.0)
			for spot: Vector2 in [Vector2(-40, -20), Vector2(-33, -11), Vector2(-49, -8)]:
				item.draw_circle(spot, 4.5, Color(0.48, 0.08, 0.06, 0.75))
		"poncho":
			item.draw_colored_polygon(_shape([-95, 0, -72, -44, -26, -66, 0, -48, 26, -66, 72, -44, 95, 0]), coat)
			for i: int in 3:
				var drop: float = i * 15.0
				item.draw_polyline(_shape([-80 - i * 4, -14 + drop, -28, -40 + drop, 0, -26 + drop, 28, -40 + drop, 80 + i * 4, -14 + drop]), accent if i != 1 else accent.lightened(0.4), 5.0)
		"":
			_both(item, [12, -66, 25, -61, 17, -46, 0, -53], coat.lightened(0.16))
			item.draw_line(Vector2(0, -50), Vector2(0, 0), coat.darkened(0.3), 2.0)
			for i: int in 3:
				item.draw_circle(Vector2(4, -40 + i * 15), 2.4, coat.lightened(0.4))
	if look.get("apron", false):
		for side: float in [-1.0, 1.0]:
			item.draw_line(Vector2(30 * side, -58), Vector2(26 * side, -28), Color(0.80, 0.77, 0.68), 5.0)
		item.draw_colored_polygon(_shape([-34, -30, 34, -30, 40, 0, -40, 0]), Color(0.88, 0.85, 0.76))
		item.draw_circle(Vector2(18, -12), 6, Color(0.45, 0.08, 0.05, 0.7))


static func _draw_extra(item: CanvasItem, extra: String) -> void:
	match extra:
		"teeth":
			item.draw_polyline(_shape([-24, -60, -17, -42, 0, -33, 17, -42, 24, -60]), LEATHER, 2.5)
			for spot: Vector2 in [Vector2(-19, -47), Vector2(-10, -38), Vector2(0, -33), Vector2(10, -38), Vector2(19, -47)]:
				item.draw_colored_polygon(PackedVector2Array([spot + Vector2(-4, -1), spot + Vector2(4, -1), spot + Vector2(1, 11)]), BONE)
		"flower":
			item.draw_line(Vector2(46, -30), Vector2(41, -8), Color(0.25, 0.42, 0.20), 3.0)
			for i: int in 6:
				item.draw_circle(Vector2(46, -32) + Vector2.from_angle(TAU * i / 6.0) * 7.0, 5, Color(0.93, 0.92, 0.88))
			item.draw_circle(Vector2(46, -32), 4.5, Color(0.90, 0.70, 0.20))
		"medal":
			item.draw_colored_polygon(_shape([36, -40, 50, -40, 47, -22, 39, -22]), Color(0.62, 0.14, 0.12))
			item.draw_line(Vector2(43, -40), Vector2(43, -22), Color(0.90, 0.88, 0.80), 4.0)
			item.draw_circle(Vector2(43, -15), 8, GOLD.darkened(0.3))
			item.draw_circle(Vector2(43, -15), 6, GOLD)
		"bandolier":
			item.draw_line(Vector2(48, -54), Vector2(-52, 6), LEATHER, 15.0)
			for i: int in 8:
				var spot: Vector2 = Vector2(42, -50).lerp(Vector2(-46, 2), i / 7.0)
				item.draw_line(spot + Vector2(-3, -6), spot + Vector2(3, 5), GOLD, 5.0)
				item.draw_line(spot + Vector2(-3, -6), spot + Vector2(-2, -4), Color(0.60, 0.28, 0.16), 5.0)
		"duck":
			item.draw_colored_polygon(_oval(Vector2(44, -14), Vector2(15, 10)), Color(0.96, 0.80, 0.18))
			item.draw_circle(Vector2(36, -27), 8, Color(0.98, 0.84, 0.24))
			item.draw_colored_polygon(_shape([30, -28, 20, -25, 30, -22]), Color(0.90, 0.42, 0.12))
			item.draw_circle(Vector2(35, -29), 1.8, DARK)


# --- Face ---------------------------------------------------------------------

static func _head_shape(face: String) -> PackedVector2Array:
	var radius: Vector2 = HEAD_SIZES.get(face, HEAD_SIZES[""])
	if face != "square":
		return _oval(HEAD, radius)
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		var way: Vector2 = Vector2.from_angle(TAU * i / 24.0)
		out.append(HEAD + Vector2(signf(way.x) * pow(absf(way.x), 0.62), signf(way.y) * pow(absf(way.y), 0.72)) * radius)
	return out


static func _draw_face(item: CanvasItem, look: Dictionary, skin: Color, hair: Color, time: float, mouth_open: float) -> void:
	var face: String = look.get("face", "")
	var mark: String = look.get("mark", "")
	var half: float = (HEAD_SIZES.get(face, HEAD_SIZES[""]) as Vector2).x
	for side: float in [-1.0, 1.0]:
		item.draw_circle(Vector2(half * side, -110), 7, skin.darkened(0.1 if side > 0.0 else 0.25))
	item.draw_colored_polygon(_head_shape(face), skin)
	var shade: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in _head_shape(face):
		if point.x < -half * 0.55:
			shade.append(point)
	shade.append(Vector2(-half * 0.68, -112))
	item.draw_colored_polygon(shade, skin.darkened(0.18))
	if look.get("extra", "") == "earring":
		item.draw_arc(Vector2(half + 1, -99), 5, 0, TAU, 14, GOLD, 2.5)
	_draw_mark(item, mark, skin)
	_draw_beard_shadow(item, look, hair)
	_draw_eyes(item, look, skin, hair, time)
	_draw_nose(item, str(look.get("nose", "")), skin)
	_draw_beard(item, Appearance.style(look, "beard", "full"), hair, half)
	_draw_mouth(item, str(look.get("mouth", "")), skin, mouth_open)
	_draw_moustache(item, Appearance.style(look, "beard", "full"), hair)
	if mark == "patch":
		item.draw_line(Vector2(-half, -128), Vector2(half - 1, -122), DARK, 3.0)
		item.draw_colored_polygon(_shape([3, -127, 26, -125, 25, -110, 15, -104, 5, -110]), DARK)


static func _draw_mark(item: CanvasItem, mark: String, skin: Color) -> void:
	match mark:
		"scar":
			item.draw_line(Vector2(19, -134), Vector2(24, -90), skin.lerp(Color(0.62, 0.18, 0.16), 0.55), 3.0)
			for i: int in 4:
				item.draw_line(Vector2(16 + i, -128 + i * 11), Vector2(25 + i, -130 + i * 11), skin.darkened(0.35), 1.5)
		"freckles":
			for i: int in 14:
				var spot: Vector2 = Vector2(-21 + Painter.noise(Vector2i(i, 3)) * 42.0, -106 + Painter.noise(Vector2i(i, 4)) * 11.0)
				item.draw_circle(spot, 1.4, skin.lerp(Color(0.50, 0.22, 0.10), 0.6))
		"burn":
			item.draw_colored_polygon(_shape([8, -148, 22, -143, 31, -126, 32, -104, 25, -88, 17, -96, 21, -108, 12, -122]), skin.lerp(Color(0.66, 0.22, 0.18), 0.55))
			for spot: Vector2 in [Vector2(20, -134), Vector2(27, -112), Vector2(24, -98)]:
				item.draw_circle(spot, 3.5, skin.lerp(Color(0.80, 0.42, 0.36), 0.7))
		"plaster":
			item.draw_line(Vector2(12, -101), Vector2(28, -92), Color(0.90, 0.76, 0.58), 8.0)
			item.draw_line(Vector2(18, -98), Vector2(23, -95), Color(0.98, 0.90, 0.78), 6.0)
		"tattoo":
			var ink: Color = skin.lerp(Color(0.10, 0.18, 0.30), 0.75)
			item.draw_polyline(_shape([22, -132, 29, -122, 23, -112, 29, -102, 22, -92]), ink, 3.0)
			item.draw_line(Vector2(17, -102), Vector2(17, -94), ink, 2.5)
			item.draw_line(Vector2(13.5, -100), Vector2(20.5, -100), ink, 2.5)
		"stitches":
			var thread: Color = Color(0.16, 0.10, 0.10)
			item.draw_polyline(_shape([-24, -140, -8, -136, 8, -141, 24, -136]), skin.lerp(Color(0.60, 0.15, 0.15), 0.6), 2.5)
			for i: int in 7:
				item.draw_line(Vector2(-21 + i * 7, -143), Vector2(-20 + i * 7, -133), thread, 1.8)
		"soot":
			for smear: Vector3 in [Vector3(20, -98, 9), Vector3(-14, -140, 8), Vector3(12, -132, 5), Vector3(-18, -92, 6)]:
				item.draw_colored_polygon(_oval(Vector2(smear.x, smear.y), Vector2(smear.z, smear.z * 0.55)), Color(0.08, 0.07, 0.06, 0.45))


static func _draw_eyes(item: CanvasItem, look: Dictionary, skin: Color, hair: Color, time: float) -> void:
	var kind: String = look.get("eyes", "")
	var iris: Color = _color(look, "iris", "#26211f")
	var tall: float = {"tired": 3.6, "wide": 7.5, "narrow": 3.0}.get(kind, 5.0)
	var closed: bool = fmod(time, 3.7) < 0.13
	var glance: float = sin(time * 0.7) * 2.0
	for side: float in [-1.0, 1.0]:
		var at: Vector2 = Vector2(14 * side, EYE_LINE)
		var glass: bool = kind == "glass" and side > 0.0
		if closed and not glass:
			item.draw_line(at + Vector2(-7, 0), at + Vector2(7, 0), skin.darkened(0.5), 2.0)
		else:
			item.draw_colored_polygon(_oval(at, Vector2(8, tall)), Color(0.92, 0.90, 0.84))
			var pupil: Vector2 = at + (Vector2(3, -1.5) if glass else Vector2(glance, 0))
			item.draw_circle(pupil, minf(4.0, tall), Color(0.60, 0.82, 0.86) if glass else iris)
			item.draw_circle(pupil, minf(1.8, tall * 0.5), Color(0.05, 0.05, 0.05))
			item.draw_circle(pupil + Vector2(1.4, -1.4), 0.9, Color(1, 1, 1, 0.85))
			item.draw_line(at + Vector2(-8, -tall + 1), at + Vector2(8, -tall + 1), skin.darkened(0.42), 2.0)
		item.draw_line(at + Vector2(-6, 9), at + Vector2(6, 9), skin.darkened(0.42 if kind == "tired" else 0.25), 3.0 if kind == "tired" else 1.0)
	_draw_brows(item, str(look.get("brows", "")), kind, skin, hair.darkened(0.3))


static func _draw_brows(item: CanvasItem, brows: String, eyes: String, skin: Color, color: Color) -> void:
	var lift: float = {"wide": -4.0, "narrow": 3.0}.get(eyes, 0.0)
	var tilt: float = 3.0 if eyes == "narrow" else -1.0
	var width: float = {"thick": 6.5, "thin": 1.6}.get(brows, 3.2)
	if brows == "none":
		color = skin.darkened(0.16)
	for side: float in [-1.0, 1.0]:
		item.draw_line(Vector2(5 * side, -127 + lift + tilt), Vector2(23 * side, -127 + lift - tilt), color, width)
	if brows == "mono":
		item.draw_line(Vector2(-22, -127 + lift), Vector2(22, -127 + lift), color, 5.0)


static func _draw_nose(item: CanvasItem, nose: String, skin: Color) -> void:
	var line: Color = skin.darkened(0.35)
	match nose:
		"small":
			item.draw_polyline(_shape([-3, -102, 0, -98, 4, -101]), line, 2.0)
		"broad":
			item.draw_colored_polygon(_oval(Vector2(0, -101), Vector2(10, 6)), skin.darkened(0.08))
			item.draw_polyline(_shape([-2, -116, -5, -106, -10, -100, -5, -96, 0, -98, 5, -96, 10, -100]), line, 2.0)
		"hook":
			item.draw_colored_polygon(_shape([1, -119, 8, -108, 5, -93, -2, -96, -6, -98]), skin.lightened(0.08))
			item.draw_polyline(_shape([1, -120, 8, -109, 5, -93, -3, -97, -7, -98]), line, 2.0)
		"broken":
			item.draw_polyline(_shape([-1, -118, 5, -111, -5, -105, 4, -97, -3, -95]), line, 2.5)
			item.draw_line(Vector2(-6, -109), Vector2(6, -108), skin.lerp(Color(0.60, 0.15, 0.15), 0.5), 2.0)
		_:
			item.draw_polyline(_shape([1, -116, -6, -98, 3, -96]), line, 2.0)


static func _draw_mouth(item: CanvasItem, mouth: String, skin: Color, open: float) -> void:
	var inside: Color = Color(0.32, 0.10, 0.09)
	if open > 1.0 or mouth == "":
		item.draw_colored_polygon(_oval(Vector2(0, -83), Vector2(12, 2.0 + open * 0.6)), inside)
		if open > 4.0:
			item.draw_line(Vector2(-7, -86), Vector2(7, -86), BONE, 2.0)
			_draw_tooth(item, mouth)
		return
	match mouth:
		"smile":
			item.draw_colored_polygon(_shape([-14, -88, 0, -85, 14, -88, 8, -79, 0, -77, -8, -79]), inside)
			item.draw_colored_polygon(_shape([-11, -87, 0, -84.5, 11, -87, 8, -82.5, 0, -81, -8, -82.5]), BONE)
		"grim":
			item.draw_polyline(_shape([-13, -79, -6, -84, 6, -84, 13, -79]), inside, 3.0)
			item.draw_line(Vector2(-5, -75), Vector2(5, -75), skin.darkened(0.25), 1.5)
		_:
			item.draw_colored_polygon(_shape([-14, -87, 0, -85, 14, -87, 9, -79, 0, -77, -9, -79]), inside)
			item.draw_colored_polygon(_shape([-11, -86, 0, -84.5, 11, -86, 9, -82, 0, -80.5, -9, -82]), BONE)
			_draw_tooth(item, mouth)


static func _draw_tooth(item: CanvasItem, mouth: String) -> void:
	if mouth in ["gap", "gold"]:
		item.draw_rect(Rect2(2, -86, 5, 5), Color(0.22, 0.06, 0.06) if mouth == "gap" else GOLD.lightened(0.15))


# --- Beard and hair -----------------------------------------------------------

static func _draw_beard_shadow(item: CanvasItem, look: Dictionary, hair: Color) -> void:
	if Appearance.style(look, "beard", "full") == "stubble":
		item.draw_colored_polygon(_shape([-30, -98, -18, -93, 0, -95, 18, -93, 30, -98, 25, -80, 13, -70, 0, -67.5, -13, -70, -25, -80]), Color(hair, 0.30))


static func _draw_beard(item: CanvasItem, beard: String, hair: Color, half: float) -> void:
	match beard:
		"full":
			item.draw_colored_polygon(_shape([-half + 2, -104, -20, -92, 0, -95, 20, -92, half - 2, -104, 28, -78, 14, -62, 0, -56, -14, -62, -28, -78]), hair)
			item.draw_line(Vector2(-6, -66), Vector2(-3, -60), hair.lightened(0.16), 2.0)
		"long":
			item.draw_colored_polygon(_shape([-half + 2, -104, -20, -92, 0, -95, 20, -92, half - 2, -104, 30, -74, 24, -46, 9, -22, 0, -14, -9, -22, -24, -46, -30, -74]), hair)
			for x: float in [-12.0, 0.0, 12.0]:
				item.draw_line(Vector2(x, -70), Vector2(x * 0.6, -32), hair.lightened(0.14), 2.0)
		"goatee":
			item.draw_colored_polygon(_shape([-10, -76, 10, -76, 8, -62, 0, -54, -8, -62]), hair)
		"sideburns":
			_both(item, [half - 7, -122, half + 1, -120, half - 2, -94, 16, -82, 20, -96], hair)


static func _draw_moustache(item: CanvasItem, beard: String, hair: Color) -> void:
	match beard:
		"moustache":
			item.draw_colored_polygon(_shape([-19, -84, -12, -93, 0, -95, 12, -93, 19, -84, 8, -87, 0, -89, -8, -87]), hair)
		"handlebar":
			_both(item, [0, -94, 11, -92, 20, -89, 26, -97, 29, -94, 23, -83, 10, -87, 0, -88], hair)
		"full", "long":
			item.draw_colored_polygon(_shape([-17, -86, -11, -93, 0, -95, 11, -93, 17, -86, 7, -88, 0, -89, -7, -88]), hair.lightened(0.08))


## Hair behind the head and the shoulders. Hats flatten whatever would stick out on top.
static func _draw_back_hair(item: CanvasItem, hair: Color, hairdo: String, covered: bool) -> void:
	match hairdo:
		"bald", "buzz", "mohawk", "sidecut":
			if hairdo == "sidecut":
				item.draw_colored_polygon(_shape([0, -150, 40, -146, 50, -100, 47, -56, 24, -50, 10, -90]), hair.darkened(0.2))
			return
		"long":
			item.draw_colored_polygon(_shape([-45, -134, 45, -134, 54, -84, 52, -36, -52, -36, -54, -84]), hair.darkened(0.2))
		"bob":
			item.draw_colored_polygon(_shape([-44, -134, 44, -134, 50, -104, 47, -76, -47, -76, -50, -104]), hair.darkened(0.2))
		"tail":
			item.draw_polyline(_shape([-26, -150, -50, -140, -62, -104, -56, -70]), hair.darkened(0.2), 18.0)
		"bun":
			if not covered:
				item.draw_circle(Vector2(-10, -174), 19, hair.darkened(0.2))
				item.draw_arc(Vector2(-10, -174), 11, 0.4, 4.0, 12, hair.lightened(0.1), 2.0)
		"dreads":
			for i: int in 9:
				var x: float = -46.0 + i * 11.5
				item.draw_line(Vector2(x * 0.85, -134), Vector2(x * 1.12, -50 - (i % 3) * 7), hair.darkened(0.12 + 0.12 * (i % 2)), 9.0)
		"curls":
			for i: int in 13:
				var spot: Vector2 = Vector2(0, -118) + Vector2.from_angle(PI * (0.86 + i * 0.107)) * 45.0
				if not covered or spot.y > -140.0:
					item.draw_circle(spot, 15, hair.darkened(0.1 + 0.12 * (i % 2)))
		"wild":
			for i: int in 11:
				var way: Vector2 = Vector2.from_angle(PI * (0.92 + i * 0.116))
				var root: Vector2 = Vector2(0, -122) + way * 34.0
				if not covered or root.y > -132.0:
					item.draw_colored_polygon(PackedVector2Array([root + way.orthogonal() * 11.0, root + way * (26.0 + (i % 3) * 7.0), root - way.orthogonal() * 11.0]), hair.darkened(0.15))
	if not covered:
		item.draw_circle(Vector2(0, -122), 43, hair.darkened(0.12))
	else:
		item.draw_colored_polygon(_shape([-42, -138, 42, -138, 42, -112, 36, -98, -36, -98, -42, -112]), hair.darkened(0.12))


static func _draw_front_hair(item: CanvasItem, hair: Color, hairdo: String, covered: bool) -> void:
	var shine: Color = hair.lightened(0.18)
	match hairdo:
		"bald":
			item.draw_line(Vector2(-12, -148), Vector2(6, -150), Color(1, 1, 1, 0.25), 4.0)
			return
		"buzz":
			item.draw_colored_polygon(_shape([-35, -116, -34, -138, -22, -154, 0, -159, 22, -154, 34, -138, 35, -116, 29, -132, 16, -143, 0, -146, -16, -143, -29, -132]), Color(hair, 0.62))
			return
		"mohawk":
			item.draw_colored_polygon(_shape([-34, -118, -33, -138, -22, -153, 22, -153, 33, -138, 34, -118, 27, -136, -27, -136]), Color(hair, 0.28))
			if not covered:
				for i: int in 7:
					item.draw_colored_polygon(PackedVector2Array([Vector2(-15 + i * 4, -146), Vector2(-27 + i * 9, -190 + absi(i - 3) * 5), Vector2(-7 + i * 4, -146)]), hair if i % 2 == 0 else hair.darkened(0.2))
			item.draw_colored_polygon(_shape([-10, -154, 10, -154, 7, -138, 0, -134, -7, -138]), hair)
			return
		"sidecut":
			item.draw_colored_polygon(_shape([-35, -114, -34, -138, -24, -152, -10, -156, -14, -140, -29, -130]), Color(hair, 0.38))
			item.draw_colored_polygon(_shape([-20, -152, -4, -166, 22, -163, 40, -146, 46, -112, 43, -76, 33, -84, 34, -114, 26, -132, 4, -142]), hair)
			item.draw_line(Vector2(6, -154), Vector2(34, -132), shine, 3.0)
			return
		"parted":
			item.draw_colored_polygon(_shape([-37, -114, -36, -144, -18, -161, -10, -154, -20, -142, -30, -130]), hair)
			item.draw_colored_polygon(_shape([-16, -161, 12, -166, 34, -150, 38, -114, 31, -128, 20, -138, -8, -146]), hair)
			item.draw_line(Vector2(-2, -156), Vector2(24, -147), shine, 3.0)
		"slick":
			item.draw_colored_polygon(_shape([-36, -112, -37, -138, -24, -158, 0, -166, 24, -158, 37, -138, 36, -112, 31, -134, 18, -149, 0, -153, -18, -149, -31, -134]), hair)
			for x: float in [-14.0, 0.0, 14.0]:
				item.draw_line(Vector2(x, -153), Vector2(x * 1.2, -161), shine, 2.0)
		"wild":
			item.draw_colored_polygon(_shape([-38, -112, -40, -146, -18, -166, 18, -166, 40, -146, 38, -112, 30, -130, 22, -122, 14, -139, 4, -126, -6, -142, -15, -126, -24, -138, -30, -122]), hair)
		"bob", "long":
			item.draw_colored_polygon(_shape([-40, -84, -43, -138, -26, -160, 0, -166, 26, -160, 43, -138, 40, -84, 33, -92, 32, -128, 22, -131, -22, -131, -32, -128, -33, -92]), hair)
			item.draw_line(Vector2(-24, -150), Vector2(14, -154), shine, 3.0)
		"curls", "dreads":
			item.draw_colored_polygon(_shape([-38, -112, -38, -146, -14, -164, 16, -164, 38, -146, 38, -112, 31, -134, -31, -134]), hair)
			for i: int in 6:
				item.draw_circle(Vector2(-28 + i * 11, -137 - absf(2.5 - i) * -1.5), 7, hair if i % 2 == 0 else hair.darkened(0.12))
		_:
			item.draw_colored_polygon(_shape([-37, -114, -35, -146, -12, -164, 16, -163, 36, -146, 37, -114, 30, -138, -14, -145, -29, -136]), hair)
			item.draw_line(Vector2(-16, -154), Vector2(12, -156), shine, 3.0)


## Braids fall over the shoulders, so they come after the clothes.
static func _draw_front_braids(item: CanvasItem, hair: Color, hairdo: String) -> void:
	var sides: Array[float] = []
	if hairdo == "braid":
		sides = [-1.0]
	elif hairdo == "pigtails":
		sides = [-1.0, 1.0]
	for side: float in sides:
		for i: int in 5:
			item.draw_circle(Vector2((40 + i * 1.5) * side, -98 + i * 14), 10.0 - i * 0.7, hair.darkened(0.1 + 0.13 * (i % 2)))
		item.draw_line(Vector2(41 * side, -35), Vector2(51 * side, -35), Color(0.66, 0.20, 0.16), 5.0)
		item.draw_colored_polygon(PackedVector2Array([Vector2(42 * side, -33), Vector2(51 * side, -33), Vector2(49 * side, -19)]), hair)


# --- Things on the head -------------------------------------------------------

static func _draw_glasses(item: CanvasItem, look: Dictionary) -> void:
	var kind: String = Appearance.style(look, "glasses", "round")
	var frame: Color = Color(0.20, 0.18, 0.15)
	match kind:
		"round":
			for side: float in [-1.0, 1.0]:
				item.draw_circle(Vector2(14 * side, -115), 10, Color(0.80, 0.92, 0.96, 0.18))
				item.draw_arc(Vector2(14 * side, -115), 11, 0, TAU, 20, frame, 2.5)
				item.draw_line(Vector2(25 * side, -117), Vector2(34 * side, -119), frame, 2.5)
			item.draw_line(Vector2(-3, -116), Vector2(3, -116), frame, 2.5)
		"taped":
			for side: float in [-1.0, 1.0]:
				item.draw_rect(Rect2(14 * side - 11, -124, 22, 17), Color(0.80, 0.92, 0.96, 0.18))
				item.draw_rect(Rect2(14 * side - 11, -124, 22, 17), frame, false, 3.0)
				item.draw_line(Vector2(25 * side, -120), Vector2(34 * side, -120), frame, 3.0)
			item.draw_rect(Rect2(-5, -122, 10, 9), Color(0.93, 0.91, 0.82))
			item.draw_line(Vector2(7, -122), Vector2(20, -109), Color(1, 1, 1, 0.55), 1.5)
		"sun":
			for side: float in [-1.0, 1.0]:
				item.draw_colored_polygon(_oval(Vector2(14 * side, -115), Vector2(12, 9)), Color(0.07, 0.07, 0.08))
				item.draw_line(Vector2(14 * side - 6, -119), Vector2(14 * side + 1, -112), Color(1, 1, 1, 0.3), 2.0)
				item.draw_line(Vector2(25 * side, -118), Vector2(34 * side, -120), frame, 3.0)
			item.draw_line(Vector2(-4, -118), Vector2(4, -118), frame, 3.0)
		"monocle":
			item.draw_circle(Vector2(14, -115), 11, Color(0.80, 0.92, 0.96, 0.22))
			item.draw_arc(Vector2(14, -115), 11.5, 0, TAU, 22, GOLD, 3.0)
			item.draw_polyline(_shape([24, -109, 31, -88, 28, -62, 34, -40]), GOLD.darkened(0.2), 1.5)
	if kind == "goggles" or look.get("goggles", false):
		item.draw_colored_polygon(_shape([-37, -148, 37, -148, 38, -138, -38, -138]), LEATHER)
		for side: float in [-1.0, 1.0]:
			item.draw_circle(Vector2(15 * side, -143), 13, Color(0.55, 0.38, 0.14))
			item.draw_circle(Vector2(15 * side, -143), 9, Color(0.35, 0.50, 0.52))
			item.draw_line(Vector2(15 * side - 4, -147), Vector2(15 * side + 1, -149), Color(1, 1, 1, 0.5), 2.0)


static func _draw_hood(item: CanvasItem, hood: Color) -> void:
	item.draw_colored_polygon(_shape([-50, -52, -50, -140, -26, -168, 0, -176, 26, -168, 50, -140, 50, -52, 33, -60, 36, -128, 22, -146, 0, -152, -22, -146, -36, -128, -33, -60]), hood)
	item.draw_polyline(_shape([-33, -60, -36, -128, -22, -146, 0, -152, 22, -146, 36, -128, 33, -60]), hood.lightened(0.16), 3.0)


static func _draw_hat(item: CanvasItem, color: Color, kind: String) -> void:
	match kind:
		"brim":
			item.draw_colored_polygon(_shape([-38, -146, -32, -182, -12, -192, 0, -186, 12, -192, 30, -184, 38, -146]), color)
			item.draw_colored_polygon(_shape([-38, -146, -36, -158, 36, -158, 38, -146]), color.darkened(0.5))
			item.draw_colored_polygon(_oval(Vector2(0, -144), Vector2(66, 9)), color.darkened(0.25))
		"top":
			item.draw_colored_polygon(_shape([-34, -146, -38, -198, 38, -198, 34, -146]), color)
			item.draw_colored_polygon(_shape([-35, -146, -36, -160, 36, -160, 35, -146]), Color(0.45, 0.10, 0.12))
			item.draw_line(Vector2(-24, -190), Vector2(-22, -166), color.lightened(0.25), 4.0)
			item.draw_colored_polygon(_oval(Vector2(0, -144), Vector2(56, 8)), color.darkened(0.3))
		"helmet":
			item.draw_colored_polygon(_shape([-46, -136, -42, -162, -20, -182, 20, -182, 42, -162, 46, -136]), color)
			item.draw_colored_polygon(_shape([-54, -141, 54, -141, 50, -132, -50, -132]), color.darkened(0.3))
			item.draw_line(Vector2(-22, -174), Vector2(6, -177), color.lightened(0.4), 5.0)
		"cook":
			for i: int in 4:
				item.draw_circle(Vector2(-30 + i * 20, -174 - (i % 2) * 5), 19, color)
			item.draw_colored_polygon(_shape([-39, -138, -38, -166, 38, -166, 39, -138, 0, -142]), color.darkened(0.12))
		"kerchief":
			item.draw_colored_polygon(_shape([-42, -112, -42, -148, -16, -168, 18, -168, 42, -148, 42, -112, 34, -134, 0, -146, -34, -134]), color)
			for spot: Vector2 in [Vector2(-20, -152), Vector2(4, -157), Vector2(26, -148)]:
				item.draw_circle(spot, 3.0, color.lightened(0.5))
			item.draw_colored_polygon(_shape([-41, -116, -60, -104, -52, -94, -40, -106]), color.darkened(0.2))
		"beanie":
			item.draw_colored_polygon(_shape([-40, -140, -36, -166, -16, -180, 16, -180, 36, -166, 40, -140]), color)
			for i: int in 5:
				item.draw_line(Vector2(-26 + i * 13, -142), Vector2(-18 + i * 9, -176), color.darkened(0.16), 2.0)
			item.draw_colored_polygon(_shape([-42, -134, -42, -148, 42, -148, 42, -134]), color.lightened(0.14))
			item.draw_circle(Vector2(0, -185), 11, color.lightened(0.35))
		"band":
			item.draw_colored_polygon(_shape([-38, -132, -38, -144, 38, -144, 38, -132, 0, -136]), color)
			item.draw_colored_polygon(_shape([36, -142, 58, -126, 52, -118, 37, -132]), color.darkened(0.2))
		"sieve":
			item.draw_colored_polygon(_shape([-46, -140, -40, -166, -20, -181, 20, -181, 40, -166, 46, -140]), Color(0.66, 0.68, 0.70))
			for row: int in 3:
				for i: int in 7 - row:
					item.draw_circle(Vector2(-33 + row * 5.5 + i * 11, -148 - row * 11), 2.6, Color(0.20, 0.20, 0.22))
			item.draw_line(Vector2(-50, -139), Vector2(50, -139), Color(0.82, 0.84, 0.86), 6.0)
			for side: float in [-1.0, 1.0]:
				item.draw_arc(Vector2(52 * side, -139), 8, 0, TAU, 14, Color(0.60, 0.62, 0.64), 3.5)
		"cone":
			item.draw_colored_polygon(_shape([-31, -144, -9, -200, 9, -200, 31, -144]), Color(0.92, 0.38, 0.10))
			item.draw_colored_polygon(_shape([-25, -159, -18, -177, 18, -177, 25, -159]), Color(0.92, 0.90, 0.84))
			item.draw_colored_polygon(_shape([-46, -148, 46, -148, 50, -137, -50, -137]), Color(0.72, 0.28, 0.08))
		_:
			item.draw_colored_polygon(_shape([-42, -140, -40, -164, -18, -176, 20, -175, 41, -162, 42, -140]), color)
			item.draw_colored_polygon(_shape([-40, -146, 42, -146, 56, -134, 0, -130, -40, -137]), color.darkened(0.35))
			item.draw_circle(Vector2(0, -175), 4, color.lightened(0.2))
