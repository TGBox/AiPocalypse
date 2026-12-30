class_name HomeProps
extends RefCounted

## What people put up when a place becomes a home: building sites, beds, benches, and a pot for everybody.

const WOOD: Color = Color(0.45, 0.32, 0.20)
const IRON: Color = Color(0.30, 0.31, 0.33)
const SOIL: Color = Color(0.24, 0.17, 0.11)
const LINEN: Color = Color(0.74, 0.71, 0.62)


static func draw(prop: Prop) -> void:
	match prop.kind:
		"site": _site(prop)
		"workbench": _workbench(prop)
		"grindstone": _grindstone(prop)
		"crops": _crops(prop)
		"bunk": _bunk(prop)
		"cauldron": _cauldron(prop)
		"bell": _bell(prop)
		"optable": _operating_table(prop)
		"grave": _grave(prop)


## A mound with a leaning stone, a wreath and one candle that somebody keeps lighting.
static func _grave(p: Prop) -> void:
	Painter.shadow(p, Vector2(0, 4), 17)
	Painter.box(p, Vector2(0, 3), Vector2(0.95, 1.25), 3, SOIL)
	Painter.box(p, Vector2(0, 0), Vector2(0.72, 1.0), 3, SOIL.lightened(0.08))
	for i: int in 9:
		p.draw_circle(Vector2(Painter.noise(p.cell, i) * 24 - 12, Painter.noise(p.cell, i + 9) * 12 - 4), 1.2, SOIL.lightened(0.18))
	Painter.box(p, Vector2(4, -7), Vector2(0.62, 0.26), 5, Color(0.40, 0.39, 0.37))
	Painter.box(p, Vector2(4, -11), Vector2(0.52, 0.18), 24, Color(0.55, 0.53, 0.50))
	p.draw_circle(Vector2(4, -35), 6.2, Color(0.55, 0.53, 0.50))
	p.draw_circle(Vector2(1, -26), 3.4, Color(0.80, 0.66, 0.40)) # The photo
	p.draw_circle(Vector2(1, -25.4), 2.2, Color(0.55, 0.38, 0.28))
	for i: int in 3:
		p.draw_line(Vector2(-4, -20 + i * 3), Vector2(4 - i, -16.5 + i * 3), Color(0.28, 0.27, 0.26), 1.0)
	p.draw_arc(Vector2(-6, -3), 5.0, 0, TAU, 14, Color(0.20, 0.32, 0.18), 3.0)
	p.draw_circle(Vector2(-9, -5), 1.6, Color(0.72, 0.16, 0.16))
	p.draw_circle(Vector2(-3, 0), 1.6, Color(0.72, 0.16, 0.16))
	p.draw_rect(Rect2(8, -4, 4, 7), Color(0.70, 0.14, 0.12))
	p.draw_circle(Vector2(10, -6), 1.7, Color(1.0, 0.82, 0.40))


## Rubble, two trestles with a plank and a bucket.
static func _site(p: Prop) -> void:
	Painter.shadow(p, Vector2(0, 3), 17)
	for i: int in 8:
		var spot: Vector2 = Vector2(Painter.noise(p.cell, i) * 26 - 13, Painter.noise(p.cell, i + 9) * 12 - 5)
		Painter.box(p, spot, Vector2.ONE * (0.18 + Painter.noise(p.cell, i + 20) * 0.22), 3 + Painter.noise(p.cell, i + 4) * 9, Color(0.46, 0.40, 0.34).darkened(Painter.noise(p.cell, i + 30) * 0.25))
	for x: float in [-11.0, 9.0]:
		for side: float in [-3.0, 3.0]:
			Painter.limb(p, Vector2(x + side, 4 + x * 0.25), Vector2(x, -17 + x * 0.25), 2.0, WOOD)
	Painter.limb(p, Vector2(-17, -21), Vector2(16, -13), 4.0, WOOD.lightened(0.15))
	p.draw_line(Vector2(-16, -22), Vector2(15, -14.5), WOOD.lightened(0.32), 1.0)
	Painter.box(p, Vector2(-5, -19), Vector2(0.26, 0.26), 8, IRON.lightened(0.15))
	p.draw_arc(Vector2(-5, -29), 4.5, PI, TAU, 8, IRON.lightened(0.3), 1.0)
	Painter.limb(p, Vector2(13, 6), Vector2(8, -14), 1.6, WOOD.darkened(0.15)) # A shovel leans on it.
	p.draw_colored_polygon(PackedVector2Array([Vector2(11, 4), Vector2(16, 3), Vector2(16, 9), Vector2(13, 11)]), IRON.lightened(0.2))


