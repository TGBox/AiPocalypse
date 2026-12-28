class_name PersonArt
extends RefCounted

## Pictures of people on the map. Appearance lists what the look data may say about hair,
## hat, clothes and build. Everything is painted from back to front, and that order turns
## around when the person looks away from the camera.

const DARK_METAL: Color = Color(0.20, 0.21, 0.22)
const BLOOD: Color = Color(0.40, 0.05, 0.03)
const LEATHER: Color = Color(0.24, 0.17, 0.11)
const LIGHT_WOOD: Color = Color(0.42, 0.27, 0.15)
const FIREARMS: Array[String] = ["pistol", "rifle", "shotgun", "nailgun", "blower"]
const HIP: float = -15.0
const SHOULDER: float = -27.0


static func draw(view: UnitView, time: float) -> void:
	var look: Dictionary = view.unit.look
	var size: float = float(look.get("size", 1.0))
	var base: Transform2D = Transform2D(0.0, Vector2(view.side() * size, size), 0.0, Vector2.ZERO)
	view.draw_set_transform_matrix(base)
	var step: float = sin(time * 9.0) if view.walking else 0.0
	var breath: float = -absf(cos(time * 9.0)) * 1.2 if view.walking else sin(time * 1.7) * 0.5
	var chest: Vector2 = Vector2(step * 0.4, breath)
	var behind: bool = view.unit.facing in [3, 4]
	var armor: String = look.get("armor", "")
	var robe: bool = look.get("robe", false) or armor == "robe"
	var coat: Color = _coat(view, armor)
	var skin: Color = view.look_color("skin", "#d8a982")
	var wide: float = float(look.get("build", 1.0))
	var wear: String = look.get("wear", "")
	var free_hand: Vector2 = chest + Vector2(-6.0 * wide - step * 4.0, -14.0 + absf(step))
	_draw_arm(view, chest + Vector2(-5.0 * wide, SHOULDER + 2.0), free_hand, coat.darkened(0.3), skin.darkened(0.15))
	var head: Vector2 = chest + Vector2(1.0, -34.0)
	var gun_shoulder: Vector2 = chest + Vector2(5.0 * wide, SHOULDER + 2.5)
	if behind:
		_draw_weapon(view, gun_shoulder, coat.lightened(0.06), skin, time)
	else:
		_draw_loose_hair(view, head)
	view.draw_rect(Rect2(head + Vector2(-2, 3), Vector2(4, 5)), skin.darkened(0.3))
	if robe:
		_draw_robe(view, chest, coat, step, wide)
	else:
		_draw_legs(view, step, wear, coat)
		_draw_body(view, chest, coat, wide, wear, behind)
		_draw_armor(view, chest, armor, coat, wide)
		if behind and view.unit.is_hero:
			_draw_pack(view, chest)
		elif not behind:
			_draw_extra(view, chest, wide, str(look.get("extra", "")))
	_draw_head(view, head, skin, behind, time)
	if behind:
		_draw_loose_hair(view, head)
		_draw_hat(view, head, look, behind)
	else:
		_draw_weapon(view, gun_shoulder, coat.lightened(0.06), skin, time)
	view.draw_set_transform(Vector2.ZERO)


static func _coat(view: UnitView, armor: String) -> Color:
	match armor:
		"coat":
			return view.tinted(Color(0.30, 0.34, 0.26))
		"harness":
			return view.tinted(Color(0.62, 0.64, 0.66))
		"guard":
			return view.tinted(Color(0.24, 0.30, 0.36))
		"robe":
			return view.tinted(Color(0.36, 0.26, 0.20))
	if view.unit.look.get("wear", "") == "labcoat":
		return view.tinted(Color(0.84, 0.85, 0.82))
	return view.look_color("coat", "#6b6455")


static func _draw_arm(view: UnitView, shoulder: Vector2, hand: Vector2, sleeve: Color, skin: Color) -> void:
	var elbow: Vector2 = (shoulder + hand) / 2.0 + Vector2(-1.5, 1.0)
	view.draw_polyline(PackedVector2Array([shoulder, elbow, hand]), Painter.OUTLINE, 5.0)
	view.draw_polyline(PackedVector2Array([shoulder, elbow, hand]), sleeve, 3.0)
	view.draw_circle(hand, 1.8, skin)


static func _draw_legs(view: UnitView, step: float, wear: String, coat: Color) -> void:
	var trousers: Color = view.look_color("trousers", "#3d3830")
	for back: bool in [true, false]:
		var way: float = -step if back else step
		var hip: Vector2 = Vector2(-2.5 if back else 2.5, HIP)
		var foot: Vector2 = Vector2((-3.0 if back else 3.0) + way * 5.5, -2.0 - maxf(0.0, way) * 1.5 - (1.0 if back else 0.0))
		var knee: Vector2 = (hip + foot) / 2.0 + Vector2(1.2 + absf(way) * 1.2, 0)
		var cloth: Color = trousers.darkened(0.3) if back else trousers
		view.draw_polyline(PackedVector2Array([hip, knee, foot]), Painter.OUTLINE, 6.0)
		view.draw_polyline(PackedVector2Array([hip, knee, foot]), cloth, 4.0)
		view.draw_rect(Rect2(foot + Vector2(-3, -1), Vector2(8, 4)), Painter.OUTLINE)
		view.draw_rect(Rect2(foot + Vector2(-2, -1), Vector2(6, 3)), LEATHER.darkened(0.2) if back else LEATHER)
	if wear in ["skirt", "coat", "labcoat"]:
		var hem: float = -6.0 if wear == "skirt" else -4.0
		var swing: float = step * 1.5
		view.draw_colored_polygon(PackedVector2Array([Vector2(-6, HIP - 1), Vector2(6, HIP - 1), Vector2(9 + swing, hem), Vector2(-9 + swing, hem)]), Painter.OUTLINE)
		view.draw_colored_polygon(PackedVector2Array([Vector2(-5, HIP - 1), Vector2(5, HIP - 1), Vector2(8 + swing, hem - 1), Vector2(-8 + swing, hem - 1)]), coat.darkened(0.12))
		view.draw_line(Vector2(1, HIP), Vector2(2 + swing, hem - 1), coat.darkened(0.45), 1.0)


