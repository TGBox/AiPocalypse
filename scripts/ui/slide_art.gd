class_name SlideArt
extends RefCounted

## Pictures for the slides before and after the game, all in the light of the same late afternoon.
## They are made of the same solid models as everything else. Space: 200 high, 356 wide, with the
## origin at the middle of the lower edge.

const Finish = FigureModel.Finish
const WIDE: float = 200.0 * 16.0 / 9.0
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const SANDSTONE: Color = Color(0.56, 0.43, 0.32)
const DUSK: Color = Color(0.92, 0.72, 0.56)
const HERO: Dictionary = {
	"kind": "person", "skin": "#c99670", "hair": "#4a3826", "wear": "coat", "coat": "#6b5238", "scarf": "#a0402c",
	"trousers": "#3d3830", "hatkind": "brim", "hat": "#4a3a28",
}

static var _painter: ScenePainter = null


static func draw(item: CanvasItem, area: Rect2, art: String, time: float) -> void:
	if _painter == null:
		_painter = ScenePainter.new()
	_painter.time = time
	_painter.begin_wide(item, area.size, clampf(snappedf(item.get_viewport().get_screen_transform().get_scale().x, 0.25), 1.0, 2.0), Vector2(WIDE, 200.0))
	paint(art, _painter)
	_painter.finish()


static func paint(art: String, p: ScenePainter) -> void:
	match art:
		"office": _office(p)
		"ledger": _ledger(p)
		"plug": _plug(p)
		"fort": _fort(p)
		"river": _river(p)
		"glider": _glider(p)
		"sparrow": _sparrow(p)
		"dog": _dog(p)
		"hero": _hero(p)
		"grave": _grave(p)
		"shoe": DailyScenes.draw(DailyScenes.SHOE, "", p)
		_: _town(p, art == "tower")
	# Whatever happened here, it happened in the evening.
	p.fade(-200, 2, Color(0.36, 0.16, 0.05, 0.22), Color(0.75, 0.42, 0.12, 0.10))


## The Minster in a few strokes, for the maps.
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


# --- Outside ------------------------------------------------------------------

static func _evening(p: ScenePainter, horizon: float) -> void:
	p.sky(Color(0.20, 0.13, 0.11), Color(0.84, 0.50, 0.22), horizon, Color(0.20, 0.15, 0.11))
	p.glow(72, horizon - 40, 96, Color(1.0, 0.62, 0.24, 0.6))
	p.glow(72, horizon - 40, 27, Color(1.0, 0.86, 0.55, 1.0))


## Rows of gabled houses. The further back they are, the more of the evening is in front of them.
static func _houses(p: ScenePainter, base: float, salt: int, high: float, count: int, tone: Color, broken: float = 0.45) -> void:
	p.stage("haeuser|%.0f|%d|%.0f|%d|%s|%.2f" % [base, salt, high, count, tone.to_html(), broken], func(s: StageModel) -> void:
		var wide: float = 368.0 / count
		for i: int in count:
			var x: float = -184.0 + i * wide
			var top: float = base - high * (0.55 + 0.55 * Painter.noise(Vector2i(i, salt + 1)))
			var wall: Color = tone.lerp([Color(0.66, 0.50, 0.32), Color(0.50, 0.32, 0.26), Color(0.46, 0.46, 0.40)][(i * 2 + salt) % 3], 0.4)
			var z: float = -30.0 + i % 3 * 4.0
			s.box(x, top, wide - 1.0, base - top + 6, z, 16, wall, Finish.PLASTER, 0.6)
			if Painter.noise(Vector2i(i, salt + 2)) > broken:
				s.slab(x + wide / 2.0 - 0.5, top + 1, z - 7, Vector3(wide * 0.34, wide * 0.34, 7), wall, Finish.PLASTER, 0.2, Vector3(0, 0, PI / 4.0))
				for side: float in [-1.0, 1.0]:
					s.slab(x + wide / 2.0 - 0.5 + wide * 0.27 * side, top - wide * 0.24, z - 7, Vector3(wide * 0.40, 1.3, 9), Color(0.46, 0.22, 0.14), Finish.TILES, 0.4, Vector3(0, 0, -0.785 * side))
			else:
				for k: int in 3:
					s.rod(x + 3 + k * wide * 0.36, top + 2, x + 5 + k * wide * 0.30, top - wide * (0.42 - 0.12 * k), z - 6, 1.0, wall.darkened(0.55), Finish.WOOD, 0.7)
				s.slab(x + wide * 0.2, top, z - 4, Vector3(wide * 0.18, 5, 5), wall, Finish.ROCK, 0.6, Vector3(0, 0, 0.6))
			for w: int in 4:
				var lit: bool = Painter.noise(Vector2i(i * 4 + w, salt + 9)) > 0.82
				s.box(x + wide * (0.18 + 0.38 * (w % 2)), top + 7 + w / 2 * 15, wide * 0.20, 8, z + 0.8, 3, Color(1.0, 0.72, 0.30) if lit else Color(0.07, 0.05, 0.05), Finish.GLOW if lit else Finish.GLASS, 0.4), DUSK)


