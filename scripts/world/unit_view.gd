class_name UnitView
extends Node2D

## Shows one unit: body, weapon, walking, attacking, falling over.

const DARK_METAL: Color = Color(0.20, 0.21, 0.22)

var unit: Unit = null
var walking: bool = false
var strike: float = 0.0
var flash: float = 0.0
var fallen: float = 0.0
var selected: bool = false
## True if the last hit was more than the body could hold together.
var torn: bool = false

var _time: float = 0.0


static func create(for_unit: Unit) -> UnitView:
	var view: UnitView = UnitView.new()
	view.unit = for_unit
	view.position = HexGrid.to_pixel(Vector2(for_unit.cell))
	view._time = Painter.noise(for_unit.cell) * 10.0
	view.fallen = 0.0 if for_unit.alive() else 1.0
	view._update_depth()
	return view


func _process(delta: float) -> void:
	_time += delta
	strike = maxf(0.0, strike - delta * 4.0)
	flash = maxf(0.0, flash - delta * 4.0)
	if not unit.alive() and fallen < 1.0:
		fallen = minf(1.0, fallen + delta * (1.6 if torn else 3.0))
		_update_depth()
	queue_redraw()


func _update_depth() -> void:
	z_index = -1 if fallen >= 1.0 else 0


## Screen rectangle that counts as a click on this figure.
func click_area() -> Rect2:
	var height: float = {"sparrow": 78.0, "sweeper": 54.0, "walker": 54.0, "vacuum": 14.0, "pigeon": 20.0, "dog": 24.0, "boar": 32.0, "mower": 22.0, "diver": 54.0, "nymph": 62.0, "mortar": 40.0}.get(str(unit.look.get("kind", "person")), 44.0)
	return Rect2(position + Vector2(-11, -height), Vector2(22, height + 5))


func _tint(color: Color) -> Color:
	return color.lerp(Color(1.0, 0.35, 0.2), flash * 0.7)


func _look_color(key: String, fallback: String) -> Color:
	var text: String = str(unit.look.get(key, ""))
	return _tint(Color(text if text != "" else fallback))


func _draw() -> void:
	if unit == null:
		return
	if selected and unit.alive():
		var ring: PackedVector2Array = PackedVector2Array()
		for corner: Vector2 in [Vector2(0, -8), Vector2(16, -4), Vector2(16, 4), Vector2(0, 8), Vector2(-16, 4), Vector2(-16, -4), Vector2(0, -8)]:
			ring.append(corner)
		draw_polyline(ring, Color(0.95, 0.75, 0.25), 1.0)
	var kind: String = unit.look.get("kind", "person")
	if fallen < 0.5:
		Painter.shadow(self, Vector2.ZERO, 26.0 if kind == "sparrow" else 11.0)
	if fallen > 0.0:
		rotation = 0.0
		_draw_remains(kind)
		return
	rotation = lerp_angle(rotation, -side() * 1.45 if unit.down else 0.0, 0.25)
	match kind:
		"person": _draw_person()
		"vacuum": _draw_vacuum()
		"drone": _draw_drone()
		"pigeon": _draw_pigeon()
		"guard": _draw_guard()
		"walker": _draw_walker()
		"sweeper": _draw_sweeper()
		"desk": _draw_desk()
		"clerk": _draw_clerk()
		"kiosk": _draw_kiosk()
		"delegate": _draw_delegate()
		"dog": _draw_dog()
		"sparrow": _draw_sparrow()
		_: CreatureArt.draw(self, kind, _look_color("color", "#6c6c73"), _time)


## -1 when looking to the left of the screen, otherwise 1.
func side() -> float:
	return -1.0 if unit.facing in [1, 2, 3] else 1.0


func _from_behind() -> bool:
	return unit.facing in [3, 4]