static func _torso(chest: Vector2, wide: float, grow: float) -> PackedVector2Array:
	var x: float = wide
	return PackedVector2Array([
		chest + Vector2(-5.0 * x - grow, HIP + 2.0 + grow), chest + Vector2(-6.5 * x - grow, SHOULDER + 3.0), chest + Vector2(-4.0 * x, SHOULDER - 1.0 - grow),
		chest + Vector2(4.0 * x, SHOULDER - 1.0 - grow), chest + Vector2(6.5 * x + grow, SHOULDER + 3.0), chest + Vector2(5.0 * x + grow, HIP + 2.0 + grow),
	])


static func _draw_body(view: UnitView, chest: Vector2, coat: Color, wide: float, wear: String, behind: bool) -> void:
	view.draw_colored_polygon(_torso(chest, wide, 1.0), Painter.OUTLINE)
	view.draw_colored_polygon(_torso(chest, wide, 0.0), coat)
	view.draw_colored_polygon(PackedVector2Array([
		chest + Vector2(-5.0 * wide, HIP + 2.0), chest + Vector2(-6.5 * wide, SHOULDER + 3.0), chest + Vector2(-4.0 * wide, SHOULDER - 1.0), chest + Vector2(-1.5 * wide, HIP + 2.0),
	]), coat.darkened(0.25))
	view.draw_line(chest + Vector2(-4.0 * wide, SHOULDER - 1.0), chest + Vector2(4.0 * wide, SHOULDER - 1.0), coat.lightened(0.18), 1.0)
	view.draw_rect(Rect2(chest + Vector2(-5.0 * wide, HIP), Vector2(10.0 * wide, 2)), LEATHER)
	if behind:
		view.draw_line(chest + Vector2(0, SHOULDER), chest + Vector2(0, HIP), coat.darkened(0.35), 1.0)
		if wear == "stripes":
			_draw_stripes(view, chest, wide)
		elif wear == "poncho":
			_draw_poncho(view, chest, coat, wide)
		return
	view.draw_rect(Rect2(chest + Vector2(1, HIP), Vector2(2, 2)), Color(0.75, 0.62, 0.30))
	match wear:
		"labcoat":
			view.draw_colored_polygon(PackedVector2Array([chest + Vector2(-1, SHOULDER - 1), chest + Vector2(5, SHOULDER - 1), chest + Vector2(2, SHOULDER + 6)]), view.look_color("scarf", "#5c7a4a"))
			view.draw_line(chest + Vector2(2, SHOULDER + 5), chest + Vector2(2, HIP), coat.darkened(0.35), 1.0)
			view.draw_circle(chest + Vector2(-2, SHOULDER + 8), 1.3, Color(BLOOD, 0.8))
		"leather":
			view.draw_colored_polygon(PackedVector2Array([chest + Vector2(-1, SHOULDER - 1), chest + Vector2(5, SHOULDER - 1), chest + Vector2(2, SHOULDER + 5)]), view.look_color("scarf", "#8a8478"))
			view.draw_line(chest + Vector2(2, SHOULDER + 4), chest + Vector2(2, HIP), Color(0.80, 0.78, 0.66), 1.0)
			for side: float in [-1.0, 1.0]:
				view.draw_rect(Rect2(chest + Vector2(5.0 * side * wide - 0.5, SHOULDER), Vector2(1.5, 1.5)), Color(0.85, 0.85, 0.82))
		"hoodie":
			view.draw_line(chest + Vector2(-4, SHOULDER - 1), chest + Vector2(5, SHOULDER - 1), coat.lightened(0.2), 3.0)
			for x: float in [0.0, 3.5]:
				view.draw_line(chest + Vector2(x, SHOULDER + 1), chest + Vector2(x, SHOULDER + 5), Color(0.90, 0.88, 0.80), 1.0)
			view.draw_line(chest + Vector2(-2, HIP - 3), chest + Vector2(5, HIP - 3), coat.darkened(0.3), 1.0)
		"stripes":
			_draw_stripes(view, chest, wide)
		"poncho":
			_draw_poncho(view, chest, coat, wide)
		"uniform", "coat":
			view.draw_line(chest + Vector2(1, SHOULDER), chest + Vector2(1, HIP), coat.darkened(0.4), 1.0)
			for i: int in 3:
				view.draw_rect(Rect2(chest + Vector2(2, SHOULDER + 2 + i * 3), Vector2(1, 1)), Color(0.88, 0.76, 0.42))
			if wear == "uniform":
				for side: float in [-1.0, 1.0]:
					view.draw_rect(Rect2(chest + Vector2(5.0 * side * wide - 1.5, SHOULDER - 1), Vector2(3, 2)), Color(0.80, 0.66, 0.30))
		"suspenders":
			for x: float in [-3.0, 4.0]:
				view.draw_line(chest + Vector2(x * wide, SHOULDER), chest + Vector2(x * wide * 0.8, HIP), LEATHER, 1.5)
		"tie":
			view.draw_colored_polygon(PackedVector2Array([chest + Vector2(-1, SHOULDER - 1), chest + Vector2(5, SHOULDER - 1), chest + Vector2(2, SHOULDER + 5)]), Color(0.86, 0.84, 0.78))
			view.draw_line(chest + Vector2(2, SHOULDER), chest + Vector2(2, SHOULDER + 8), Color(0.55, 0.12, 0.12), 2.0)
		"scarf":
			view.draw_line(chest + Vector2(-4, SHOULDER - 1), chest + Vector2(5, SHOULDER), view.look_color("scarf", "#a0402c"), 3.0)
			view.draw_line(chest + Vector2(4, SHOULDER), chest + Vector2(3, SHOULDER + 8), view.look_color("scarf", "#a0402c").darkened(0.15), 2.5)
		"rags":
			for i: int in 3:
				view.draw_line(chest + Vector2(-5 + i * 4, HIP), chest + Vector2(-4 + i * 4, HIP + 5), coat.darkened(0.2), 2.0)
			view.draw_line(chest + Vector2(-5, SHOULDER + 2), chest + Vector2(5, HIP - 2), LEATHER, 2.0)
		"skirt":
			view.draw_colored_polygon(PackedVector2Array([chest + Vector2(-1, SHOULDER - 1), chest + Vector2(4, SHOULDER - 1), chest + Vector2(2, SHOULDER + 3)]), coat.lightened(0.45))
		_:
			view.draw_line(chest + Vector2(1.5, SHOULDER), chest + Vector2(1.5, HIP), coat.darkened(0.3), 1.0)
	if view.unit.look.get("apron", false):
		var apron: Color = Color(0.88, 0.85, 0.76)
		view.draw_rect(Rect2(chest + Vector2(-2, SHOULDER + 4), Vector2(7, 9)), apron)
		view.draw_colored_polygon(PackedVector2Array([Vector2(-3, HIP), Vector2(6, HIP), Vector2(7, -6), Vector2(-3, -6)]), apron.darkened(0.06))
		view.draw_circle(Vector2(3, -10), 1.5, Color(BLOOD, 0.7))