static func _minster(p: ScenePainter, x: float, base: float, grow: float, complete: bool) -> void:
	p.piece("muenster|%s" % complete, func(s: StageModel) -> void:
		s.box(6, -50, 74, 54, -14, 18, SANDSTONE, Finish.MASONRY, 0.4)
		s.slab(43, -51, -18, Vector3(38, 1.6, 15), Color(0.42, 0.26, 0.20), Finish.TILES, 0.3, Vector3(0.75, 0, 0))
		s.box(12, -34, 70, 38, -4, 12, SANDSTONE.darkened(0.06), Finish.MASONRY, 0.4)
		for i: int in 7: # Buttresses with their little spires, and a window between each pair
			s.box(12 + i * 10.6, -38, 3, 42, 0, 6, SANDSTONE.lightened(0.05), Finish.PLASTER, 0.3)
			s.rod(13.5 + i * 10.6, -38, 13.5 + i * 10.6, -48, -2, 1.3, SANDSTONE.lightened(0.05), Finish.PLASTER, 0.2)
			if i < 6:
				s.ball(20.3 + i * 10.6, -16, -3.6, Vector3(2.4, 13, 1), Color(0.10, 0.08, 0.10), Finish.GLASS)
				s.ball(20.3 + i * 10.6, -42, -13.6, Vector3(2.0, 6, 1), Color(0.10, 0.08, 0.10), Finish.GLASS)
		s.rod(76, -48, 76, -82, -18, 3.4, SANDSTONE, Finish.PLASTER, 0.3)
		s.box(-16, -84, 30, 88, 2, 26, SANDSTONE.lightened(0.03), Finish.MASONRY, 0.6)
		s.carve(0.5)
		s.ball(-1, -4, 3, Vector3(7, 20, 7), Color(0.10, 0.07, 0.06), Finish.PLASTER)
		s.ball(-1, -56, 3, Vector3(5, 20, 5), Color(0.10, 0.07, 0.06), Finish.PLASTER)
		s.fresh()
		for k: int in 3:
			s.rod(-4.4 + k * 3.4, -38, -4.4 + k * 3.4, -72, 0, 0.6, SANDSTONE, Finish.PLASTER)
		for side: float in [-1.0, 1.0]:
			s.box(-1 + 15 * side - 2.4, -86, 4.8, 90, 5, 8, SANDSTONE.lightened(0.07), Finish.PLASTER, 0.4)
			for k: int in 3:
				s.box(-1 + 15 * side - 3, -26 - k * 26, 6, 2, 6, 9, SANDSTONE.darkened(0.1), Finish.PLASTER, 0.4)
			s.rod(-1 + 15 * side, -86, -1 + 15 * side, -102, 1, 2.0, SANDSTONE.lightened(0.05), Finish.PLASTER, 0.2)
		s.box(-18, -86, 34, 3, 6, 28, SANDSTONE.darkened(0.08), Finish.PLASTER, 0.6)
		s.box(-11, -112, 20, 28, -2, 18, SANDSTONE, Finish.PLASTER, 2)
		s.carve(0.4)
		s.ball(-1, -96, -1, Vector3(4, 12, 4), Color(0.10, 0.07, 0.06), Finish.PLASTER)
		s.fresh()
		for side: float in [-1.0, 1.0]:
			s.rod(-1 + 10 * side, -104, -1 + 10 * side, -122, -2, 1.7, SANDSTONE.lightened(0.05), Finish.PLASTER, 0.2)
		if complete:
			s.rod(-1, -110, -1, -166, -10, 9.6, SANDSTONE, Finish.PLASTER, 0.7)
			for k: int in 6: # Crockets all the way up
				for side: float in [-1.0, 1.0]:
					var y: float = -116.0 - k * 7.6
					s.ball(-1 + (9.0 - k * 1.3) * side, y, -6, Vector3(1.5, 1.2, 1.5), SANDSTONE.lightened(0.06), Finish.PLASTER)
			s.ball(-1, -166, -10, Vector3(1.8, 1.8, 1.8), Color(0.86, 0.66, 0.26), Finish.METAL)
			s.rod(-1, -166, -1, -173, -10, 0.6, Color(0.86, 0.66, 0.26))
		else:
			for k: int in 5:
				s.rod(-8 + k * 3.5, -110, -8.6 + k * 3.8, -121 - (k * 7) % 12, -8 - k % 2 * 4, 2.2, SANDSTONE.darkened(0.08 * (k % 2)), Finish.ROCK, 1.0)
			s.slab(-20, -3, 14, Vector3(6, 5, 5), SANDSTONE, Finish.ROCK, 1, Vector3(0.3, 0.5, 0.4))
			s.rod(26, -2, 48, -7, 12, 4, SANDSTONE, Finish.PLASTER, 0.6), x, base, Vector3(86, 178, 12), grow, 0.0, 0.0, false, DUSK)


static func _town(p: ScenePainter, complete: bool) -> void:
	_evening(p, -44)
	_houses(p, -42, 6, 30, 15, SANDSTONE.lightened(0.05), 0.3 if complete else 0.6)
	_minster(p, -36, -30, 0.92, complete)
	p.fade(-90, -26, Color(0.78, 0.46, 0.22, 0.0), Color(0.78, 0.46, 0.22, 0.40))
	_houses(p, -4, 17, 34, 11, Color(0.44, 0.32, 0.25), 0.25 if complete else 0.55)
	if complete:
		for i: int in 5:
			p.piece("dohle|%d" % int(fmod(p.time * 5.0 + i, 3.0)), _bird.bind(int(fmod(p.time * 5.0 + i, 3.0))), fposmod(i * 71.0 - p.time * (5.0 + i), 380.0) - 190.0, -150 + i * 9 + 4 * p.sway(0.8, i), Vector3(10, 8, 8), 0.8)
	else:
		for i: int in 3:
			for k: int in 6: # Something is always still burning.
				var up: float = fmod(p.time * 0.12 + k / 6.0 + i * 0.21, 1.0)
				p.glow(-130 + i * 118 + up * 34, -46 - up * 92, 9 + up * 24, Color(0.16, 0.11, 0.09, 0.5 * (1.0 - up)))