## Pieces fly apart in small arcs and stay where they land.
func _draw_pieces() -> void:
	var coat: Color = _look_color("coat", "#6b6455")
	var skin: Color = _look_color("skin", "#d8a982")
	var blood: Color = Color(0.40, 0.05, 0.03)
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, 17.0 * fallen, Color(blood, 0.85))
	draw_set_transform(Vector2.ZERO)
	for i: int in 9:
		var angle: float = TAU * (i + Painter.noise(unit.home, i + 40)) / 9.0
		var reach: float = (11.0 + 17.0 * Painter.noise(unit.home, i + 50)) * fallen
		var height: float = sin(PI * fallen) * (14.0 + 16.0 * Painter.noise(unit.home, i + 60))
		var ground_spot: Vector2 = Vector2(cos(angle) * reach, sin(angle) * reach * 0.55)
		var spot: Vector2 = ground_spot - Vector2(0, height)
		var turn: Vector2 = Vector2.from_angle(angle + fallen * 7.0)
		if fallen >= 1.0:
			draw_circle(ground_spot + Vector2(1, 1), 3.0, Color(blood, 0.7))
		match i:
			0:
				draw_circle(spot, 4.0, skin)
				draw_line(spot + Vector2(-2, 1), spot + Vector2(2, 1), blood, 1.0)
			1, 2:
				Painter.limb(self, spot, spot + turn * Vector2(9, 5), 3.0, Color(0.22, 0.19, 0.16))
			3, 4:
				Painter.limb(self, spot, spot + turn * Vector2(7, 4), 2.0, coat)
				draw_circle(spot + turn * Vector2(8, 5), 1.5, skin)
			5:
				Painter.limb(self, spot, spot + turn * Vector2(7, 4), 6.0, coat)
			_:
				draw_circle(spot, 1.5 + Painter.noise(unit.home, i + 70), blood.lightened(0.15))


func _draw_remains(kind: String) -> void:
	if kind == "person" and torn:
		_draw_pieces()
		return
	if kind == "person":
		var coat: Color = _look_color("coat", "#6b6455")
		draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5))
		draw_circle(Vector2(2, 0), 14.0 * fallen, Color(0.33, 0.06, 0.04, 0.8))
		draw_set_transform(Vector2.ZERO)
		Painter.limb(self, Vector2(-14, 4), Vector2(-4, 0), 3.0, Color(0.22, 0.19, 0.16))
		Painter.limb(self, Vector2(-12, -2), Vector2(-3, -2), 3.0, Color(0.22, 0.19, 0.16))
		Painter.limb(self, Vector2(-3, -1), Vector2(8, -3), 7.0, coat)
		Painter.limb(self, Vector2(3, 0), Vector2(8, 6), 2.0, coat.darkened(0.2))
		draw_circle(Vector2(13, -4), 4, _look_color("skin", "#d8a982"))
		return
	var metal: Color = _look_color("color", "#6c6c73").darkened(0.35)
	var size: float = 2.2 if kind == "sparrow" else 1.0
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1, 0.5) * size)
	draw_circle(Vector2.ZERO, 14.0 * fallen, Color(0.04, 0.04, 0.05, 0.75))
	draw_set_transform(Vector2.ZERO)
	for i: int in 7:
		var spot: Vector2 = Vector2(Painter.noise(unit.home, i) * 26 - 13, Painter.noise(unit.home, i + 9) * 12 - 6) * size
		Painter.box(self, spot, Vector2.ONE * (0.2 + 0.2 * Painter.noise(unit.home, i + 20)) * size, 3.0 + 4.0 * Painter.noise(unit.home, i + 30), metal.lightened(0.1 * (i % 3)))
	if fmod(_time, 2.0) < 0.12:
		draw_circle(Vector2(3, -7), 1.5, Color(0.7, 0.9, 1.0))