static func _draw_stripes(view: UnitView, chest: Vector2, wide: float) -> void:
	for i: int in 3:
		var reach: float = (6.0 - i * 0.5) * wide
		view.draw_line(chest + Vector2(-reach, SHOULDER + 3 + i * 3.5), chest + Vector2(reach, SHOULDER + 3 + i * 3.5), view.look_color("scarf", "#a0402c"), 1.5)


static func _draw_poncho(view: UnitView, chest: Vector2, coat: Color, wide: float) -> void:
	var trim: Color = view.look_color("scarf", "#a0402c")
	var cloth: PackedVector2Array = PackedVector2Array([chest + Vector2(-8.5 * wide, HIP + 1), chest + Vector2(-4, SHOULDER - 1), chest + Vector2(4, SHOULDER - 1), chest + Vector2(8.5 * wide, HIP + 1), chest + Vector2(1, HIP + 6)])
	view.draw_colored_polygon(cloth, coat)
	view.draw_polyline(PackedVector2Array([cloth[0], cloth[4], cloth[3]]), trim, 1.5)
	view.draw_polyline(PackedVector2Array([chest + Vector2(-6.5 * wide, SHOULDER + 7), chest + Vector2(1, SHOULDER + 11), chest + Vector2(6.5 * wide, SHOULDER + 7)]), trim.lightened(0.2), 1.5)


## The backpack lies on top of everything the hero wears.
static func _draw_pack(view: UnitView, chest: Vector2) -> void:
	view.draw_rect(Rect2(chest + Vector2(-5, SHOULDER + 1), Vector2(10, 11)), Painter.OUTLINE)
	view.draw_rect(Rect2(chest + Vector2(-4, SHOULDER + 2), Vector2(8, 9)), Color(0.40, 0.34, 0.20))
	view.draw_line(chest + Vector2(-4, SHOULDER + 5), chest + Vector2(4, SHOULDER + 5), LEATHER, 1.0)


static func _draw_extra(view: UnitView, chest: Vector2, wide: float, extra: String) -> void:
	match extra:
		"teeth":
			for i: int in 3:
				view.draw_rect(Rect2(chest + Vector2(-1.0 + i * 2.0, SHOULDER + 2 + (i % 2)), Vector2(1, 2)), Color(0.92, 0.90, 0.80))
		"flower":
			view.draw_circle(chest + Vector2(4, SHOULDER + 4), 2.0, Color(0.93, 0.92, 0.88))
			view.draw_circle(chest + Vector2(4, SHOULDER + 4), 0.9, Color(0.90, 0.70, 0.20))
		"medal":
			view.draw_rect(Rect2(chest + Vector2(3, SHOULDER + 2), Vector2(2, 3)), Color(0.62, 0.14, 0.12))
			view.draw_circle(chest + Vector2(4, SHOULDER + 6), 1.4, Color(0.84, 0.70, 0.34))
		"bandolier":
			view.draw_line(chest + Vector2(5.0 * wide, SHOULDER), chest + Vector2(-4.5 * wide, HIP), LEATHER, 3.0)
			for i: int in 4:
				view.draw_rect(Rect2(chest + Vector2(5.0 * wide, SHOULDER).lerp(Vector2(-4.5 * wide, HIP), 0.15 + i * 0.22) - Vector2(0.5, 1), Vector2(1, 2)), Color(0.84, 0.70, 0.34))
		"duck":
			view.draw_circle(chest + Vector2(-3, HIP + 1), 2.6, Color(0.96, 0.80, 0.18))
			view.draw_circle(chest + Vector2(-1, HIP - 2), 1.7, Color(0.98, 0.84, 0.24))
			view.draw_rect(Rect2(chest + Vector2(0.5, HIP - 2), Vector2(1.5, 1)), Color(0.90, 0.42, 0.12))