static func _bird(s: StageModel, wing: int) -> void:
	s.ball(0, 0, 0, Vector3(4, 2, 2), INK, Finish.HAIR)
	for side: float in [-1.0, 1.0]:
		s.rod(0, 0, 8 * side, [-5, 0, 4][wing], 0, 1.4, INK, Finish.HAIR, 0.4)


## The Wilhelmsburg, still held by whoever had the key last.
static func _fort(p: ScenePainter) -> void:
	_evening(p, -40)
	p.stage("festung", func(s: StageModel) -> void:
		s.ball(-10, 20, -64, Vector3(240, 118, 20), Color(0.40, 0.34, 0.20), Finish.GRASS)
		for i: int in 16:
			var x: float = -168.0 + i * 22.0 + 8.0 * Painter.noise(Vector2i(i, 4))
			if absf(x) < 98.0:
				continue
			s.rod(x, -44, x + 1, -66, -44, 1.6, Color(0.20, 0.15, 0.11), Finish.WOOD, 0.4)
			s.rod(x, -54, x + 6, -64, -44, 0.9, Color(0.20, 0.15, 0.11), Finish.WOOD, 0.3)
			s.rod(x, -52, x - 5, -62, -44, 0.9, Color(0.20, 0.15, 0.11), Finish.WOOD, 0.3)
		s.box(-92, -122, 184, 70, -30, 24, SANDSTONE, Finish.MASONRY, 0.6)
		for i: int in 13:
			s.box(-92 + i * 14.4, -130, 9, 11, -30, 10, SANDSTONE.lightened(0.04), Finish.MASONRY, 0.6)
		s.box(-94, -119, 188, 3, -28, 6, SANDSTONE.darkened(0.12), Finish.PLASTER, 0.6)
		for side: float in [-1.0, 1.0]:
			s.drum(92 * side, -140, -34, 19, 90, SANDSTONE.lightened(0.03), Finish.MASONRY, 0.6)
			s.drum(92 * side, -142, -34, 21, 5, SANDSTONE.darkened(0.08), Finish.PLASTER, 0.6)
			for k: int in 5:
				var a: float = -1.2 + k * 0.6
				s.box(92 * side + 18 * sin(a) - 3, -150, 6, 9, -34 + 18 * cos(a), 4, SANDSTONE, Finish.MASONRY, 0.4)
			for k: int in 2:
				s.box(92 * side - 2 + (k * 2 - 1) * 7, -122 + k * 14, 3, 9, -14, 6, INK, Finish.GLASS, 0.4)
		for i: int in 9:
			if i != 4:
				s.box(-73 + i * 17.4, -104, 6, 10, -29, 3, Color(1.0, 0.72, 0.30) if i in [1, 6] else INK, Finish.GLOW if i in [1, 6] else Finish.GLASS, 2.0)
		s.ball(0, -36, -18, Vector3(190, 40, 14), Color(0.40, 0.34, 0.20), Finish.GRASS)
		s.box(-15, -128, 30, 60, -22, 20, SANDSTONE.lightened(0.05), Finish.MASONRY, 0.8)
		s.carve(0.4)
		s.ball(0, -78, -22, Vector3(9, 24, 9), INK, Finish.PLASTER)
		s.fresh()
		for k: int in 4:
			s.rod(-6 + k * 4, -76, -6 + k * 4, -100, -25, 0.8, STEEL.darkened(0.4))
		s.slab(0, -132, -30, Vector3(18, 2, 14), Color(0.42, 0.24, 0.17), Finish.TILES, 0.6, Vector3(0.5, 0, 0))
		s.rod(0, -134, 0, -168, -30, 1.0, STEEL), DUSK)
	p.piece("fahne|%d" % int(fmod(p.time * 4.0, 4.0)), _flag.bind(int(fmod(p.time * 4.0, 4.0))), 0, -160, Vector3(34, 12, 14), 1.0)
	p.stage("vorfeld", func(s: StageModel) -> void:
		s.ball(-70, 22, -10, Vector3(150, 56, 16), Color(0.24, 0.20, 0.13), Finish.GRASS)
		s.ball(110, 22, -14, Vector3(130, 48, 16), Color(0.22, 0.18, 0.12), Finish.GRASS)
		for i: int in 9: # The way up, with a fence that has kept nobody out
			s.rod(-150 + i * 26, -20 - i % 3 * 3, -148 + i * 26, -40 - i % 3 * 3, 10, 1.4, WOOD.darkened(0.3), Finish.WOOD)
			s.rod(-150 + i * 26, -34 - i % 3 * 3, -124 + i * 26, -34 - (i + 1) % 3 * 3, 10, 0.6, STEEL.darkened(0.3)))


static func _flag(s: StageModel, wind: int) -> void:
	for i: int in 8:
		var y: float = 1.6 * sin(i * 0.9 - wind * PI / 2.0) * i / 7.0
		s.box(1 + i * 3.4, -6 + y, 4, 7, 1.4 * sin(i * 0.9 - wind * PI / 2.0), 1.2, INK.lightened(0.08), Finish.CLOTH, 0.4)
		s.box(1 + i * 3.4, 1 + y, 4, 7, 1.4 * sin(i * 0.9 - wind * PI / 2.0), 1.2, Color(0.88, 0.84, 0.74), Finish.CLOTH, 0.4)