func _draw_person() -> void:
	var s: float = float(unit.look.get("size", 1.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(side() * s, s))
	var coat: Color = _look_color("coat", "#6b6455")
	var skin: Color = _look_color("skin", "#d8a982")
	var hair: Color = _look_color("hair", "#4a3826")
	var trousers: Color = _tint(Color(0.24, 0.22, 0.19))
	var armor: String = unit.look.get("armor", "")
	match armor:
		"coat": coat = _tint(Color(0.30, 0.34, 0.26))
		"harness": coat = _tint(Color(0.62, 0.64, 0.66))
		"guard": coat = _tint(Color(0.24, 0.30, 0.36))
	var behind: bool = _from_behind()
	var stride: float = sin(_time * 9.0) * 5.0 if walking else 0.0
	var bob: float = absf(cos(_time * 9.0)) * -1.0 if walking else sin(_time * 1.6) * 0.4
	var robe: bool = unit.look.get("robe", false)
	if robe:
		draw_colored_polygon(PackedVector2Array([Vector2(-8, 1), Vector2(8, 1), Vector2(6, -27), Vector2(-6, -27)]), Painter.OUTLINE)
		draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(5, -27), Vector2(-5, -27)]), coat)
		draw_line(Vector2(-2 + stride * 0.4, 0), Vector2(-1, -20), coat.darkened(0.35), 1.0)
		draw_line(Vector2(3 - stride * 0.4, 0), Vector2(2, -20), coat.darkened(0.35), 1.0)
	else:
		Painter.limb(self, Vector2(-3 - stride, -1), Vector2(-2, -14), 4.0, trousers.darkened(0.25))
		Painter.limb(self, Vector2(3 + stride, 0), Vector2(2, -14), 4.0, trousers)
		draw_rect(Rect2(Vector2(1 + stride, -2), Vector2(6, 3)), Painter.OUTLINE)
		draw_rect(Rect2(Vector2(-5 - stride, -3), Vector2(6, 3)), Painter.OUTLINE)
	var chest: Vector2 = Vector2(0, bob)
	if not robe:
		draw_colored_polygon(PackedVector2Array([chest + Vector2(-7, -12), chest + Vector2(7, -12), chest + Vector2(7, -28), chest + Vector2(-7, -28)]), Painter.OUTLINE)
		draw_colored_polygon(PackedVector2Array([chest + Vector2(-6, -13), chest + Vector2(6, -13), chest + Vector2(6, -27), chest + Vector2(-6, -27)]), coat)
		draw_rect(Rect2(chest + Vector2(-6, -27), Vector2(4, 14)), coat.darkened(0.25))
		draw_rect(Rect2(chest + Vector2(-6, -15), Vector2(12, 2)), coat.darkened(0.55))
	if armor == "vest" or (unit.is_hero and armor == ""):
		var bright: Color = _tint(Color(0.93, 0.52, 0.12)) if armor == "vest" else coat
		draw_rect(Rect2(chest + Vector2(-6, -27), Vector2(12, 12)), bright)
		if armor == "vest":
			draw_rect(Rect2(chest + Vector2(-6, -21), Vector2(12, 2)), Color(0.92, 0.92, 0.78))
			draw_line(chest + Vector2(0, -27), chest + Vector2(0, -15), bright.darkened(0.45), 1.0)
	elif armor in ["harness", "guard", "coat"]:
		draw_line(chest + Vector2(0, -27), chest + Vector2(0, -13), coat.darkened(0.4), 1.0)
		draw_rect(Rect2(chest + Vector2(-8, -28), Vector2(4, 5)), coat.lightened(0.12))
		draw_rect(Rect2(chest + Vector2(5, -28), Vector2(4, 5)), coat.lightened(0.12))
	if unit.look.get("beard", false) and not behind:
		draw_rect(Rect2(chest + Vector2(-1, -31), Vector2(6, 5)), hair)
	_draw_head(chest + Vector2(1, -33), skin, hair, behind)
	_draw_weapon(chest + Vector2(5, -24), coat.lightened(0.05), skin)
	draw_set_transform(Vector2.ZERO)