static func _draw_armor(view: UnitView, chest: Vector2, armor: String, coat: Color, wide: float) -> void:
	if armor == "vest":
		var bright: Color = view.tinted(Color(0.93, 0.52, 0.12))
		view.draw_colored_polygon(_torso(chest, wide * 0.94, 0.0), bright)
		view.draw_rect(Rect2(chest + Vector2(-5.5, SHOULDER + 5), Vector2(11, 2)), Color(0.92, 0.92, 0.78))
		view.draw_line(chest + Vector2(1.5, SHOULDER), chest + Vector2(1.5, HIP), bright.darkened(0.45), 1.0)
		view.draw_rect(Rect2(chest + Vector2(-5, HIP), Vector2(10, 2)), LEATHER)
	elif armor in ["harness", "guard", "coat"]:
		view.draw_rect(Rect2(chest + Vector2(-5, SHOULDER + 5), Vector2(10, 1)), coat.darkened(0.35))
		for side: float in [-1.0, 1.0]:
			view.draw_circle(chest + Vector2(6.5 * side, SHOULDER + 1), 3.5, Painter.OUTLINE)
			view.draw_circle(chest + Vector2(6.5 * side, SHOULDER + 1), 2.5, coat.lightened(0.2))


static func _draw_robe(view: UnitView, chest: Vector2, coat: Color, step: float, wide: float) -> void:
	var swing: float = step * 1.5
	var hem: PackedVector2Array = PackedVector2Array([Vector2(-8 + swing, 0), Vector2(-3 + swing, 1), Vector2(3 + swing, 1), Vector2(8 + swing, 0)])
	var top: PackedVector2Array = PackedVector2Array([chest + Vector2(5.5 * wide, SHOULDER + 1), chest + Vector2(3, SHOULDER - 2), chest + Vector2(-3, SHOULDER - 2), chest + Vector2(-5.5 * wide, SHOULDER + 1)])
	var shape: PackedVector2Array = hem + top
	view.draw_colored_polygon(shape, coat)
	view.draw_colored_polygon(PackedVector2Array([hem[0], hem[1], top[2], top[3]]), coat.darkened(0.25))
	for x: float in [-1.0, 4.0]:
		view.draw_line(Vector2(x + swing, 0), chest + Vector2(x * 0.5, SHOULDER + 10), coat.darkened(0.35), 1.0)
	shape.append(shape[0])
	view.draw_polyline(shape, Painter.OUTLINE, 1.0)
	view.draw_line(chest + Vector2(-5.5, HIP), chest + Vector2(5.5, HIP + 1), Color(0.70, 0.62, 0.42), 1.5)
	view.draw_line(chest + Vector2(3, HIP + 1), Vector2(4 + swing, -5), Color(0.70, 0.62, 0.42), 1.0)


static func _draw_head(view: UnitView, at: Vector2, skin: Color, behind: bool, time: float) -> void:
	var look: Dictionary = view.unit.look
	var hair: Color = view.look_color("hair", "#4a3826")
	var hairdo: String = look.get("hairdo", "")
	var radius: Vector2 = {"round": Vector2(1.08, 0.97), "square": Vector2(1.04, 1.0), "narrow": Vector2(0.88, 1.06)}.get(look.get("face", ""), Vector2.ONE)
	var shaved: bool = hairdo in ["bald", "buzz", "mohawk"]
	var back: Color = skin if hairdo == "bald" else skin.lerp(hair, 0.55) if shaved else hair
	view.draw_colored_polygon(_oval(at, radius * 6.2), Painter.OUTLINE)
	view.draw_colored_polygon(_oval(at, radius * 5.2), back if behind else skin)
	if not behind:
		view.draw_arc(at, 4.4, PI * 0.55, PI * 1.25, 8, skin.darkened(0.2), 1.6)
		_draw_face(view, at, skin, hair, time)
		_draw_hair(view, at, skin, hair, hairdo)
		_draw_glasses(view, at, Appearance.style(look, "glasses", "round"))
	if look.get("goggles", false) or Appearance.style(look, "glasses", "round") == "goggles":
		view.draw_line(at + Vector2(-5, -4), at + Vector2(5, -4), LEATHER, 2.0)
		if not behind:
			for x: float in [0.0, 4.0]:
				view.draw_circle(at + Vector2(x, -4), 2.0, Color(0.75, 0.55, 0.2))
				view.draw_circle(at + Vector2(x, -4), 1.0, Color(0.45, 0.65, 0.68))
	if hairdo == "mohawk" and not Appearance.covers_hair(look):
		for i: int in 5:
			view.draw_line(at + Vector2(-4 + i * 2, -4), at + Vector2(-5 + i * 2, -10 + absi(i - 2)), hair, 2.0)
	if not behind:
		_draw_hat(view, at, look, behind)