static func _waves(p: ScenePainter, top: float, color: Color, count: int = 16) -> void:
	p.fade(top, 2, color.lightened(0.10), color.darkened(0.45))
	p.stage("wasser|%.0f|%s" % [top, color.to_html()], func(s: StageModel) -> void:
		s.slab(0, top / 2.0 + 2.0, -10, Vector3(184, -top / 2.0 + 5.0, 2), color, Finish.CLOTH, 0.2, Vector3(-0.6, 0, 0))
		for i: int in 40:
			var deep: float = Painter.noise(Vector2i(i, 3))
			s.ball(-178.0 + fmod(i * 61.0, 356.0), top + 4 - deep * (top + 6), -4, Vector3(10 + deep * 14, 0.8 + deep, 2), color.lightened(0.06), Finish.GLASS))
	for i: int in count:
		var deep: float = float(i) / count
		var x: float = fposmod(i * 97.0 + p.time * (4.0 + deep * 9.0), 400.0) - 200.0
		p.line(x, top + 4 - deep * (top + 6), x + 12 + deep * 26, top + 4 - deep * (top + 6), Color(1.0, 0.70, 0.36, 0.20 + 0.25 * deep), 0.6 + deep)


## The Danube and the leaning tower of the butchers, who have been blamed for it ever since.
static func _river(p: ScenePainter) -> void:
	_evening(p, -76)
	_houses(p, -70, 4, 46, 13, SANDSTONE.lightened(0.06), 0.35)
	p.fade(-112, -68, Color(0.78, 0.46, 0.22, 0.0), Color(0.78, 0.46, 0.22, 0.30))
	p.stage("stadtmauer", func(s: StageModel) -> void:
		s.box(-184, -84, 368, 26, -10, 10, SANDSTONE.darkened(0.12), Finish.MASONRY, 0.6)
		s.box(-184, -88, 368, 5, -8, 14, SANDSTONE, Finish.PLASTER, 0.8)
		s.slab(98, -108, 0, Vector3(17, 44, 12), SANDSTONE.lightened(0.03), Finish.MASONRY, 0.6, Vector3(0, 0, 0.07))
		s.carve(0.5)
		s.ball(101, -66, 12, Vector3(8, 22, 10), INK, Finish.PLASTER)
		s.fresh()
		for i: int in 3:
			s.box(88 + i * 8 - i % 2, -122 - i % 2 * 14, 4, 8, 13, 3, INK, Finish.GLASS, 1.0)
		s.slab(93, -154, 0, Vector3(20, 2.4, 15), SANDSTONE.darkened(0.1), Finish.PLASTER, 0.6, Vector3(0, 0, 0.07))
		s.slab(92, -157, -2, Vector3(11, 11, 10), SANDSTONE, Finish.PLASTER, 0.4, Vector3(0, 0, 0.07 + PI / 4.0))
		for side: float in [-1.0, 1.0]:
			s.slab(92 + 8.6 * side, -166, 0, Vector3(16, 1.6, 15), [Color(0.24, 0.42, 0.28), Color(0.70, 0.30, 0.18)][0 if side < 0.0 else 1], Finish.TILES, 0.6, Vector3(0, 0, 0.07 - 0.95 * side))
		s.rod(91, -178, 90.4, -190, 0, 1.0, Color(0.86, 0.66, 0.26))
		for i: int in 7: # Reeds and a landing stage
			s.rod(-150 + i * 9, -58, -152 + i * 9, -50, 6, 2.0, WOOD.darkened(0.2), Finish.WOOD)
		s.box(-156, -62, 70, 4, 10, 16, WOOD, Finish.BOARDS, 0.6), DUSK)
	_waves(p, -58, Color(0.22, 0.24, 0.22))
	var bob: float = 1.4 * p.sway(1.2)
	p.piece("schachtel", func(s: StageModel) -> void: # A flat boat, the kind that only ever goes downstream
		s.box(-40, -8, 80, 14, 6, 18, WOOD, Finish.BOARDS, 3)
		s.carve(0.4)
		s.slab(-46, 6, 0, Vector3(12, 9, 30), WOOD, Finish.WOOD, 0.4, Vector3(0, 0, 0.8))
		s.slab(46, 6, 0, Vector3(12, 9, 30), WOOD, Finish.WOOD, 0.4, Vector3(0, 0, -0.8))
		s.fresh()
		for i: int in 4:
			s.slab(-24 + i * 16, -1, 6.4, Vector3(4, 7, 0.8), INK if i % 2 == 0 else Color(0.88, 0.84, 0.74), Finish.WOOD, 0.4, Vector3(0, 0, 0.7))
		s.box(-14, -24, 32, 17, 2, 12, WOOD.lightened(0.1), Finish.BOARDS, 0.6)
		s.slab(2, -26, -4, Vector3(20, 1.6, 10), Color(0.42, 0.24, 0.17), Finish.TILES, 0.6, Vector3(0.35, 0, 0))
		s.box(-8, -19, 7, 7, 2.6, 2, Color(1.0, 0.72, 0.30), Finish.GLOW, 0.4)
		s.rod(34, -6, 62, 14, 8, 1.0, WOOD, Finish.WOOD), -64, -20 + bob, Vector3(66, 34, 16), 1.15, 0.015 * p.sway(0.9))
	p.person(HERO, -26, -24 + bob, 0.62, -0.7)