func _draw_head(at: Vector2, skin: Color, hair: Color, behind: bool) -> void:
	draw_circle(at, 6.0, Painter.OUTLINE)
	draw_circle(at, 5.0, hair if behind else skin)
	if not behind:
		draw_rect(Rect2(at + Vector2(-5, -5), Vector2(9, 3)), hair)
		draw_rect(Rect2(at + Vector2(-5, -4), Vector2(2, 6)), hair)
		draw_rect(Rect2(at + Vector2(2, -1), Vector2(1, 2)), Painter.OUTLINE)
		if unit.look.get("glasses", false):
			draw_rect(Rect2(at + Vector2(0, -1), Vector2(5, 2)), Color(0.75, 0.85, 0.9))
		if unit.look.get("goggles", false):
			draw_rect(Rect2(at + Vector2(-4, -5), Vector2(9, 3)), Color(0.75, 0.55, 0.2))
	var hat: String = str(unit.look.get("hat", ""))
	if hat != "":
		if unit.look.get("robe", false):
			draw_colored_polygon(PackedVector2Array([at + Vector2(-6, 4), at + Vector2(-6, -5), at + Vector2(0, -9), at + Vector2(5, -5), at + Vector2(1, -4), at + Vector2(-2, 4)]), Color(hat))
		else:
			draw_rect(Rect2(at + Vector2(-6, -5), Vector2(13, 2)), Color(hat).darkened(0.3))
			draw_rect(Rect2(at + Vector2(-5, -8), Vector2(9, 4)), Color(hat))


func _draw_weapon(shoulder: Vector2, sleeve: Color, skin: Color) -> void:
	var icon: String = str(unit.weapon.get("icon", "fist"))
	var recoil: float = strike
	var ready: Vector2 = Vector2(5, 8)
	if icon in ["pistol", "rifle", "shotgun", "nailgun", "blower"] and (recoil > 0.0 or selected):
		ready = Vector2(8 - recoil * 2.0, 1)
	elif recoil > 0.0:
		ready = Vector2(10, 2 - recoil * 6.0)
	var hand: Vector2 = shoulder + ready
	match icon:
		"pistol":
			draw_line(hand, hand + Vector2(6, 0 if ready.y < 3 else 5), DARK_METAL, 2.0)
		"rifle", "shotgun", "nailgun":
			var tip: Vector2 = Vector2(13, -1) if ready.y < 3 else Vector2(9, -9)
			draw_line(hand - tip * 0.7, hand + tip, Painter.OUTLINE, 4.0)
			draw_line(hand - tip * 0.7, hand, Color(0.42, 0.27, 0.15), 2.0)
			draw_line(hand, hand + tip, Color(0.75, 0.55, 0.15) if icon == "nailgun" else DARK_METAL.lightened(0.15), 2.0)
		"blower":
			draw_line(hand - Vector2(6, 0), hand + Vector2(4, 2), Color(0.85, 0.42, 0.10), 5.0)
			draw_line(hand + Vector2(4, 2), hand + Vector2(15, 5), DARK_METAL, 3.0)
		"broom", "sword", "prod":
			var angle: Vector2 = Vector2(14, -4) if recoil > 0.0 else Vector2(3, -20)
			var shaft: Color = {"broom": Color(0.60, 0.45, 0.25), "sword": Color(0.75, 0.77, 0.80), "prod": Color(0.35, 0.40, 0.45)}[icon]
			draw_line(hand - angle * 0.6, hand + angle, Painter.OUTLINE, 3.0)
			draw_line(hand - angle * 0.6, hand + angle, shaft, 1.0)
			if icon == "broom":
				draw_line(hand - angle * 0.6 + Vector2(-3, 0), hand - angle * 0.9 + Vector2(3, 1), Color(0.75, 0.62, 0.30), 4.0)
			elif icon == "prod":
				draw_circle(hand + angle, 2, Color(0.5, 0.8, 1.0, 0.6 + 0.4 * sin(_time * 20.0)))
		"cleaver", "press":
			var up: Vector2 = Vector2(9, 0) if recoil > 0.0 else Vector2(2, -7)
			draw_line(hand, hand + up, Color(0.70, 0.72, 0.74), 4.0)
	Painter.limb(self, shoulder, hand, 3.0, sleeve)
	draw_rect(Rect2(hand - Vector2(1, 1), Vector2(3, 3)), skin)