static func _workbench(p: Prop) -> void:
	for at: Vector2 in [Vector2(-10, 2), Vector2(10, 2), Vector2(0, 7)]:
		Painter.box(p, at, Vector2(0.14, 0.14), 14, WOOD.darkened(0.2))
	Painter.box(p, Vector2(0, -12), Vector2(1.05, 0.8), 4, WOOD.lightened(0.05))
	Painter.box(p, Vector2(-9, -17), Vector2(0.26, 0.2), 6, IRON) # The vice with its handle.
	Painter.box(p, Vector2(-6, -17), Vector2(0.1, 0.2), 8, IRON.lightened(0.15))
	p.draw_line(Vector2(-14, -20), Vector2(-14, -13), IRON.lightened(0.35), 1.5)
	Painter.box(p, Vector2(8, -16), Vector2(0.18, 0.18), 8, Color(0.62, 0.70, 0.64, 0.75)) # Fingers in a jar.
	for i: int in 3:
		p.draw_line(Vector2(6 + i * 2, -17), Vector2(6.4 + i * 2, -22), Color(0.82, 0.62, 0.52), 1.4)
	Painter.limb(p, Vector2(-1, -14), Vector2(5, -11), 1.6, WOOD.lightened(0.25))
	Painter.box(p, Vector2(6, -10.6), Vector2(0.14, 0.09), 3, IRON.lightened(0.1))
	for i: int in 5:
		p.draw_circle(Vector2(Painter.noise(p.cell, i) * 18 - 9, 8 + Painter.noise(p.cell, i + 5) * 3), 1.0, WOOD.lightened(0.3))


static func _grindstone(p: Prop) -> void:
	Painter.shadow(p, Vector2(0, 3), 13)
	for x: float in [-9.0, 9.0]:
		Painter.limb(p, Vector2(x, 5), Vector2(x * 0.4, -13), 2.4, WOOD)
		Painter.limb(p, Vector2(x, 1), Vector2(x * 0.4, -13), 2.0, WOOD.darkened(0.2))
	p.draw_circle(Vector2(0, -16), 12, Painter.OUTLINE)
	p.draw_circle(Vector2(0, -16), 11, Color(0.58, 0.56, 0.52))
	p.draw_circle(Vector2(1, -17), 8.5, Color(0.64, 0.62, 0.57))
	var turn: float = p._time * 2.2
	for i: int in 3: # Letters of the inscription go round.
		var way: Vector2 = Vector2.from_angle(turn + i * 0.5)
		p.draw_line(Vector2(0, -16) + way * 5.0, Vector2(0, -16) + way * 8.0, Color(0.36, 0.34, 0.32), 1.5)
	p.draw_circle(Vector2(0, -16), 2, IRON)
	Painter.limb(p, Vector2(0, -16), Vector2(0, -16) + Vector2.from_angle(turn) * 7.0, 1.4, IRON.lightened(0.2))
	for i: int in 3:
		var spark: float = fmod(p._time * 3.0 + i * 0.33, 1.0)
		p.draw_circle(Vector2(-11 - spark * 9, -12 + spark * spark * 12 - i * 2), 0.9, Color(1.0, 0.8, 0.35, 1.0 - spark))