## The tailor of Ulm, two hundred years late and finally over the river.
static func _glider(p: ScenePainter) -> void:
	_evening(p, -30)
	_houses(p, -26, 8, 24, 17, SANDSTONE.lightened(0.05), 0.4)
	_minster(p, -128, -24, 0.42, false)
	p.fade(-60, -24, Color(0.78, 0.46, 0.22, 0.0), Color(0.78, 0.46, 0.22, 0.35))
	_waves(p, -24, Color(0.22, 0.24, 0.22), 10)
	var at: Vector2 = Vector2(-10 + 26 * p.sway(0.5), -116 + 8 * p.sway(0.9))
	var lean: float = 0.10 * p.sway(0.5, 1.4)
	p.piece("gleiter", func(s: StageModel) -> void:
		var silk: Color = Color(0.82, 0.68, 0.46)
		for side: float in [-1.0, 1.0]:
			for i: int in 6: # Seven ribs a side and the cloth between them
				var x: float = 6.0 + i * 14.0
				var y: float = -7.0 - 9.0 * sin(i * 0.5)
				s.slab((x + 7) * side, y + 7 + i * 0.6, -4, Vector3(8.6, 15 - i * 1.6, 0.7), silk.darkened(0.05 * (i % 2)), Finish.CLOTH, 0.4, Vector3(0.3, 0, -0.17 * side * (i - 2.4)))
				s.rod(x * side, y - 6, x * side * 1.03, y + 24 - i * 3, -1, 0.9, WOOD, Finish.WOOD, 0.5, 4)
			s.rod(4 * side, -12, 48 * side, -23, -2, 1.5, WOOD, Finish.WOOD, 1.2)
			s.rod(48 * side, -23, 92 * side, -12, -2, 1.2, WOOD, Finish.WOOD, 0.5)
			s.rod(3 * side, 8, 46 * side, -20, 2, 0.5, STEEL, Finish.HAIR)
		s.slab(0, 36, -8, Vector3(11, 9, 0.7), silk, Finish.CLOTH, 0.4, Vector3(0.8, 0, 0))
		s.rod(0, -6, 0, 40, -6, 1.2, WOOD, Finish.WOOD), at.x, at.y, Vector3(98, 34, 50), 1.0, lean)
	p.person({"kind": "person", "skin": "#d8a982", "hair": "#6b4a2c", "wear": "uniform", "coat": "#7a2f28", "trousers": "#d0c8b4", "hatkind": "top", "hat": "#26262a", "beard": "sideburns", "eyes": "wide", "mouth": "smile"}, at.x + sin(-lean) * 40, at.y + 40, 1.05, -0.35, lean)


## SPATZ by the sea.
static func _sparrow(p: ScenePainter) -> void:
	_evening(p, -72)
	_waves(p, -72, Color(0.24, 0.32, 0.33), 20)
	p.stage("strand", func(s: StageModel) -> void:
		s.ball(-90, 26, 4, Vector3(150, 52, 12), Color(0.70, 0.54, 0.34), Finish.ROCK)
		for i: int in 12:
			s.ball(-168 + i * 15, -10 - i % 4 * 3, 16, Vector3(3 + i % 3, 1.6, 2), Color(0.86, 0.76, 0.60).darkened(0.12 * (i % 3)), Finish.SHELL)
		s.box(-150, -46, 5, 40, 18, 5, WOOD, Finish.WOOD, 0.8)
		s.box(-172, -58, 50, 17, 20, 3, WOOD.lightened(0.14), Finish.WOOD, 1.2)
		s.slab(2, -18, 18, Vector3(9, 3, 6), Color(0.76, 0.26, 0.16), Finish.SHELL, 2) # The crab that wanted to
		for side: float in [-1.0, 1.0]:
			s.rod(2 + 8 * side, -19, 2 + 15 * side, -26, 20, 1.2, Color(0.76, 0.26, 0.16), Finish.SHELL)
			s.ball(2 + 15 * side, -28, 20, Vector3(3.6, 3, 2), Color(0.80, 0.30, 0.18), Finish.SHELL)
			s.rod(2 + 3 * side, -20, 2 + 3 * side, -25, 20, 0.5, INK)
			for k: int in 3:
				s.rod(2 + (4 + k * 2) * side, -16, 2 + (11 + k * 3) * side, -11, 20, 0.8, Color(0.66, 0.22, 0.14), Finish.SHELL, 0.4), DUSK)
	p.words(Language.t("Meer"), -147, -46, 11, INK, 46)
	var up: float = 6.0 * p.sway(1.0)
	p.shadow(-58, -20, 40, 5)
	var beat: float = snappedf(fmod(p.time * 5.0, TAU), TAU / 8.0)
	p.model("spatz|%.2f" % beat, CreatureModel.build.bind({"kind": "sparrow", "color": "#d9a52e"}, {"idle": beat}), -58, -20 + up, 1.5, -0.5, 0.0, Vector2(52, 90), false, "spatz")