func eye(at: Vector2, radius: float) -> void:
	var angry: bool = unit.side == Unit.Team.HOSTILE
	var color: Color = Color(1.0, 0.25, 0.15) if angry else Color(0.45, 0.95, 0.65)
	draw_circle(at, radius + 1.0, Color(color, 0.25))
	draw_circle(at, radius, color)


func _draw_vacuum() -> void:
	var color: Color = _look_color("color", "#6c6c73")
	draw_set_transform(Vector2(0, -3 + sin(_time * 20.0) * 0.3), 0.0, Vector2(1, 0.55))
	draw_circle(Vector2(0, 4), 13, Painter.OUTLINE)
	draw_circle(Vector2(0, 3), 12, color.darkened(0.4))
	draw_circle(Vector2(0, -2), 12, color)
	draw_circle(Vector2(0, -2), 6, color.lightened(0.15))
	draw_set_transform(Vector2.ZERO)
	eye(Vector2(8 * side(), -4), 2)
	var arm: Vector2 = Vector2((12 + strike * 6.0) * side(), -12)
	Painter.limb(self, Vector2(0, -6), arm, 1.0, Color(0.7, 0.7, 0.7))
	draw_line(arm, arm + Vector2(6 * side(), 2), Color(0.85, 0.87, 0.90), 2.0)


func _draw_drone() -> void:
	var at: Vector2 = Vector2(0, -34 + sin(_time * 3.0) * 3.0)
	var color: Color = _look_color("color", "#6d7f8c")
	for side: float in [-1.0, 1.0]:
		draw_line(at, at + Vector2(15 * side, -5), DARK_METAL, 2.0)
		var spin: float = absf(sin(_time * 40.0)) * 9.0
		draw_line(at + Vector2(15 * side - spin, -7), at + Vector2(15 * side + spin, -7), Color(0.8, 0.85, 0.9, 0.6), 1.0)
	draw_circle(at, 9, Painter.OUTLINE)
	draw_circle(at, 8, color)
	draw_circle(at + Vector2(-2, -3), 4, color.lightened(0.18))
	eye(at + Vector2(4 * side(), 1), 2.5)
	draw_rect(Rect2(at + Vector2(-6, 8), Vector2(12, 7)), Color(0.60, 0.46, 0.28))
	draw_line(at + Vector2(0, 8), at + Vector2(0, 15), Color(0.80, 0.72, 0.50), 1.0)


func _draw_pigeon() -> void:
	var toward: float = side()
	var hop: float = absf(sin(_time * 7.0)) * -3.0 if walking else 0.0
	var color: Color = _look_color("color", "#8c93a0")
	draw_line(Vector2(-2, 0), Vector2(-2, -5 + hop), Color(0.75, 0.35, 0.25), 1.0)
	draw_line(Vector2(2, 0), Vector2(2, -5 + hop), Color(0.75, 0.35, 0.25), 1.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-11 * toward, -7 + hop), Vector2(0, -14 + hop), Vector2(7 * toward, -11 + hop), Vector2(3 * toward, -4 + hop)]), color)
	draw_circle(Vector2(6 * toward, -15 + hop), 4, color.darkened(0.2))
	draw_line(Vector2(9 * toward, -15 + hop), Vector2(13 * toward, -14 + hop), Color(0.8, 0.6, 0.2), 2.0)
	draw_rect(Rect2(Vector2(3 * toward - 3, -21 + hop), Vector2(7, 3)), Color(0.15, 0.2, 0.35))
	eye(Vector2(7 * toward, -16 + hop), 1)