## Three furrows. What grows in them depends on the place, and one bed holds a hand.
static func _crops(p: Prop) -> void:
	Painter.box(p, Vector2.ZERO, Vector2(1.08, 1.08), 5, WOOD.darkened(0.12))
	Painter.box(p, Vector2(0, -4), Vector2(0.94, 0.94), 2, SOIL)
	var sort: int = int(Painter.noise(p.cell, 3) * 4.0)
	if p.object.has("id"):
		sort = (int(str(p.object["id"]).right(1)) - 1) % 6
	for row: int in 3:
		for i: int in 3:
			var at: Vector2 = Vector2(-9 + i * 9 + (row - 1) * 8, -8 + (row - 1) * 5 - i * 0.2 + (i - 1) * 4.4)
			match sort:
				0: # Turnips
					p.draw_circle(at, 2.6, Color(0.80, 0.66, 0.60))
					p.draw_circle(at + Vector2(0, -1), 2.2, Color(0.58, 0.24, 0.36))
					for x: float in [-3.0, 0.0, 3.0]:
						p.draw_line(at + Vector2(0, -2), at + Vector2(x, -8), Color(0.36, 0.50, 0.22), 1.6)
				1: # Cabbages
					p.draw_circle(at + Vector2(0, -2), 4.4, Color(0.30, 0.42, 0.24))
					p.draw_circle(at + Vector2(0, -3), 3.0, Color(0.52, 0.64, 0.38))
				3: # Beans on bones
					Painter.limb(p, at, at + Vector2(0, -17), 1.3, Color(0.86, 0.82, 0.70))
					p.draw_circle(at + Vector2(-1, -17), 1.5, Color(0.86, 0.82, 0.70))
					p.draw_circle(at + Vector2(1.4, -17), 1.5, Color(0.86, 0.82, 0.70))
					for h: int in 3:
						p.draw_circle(at + Vector2(-2 + h * 2, -4 - h * 4), 1.8, Color(0.32, 0.48, 0.22))
				4: # Onions
					p.draw_circle(at, 2.6, Color(0.74, 0.54, 0.28))
					p.draw_line(at, at + Vector2(-2, -9), Color(0.44, 0.58, 0.30), 1.5)
					p.draw_line(at, at + Vector2(2, -8), Color(0.44, 0.58, 0.30), 1.5)
				_:
					for x: float in [-2.5, 0.0, 2.5]:
						p.draw_line(at, at + Vector2(x, -6 - absf(x)), Color(0.34, 0.50, 0.24), 1.6)
					p.draw_circle(at, 1.6, Color(0.76, 0.16, 0.22))
	if sort == 2:
		Painter.limb(p, Vector2(0, -6), Vector2(1, -17), 3.6, Color(0.70, 0.60, 0.50))
		for x: float in [-2.0, 0.6, 3.0]:
			Painter.limb(p, Vector2(1, -17), Vector2(1 + x, -22), 1.1, Color(0.70, 0.60, 0.50))
		p.draw_circle(Vector2(1.5, -23), 2.4, Color(0.80, 0.16, 0.24))
		p.draw_line(Vector2(1.5, -25), Vector2(4, -30), Color(0.36, 0.52, 0.24), 1.4)


static func _bunk(p: Prop) -> void:
	for at: Vector2 in [Vector2(-13, -1), Vector2(13, 1), Vector2(-1, 8), Vector2(1, -8)]:
		Painter.box(p, at, Vector2(0.1, 0.1), 50, WOOD.darkened(0.15))
	for floor_number: int in 3:
		var base: Vector2 = Vector2(0, -4 - floor_number * 16)
		Painter.box(p, base, Vector2(0.86, 1.1), 3, WOOD)
		Painter.box(p, base + Vector2(0, -3), Vector2(0.78, 1.0), 3, [Color(0.46, 0.30, 0.26), Color(0.34, 0.40, 0.34), Color(0.36, 0.36, 0.46)][floor_number])
		Painter.box(p, base + Vector2(6, -9), Vector2(0.5, 0.24), 2, LINEN)
		if floor_number == 1: # Somebody is at home.
			p.draw_circle(base + Vector2(5, -12), 3, Color(0.82, 0.64, 0.52))
			p.draw_arc(base + Vector2(5, -13), 3, PI, TAU, 6, Color(0.36, 0.26, 0.18), 1.6)
	for i: int in 5: # Ladder
		p.draw_line(Vector2(-14, 1 - i * 9), Vector2(-7, 5 - i * 9), WOOD.lightened(0.2), 1.6)