static func _dog(p: ScenePainter) -> void:
	_evening(p, -44)
	_houses(p, -40, 12, 44, 13, SANDSTONE.lightened(0.05))
	p.fade(-90, -38, Color(0.78, 0.46, 0.22, 0.0), Color(0.78, 0.46, 0.22, 0.32))
	_road(p)
	p.shadow(-26, -14, 30, 5)
	p.shadow(38, -12, 34, 5)
	var step: float = snappedf(fmod(p.time * 4.0, TAU), TAU / 8.0)
	p.person(HERO, -26, -13, 2.2, 0.6, 0.0, {"walk": step})
	p.model("hund|%.2f" % step, CreatureModel.build.bind({"kind": "dog"}, {"walk": step}), 40, -11, 1.9, 0.8, 0.0, Vector2(36, 44), false, "hund")


static func _road(p: ScenePainter) -> void:
	p.stage("landstrasse", func(s: StageModel) -> void:
		s.slab(0, -20, -10, Vector3(184, 26, 2), Color(0.26, 0.23, 0.21), Finish.ROCK, 0.4, Vector3(-0.6, 0, 0))
		for i: int in 5:
			s.slab(-150 + i * 76, -16, 4, Vector3(17, 1.4, 1), Color(0.80, 0.74, 0.60), Finish.PLASTER, 0.3, Vector3(-0.6, 0, 0))
		for i: int in 26:
			var x: float = -176.0 + fmod(i * 83.0, 352.0)
			s.ball(x, -36 + i % 6 * 6, 4, Vector3(3 + i % 3, 2, 3), Color(0.40, 0.34, 0.28), Finish.ROCK)
		for i: int in 12:
			s.rod(-170 + i * 31, -38, -168 + i * 31 + i % 3, -46 - i % 4 * 2, 0, 0.8, Color(0.50, 0.42, 0.20), Finish.GRASS, 0.2), DUSK)


static func _hero(p: ScenePainter) -> void:
	_evening(p, -62)
	_houses(p, -58, 6, 26, 17, SANDSTONE.lightened(0.05), 0.5)
	_minster(p, -92, -52, 0.66, false)
	p.fade(-104, -50, Color(0.78, 0.46, 0.22, 0.0), Color(0.78, 0.46, 0.22, 0.40))
	_houses(p, -34, 21, 24, 15, Color(0.44, 0.32, 0.25), 0.5)
	p.stage("anhoehe", func(s: StageModel) -> void:
		s.ball(74, 24, 6, Vector3(170, 62, 16), Color(0.34, 0.28, 0.17), Finish.GRASS)
		for i: int in 24:
			var x: float = -70.0 + i * 11.0
			var y: float = 24.0 - 62.0 * sqrt(maxf(0.0, 1.0 - pow((x - 74.0) / 170.0, 2.0)))
			s.rod(x, y + 3, x + 2 - i % 3 * 2, y - 7 - i % 4 * 2, 6, 0.9, Color(0.52, 0.44, 0.22), Finish.GRASS, 0.2)
		s.box(136, -64, 4, 40, 12, 4, WOOD, Finish.WOOD, 0.8)
		s.slab(140, -58, 14, Vector3(21, 6, 1.4), WOOD.lightened(0.12), Finish.WOOD, 0.8, Vector3(0, 0, 0.06))
		s.slab(163, -56.8, 14, Vector3(4.4, 4.4, 1.4), WOOD.lightened(0.12), Finish.WOOD, 0.6, Vector3(0, 0, PI / 4.0)), DUSK)
	p.words(Language.t("Ulm"), 140, -55, 9, INK, 40)
	p.shadow(58, -36, 26, 4)
	p.piece("gepaeck", func(s: StageModel) -> void:
		s.box(-11, -14, 20, 28, 4, 12, Color(0.40, 0.34, 0.22), Finish.CLOTH, 4)
		s.rod(-12, -17, 10, -17, 0, 4.4, Color(0.46, 0.26, 0.20), Finish.CLOTH)
		s.rod(-6, -20, -6, 12, 5, 0.8, INK, Finish.LEATHER)
		s.rod(5, -20, 5, 12, 5, 0.8, INK, Finish.LEATHER), 46, -100, Vector3(18, 24, 18), 1.0, 0.06)
	p.person(HERO, 58, -35 + 0.5 * p.sway(1.4), 2.3, -0.75, 0.0, {}, "broom")


## The family plot. Somebody has put the shovel back very neatly.
static func _grave(p: ScenePainter) -> void:
	_evening(p, -58)
	_houses(p, -54, 11, 24, 17, SANDSTONE.lightened(0.05), 0.4)
	_minster(p, 96, -50, 0.6, true)
	p.stage("familiengrab", func(s: StageModel) -> void:
		s.ball(-20, 34, 0, Vector3(230, 84, 20), Color(0.32, 0.28, 0.16), Finish.GRASS)
		for i: int in 5: # The rest of the family, in the order in which they did not listen
			var x: float = -164.0 + i * 24
			s.box(x, -64 - i % 3 * 7, 15, 34 + i % 3 * 7, 8, 5, Color(0.48, 0.46, 0.43).darkened(0.08 * (i % 3)), Finish.ROCK, 2.4, (i % 3 - 1) * 0.09)
		s.ball(6, -16, 24, Vector3(58, 12, 16), Color(0.26, 0.18, 0.12), Finish.ROCK)
		s.rod(112, -76, 98, -12, 26, 1.8, WOOD, Finish.WOOD)
		s.slab(96, -8, 26, Vector3(8, 11, 1.6), STEEL, Finish.METAL, 2.0, Vector3(0, 0, 0.2)), DUSK)
	p.place(Vector2(4, -22), 0.03, Vector2.ONE * 1.05)
	HeirScenes.stone(p)
	p.place()
	p.thing("sparrow", 20, -115, 1.0, -0.5)