func _draw_guard() -> void:
	var toward: float = side()
	var color: Color = _look_color("color", "#4a5a66")
	var stride: float = sin(_time * 8.0) * 5.0 if walking else 0.0
	Painter.limb(self, Vector2(-4 - stride, 0), Vector2(-3, -17), 4.0, DARK_METAL)
	Painter.limb(self, Vector2(4 + stride, 1), Vector2(3, -17), 4.0, DARK_METAL.lightened(0.1))
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -15), Vector2(9, -15), Vector2(12, -36), Vector2(-12, -36)]), Painter.OUTLINE)
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -16), Vector2(8, -16), Vector2(11, -35), Vector2(-11, -35)]), color)
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -16), Vector2(-3, -16), Vector2(-4, -35), Vector2(-11, -35)]), color.darkened(0.25))
	draw_colored_polygon(PackedVector2Array([Vector2(-1, -35), Vector2(3, -35), Vector2(2, -20), Vector2(1, -18), Vector2(0, -20)]), Color(0.60, 0.14, 0.12))
	draw_rect(Rect2(-6, -46, 12, 10), Painter.OUTLINE)
	draw_rect(Rect2(-5, -45, 10, 8), color.lightened(0.15))
	draw_line(Vector2(-4, -41), Vector2(4, -41), Color(0.1, 0.1, 0.1), 3.0)
	eye(Vector2(3 * toward, -41), 1.5)
	var hand: Vector2 = Vector2((15 - strike * 3.0) * toward, -28)
	Painter.limb(self, Vector2(10 * toward, -33), hand, 3.0, color.darkened(0.1))
	draw_line(hand, hand + Vector2(9 * toward, 0), Color(0.75, 0.75, 0.78), 3.0)
	if strike > 0.5:
		draw_circle(hand + Vector2(10 * toward, 0), 3, Color(1.0, 0.6, 0.4))


func _draw_walker() -> void:
	var color: Color = _look_color("color", "#7a3f38")
	var stride: float = sin(_time * 6.0) * 4.0 if walking else 0.0
	for i: int in 4:
		var side: float = -1.0 if i < 2 else 1.0
		var foot: Vector2 = Vector2(side * (12 + (i % 2) * 6) + stride * (1 if i % 2 == 0 else -1), (i % 2) * 5 - 2)
		var knee: Vector2 = Vector2(side * 14, -24)
		Painter.limb(self, Vector2(side * 5, -20), knee, 3.0, DARK_METAL)
		Painter.limb(self, knee, foot, 3.0, DARK_METAL.lightened(0.1))
	Painter.box(self, Vector2(0, -18), Vector2(0.95, 0.95), 22, color)
	Painter.panel(self, Vector2(0, -18), true, 0.2, 0.8, 5, 17, Color(0.85, 0.82, 0.72))
	draw_line(Vector2(-10, -30), Vector2(-4, -26), Color(0.7, 0.1, 0.1), 2.0)
	eye(Vector2(6, -32), 2.5)
	var ram: Vector2 = Vector2(side() * (16 + strike * 9.0), -26 + strike * 6.0)
	Painter.limb(self, Vector2(0, -30), ram, 4.0, DARK_METAL)
	draw_circle(ram, 5, Color(0.55, 0.12, 0.10))


func _draw_sweeper() -> void:
	var color: Color = _look_color("color", "#c77b2a")
	Painter.box(self, Vector2(0, 0), Vector2(1.1, 1.1), 9, DARK_METAL)
	for i: int in 3:
		draw_circle(Vector2(-12 + i * 12, 4 - absf(i - 1) * -2.0), 5, Color(0.55, 0.45, 0.22))
		draw_circle(Vector2(-12 + i * 12 + sin(_time * 12.0) * 2.0, 4), 2, Color(0.30, 0.24, 0.12))
	Painter.box(self, Vector2(0, -8), Vector2(0.85, 0.85), 32, color)
	Painter.panel(self, Vector2(-1, -10), true, 0.2, 0.7, 16, 26, Color(0.08, 0.08, 0.08))
	eye(Vector2(-8, -28), 2)
	eye(Vector2(-3, -25), 2)
	draw_circle(Vector2(0, -43), 3, Color(1.0, 0.65, 0.15) if fmod(_time, 1.0) < 0.5 else Color(0.45, 0.25, 0.05))
	Painter.limb(self, Vector2(8, -28), Vector2(18 + strike * 6.0, -14), 3.0, DARK_METAL)
	draw_line(Vector2(18 + strike * 6.0, -14), Vector2(28 + strike * 6.0, -10), Color(0.25, 0.25, 0.25), 4.0)