static func _oval(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 16:
		out.append(center + Vector2.from_angle(TAU * i / 16.0) * radius)
	return out


static func _draw_face(view: UnitView, at: Vector2, skin: Color, hair: Color, time: float) -> void:
	var look: Dictionary = view.unit.look
	var mark: String = look.get("mark", "")
	match mark:
		"scar", "tattoo":
			view.draw_line(at + Vector2(4, -3), at + Vector2(4.5, 3), skin.lerp(Color(0.62, 0.16, 0.14) if mark == "scar" else Color(0.10, 0.18, 0.30), 0.7), 1.0)
		"burn":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(1, -5), at + Vector2(4.5, -2.5), at + Vector2(4.5, 3), at + Vector2(2.5, 1)]), skin.lerp(Color(0.66, 0.22, 0.18), 0.6))
		"soot":
			view.draw_circle(at + Vector2(3, 2), 1.7, Color(0.08, 0.07, 0.06, 0.5))
		"plaster":
			view.draw_line(at + Vector2(-2, 1.5), at + Vector2(0.5, 2.5), Color(0.95, 0.84, 0.66), 1.6)
		"freckles":
			for x: float in [-1.0, 1.0, 3.0]:
				view.draw_rect(Rect2(at + Vector2(x, 1.3), Vector2(0.7, 0.7)), skin.darkened(0.35))
		"stitches":
			view.draw_line(at + Vector2(-1, -3), at + Vector2(4, -2.5), Color(0.45, 0.12, 0.12), 1.0)
	var nose: String = look.get("nose", "")
	var length: float = {"small": 0.8, "broad": 1.8, "hook": 2.6}.get(nose, 1.5)
	view.draw_rect(Rect2(at + Vector2(5, 0), Vector2(length, 3 if nose == "hook" else 2)), skin.darkened(0.08))
	var eyes: String = look.get("eyes", "")
	if fmod(time, 4.3) > 0.12:
		for x: float in [0.0, 3.0]:
			if eyes == "wide":
				view.draw_rect(Rect2(at + Vector2(x - 0.5, -2), Vector2(2, 3)), Color(0.94, 0.92, 0.86))
			var tall: float = 1.0 if eyes in ["narrow", "tired"] else 2.0
			view.draw_rect(Rect2(at + Vector2(x, 1.0 - tall), Vector2(1, tall)), Color(0.62, 0.86, 0.90) if eyes == "glass" and x > 0.0 else Painter.OUTLINE)
	else:
		view.draw_line(at + Vector2(0, 0), at + Vector2(4, 0), skin.darkened(0.45), 1.0)
	var brows: String = look.get("brows", "")
	if brows in ["thick", "mono"]:
		view.draw_line(at + Vector2(-0.5, -2), at + Vector2(4.5, -2), hair.darkened(0.3), 1.2)
	if mark == "patch":
		view.draw_line(at + Vector2(-4.5, -3), at + Vector2(5, -1), DARK_METAL, 1.0)
		view.draw_rect(Rect2(at + Vector2(2.3, -1.6), Vector2(2.6, 2.8)), DARK_METAL)
	if look.get("mouth", "") in ["smile", "gap", "gold"]:
		view.draw_line(at + Vector2(0.5, 2.7), at + Vector2(4, 2.7), Color(0.92, 0.90, 0.80), 1.0)
	else:
		view.draw_line(at + Vector2(1, 3), at + Vector2(3.5, 3), skin.darkened(0.45), 1.0)
	_draw_beard(view, at, Appearance.style(look, "beard", "full"), hair)
	if look.get("extra", "") == "earring":
		view.draw_rect(Rect2(at + Vector2(-3, 2), Vector2(1.2, 1.8)), Color(0.88, 0.74, 0.36))


static func _draw_beard(view: UnitView, at: Vector2, beard: String, hair: Color) -> void:
	match beard:
		"full", "long":
			var tip: float = 8.0 if beard == "full" else 14.0
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-3.5, 1), at + Vector2(0, 2.5), at + Vector2(5, 2), at + Vector2(4.5, 6), at + Vector2(1, tip), at + Vector2(-2.5, 5.5)]), hair)
		"stubble":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-3.5, 1), at + Vector2(0, 2.5), at + Vector2(5, 2), at + Vector2(3.5, 4.4), at + Vector2(0.5, 5), at + Vector2(-2, 4.4)]), Color(hair, 0.35))
		"moustache", "handlebar":
			view.draw_line(at + Vector2(0, 2), at + Vector2(5, 2), hair, 1.5)
			if beard == "handlebar":
				view.draw_rect(Rect2(at + Vector2(-1, 0.6), Vector2(1, 1.4)), hair)
				view.draw_rect(Rect2(at + Vector2(5, 0.6), Vector2(1, 1.4)), hair)
		"goatee":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(1, 4), at + Vector2(4, 4), at + Vector2(2.5, 8)]), hair)
		"sideburns":
			view.draw_line(at + Vector2(-3, -1), at + Vector2(-1.8, 4), hair, 2.0)


static func _draw_glasses(view: UnitView, at: Vector2, kind: String) -> void:
	if not kind in ["round", "taped", "sun", "monocle"]:
		return
	var glass: Color = Color(0.08, 0.08, 0.09) if kind == "sun" else Color(0.80, 0.90, 0.94)
	if kind != "monocle":
		view.draw_rect(Rect2(at + Vector2(-1, -2), Vector2(3, 3)), glass)
		view.draw_line(at + Vector2(-5, -1), at + Vector2(6, -1), Painter.OUTLINE, 1.0)
	view.draw_rect(Rect2(at + Vector2(3, -2), Vector2(3, 3)), glass)
	if kind == "taped":
		view.draw_rect(Rect2(at + Vector2(1.8, -2), Vector2(1.4, 2)), Color(0.95, 0.93, 0.84))
	elif kind == "monocle":
		view.draw_rect(Rect2(at + Vector2(3, -2), Vector2(3, 3)), Color(0.84, 0.70, 0.34), false, 1.0)