# --- Inside -------------------------------------------------------------------

static func _hall(p: ScenePainter) -> void:
	p.stage("halle", func(s: StageModel) -> void:
		s.box(-184, -206, 368, 170, -60, 6, Color(0.36, 0.29, 0.22), Finish.PLASTER)
		for i: int in 9:
			s.box(-172 + i * 42, -206, 9, 172, -54, 8, Color(0.30, 0.23, 0.17), Finish.WOOD, 1)
		s.slab(0, -16, -20, Vector3(184, 32, 2), Color(0.30, 0.25, 0.20), Finish.TILES, 0.3, Vector3(-0.6, 0, 0)), DUSK)
	p.shape([-24, -202, 24, -202, 118, 2, -118, 2], Color(1.0, 0.76, 0.40, 0.10))
	p.fade(-200, -110, Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.0))


## Everybody was replaced on the same day. The replacements still smile.
static func _office(p: ScenePainter) -> void:
	_hall(p)
	p.words("SPATZ", 0, -152, 26, Color(0.94, 0.72, 0.36, 0.9), 200)
	for row: int in 2:
		var grow: float = 0.74 + row * 0.36
		var many: int = 5 - row * 2
		for i: int in many:
			var x: float = (i - (many - 1) / 2.0) * (68.0 + row * 40.0)
			var y: float = -46.0 + row * 38.0
			p.shadow(x, y, 34 * grow, 6 * grow)
			p.piece("arbeitsplatz|%d" % ((i + row) % 3), _workplace.bind((i + row) % 3), x, y, Vector3(38, 74, 6), grow, 0.0, 0.0, false, DUSK)
			p.glow(x, y - 54 * grow, 30 * grow, Color(0.35, 0.95, 0.45, 0.20 + 0.10 * p.sway(2.0, i * 1.7 + row)))


static func _workplace(s: StageModel, kind: int) -> void:
	s.box(-34, -34, 68, 4, 14, 26, WOOD.lightened(0.05), Finish.WOOD, 1)
	for side: float in [-1.0, 1.0]:
		s.box(30 * side - 2, -31, 4, 33, 12, 4, WOOD.darkened(0.2), Finish.WOOD, 0.8)
	s.box(10, -31, 20, 24, 11, 16, WOOD, Finish.WOOD, 1)
	for i: int in 2:
		s.box(12, -29 + i * 11, 16, 9, 12, 2, WOOD.lightened(0.08), Finish.WOOD, 0.8)
		s.ball(20, -25 + i * 11, 12.4, Vector3(1.4, 1.4, 1), STEEL, Finish.METAL)
	s.box(-17, -66, 34, 28, 6, 18, Color(0.62, 0.58, 0.48), Finish.SHELL, 3)
	s.box(-13, -62.5, 26, 20, 6.8, 3, Color(0.06, 0.16, 0.09), Finish.GLASS, 2)
	s.drum(0, -38, 0, 8, 4, Color(0.56, 0.52, 0.42), Finish.SHELL, 1)
	var glow: Color = Color(0.40, 1.0, 0.52)
	for side: float in [-1.0, 1.0]:
		s.ball(5 * side, -56, 7.4, Vector3(1.7, 2.2, 0.8), glow, Finish.GLOW)
	for i: int in 5:
		var a: float = 0.4 + i * (PI - 0.8) / 5.0
		var b: float = 0.4 + (i + 1) * (PI - 0.8) / 5.0
		s.rod(cos(a) * 7, -51 + sin(a) * 4, cos(b) * 7, -51 + sin(b) * 4, 7.4, 0.8, glow, Finish.GLOW)
	s.slab(0, -35, 12, Vector3(14, 1.2, 4), Color(0.56, 0.52, 0.44), Finish.SHELL, 0.6, Vector3(0.3, 0, 0))
	match kind:
		0: # A plant that nobody told
			s.drum(-26, -42, 6, 4, 8, Color(0.62, 0.32, 0.20), Finish.ROCK, 0.6)
			for i: int in 5:
				s.rod(-26, -42, -34 + i * 4, -50 + absf(i - 2.0) * 3, 6, 0.8, Color(0.46, 0.36, 0.18), Finish.GRASS, 0.3)
		1:
			for i: int in 5:
				s.box(-32 + i % 2, -36 - i * 1.8, 13, 1.7, 10, 10, Color(0.84, 0.78, 0.64), Finish.CLOTH, 0.3)
		2:
			s.drum(25, -41, 6, 3.4, 7, Color(0.82, 0.78, 0.70), Finish.SHELL, 0.6)
			s.hoop(29.4, -37.6, 6, 2, 0.7, Color(0.82, 0.78, 0.70), Finish.SHELL)