func _draw_desk() -> void:
	var color: Color = _look_color("color", "#c9c2ae")
	Painter.box(self, Vector2(0, 0), Vector2(1.7, 0.9), 17, Color(0.62, 0.62, 0.60))
	draw_line(Vector2(0, -17), Vector2(0, -28), DARK_METAL, 3.0)
	draw_rect(Rect2(-16, -52, 32, 25), Painter.OUTLINE)
	draw_rect(Rect2(-15, -51, 30, 23), color)
	draw_rect(Rect2(-13, -49, 26, 18), Color(0.06, 0.11, 0.12))
	var angry: bool = unit.side == Unit.Team.HOSTILE
	var glow: Color = Color(1.0, 0.35, 0.25) if angry else Color(0.45, 0.95, 0.80)
	var blink: float = 1.0 if fmod(_time, 4.0) < 0.15 else 3.0
	draw_rect(Rect2(-7, -46, 3, blink), glow)
	draw_rect(Rect2(5, -46, 3, blink), glow)
	for i: int in 5:
		var curve: float = absf(i - 2) * (2.0 if angry else -2.0)
		draw_rect(Rect2(-6 + i * 3, -36 + curve + (0.0 if angry else 2.0) - (4.0 if angry else 0.0), 2, 2), glow)


func _draw_clerk() -> void:
	var color: Color = _look_color("color", "#77806a")
	Painter.box(self, Vector2(0, 0), Vector2(0.8, 0.8), 30, color)
	draw_rect(Rect2(-9, -47, 18, 15), Painter.OUTLINE)
	draw_rect(Rect2(-8, -46, 16, 13), color.lightened(0.2))
	eye(Vector2(-3, -40), 1.5)
	eye(Vector2(4, -40), 1.5)
	draw_rect(Rect2(-9, -49, 18, 3), Color(0.20, 0.35, 0.22))
	for side: float in [-1.0, 1.0]:
		var hand: Vector2 = Vector2(side * 14, -12 - strike * 12.0 + sin(_time * 1.5 + side) * 1.5)
		Painter.limb(self, Vector2(side * 9, -26), hand, 3.0, Color(0.15, 0.15, 0.17))
		draw_rect(Rect2(hand - Vector2(2, 0), Vector2(5, 6)), Color(0.55, 0.30, 0.15))


func _draw_kiosk() -> void:
	var color: Color = _look_color("color", "#7a5a9a")
	Painter.box(self, Vector2(0, 0), Vector2(0.8, 0.8), 34, color)
	draw_circle(Vector2(0, -42), 9, Color(0.88, 0.72, 0.58))
	for i: int in 11:
		var angle: float = PI + i * PI / 10.0
		var wobble: float = sin(_time * 5.0 + i) * 1.5
		draw_line(Vector2(0, -43) + Vector2.from_angle(angle) * 7.0, Vector2(0, -43) + Vector2.from_angle(angle) * (14.0 + wobble), Color(0.92, 0.92, 0.95), 2.0)
	draw_rect(Rect2(-4, -43, 2, 2), Color.BLACK)
	draw_rect(Rect2(3, -43, 2, 2), Color.BLACK)
	draw_line(Vector2(-5, -38), Vector2(5, -38), Color(0.90, 0.90, 0.92), 3.0)
	draw_rect(Rect2(-1, -36, 3, 5), Color(0.80, 0.30, 0.32))


func _draw_delegate() -> void:
	var color: Color = _look_color("color", "#b8452f")
	Painter.box(self, Vector2(0, 0), Vector2(0.6, 0.6), 7, DARK_METAL)
	draw_colored_polygon(PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(8, -28), Vector2(-8, -28)]), Painter.OUTLINE)
	draw_colored_polygon(PackedVector2Array([Vector2(-5, -7), Vector2(5, -7), Vector2(7, -27), Vector2(-7, -27)]), color)
	for i: int in 3:
		draw_line(Vector2(-6, -24 + i * 6), Vector2(6, -24 + i * 6), Color(0.90, 0.75, 0.25), 1.0)
	draw_circle(Vector2(0, -34), 6, Color(0.70, 0.70, 0.68))
	eye(Vector2(3 * side(), -34), 2)
	var pole: float = 14.0 + sin(_time * 1.2) * 5.0
	draw_line(Vector2(9, -14), Vector2(9, -30 - pole), Color(0.90, 0.80, 0.30), 2.0)