## Everything that hangs down from the head. It lies behind the body or, seen from behind, on the back.
static func _draw_loose_hair(view: UnitView, at: Vector2) -> void:
	var look: Dictionary = view.unit.look
	if look.get("robe", false):
		return
	var hair: Color = view.look_color("hair", "#4a3826")
	var covered: bool = Appearance.covers_hair(look)
	match str(look.get("hairdo", "")):
		"long", "dreads":
			var strands: bool = look["hairdo"] == "dreads"
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.5, -3), at + Vector2(5, -3), at + Vector2(5, 9), at + Vector2(-7.5, 9)]), Painter.OUTLINE)
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-5.5, -3), at + Vector2(4, -3), at + Vector2(4, 8), at + Vector2(-6.5, 8)]), hair.darkened(0.15))
			for i: int in 4 if strands else 0:
				view.draw_line(at + Vector2(-4.5 + i * 2.5, 0), at + Vector2(-5 + i * 2.6, 9), hair.darkened(0.45), 1.0)
		"bob":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.8, -3), at + Vector2(5.6, -3), at + Vector2(5.2, 5), at + Vector2(-7, 5)]), Painter.OUTLINE)
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-5.8, -3), at + Vector2(4.6, -3), at + Vector2(4.2, 4), at + Vector2(-6, 4)]), hair.darkened(0.15))
		"sidecut":
			view.draw_line(at + Vector2(4.5, -3), at + Vector2(5.5, 5), Painter.OUTLINE, 4.0)
			view.draw_line(at + Vector2(4.5, -3), at + Vector2(5.5, 4.5), hair, 2.5)
		"braid", "pigtails":
			var sides: Array[float] = [-5.5]
			if look["hairdo"] == "pigtails":
				sides.append(5.5)
			for x: float in sides:
				for i: int in 4:
					view.draw_circle(at + Vector2(x, 1 + i * 3.4), 2.4, Painter.OUTLINE)
					view.draw_circle(at + Vector2(x, 1 + i * 3.4), 1.6, hair)
		"tail":
			view.draw_line(at + Vector2(-5, -2), at + Vector2(-8, 6), Painter.OUTLINE, 4.0)
			view.draw_line(at + Vector2(-5, -2), at + Vector2(-8, 5), hair, 2.5)
		"bun":
			if not covered:
				view.draw_circle(at + Vector2(-4, -6), 3.8, Painter.OUTLINE)
				view.draw_circle(at + Vector2(-4, -6), 2.9, hair)
		"curls", "wild":
			for i: int in 7:
				var spot: Vector2 = at + Vector2.from_angle(PI * (0.75 + i * 0.17)) * 6.0
				if covered and spot.y < at.y - 2.0:
					continue
				view.draw_circle(spot, 3.0, Painter.OUTLINE)
				view.draw_circle(spot, 2.2, hair)


static func _draw_hair(view: UnitView, at: Vector2, skin: Color, hair: Color, hairdo: String) -> void:
	match hairdo:
		"bald":
			view.draw_line(at + Vector2(-5, -1), at + Vector2(-4.5, 2), hair, 1.5)
			view.draw_line(at + Vector2(-2, -4), at + Vector2(0, -4.5), Color(1, 1, 1, 0.35), 1.0)
			return
		"buzz", "mohawk":
			hair = skin.lerp(hair, 0.55)
	var fringe: float = -1.5 if hairdo in ["long", "curls", "bob", "wild"] else -3.4 if hairdo in ["slick", "buzz", "mohawk"] else -2.5
	view.draw_colored_polygon(PackedVector2Array([
		at + Vector2(-5.2, 2), at + Vector2(-5.4, -2), at + Vector2(-3, -5), at + Vector2(1, -5.6), at + Vector2(4.4, -3.6), at + Vector2(4.6, fringe), at + Vector2(-1.5, fringe - 0.5), at + Vector2(-3, 1.5),
	]), hair)
	if hairdo == "sidecut":
		view.draw_line(at + Vector2(-4.6, 1), at + Vector2(-4, -3), skin.lerp(hair, 0.35), 2.0)
	elif hairdo == "parted":
		view.draw_line(at + Vector2(-1.5, -5), at + Vector2(-0.5, -3), skin.darkened(0.1), 1.0)
	if not hairdo in ["buzz", "mohawk"]:
		view.draw_line(at + Vector2(-2.5, -4.5), at + Vector2(1.5, -5), hair.lightened(0.22), 1.0)