static func _cauldron(p: Prop) -> void:
	for i: int in 5:
		var log: Vector2 = Vector2.from_angle(i * TAU / 5.0) * Vector2(12, 6) + Vector2(0, 3)
		Painter.limb(p, log, Vector2(0, 1), 2.4, WOOD.darkened(0.45))
	for i: int in 5:
		var high: float = 7.0 + 3.0 * sin(p._time * 9.0 + i * 2.1)
		p.draw_line(Vector2(-10 + i * 5, 3), Vector2(-9 + i * 5, 3 - high), Color(1.0, 0.55 + 0.08 * i, 0.15, 0.85), 2.4)
	p.draw_circle(Vector2(0, -14), 15, Painter.OUTLINE)
	p.draw_circle(Vector2(0, -14), 14, Color(0.17, 0.17, 0.19))
	p.draw_circle(Vector2(-4, -17), 8, Color(0.24, 0.24, 0.26))
	p.draw_set_transform(Vector2(0, -23), 0.0, Vector2(1, 0.42))
	p.draw_circle(Vector2.ZERO, 14.5, Color(0.30, 0.30, 0.32))
	p.draw_circle(Vector2.ZERO, 12.5, Color(0.42, 0.24, 0.12))
	for i: int in 4:
		var rise: float = fmod(p._time * 0.7 + i * 0.25, 1.0)
		p.draw_arc(Vector2(-7 + i * 5, sin(i * 2.0) * 5), 1.0 + rise * 2.4, 0, TAU, 8, Color(0.62, 0.42, 0.24, 1.0 - rise), 1.0)
	p.draw_set_transform(Vector2.ZERO)
	p.draw_line(Vector2(3, -23), Vector2(11, -40), WOOD.lightened(0.2), 2.0) # The spoon
	p.draw_colored_polygon(PackedVector2Array([Vector2(-6, -24), Vector2(-2, -26), Vector2(2, -24), Vector2(-2, -23)]), Color(0.36, 0.44, 0.22))
	for i: int in 3:
		var smoke: float = fmod(p._time * 0.35 + i * 0.33, 1.0)
		p.draw_circle(Vector2(-4 + i * 4 + sin(p._time + i) * 3, -28 - smoke * 22), 2.5 + smoke * 4, Color(0.80, 0.78, 0.74, 0.22 * (1.0 - smoke)))


static func _bell(p: Prop) -> void:
	Painter.box(p, Vector2(0, 2), Vector2(0.9, 0.7), 4, Color(0.46, 0.43, 0.38))
	for x: float in [-11.0, 11.0]:
		Painter.limb(p, Vector2(x, x * 0.2), Vector2(x, -38 + x * 0.2), 2.8, WOOD)
	Painter.limb(p, Vector2(-14, -41), Vector2(14, -35), 3.4, WOOD.lightened(0.08))
	p.draw_colored_polygon(PackedVector2Array([Vector2(-16, -43), Vector2(0, -52), Vector2(17, -37), Vector2(1, -43)]), Color(0.40, 0.20, 0.15))
	var brass: Color = Color(0.68, 0.52, 0.22)
	p.draw_colored_polygon(PackedVector2Array([Vector2(-3, -36), Vector2(3, -35), Vector2(6, -24), Vector2(9, -18), Vector2(-9, -19), Vector2(-6, -26)]), Painter.OUTLINE)
	p.draw_colored_polygon(PackedVector2Array([Vector2(-2.4, -35), Vector2(2.4, -34), Vector2(5, -24), Vector2(7.6, -19), Vector2(-7.6, -20), Vector2(-5, -26)]), brass)
	p.draw_line(Vector2(-3, -33), Vector2(-5, -22), brass.lightened(0.35), 1.4)
	p.draw_circle(Vector2(0, -17), 1.8, IRON)
	p.draw_line(Vector2(0, -16), Vector2(2, -2), Color(0.72, 0.64, 0.48), 1.4) # The rope, with a knot.
	p.draw_circle(Vector2(2, -3), 1.7, Color(0.72, 0.64, 0.48))


static func _operating_table(p: Prop) -> void:
	for at: Vector2 in [Vector2(-9, 2), Vector2(9, 2)]:
		Painter.box(p, at, Vector2(0.16, 0.16), 14, IRON.lightened(0.2))
	Painter.box(p, Vector2(0, -13), Vector2(0.8, 1.3), 4, Color(0.66, 0.68, 0.68))
	p.draw_line(Vector2(9, -23), Vector2(-9, -11), Color(0.44, 0.10, 0.09), 1.6)
	p.draw_line(Vector2(-10, -11), Vector2(-11, 1), Color(0.44, 0.10, 0.09), 1.4)
	Painter.box(p, Vector2(-14, 7), Vector2(0.24, 0.24), 6, IRON.lightened(0.1))
	for i: int in 3:
		p.draw_line(Vector2(-3 + i * 4, -21 + i), Vector2(1 + i * 4, -18 + i), Color(0.88, 0.90, 0.92), 1.2)
	Painter.limb(p, Vector2(14, 0), Vector2(14, -40), 1.6, IRON.lightened(0.2))
	Painter.limb(p, Vector2(14, -40), Vector2(2, -42), 1.6, IRON.lightened(0.2))
	p.draw_colored_polygon(PackedVector2Array([Vector2(-5, -39), Vector2(1, -45), Vector2(8, -40), Vector2(1, -36)]), IRON.lightened(0.3))
	p.draw_colored_polygon(PackedVector2Array([Vector2(-3, -38), Vector2(5, -38), Vector2(9, -16), Vector2(-9, -16)]), Color(1.0, 0.95, 0.75, 0.13))