func _draw_dog() -> void:
	var toward: float = side()
	var color: Color = _look_color("color", "#8a5a34")
	var stride: float = sin(_time * 12.0) * 3.0 if walking else 0.0
	for x: float in [-9.0, -5.0, 6.0, 10.0]:
		var swing: float = stride if x in [-9.0, 6.0] else -stride
		Painter.limb(self, Vector2(x * toward, -6), Vector2(x * toward + swing, 0), 2.0, color.darkened(0.3))
	Painter.limb(self, Vector2(-11 * toward, -9), Vector2(10 * toward, -9), 8.0, color)
	draw_line(Vector2(-12 * toward, -11), Vector2(-17 * toward, -17 + sin(_time * 10.0) * 2.0), color, 2.0)
	var nod: float = sin(_time * 4.0) * 2.5
	var head: Vector2 = Vector2(14 * toward, -17 + nod)
	draw_line(Vector2(10 * toward, -11), head, Color(0.7, 0.7, 0.72), 2.0)
	draw_circle(head, 6, Painter.OUTLINE)
	draw_circle(head, 5, color.lightened(0.08))
	Painter.limb(self, head, head + Vector2((9 + strike * 4.0) * toward, 2), 3.0, color.lightened(0.12))
	draw_rect(Rect2(head + Vector2((10 + strike * 4.0) * toward - 1, 0), Vector2(2, 2)), Color.BLACK)
	draw_line(head + Vector2(-2 * toward, -3), head + Vector2(-5 * toward, 6), color.darkened(0.35), 3.0)
	draw_rect(Rect2(head + Vector2(2 * toward, -3), Vector2(2, 2)), Color.BLACK)


func _draw_sparrow() -> void:
	var gold: Color = _look_color("color", "#d9a52e")
	var breath: float = sin(_time * 1.4) * 1.5
	for side: float in [-1.0, 1.0]:
		Painter.limb(self, Vector2(6 * side, 0), Vector2(5 * side, -16), 3.0, gold.darkened(0.5))
	draw_circle(Vector2(-4, -32), 23 + breath * 0.3, Painter.OUTLINE)
	draw_circle(Vector2(-4, -32), 22 + breath * 0.3, gold.darkened(0.18))
	draw_circle(Vector2(0, -36), 17, gold)
	draw_colored_polygon(PackedVector2Array([Vector2(-22, -30), Vector2(-44, -40), Vector2(-40, -28), Vector2(-20, -18)]), gold.darkened(0.4))
	for i: int in 4:
		Painter.box(self, Vector2(-14 + i * 5, -26 + i * 3), Vector2(0.35, 0.5), 14 + strike * 8.0, Color(0.55, 0.50, 0.42).darkened(i * 0.06))
	var head: Vector2 = Vector2(16, -62 + breath)
	draw_circle(head, 14, Painter.OUTLINE)
	draw_circle(head, 13, gold.lightened(0.08))
	draw_colored_polygon(PackedVector2Array([head + Vector2(11, -4), head + Vector2(25, 1), head + Vector2(11, 6)]), Color(0.45, 0.33, 0.15))
	draw_line(head + Vector2(20, -20), head + Vector2(22, 24), Color(0.62, 0.48, 0.18), 3.0)
	draw_rect(Rect2(head + Vector2(1, -6), Vector2(8, 7)), Color(0.05, 0.08, 0.06))
	for i: int in 3:
		draw_line(head + Vector2(2, -5 + i * 2), head + Vector2(3 + fmod(_time * 6.0 + i * 2.0, 5.0), -5 + i * 2), Color(1.0, 0.3, 0.2) if unit.side == Unit.Team.HOSTILE else Color(0.4, 1.0, 0.5), 1.0)