static func _draw_hat(view: UnitView, at: Vector2, look: Dictionary, behind: bool) -> void:
	var robe: bool = look.get("robe", false)
	if not robe and not Appearance.wears_hat(look):
		return
	var hat: String = str(look.get("hat", ""))
	var color: Color = view.tinted(Color(hat if hat != "" else "#2c263d"))
	if robe:
		view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.5, 6), at + Vector2(-7, -3), at + Vector2(-2, -8), at + Vector2(4.5, -6), at + Vector2(5, -3.5), at + Vector2(-1, -4), at + Vector2(-3, 0), at + Vector2(-1.5, 6)]), color)
		if behind:
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.5, 6), at + Vector2(-7, -3), at + Vector2(-2, -8), at + Vector2(4.5, -6), at + Vector2(6, 0), at + Vector2(5, 6)]), color)
		view.draw_line(at + Vector2(-2, -8), at + Vector2(4.5, -6), color.lightened(0.2), 1.0)
		return
	match str(look.get("hatkind", "cap")):
		"brim":
			view.draw_line(at + Vector2(-8, -3.5), at + Vector2(9, -3.5), Painter.OUTLINE, 3.0)
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-5, -4), at + Vector2(-4, -10), at + Vector2(3, -10), at + Vector2(5, -4)]), color)
			view.draw_line(at + Vector2(-5, -5), at + Vector2(5, -5), color.darkened(0.45), 1.0)
			view.draw_line(at + Vector2(-7, -3.7), at + Vector2(8, -3.7), color.darkened(0.15), 2.0)
		"top":
			view.draw_rect(Rect2(at + Vector2(-5.5, -15), Vector2(11, 12)), Painter.OUTLINE)
			view.draw_rect(Rect2(at + Vector2(-4.5, -14), Vector2(9, 10)), color)
			view.draw_line(at + Vector2(-4.5, -5.6), at + Vector2(4.5, -5.6), Color(0.45, 0.10, 0.12), 1.5)
			view.draw_line(at + Vector2(-8, -3.7), at + Vector2(8, -3.7), color.darkened(0.3), 2.0)
		"helmet", "sieve":
			var metal: Color = color if look["hatkind"] == "helmet" else view.tinted(Color(0.68, 0.70, 0.72))
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -2), at + Vector2(-6, -7), at + Vector2(-2, -10), at + Vector2(3, -10), at + Vector2(6.5, -7), at + Vector2(7.5, -2)]), Painter.OUTLINE)
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -3), at + Vector2(-5, -6.5), at + Vector2(-1.5, -9), at + Vector2(2.5, -9), at + Vector2(5.5, -6.5), at + Vector2(6.5, -3)]), metal)
			view.draw_line(at + Vector2(-7, -2.6), at + Vector2(8, -2.6), metal.darkened(0.3), 1.6)
			if look["hatkind"] == "sieve":
				for i: int in 5:
					view.draw_rect(Rect2(at + Vector2(-4 + i * 2, -5.5 - (i % 2) * 2), Vector2(1, 1)), DARK_METAL)
			else:
				view.draw_line(at + Vector2(-2, -7.8), at + Vector2(1, -8.2), metal.lightened(0.35), 1.0)
		"cook":
			for x: float in [-3.5, 0.0, 3.5]:
				view.draw_circle(at + Vector2(x, -8.5), 3.0, color)
			view.draw_rect(Rect2(at + Vector2(-5, -7), Vector2(10, 4)), color.darkened(0.12))
		"kerchief":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, 1), at + Vector2(-5, -4), at + Vector2(0, -6.4), at + Vector2(5, -3.5), at + Vector2(4, -2.5), at + Vector2(-2, -2.5), at + Vector2(-4, 4), at + Vector2(-7, 5)]), color)
			view.draw_rect(Rect2(at + Vector2(-2, -5), Vector2(1, 1)), color.lightened(0.5))
		"beanie":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-5.8, -2.5), at + Vector2(-4.5, -7.5), at + Vector2(0, -9), at + Vector2(4, -7.5), at + Vector2(5.4, -2.5)]), color)
			view.draw_line(at + Vector2(-6, -3), at + Vector2(5.6, -3), color.lightened(0.16), 2.0)
			view.draw_circle(at + Vector2(0, -10), 1.9, color.lightened(0.35))
		"band":
			view.draw_line(at + Vector2(-5.3, -2.6), at + Vector2(5, -2.8), color, 1.8)
			view.draw_line(at + Vector2(-5, -2.5), at + Vector2(-8, 1), color.darkened(0.2), 1.5)
		"cone":
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-4.5, -4), at + Vector2(-1, -16), at + Vector2(1, -16), at + Vector2(4.5, -4)]), Color(0.92, 0.38, 0.10))
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-3.4, -8), at + Vector2(-2.4, -11.5), at + Vector2(2.4, -11.5), at + Vector2(3.4, -8)]), Color(0.92, 0.90, 0.84))
			view.draw_line(at + Vector2(-7, -3.6), at + Vector2(7, -3.6), Color(0.72, 0.28, 0.08), 2.0)
		_:
			view.draw_colored_polygon(PackedVector2Array([at + Vector2(-5.6, -3), at + Vector2(-4.5, -7.5), at + Vector2(3, -8), at + Vector2(5, -3)]), color)
			if not behind:
				view.draw_line(at + Vector2(1, -3), at + Vector2(9, -2.5), color.darkened(0.4), 2.0)
			view.draw_line(at + Vector2(-5, -4), at + Vector2(5, -4), color.darkened(0.25), 1.0)


static func _draw_weapon(view: UnitView, shoulder: Vector2, sleeve: Color, skin: Color, time: float) -> void:
	var icon: String = str(view.unit.weapon.get("icon", "fist"))
	var recoil: float = view.strike
	var ready: Vector2 = Vector2(4, 11)
	if icon in FIREARMS and (recoil > 0.0 or view.selected):
		ready = Vector2(8 - recoil * 2.0, 1)
	elif recoil > 0.0:
		ready = Vector2(10, 2 - recoil * 6.0)
	elif icon != "fist":
		ready = Vector2(5, 8)
	elif view.walking:
		ready.x += sin(time * 9.0) * 4.0
	var hand: Vector2 = shoulder + ready
	var raised: bool = ready.y < 3
	match icon:
		"pistol":
			var muzzle: Vector2 = hand + Vector2(6, 0 if raised else 5)
			view.draw_line(hand, muzzle, Painter.OUTLINE, 3.5)
			view.draw_line(hand, muzzle, DARK_METAL.lightened(0.2), 2.0)
		"rifle", "shotgun", "nailgun":
			var tip: Vector2 = Vector2(13, -1) if raised else Vector2(9, -9)
			view.draw_line(hand - tip * 0.7, hand + tip, Painter.OUTLINE, 4.0)
			view.draw_line(hand - tip * 0.7, hand, LIGHT_WOOD, 2.0)
			view.draw_line(hand, hand + tip, Color(0.75, 0.55, 0.15) if icon == "nailgun" else DARK_METAL.lightened(0.15), 2.0)
		"blower":
			view.draw_line(hand - Vector2(6, 0), hand + Vector2(4, 2), Color(0.85, 0.42, 0.10), 5.0)
			view.draw_line(hand + Vector2(4, 2), hand + Vector2(15, 5), DARK_METAL, 3.0)
		"broom", "sword", "prod":
			var angle: Vector2 = Vector2(14, -4) if recoil > 0.0 else Vector2(3, -20)
			var shaft: Color = {"broom": Color(0.60, 0.45, 0.25), "sword": Color(0.75, 0.77, 0.80), "prod": Color(0.35, 0.40, 0.45)}[icon]
			view.draw_line(hand - angle * 0.6, hand + angle, Painter.OUTLINE, 3.0)
			view.draw_line(hand - angle * 0.6, hand + angle, shaft, 1.0)
			if icon == "broom":
				view.draw_line(hand - angle * 0.6 + Vector2(-3, 0), hand - angle * 0.9 + Vector2(3, 1), Color(0.75, 0.62, 0.30), 4.0)
			elif icon == "prod":
				view.draw_circle(hand + angle, 2, Color(0.5, 0.8, 1.0, 0.6 + 0.4 * sin(time * 20.0)))
			else:
				view.draw_line(hand + Vector2(-3, -2), hand + Vector2(3, -1), Color(0.70, 0.55, 0.25), 2.0)
		"cleaver", "press":
			var up: Vector2 = Vector2(9, 0) if recoil > 0.0 else Vector2(2, -7)
			view.draw_line(hand, hand + up, Painter.OUTLINE, 6.0)
			view.draw_line(hand, hand + up, Color(0.70, 0.72, 0.74), 4.0)
	_draw_arm(view, shoulder, hand, sleeve, skin)