static func _ledger(p: ScenePainter) -> void:
	p.stage("schreibpult", func(s: StageModel) -> void:
		for i: int in 5:
			s.box(-184, -206 + i * 43, 368, 42.4, -10, 6, Color(0.34, 0.22, 0.14).lightened(0.03 * (i % 2)), Finish.WOOD, 1.2)
		s.box(-112, -176, 224, 156, -3, 6, Color(0.30, 0.13, 0.10), Finish.LEATHER, 4)
		for side: float in [-1.0, 1.0]:
			for i: int in 4:
				s.box(-106 if side < 0.0 else 2.0, -170 + i * 0.7, 104 - i * 0.6, 144, -1 + i * 1.2, 2, Color(0.82, 0.74, 0.56).darkened(0.04 * (3 - i)), Finish.CLOTH, 0.8)
			s.box(108 * side - 5, -178, 10, 12, 0, 8, Color(0.80, 0.60, 0.24), Finish.METAL, 2)
			s.box(108 * side - 5, -30, 10, 12, 0, 8, Color(0.80, 0.60, 0.24), Finish.METAL, 2)
		s.rod(0, -170, 0, -26, 2, 1.4, Color(0.44, 0.34, 0.22), Finish.CLOTH)
		s.box(-3, -40, 6, 38, 5, 1, Color(0.62, 0.12, 0.10), Finish.CLOTH, 0.4)
		s.drum(150, -154, 0, 13, 18, Color(0.16, 0.18, 0.24), Finish.GLASS, 3)
		s.drum(150, -164, 0, 7, 10, Color(0.16, 0.18, 0.24), Finish.GLASS, 2)
		s.rod(152, -168, 172, -204, 4, 1.4, Color(0.88, 0.84, 0.76), Finish.HAIR)
		s.slab(168, -194, 4, Vector3(4.4, 14, 0.8), Color(0.88, 0.84, 0.76), Finish.HAIR, 0.6, Vector3(0, 0, -0.5))
		s.box(134, -52, 34, 12, 8, 20, WOOD, Finish.WOOD, 3) # The stamp that did it
		s.rod(151, -52, 151, -74, 0, 4.4, WOOD.lightened(0.1), Finish.WOOD, 3.4)
		s.ball(151, -80, 0, Vector3(8.4, 8, 8), WOOD.lightened(0.1), Finish.WOOD), DUSK)
	for side: int in 2:
		for i: int in 11:
			var x: float = -98.0 + side * 108.0
			var y: float = -156.0 + i * 12.0
			var wide: float = 40.0 + 26.0 * Painter.noise(Vector2i(i, 5 + side))
			p.line(x, y, x + wide, y, Color(0.26, 0.19, 0.13), 1.6)
			p.line(x + 74, y, x + 88, y, Color(0.26, 0.19, 0.13), 1.6)
			p.line(x - 2, y - 0.4, x + wide + 2, y + 0.6, Color(0.62, 0.12, 0.08, 0.8), 0.7)
	p.glow(0, -110, 150, Color(1.0, 0.74, 0.36, 0.16))
	p.place(Vector2(0, -92), -0.18)
	p.frame(-104, -19, 208, 38, Color(0.70, 0.12, 0.08, 0.92), 3.2)
	p.frame(-99, -14, 198, 28, Color(0.70, 0.12, 0.08, 0.92), 0.9)
	p.words(Language.t("ABGESCHRIEBEN"), 0, 11, 29, Color(0.70, 0.12, 0.08, 0.92), 196)
	p.place()


static func _plug(p: ScenePainter) -> void:
	_hall(p)
	p.stage("steckdose", func(s: StageModel) -> void:
		var cream: Color = Color(0.80, 0.76, 0.64)
		s.box(-58, -156, 116, 104, -34, 10, cream, Finish.SHELL, 8)
		s.plate(0, -104, -33, 40, 4, cream.darkened(0.08), Finish.SHELL, 2)
		s.plate(0, -104, -31, 33, 4, Color(0.12, 0.11, 0.10), Finish.SHELL, 1)
		s.hoop(0, -104, -27, 33, 2.4, cream.darkened(0.14), Finish.SHELL)
		for side: float in [-1.0, 1.0]:
			s.plate(14 * side, -104, -26.4, 5, 1, Color(0.02, 0.02, 0.02), Finish.GLASS, 0.4)
			s.hoop(14 * side, -104, -26, 5.4, 1.0, STEEL)
			s.box(-4, -104 + 30 * side - 3, 8, 6, -25, 4, STEEL.lightened(0.1), Finish.METAL, 1)
			s.ball(49 * side, -104, -33, Vector3(3.4, 3.4, 2), STEEL, Finish.METAL)
		for i: int in 5: # It has been warm for a while
			s.ball(-24 + i * 12, -140 - i % 2 * 5, -33, Vector3(8, 9, 1.0), Color(0.24, 0.19, 0.15), Finish.PLASTER)
		var way: Array[Vector2] = [Vector2(-188, -14), Vector2(-150, -8), Vector2(-112, -16), Vector2(-78, -12), Vector2(-46, -22), Vector2(-20, -24)]
		for i: int in 5:
			s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 10, 5, INK.lightened(0.05), Finish.LEATHER)
			s.melt(1.5)
		s.fresh()
		s.rod(-22, -24, 6, -27, 10, 9, cream, Finish.SHELL, 13)
		s.rod(6, -27, 26, -29, 10, 14, cream, Finish.SHELL, 15)
		for i: int in 4:
			s.rod(-14 + i * 5, -34 - i * 1.4, -14 + i * 5, -16 + i * 1.2, 20 + i, 1.0, cream.darkened(0.2), Finish.SHELL)
		for i: int in 2:
			s.rod(38, -36 + i * 14, 60, -38 + i * 14, 12, 2.8, STEEL.lightened(0.2)), DUSK)
	if fmod(p.time, 2.4) < 0.25:
		for side: float in [-1.0, 1.0]:
			p.glow(14 * side, -104, 26, Color(0.6, 0.85, 1.0, 0.9))
			p.path([14 * side, -104, 18 * side, -94, 12 * side, -88, 20 * side, -76], Color(0.80, 0.94, 1.0), 1.4)