# --- The dead -----------------------------------------------------------------

static func draw_remains(view: UnitView) -> void:
	if view.torn:
		_draw_pieces(view)
		return
	var fallen: float = view.fallen
	var coat: Color = _coat(view, str(view.unit.look.get("armor", "")))
	var skin: Color = view.look_color("skin", "#d8a982").lerp(Color(0.62, 0.66, 0.58), 0.35)
	var trousers: Color = view.look_color("trousers", "#3d3830")
	var toward: float = 1.0 if Painter.noise(view.unit.home, 7) > 0.5 else -1.0
	view.draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
	view.draw_circle(Vector2(5 * toward, 0), 14.0 * fallen, Color(0.33, 0.06, 0.04, 0.8))
	view.draw_circle(Vector2(-6 * toward, 5), 7.0 * fallen, Color(0.33, 0.06, 0.04, 0.7))
	view.draw_set_transform(Vector2.ZERO, 0.0, Vector2(toward, 1))
	Painter.limb(view, Vector2(-15, 4), Vector2(-4, 0), 3.0, trousers)
	Painter.limb(view, Vector2(-9, -6), Vector2(-3, -2), 3.0, trousers.darkened(0.2))
	Painter.limb(view, Vector2(-15, -3), Vector2(-9, -6), 3.0, trousers.darkened(0.2))
	view.draw_rect(Rect2(Vector2(-18, 2), Vector2(4, 4)), LEATHER)
	Painter.limb(view, Vector2(-3, -1), Vector2(8, -3), 7.0, coat)
	view.draw_line(Vector2(-3, -3), Vector2(8, -5), coat.lightened(0.15), 1.0)
	Painter.limb(view, Vector2(3, 0), Vector2(9, 7), 2.0, coat.darkened(0.2))
	view.draw_circle(Vector2(10, 7), 1.8, skin)
	view.draw_circle(Vector2(13, -4), 5, Painter.OUTLINE)
	view.draw_circle(Vector2(13, -4), 4, skin)
	view.draw_arc(Vector2(13, -4), 3.2, -PI * 0.6, PI * 0.35, 8, view.look_color("hair", "#4a3826"), 2.2)
	for x: float in [10.0, 13.0]:
		view.draw_line(Vector2(x, -5), Vector2(x + 1.5, -3.5), Painter.OUTLINE, 1.0)
		view.draw_line(Vector2(x + 1.5, -5), Vector2(x, -3.5), Painter.OUTLINE, 1.0)
	view.draw_set_transform(Vector2.ZERO)


## Pieces fly apart in small arcs and stay where they land.
static func _draw_pieces(view: UnitView) -> void:
	var home: Vector2i = view.unit.home
	var fallen: float = view.fallen
	var coat: Color = view.look_color("coat", "#6b6455")
	var skin: Color = view.look_color("skin", "#d8a982")
	view.draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
	view.draw_circle(Vector2.ZERO, 17.0 * fallen, Color(BLOOD, 0.85))
	view.draw_set_transform(Vector2.ZERO)
	for i: int in 9:
		var angle: float = TAU * (i + Painter.noise(home, i + 40)) / 9.0
		var reach: float = (11.0 + 17.0 * Painter.noise(home, i + 50)) * fallen
		var height: float = sin(PI * fallen) * (14.0 + 16.0 * Painter.noise(home, i + 60))
		var ground_spot: Vector2 = Vector2(cos(angle) * reach, sin(angle) * reach * 0.55)
		var spot: Vector2 = ground_spot - Vector2(0, height)
		var turn: Vector2 = Vector2.from_angle(angle + fallen * 7.0)
		if fallen >= 1.0:
			view.draw_circle(ground_spot + Vector2(1, 1), 3.0, Color(BLOOD, 0.7))
		match i:
			0:
				view.draw_circle(spot, 4.0, skin)
				view.draw_line(spot + Vector2(-2, 1), spot + Vector2(2, 1), BLOOD, 1.0)
			1, 2:
				Painter.limb(view, spot, spot + turn * Vector2(9, 5), 3.0, Color(0.22, 0.19, 0.16))
			3, 4:
				Painter.limb(view, spot, spot + turn * Vector2(7, 4), 2.0, coat)
				view.draw_circle(spot + turn * Vector2(8, 5), 1.5, skin)
			5:
				Painter.limb(view, spot, spot + turn * Vector2(7, 4), 6.0, coat)
			_:
				view.draw_circle(spot, 1.5 + Painter.noise(home, i + 70), BLOOD.lightened(0.15))
