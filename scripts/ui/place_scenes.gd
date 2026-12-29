class_name PlaceScenes
extends RefCounted

## Pictures for things in the places around the city, from Altheim to the university.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const RED: Color = Color(0.70, 0.18, 0.13)
const IVORY: Color = Color(0.89, 0.82, 0.66)
const PLASTER: Color = Color(0.78, 0.74, 0.64)

const IDS: Array[String] = ["zapfsaeule", "altheim", "reh", "loewenmensch", "hoehlenbild", "baerengrube", "brot", "vitrine", "theater", "auffuehrung", "linienrichter", "hausmeister", "festung", "zisterne"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"zapfsaeule": _pump(p, node)
		"altheim": _candidate(p)
		"reh": _deer(p, node)
		"loewenmensch": _lion_man(p)
		"hoehlenbild": _cave_painting(p, node == "malen")
		"baerengrube": _bear_pit(p, node)
		"brot": _display_case(p, true, false)
		"vitrine": _display_case(p, node in ["start", "unten"], node == "unten")
		"theater": _stage(p, "", true)
		"auffuehrung": _stage(p, node, node in ["leer"])
		"linienrichter": _linesman(p, node)
		"hausmeister": _caretaker(p, node)
		"festung": _field_post(p)
		"zisterne": _cistern(p, node)


## The only pump that still runs. It does not run on petrol.
static func _pump(p: ScenePainter, node: String) -> void:
	p.country(-46, Color(0.24, 0.23, 0.22))
	p.shadow(-14, -10, 42, 7)
	p.stage("zapfsaeule", func(s: StageModel) -> void:
		var paint: Color = Color(0.86, 0.84, 0.78)
		s.box(-94, -200, 188, 16, 20, 60, paint.darkened(0.12), Finish.METAL, 2.0)
		s.box(-94, -186, 188, 5, 21, 60, RED, Finish.METAL, 1.4)
		for x: float in [-78.0, 80.0]:
			s.rod(x, -184, x, -20, -20, 3.4, STEEL)
		s.box(-60, -14, 128, 12, 14, 34, Color(0.46, 0.44, 0.40), Finish.PLASTER, 2.0)
		s.box(-46, -150, 62, 140, 8, 24, paint, Finish.METAL, 5.0)
		s.box(-48, -154, 66, 22, 10, 28, RED, Finish.METAL, 4.0)
		s.box(-42, -130, 54, 38, 9.4, 4, STEEL.darkened(0.2), Finish.METAL, 3.0)
		s.box(-39, -127, 48, 32, 10, 4, Color(0.05, 0.09, 0.08), Finish.GLASS, 2.0)
		# A small window, so that the customer can see what he gets.
		s.box(-37, -87, 44, 50, 9.4, 4, STEEL.darkened(0.1), Finish.METAL, 3.0)
		s.box(-33, -83, 36, 42, 10, 4, Color(0.13, 0.13, 0.14), Finish.GLASS, 2.0)
		for i: int in 4:
			s.ball(-34.6 + i % 2 * 39, -84.6 + i / 2 * 45, 10, Vector3(1.4, 1.4, 1), STEEL, Finish.METAL)
		s.box(12, -90, 8, 12, 6, 10, INK, Finish.METAL, 2.0)
		var way: Array[Vector2] = [Vector2(18, -84), Vector2(32, -64), Vector2(38, -40), Vector2(46, -20), Vector2(56, -28), Vector2(60, -56), Vector2(57, -86)]
		for i: int in 6:
			s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 12, 2.8, INK.lightened(0.06), Finish.LEATHER)
			s.melt(1.0)
		s.fresh()
		s.slab(57, -88, 13, Vector3(9, 6, 3.4), RED, Finish.SHELL, 2.4, Vector3(0, 0, 0.2))
		s.rod(58, -84, 55, -70, 13, 3.4, RED.darkened(0.15), Finish.SHELL, 2.8)
		s.rod(49, -92, 37, -108, 13, 1.7, STEEL.lightened(0.1))
		s.ball(38, -12, 18, Vector3(13, 1.6, 6), ScenePainter.BLOOD, Finish.WET)
		for i: int in 3:
			s.rod(-30 + i * 13, -38, -30 + i * 13, -30 + i * 6, 9, 1.0, ScenePainter.BLOOD.darkened(0.1), Finish.WET, 1.6))
	p.words("4", -15, -138, 14, ScenePainter.PAPER, 40)
	var amount: String = {"gut": "3,9", "spende": "5,9", "leer": "0,0"}.get(node, "5,4")
	p.words(amount + " l", -15, -113, 13, Color(1.0, 0.45, 0.35), 44)
	p.words(Language.t("Typ: gemischt"), -15, -101, 7, Color(1.0, 0.45, 0.35, 0.8), 44)
	var level: float = 4.0 if node == "leer" else 28.0 + p.sway(1.4) * 1.5
	p.rect(-31, -43 - level, 32, level, ScenePainter.BLOOD.lightened(0.08))
	p.oval(-15, -43 - level, 16, 1.8, ScenePainter.BLOOD.lightened(0.28))
	p.rect(-29, -43 - level, 3, level, Color(1, 1, 1, 0.14))
	for i: int in 0 if node == "leer" else 3:
		var rise: float = fmod(p.time * 9.0 + i * 11.0, 24.0)
		p.oval(-24 + i * 9, -46 - rise, 1.6, 1.6, Color(0.95, 0.45, 0.40, 0.8))
	p.path([-30, -80, -20, -80], Color(1, 1, 1, 0.5), 1.4)
	var drop: float = fmod(p.time * 0.8, 1.0)
	if node != "leer":
		p.oval(37, -107 + drop * 92, 1.6, 2.8, Color(ScenePainter.BLOOD.lightened(0.1), 1.0 - drop * 0.4))
	if node == "spende":
		p.glow(0, -100, 90, Color(0.9, 0.5, 0.9, 0.20 + 0.08 * p.sway(3.0)))


## He ran for mayor. The draught still runs through him.
static func _candidate(p: ScenePainter) -> void:
	p.room(PLASTER.darkened(0.25), -40, Color(0.32, 0.23, 0.15), Finish.PLASTER, Finish.WOOD)
	p.stage("rathausflur", func(s: StageModel) -> void:
		for x: float in [-76.0, 72.0]: # Half-timbering
			s.box(x - 5, -206, 10, 168, -14, 6, WOOD.darkened(0.15), Finish.WOOD, 1.6)
		s.rod(-72, -96, -20, -44, -15, 4.4, WOOD.darkened(0.18), Finish.WOOD)
		s.box(-94, -204, 188, 10, -13, 6, WOOD.darkened(0.12), Finish.WOOD, 1.6)
		s.box(28, -176, 40, 52, -13, 6, WOOD.darkened(0.05), Finish.WOOD, 2.0)
		s.carve(0.4)
		s.box(33, -171, 30, 42, -8, 8, INK, Finish.WOOD, 0.4)
		s.fresh()
		s.box(32, -172, 32, 44, -18, 2, Color(0.80, 0.62, 0.40), Finish.GLASS, 0.4)
		s.box(47, -172, 2.4, 44, -14, 3, WOOD.darkened(0.05), Finish.WOOD, 0.6)
		s.box(32, -151, 32, 2.4, -14, 3, WOOD.darkened(0.05), Finish.WOOD, 0.6)
		s.box(2, -46, 74, 6, 8, 26, WOOD.lightened(0.10), Finish.WOOD, 1.6)
		for x: float in [8.0, 66.0]:
			s.box(x, -42, 6, 34, 4, 6, WOOD.darkened(0.05), Finish.WOOD, 1.2)
		for i: int in 6:
			s.ball(-60 + i * 9, -14 - i % 3 * 5, 14, Vector3(6, 2, 3), [ScenePainter.LEAF, Color(0.62, 0.40, 0.12)][i % 2], Finish.LEATHER))
	p.sheet(-22, -134, 68, 88, -0.05, ScenePainter.PAPER)
	p.place(Vector2(-22, -120), -0.05)
	p.rect(-30, -54, 60, 48, Color(0.56, 0.68, 0.74))
	p.piece("kandidat", func(s: StageModel) -> void:
		s.ball(0, 10, 0, Vector3(25, 17, 6), Color("#33506a"), Finish.CLOTH)
		s.carve(0.2)
		s.box(-40, 6, 80, 40, 20, 40, INK, Finish.CLOTH, 0.2)
		s.fresh()
		s.slab(0, 1, 6, Vector3(3.4, 5, 1), RED, Finish.CLOTH, 0.8), 0, -12, Vector3(28, 10, 8))
	p.head({"skin": "#d8a982", "hair": "#4a3826", "coat": "#33506a", "beard": "moustache", "smile": true}, 0, -20, 2.4)
	p.words(Language.t("Ein frischer Wind"), 0, 8, 8, RED, 62)
	p.words(Language.t("Wählt mich"), 0, 19, 7, INK, 62, false)
	p.place()
	p.bones("sit", {"coat": "#33506a", "trousers": "#2c3038", "shoes": "#2a1c12"}, 26, -14, 2.4, -0.4)
	for i: int in 4:
		var x: float = fmod(p.time * 40.0 + i * 47.0, 190.0) - 95.0
		p.path([x - 18, -70 - i * 9, x, -73 - i * 9 + 2 * p.sway(3.0, i), x + 16, -70 - i * 9], Color(1, 1, 1, 0.22), 1.4)


## The pick-up service has found somebody with the right number.
static func _deer(p: ScenePainter, node: String) -> void:
	p.country(-54)
	p.stage("landstrasse", func(s: StageModel) -> void:
		s.slab(0, -14, 4, Vector3(96, 20, 2), ScenePainter.ASPHALT.lightened(0.08), Finish.ROCK, 0.6, Vector3(-0.5, 0, 0.04))
		for i: int in 4:
			s.slab(-72 + i * 46, -13 - i * 1.8, 8, Vector3(12, 1.8, 0.8), ScenePainter.PAPER.darkened(0.1), Finish.PLASTER, 0.4, Vector3(-0.5, 0, 0.04))
		s.rod(76, -92, 76, -30, -6, 1.8, STEEL)
		for i: int in 3:
			var a: Vector2 = Vector2.from_angle(-PI / 2.0 + i * TAU / 3.0) * 16.0
			var b: Vector2 = Vector2.from_angle(-PI / 2.0 + (i + 1) * TAU / 3.0) * 16.0
			s.rod(76 + a.x, -100 + a.y, 76 + b.x, -100 + b.y, -4, 2.4, RED, Finish.SHELL)
		s.m.skirt(Vector3(76, 95, -5), 9, 2, 6, 0.6, ScenePainter.PAPER, Finish.SHELL)
		for i: int in 14:
			s.rod(-88 + i * 13, -40, -86 + i * 13 + sin(i * 2.0) * 4, -50 - i % 4 * 3, -2, 1.0, Color(0.46, 0.42, 0.22), Finish.GRASS, 0.3))
	if node == "geh":
		p.shadow(4, -12, 54, 7)
		p.thing("coffin", 4, -14, 2.3, 0.5, 0.0, WOOD)
		p.somebody("aussendienst", -54, -12, 1.9, 0.4)
		p.piece("geweih", func(s: StageModel) -> void:
			var horn: Color = Color(0.62, 0.46, 0.30)
			s.rod(0, 0, 6, -14, 0, 2.0, horn, Finish.WOOD, 1.6)
			s.rod(6, -14, 12, -26, 0, 1.6, horn, Finish.WOOD, 0.6)
			s.rod(3, -8, 13, -12, 0, 1.4, horn, Finish.WOOD, 0.5)
			s.rod(6, -14, 0, -24, 0, 1.3, horn, Finish.WOOD, 0.5), 30, -60, Vector3(16, 30, 4), 1.0, 0.08 * p.sway(9.0))
		return
	var hop: float = absf(p.sway(5.0)) * 16.0 if node == "klatsch" else 0.0
	p.shadow(18, -10, 32)
	p.thing("deer", 18 + hop, -10 - hop, 2.5, -0.5, 0.0, Color(0.55, 0.36, 0.20))
	p.somebody("aussendienst", -58, -10, 1.9, 0.6)
	p.somebody("aussendienst", -30, -22, 1.7, 0.4)
	p.board(-22, -140 - hop, 80, 20, ScenePainter.PAPER, RED)
	p.words(Language.t("Verstorben"), 18, -126 - hop, 9, RED, 76)


static func _rock_wall(s: StageModel, color: Color) -> void:
	s.box(-94, -206, 188, 212, -10, 10, color, Finish.ROCK, 2.0)
	s.melt(9.0)
	for i: int in 22:
		var x: float = -88.0 + (i * 53) % 178
		var y: float = -196.0 + (i * 67) % 196
		s.ball(x, y, -12, Vector3(20, 14, 5) * (0.7 + 0.6 * Painter.noise(Vector2i(i, 6))), color, Finish.ROCK)


## Thirty-one centimetres of patience.
static func _lion_man(p: ScenePainter) -> void:
	p.fade(-200, 4, Color(0.10, 0.08, 0.07), Color(0.24, 0.18, 0.13))
	p.stage("hoehle", func(s: StageModel) -> void:
		var rock: Color = Color(0.38, 0.31, 0.24)
		_rock_wall(s, rock)
		s.fresh()
		for i: int in 9: # Stalactites, some of them older than the figure
			var x: float = -84.0 + i * 21.0
			s.rod(x, -208, x + 2, -178 + (i * 17) % 34, 2 + i % 3 * 4, 7, rock.lightened(0.08), Finish.ROCK, 0.8)
		for i: int in 4:
			s.rod([-78.0, -64.0, 70.0, 82.0][i], 2, [-78.0, -64.0, 70.0, 82.0][i], [-44.0, -24.0, -30.0, -58.0][i], 6, 9, rock.lightened(0.06), Finish.ROCK, 1.0)
		s.ball(0, -4, 6, Vector3(52, 28, 22), rock.lightened(0.16), Finish.ROCK)
		s.melt(4.0)
		s.slab(0, -28, 6, Vector3(34, 4, 16), rock.lightened(0.18), Finish.ROCK, 3.0)
		s.fresh()
		for i: int in 9: # Splinters that nobody has been able to place
			s.slab(-44 + i * 11, -14 + i % 3 * 5, 26, Vector3(3 + i % 3, 1.4, 1.4), IVORY.darkened(0.12), Finish.SHELL, 1.0, Vector3(0.3, i, i * 0.9)))
	p.glow(0, -96, 100, Color(1.0, 0.75, 0.4, 0.28 + 0.05 * p.sway(5.0)))
	var look: Dictionary = {"skin": "#e3d1a8", "hair": "#e3d1a8", "coat": "#e3d1a8", "trousers": "#d8c69c", "shoes": "#d0bd92", "hat": "#e3d1a8", "hatkind": "lion", "hairdo": "bald"}
	p.shadow(0, -31, 24, 4)
	p.person(look, 0, -32, 2.5, -0.25)
	p.piece("kerben", func(s: StageModel) -> void: # Cuts in the arm, seven of them
		for i: int in 7:
			s.rod(-3.4, -12 + i * 4, 3.4, -13 + i * 4, 0, 0.6, IVORY.darkened(0.5), Finish.WOOD, 0.4), 24, -80, Vector3(6, 16, 16))


static func _cave_painting(p: ScenePainter, added: bool) -> void:
	p.stage("hoehlenbild|%s" % added, func(s: StageModel) -> void:
		_rock_wall(s, Color(0.66, 0.51, 0.36))
		s.stain()
		var soot: Color = Color(0.15, 0.10, 0.08)
		var ochre: Color = Color(0.62, 0.24, 0.11)
		var deep: float = 30.0
		for i: int in 2: # Mammoths
			var x: float = -52.0 + i * 12.0
			var y: float = -140.0 + i * 52.0
			s.ball(x, y, 0, Vector3(22, 14, deep), ochre, Finish.ROCK)
			s.ball(x - 18, y - 7, 0, Vector3(10, 10, deep), ochre.darkened(0.12), Finish.ROCK)
			_stroke(s, [x - 26, y - 4, x - 32, y + 8, x - 26, y + 14], ochre, 1.8)
			_stroke(s, [x - 24, y + 2, x - 36, y + 4, x - 40, y - 5], IVORY, 1.1)
			for leg: int in 4:
				_stroke(s, [x - 13 + leg * 9, y + 8, x - 13 + leg * 9, y + 21], ochre.darkened(0.1), 2.2)
		for i: int in 4: # People in a hurry
			var x: float = 2.0 + i * 11.0
			var y: float = -108.0 + i % 2 * 15.0
			s.ball(x, y - 15, 0, Vector3(3, 3.4, deep), soot, Finish.ROCK)
			_stroke(s, [x, y - 12, x - 2, y], soot, 1.2)
			_stroke(s, [x - 8, y + 9, x - 2, y, x + 5, y + 8], soot, 1.1)
			_stroke(s, [x - 7, y - 11, x, y - 8, x + 6, y - 14], soot, 1.0)
		# The thing they are running from.
		s.box(52, -132, 26, 18, 20, 60, soot, Finish.ROCK, 0.0)
		_stroke(s, [57, -132, 53, -148], soot, 1.1)
		_stroke(s, [73, -132, 78, -148], soot, 1.1)
		_stroke(s, [56, -114, 52, -104], soot, 1.4)
		_stroke(s, [74, -114, 78, -104], soot, 1.4)
		for i: int in 7:
			_stroke(s, [-66 + i * 7, -44, -67 + i * 7, -26], soot, 1.1)
		for h: int in 2: # Hands
			var x: float = 36.0 + h * 34.0
			s.ball(x, -36, 0, Vector3(10, 11, deep), ochre if h == 0 else soot, Finish.ROCK)
			for i: int in 4:
				_stroke(s, [x - 7 + i * 4.6, -42, x - 11 + i * 7, -62 + absf(i - 1.4) * 3], ochre if h == 0 else soot, 2.2)
			_stroke(s, [x + 7, -36, x + 17, -44], ochre if h == 0 else soot, 2.2)
		if added:
			s.ball(4, -48, 0, Vector3(10, 13, deep), soot, Finish.ROCK)
			for x: float in [0.0, 8.0]:
				s.ball(x, -51, 0, Vector3(1.8, 1.8, deep), IVORY, Finish.ROCK)
			_stroke(s, [0, -42, 4, -45, 8, -42], IVORY, 0.9))
	for i: int in 3:
		p.oval(58 + i * 7, -122, 2, 2, Color(1.0, 0.55, 0.25) if fmod(p.time * 2.0 + i, 3.0) < 1.5 else Color(0.62, 0.24, 0.11))
	p.fade(-200, -150, Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.0))
	p.glow(-10, -90, 120, Color(1.0, 0.7, 0.35, 0.16 + 0.04 * p.sway(6.0)))


static func _stroke(s: StageModel, points: Array, color: Color, thick: float) -> void:
	for i: int in range(0, points.size() - 2, 2):
		var a: Vector2 = Vector2(points[i], points[i + 1])
		var b: Vector2 = Vector2(points[i + 2], points[i + 3])
		s.slab((a.x + b.x) / 2.0, (a.y + b.y) / 2.0, 0, Vector3(a.distance_to(b) / 2.0 + thick * 0.6, thick, 30), color, Finish.ROCK, 0.0, Vector3(0, 0, -(b - a).angle()))


static func _bear_pit(p: ScenePainter, node: String) -> void:
	p.fade(-200, 4, Color(0.30, 0.24, 0.18), Color(0.20, 0.15, 0.11))
	p.stage("grube", func(s: StageModel) -> void:
		var earth: Color = Color(0.46, 0.36, 0.26)
		s.box(-94, -206, 188, 212, -10, 30, earth, Finish.ROCK, 2.0)
		s.carve(6.0)
		s.ball(0, -90, -6, Vector3(72, 66, 34), earth, Finish.ROCK)
		s.fresh()
		s.ball(0, -84, -40, Vector3(74, 66, 6), Color(0.12, 0.09, 0.07), Finish.ROCK)
		for i: int in 20:
			var way: Vector2 = Vector2.from_angle(i * TAU / 20.0)
			s.ball(way.x * 76, -90 + way.y * 70, -6, Vector3(11, 9, 7) * (0.7 + 0.6 * Painter.noise(Vector2i(i, 4))), earth.lightened(0.10), Finish.ROCK)
		for i: int in 10: # What visitors have left behind
			var x: float = -78.0 + i * 17.0
			s.rod(x, -10 - i % 3 * 6, x + 10, -13 - i % 2 * 7, 2, 1.5, ScenePainter.BONE, Finish.SHELL)
			s.ball(x, -10 - i % 3 * 6, 2, Vector3(2.6, 2.2, 2), ScenePainter.BONE, Finish.SHELL)
		for i: int in 5: # Berries
			s.ball(-70 + i * 34, -24 + i % 2 * 9, 2, Vector3(5, 4.4, 4), Color(0.56, 0.12, 0.20), Finish.GLASS))
	# Down there is a lot of fur, and it breathes. Or something in it does.
	var breath: float = p.sway(1.1) * 1.4
	p.piece("baer", func(s: StageModel) -> void:
		var fur: Color = Color(0.34, 0.22, 0.14)
		s.ball(-6, -4, -4, Vector3(38, 22, 16), fur, Finish.HAIR)
		s.melt(5.0)
		s.ball(-22, 6, 0, Vector3(16, 14, 12), fur, Finish.HAIR)
		s.ball(10, 8, 2, Vector3(12, 9, 10), fur, Finish.HAIR)
		s.fresh()
		s.ball(24, -8, 8, Vector3(15, 13, 12), fur.lightened(0.06), Finish.HAIR)
		s.melt(3.0)
		s.ball(28, -3, 17, Vector3(7, 5.6, 7), fur.lightened(0.16), Finish.HAIR)
		s.fresh()
		for x: float in [14.0, 33.0]:
			s.ball(x, -19, 6, Vector3(4.6, 4.6, 3), fur, Finish.HAIR)
			s.ball(x, -18.6, 8, Vector3(2.6, 2.6, 2), Color(0.52, 0.36, 0.28), Finish.SKIN)
		s.ball(29, -6, 23, Vector3(2.8, 2, 1.8), INK, Finish.WET)
		for x: float in [18.0, 30.0]:
			s.rod(x - 2, -10.4, x + 2, -10, 19, 0.7, INK, Finish.CLOTH)
		for i: int in 3:
			s.rod(2 + i * 4, 14, 1 + i * 4, 18, 9, 1.2, Color(0.74, 0.70, 0.60), Finish.SHELL, 0.4), 0, -72 - breath, Vector3(48, 30, 24))
	p.oval(0, -84, 74, 68, Color(0.02, 0.01, 0.01, 0.35))
	if node == "ruf":
		p.glow(-22, -88, 34, Color(0.4, 1.0, 0.5, 0.5))
		p.piece("handy", func(s: StageModel) -> void:
			s.box(-6.4, -10, 12.8, 20, 2, 3, INK, Finish.SHELL, 1.6)
			s.box(-5, -8, 10, 15, 2.6, 3, Color(0.40, 0.98, 0.52), Finish.GLOW, 0.6), -22, -88, Vector3(9, 12, 12), 1.0, 0.03 * signf(p.sway(26.0)))
	elif node == "blume":
		var fly: float = fmod(p.time * 0.7, 1.0)
		p.piece("schuh", func(s: StageModel) -> void:
			var hide: Color = Color(0.44, 0.27, 0.15)
			s.ball(3, 0, 0, Vector3(10, 4.2, 4.4), hide, Finish.LEATHER)
			s.melt(2.0)
			s.rod(-5, 0, -6, -6, 0, 4.2, hide, Finish.LEATHER)
			s.fresh()
			s.box(-10, 2.6, 23, 2.6, 4.6, 9, INK, Finish.LEATHER, 1.0), 10 + 24 * fly, -80 - 90 * fly + 60 * fly * fly, Vector3(15, 12, 8), 1.0, fly * 6.0)


## The last bread in the world. From below one can see the seam.
static func _display_case(p: ScenePainter, bread: bool, below: bool) -> void:
	p.room(Color(0.48, 0.41, 0.34), -40, Color(0.30, 0.22, 0.15), Finish.PLASTER, Finish.WOOD)
	p.shadow(0, -12, 58, 8)
	p.stage("vitrine|%s|%s" % [bread, below], func(s: StageModel) -> void:
		for side: float in [-1.0, 1.0]: # Other bakers, in oil
			s.box(66 * side - 17, -176, 34, 44, -10, 4, Color(0.72, 0.56, 0.26), Finish.METAL, 2.0)
			s.box(66 * side - 13, -172, 26, 36, -9, 4, Color(0.24, 0.20, 0.17), Finish.CLOTH, 0.4)
			s.ball(66 * side, -156, -5, Vector3(6, 7, 3), Color(0.76, 0.58, 0.44), Finish.SKIN)
			s.ball(66 * side, -165, -5, Vector3(8, 5, 3), ScenePainter.PAPER, Finish.CLOTH)
			s.ball(66 * side, -141, -5, Vector3(10, 6, 2.4), ScenePainter.PAPER.darkened(0.15), Finish.CLOTH)
		s.box(-46, -64, 92, 54, 12, 34, WOOD.darkened(0.05), Finish.WOOD, 1.4)
		s.box(-50, -14, 100, 8, 14, 38, WOOD.darkened(0.15), Finish.WOOD, 1.6)
		s.box(-40, -58, 80, 40, 13.4, 3, WOOD.lightened(0.08), Finish.WOOD, 1.4)
		s.box(-53, -72, 106, 9, 16, 42, WOOD.lightened(0.10), Finish.WOOD, 2.0)
		s.ball(0, -76, 2, Vector3(41, 8, 16), RED.darkened(0.08), Finish.CLOTH)
		for x: float in [-1.0, 1.0]:
			s.ball(39 * x, -74, 6, Vector3(3, 3, 3), Color(0.82, 0.64, 0.26), Finish.HAIR)
		if bread:
			var crust: Color = Color(0.70, 0.42, 0.17)
			s.ball(0, -94, 4, Vector3(34, 19, 17), crust, Finish.PLASTER)
			s.stain()
			for i: int in 3:
				s.ball(-18 + i * 17, -108, 12, Vector3(3.4, 13, 14), Color(0.94, 0.82, 0.60), Finish.PLASTER, Vector3(0, 0, 0.45))
			if below:
				s.ball(0, -76, 14, Vector3(40, 8, 30), Color(0.94, 0.93, 0.89), Finish.PLASTER)
			s.fresh()
			for i: int in 10:
				s.ball(-26 + (i * 23) % 52, -103 + (i * 7) % 15, 18 - absf(-26 + (i * 23) % 52) * 0.25, Vector3(1.6, 1.0, 1.0), Color(0.90, 0.80, 0.58), Finish.SHELL)
		for side: float in [-1.0, 1.0]: # Edges of the glass
			for z: float in [-18.0, 14.0]:
				s.rod(47 * side, -138, 47 * side, -72, z, 0.9, FigureModel.BRASS)
			s.rod(47 * side, -138, 47 * side, -138, -18, 0.9, FigureModel.BRASS, Finish.METAL, 0.9, 14)
		for z: float in [-18.0, 14.0]:
			s.rod(-47, -138, 47, -138, z, 0.9, FigureModel.BRASS))
	if bread:
		if below:
			p.words(Language.t("Gips"), 0, -80, 9, RED, 50, false)
	else:
		p.thing("hand", 0, -80, 1.5, 0.2, 0.0, Color(0.35, 0.24, 0.16))
	p.glow(0, -110, 80, Color(1.0, 0.85, 0.55, 0.20))
	p.rect(-47, -136, 94, 66, Color(0.75, 0.90, 0.95, 0.09))
	p.shape([-40, -134, -28, -134, -42, -92, -45, -92], Color(1, 1, 1, 0.20))
	p.shape([-22, -134, -18, -134, -36, -84, -39, -84], Color(1, 1, 1, 0.14))
	# Dull spots at the height of a mouth.
	for x: float in [-24.0, 12.0, 32.0]:
		p.glow(x, -112, 9, Color(0.9, 0.95, 0.95, 0.55))
	p.board(-24, -49, 48, 16, ScenePainter.PAPER, FigureModel.BRASS)
	p.words(Language.t("Bitte nicht lecken"), 0, -38.6, 5, INK, 42, false)


## Curtain up. Death stands on the cross, or slips on it.
static func _stage(p: ScenePainter, node: String, manfred: bool) -> void:
	p.fade(-200, -40, Color(0.08, 0.05, 0.07), Color(0.22, 0.12, 0.12))
	p.stage("buehne", func(s: StageModel) -> void:
		var cloth: Color = RED.darkened(0.05)
		s.box(-94, -206, 188, 170, -40, 3, Color(0.24, 0.17, 0.22), Finish.CLOTH, 0.4)
		for i: int in 4: # A painted wood behind
			s.rod(-44 + i * 30, -44, -42 + i * 30, -120 - i % 2 * 24, -37, 3, Color(0.17, 0.13, 0.15), Finish.WOOD, 1.4)
			s.ball(-42 + i * 30, -124 - i % 2 * 24, -38, Vector3(17, 22, 2), Color(0.18, 0.22, 0.20), Finish.GRASS)
		s.slab(0, -20, -8, Vector3(96, 40, 2), Color(0.56, 0.38, 0.22), Finish.BOARDS, 0.4, Vector3(-0.9, 0, 0))
		s.box(-94, -8, 188, 14, 22, 4, Color(0.40, 0.25, 0.15), Finish.WOOD, 1.0)
		for side: float in [-1.0, 1.0]:
			for i: int in 6:
				s.rod(side * (92 - i * 8.0), -206, side * (92 - i * 7.0), -34, 2 - i % 2 * 6, 6.4, cloth.darkened(0.12 * (i % 2)), Finish.CLOTH, 5.0)
			s.rod(side * 94, -98, side * 50, -86, 8, 2.0, Color(0.86, 0.66, 0.26), Finish.HAIR)
			s.ball(side * 50, -78, 8, Vector3(3, 7, 3), Color(0.86, 0.66, 0.26), Finish.HAIR)
		for i: int in 9:
			s.ball(-80 + i * 20, -186, 6, Vector3(12, 15, 7), cloth.darkened(0.06 * (i % 2)), Finish.CLOTH)
			s.rod(-88 + i * 20, -172, -72 + i * 20, -172, 11, 1.3, Color(0.86, 0.66, 0.26), Finish.HAIR)
		s.box(-94, -206, 188, 14, 12, 14, cloth.darkened(0.15), Finish.CLOTH, 4.0)
		for i: int in 7: # Footlights
			s.ball(-72 + i * 24, -8, 24, Vector3(6, 5, 5), FigureModel.BRASS, Finish.METAL))
	if not manfred:
		p.shape([-10, -200, 14, -200, 58, -20, -54, -20], Color(1.0, 0.92, 0.70, 0.13))
		p.oval(2, -20, 58, 8, Color(1.0, 0.92, 0.70, 0.16))
	p.line(-12, -24, 12, -16, ScenePainter.PAPER, 2.4)
	p.line(-12, -16, 12, -24, ScenePainter.PAPER, 2.4)
	var death: Dictionary = {"coat": "#141216", "trousers": "#141216", "shoes": "#141216", "hat": "#141216", "hatkind": "kerchief", "skin": "#d8d4c8", "hair": "#141216", "robe": true}
	if manfred:
		p.person(death, -34, -20, 1.9, 0.0, PI / 2.0)
	elif node == "komoedie":
		p.person(death, -36, -34, 1.9, 0.2, 1.2 + 0.1 * p.sway(9.0))
		p.piece("banane", func(s: StageModel) -> void:
			var peel: Color = Color(0.92, 0.78, 0.22)
			for i: int in 4:
				s.rod(0, -3, -12 + i * 8, 3 - i % 2 * 5, i % 2 * 5, 2.8, peel, Finish.SHELL, 1.2)
				s.melt(1.0)
			s.fresh()
			s.rod(0, -3, 2, -8, 0, 1.6, peel.darkened(0.4), Finish.WOOD), 38, -26, Vector3(16, 12, 8))
	else:
		var struck: bool = node == "monster"
		p.shadow(-20, -18, 26, 5)
		p.shadow(40, -18, 22, 4)
		p.person({"coat": "#7a5a3a", "trousers": "#33302f", "shoes": "#2a1c12", "skin": "#d8a982", "hair": "#4a3826", "nose": "broad"}, 40, -18, 1.7, 0.5, 0.0 if not struck else 0.5)
		p.stage("sense", func(s: StageModel) -> void:
			s.rod(-45, -16, -39, -142, 26, 1.9, WOOD.lightened(0.12), Finish.WOOD)
			s.rod(-43, -80, -36, -78, 28, 1.4, WOOD.lightened(0.12), Finish.WOOD)
			var way: Array[Vector2] = [Vector2(-39, -140), Vector2(-20, -146), Vector2(0, -145), Vector2(16, -138), Vector2(27, -127)]
			for i: int in 4:
				var mid: Vector2 = (way[i] + way[i + 1]) / 2.0
				s.slab(mid.x, mid.y, 26, Vector3(way[i].distance_to(way[i + 1]) / 2.0 + 1.0, 4.2 - i, 0.7), STEEL.lightened(0.25), Finish.METAL, 0.5, Vector3(0, 0, -(way[i + 1] - way[i]).angle()))
				s.melt(1.0))
		p.person(death, -20, -18, 2.3, -0.2, 0.0, {"reach": [ScenePainter.grasp(Vector2(-41.5, -82), 6.0, -20, -18, 2.3, -0.2)]})
		if struck:
			p.stage("theaterblut", func(s: StageModel) -> void:
				s.ball(44, -14, 24, Vector3(17, 1.8, 6), ScenePainter.BLOOD, Finish.WET)
				s.ball(62, -10, 24, Vector3(7, 1.4, 4), ScenePainter.BLOOD, Finish.WET))
	if node in ["held", "komoedie", "monster", "vorbei"]:
		for i: int in 8:
			var t: float = fmod(p.time * 0.4 + i * 0.13, 1.0)
			p.piece("rose", func(s: StageModel) -> void:
				s.rod(0, 0, 3, 11, 0, 0.8, Color(0.24, 0.42, 0.20), Finish.GRASS)
				s.ball(0, 0, 0, Vector3(3.6, 3.4, 3.4), RED.lightened(0.12), Finish.CLOTH)
				s.ball(0.6, -1, 2.4, Vector3(1.8, 1.8, 1.6), RED.darkened(0.2), Finish.CLOTH), -76 + i * 21, -170 + t * 150, Vector3(12, 12, 14), 1.0, p.time * 1.5 + i)
	for i: int in 5:
		p.skull({}, -70 + i * 35, 8, 1.35, PI)


## He swallowed the whistle in the ninetieth minute.
static func _linesman(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.27, 0.25, 0.24), Color(0.66, 0.50, 0.29), -62, Color(0.24, 0.30, 0.15))
	p.stage("tribuene", func(s: StageModel) -> void:
		for row: int in 3:
			s.box(-94, -98 + row * 12, 188, 14, -40 + row * 8, 10, Color(0.44, 0.41, 0.39).darkened(row * 0.08), Finish.PLASTER, 1.0)
			for i: int in 11: # Season ticket holders
				var x: float = -80.0 + i * 16.0 + row * 5.0
				s.ball(x, -100 + row * 12, -36 + row * 8, Vector3(3.2, 3.8, 3), ScenePainter.BONE.darkened(0.12), Finish.SHELL)
				s.ball(x, -94 + row * 12, -37 + row * 8, Vector3(4.6, 3.6, 2.4), [Color(0.20, 0.20, 0.22), ScenePainter.PAPER, Color(0.52, 0.20, 0.16)][(i + row) % 3], Finish.CLOTH)
		s.box(-94, -66, 188, 12, -14, 3, Color(0.50, 0.46, 0.34), Finish.METAL, 1.0)
		s.slab(0, -26, 0, Vector3(96, 38, 2), Color(0.32, 0.40, 0.18), Finish.GRASS, 0.4, Vector3(-0.6, 0, 0))
		s.slab(-44, -19, 14, Vector3(50, 1.6, 1), ScenePainter.PAPER, Finish.PLASTER, 0.4, Vector3(-0.6, 0, 0.08))
		s.slab(48, -22, 14, Vector3(50, 1.6, 1), ScenePainter.PAPER, Finish.PLASTER, 0.4, Vector3(-0.6, 0, -0.14)))
	p.board(-84, -66, 70, 13, Color(0.74, 0.62, 0.24), WOOD)
	p.words("HILLER & SÖHNE", -49, -57, 8, INK, 66)
	p.shadow(0, -10, 30, 5)
	p.stage("fahnenstock", func(s: StageModel) -> void:
		s.rod(20, -8, 20, -172, 12, 1.8, WOOD.lightened(0.24), Finish.WOOD)
		s.ball(20, -174, 12, Vector3(3, 3, 3), FigureModel.BRASS, Finish.METAL))
	var cloth: Color = Color(0.94, 0.74, 0.14)
	if node != "klopf":
		p.piece("linienfahne", func(s: StageModel) -> void:
			for i: int in 5:
				s.slab(4 + i * 7.6, 14 + i * 0.6, 0, Vector3(5.2, 14, 1.0), cloth if i % 2 == 0 else RED.lightened(0.1), Finish.CLOTH, 0.8, Vector3(0, 0.6 if i % 2 == 0 else -0.6, -0.03 * i))
				s.melt(1.0), 20, -170, Vector3(44, 6, 34), 1.0, 0.05 * p.sway(3.0))
		p.bones("lean", {"coat": "#1c1b20", "trousers": "#1c1b20", "shoes": "#141216"}, -2, -10, 2.3, -0.3)
	else:
		p.bones("stand", {"coat": "#1c1b20", "trousers": "#1c1b20", "shoes": "#141216"}, 0, -10, 2.3, -0.2, 0.18)
		# The flag has come down and hides what is no longer there.
		p.stage("fahne_unten", func(s: StageModel) -> void:
			s.ball(20, -122, 22, Vector3(14, 12, 8), cloth, Finish.CLOTH)
			s.melt(5.0)
			for i: int in 5:
				s.rod(8 + i * 6, -120, 3 + i * 8.6, -92 - i % 2 * 6, 24 - absf(i - 2.0) * 2, 4.4, cloth, Finish.CLOTH, 3.6)
			s.stain()
			for i: int in 2:
				s.slab(12 + i * 17, -110, 26, Vector3(4, 40, 40), RED.lightened(0.1), Finish.CLOTH, 0.0, Vector3(0, 0, 0.12 - i * 0.3)))
		p.skull({}, -58, -10, 2.0, 0.4, 0.8 + p.time * 0.6)
	if node == "start":
		for i: int in 3:
			var t: float = fmod(p.time * 0.6 + i / 3.0, 1.0)
			p.words("~", -26 - t * 40, -112 - i * 6 - t * 10, 12, Color(1, 1, 1, 0.7 * (1.0 - t)), 20)


## The rest of the head in the pickle jar.
static func _caretaker(p: ScenePainter, node: String) -> void:
	p.room(Color(0.48, 0.53, 0.49), -44, Color(0.38, 0.40, 0.38), Finish.TILES, Finish.TILES)
	p.stage("putzraum", func(s: StageModel) -> void:
		s.box(-86, -176, 50, 7, 4, 22, STEEL, Finish.METAL, 1.4)
		for i: int in 4:
			s.drum(-79 + i * 12, -198 + i % 2 * 6, -6, 4.6, 22 - i % 2 * 6, [Color(0.24, 0.44, 0.66), Color(0.76, 0.62, 0.20), Color(0.30, 0.54, 0.34), RED][i], Finish.SHELL, 1.6)
		s.rod(70, -206, 70, -96, -12, 3.4, STEEL.darkened(0.1))
		s.hoop(70, -112, -6, 9, 1.6, RED, Finish.SHELL)
		s.rod(61, -112, 79, -112, -6, 1.0, RED, Finish.SHELL)
		s.ball(-40, -8, 12, Vector3(36, 1.8, 10), Color(0.52, 0.66, 0.72), Finish.WATER)
		s.m.skirt(Vector3(60, 14, 12), 9, 13, 13, 1.0, Color(0.86, 0.68, 0.18), Finish.SHELL)
		s.drum(60, -42, 12, 14, 4, Color(0.92, 0.74, 0.22), Finish.SHELL, 1.4)
		s.drum(60, -43, 12, 11.6, 2, Color(0.40, 0.52, 0.52), Finish.WATER, 0.4)
		s.rod(47, -39, 60, -54, 16, 0.9, STEEL)
		s.rod(60, -54, 73, -39, 16, 0.9, STEEL))
	var reach: float = p.sway(1.6) * 5.0 if node == "start" else 0.0
	p.shadow(4, -12, 30)
	p.piece("wischmopp", func(s: StageModel) -> void:
		s.rod(0, -4, 0, -92, 0, 1.8, WOOD.lightened(0.2), Finish.WOOD)
		s.box(-9, -8, 18, 5, 3, 6, RED, Finish.SHELL, 1.6)
		for i: int in 11:
			s.rod(-8 + i * 1.6, -4, -15 + i * 3, 6 + i % 2 * 2, i % 3 * 2, 2.0, ScenePainter.PAPER.darkened(0.06 * (i % 3)), Finish.CLOTH, 1.8), -38 + reach, -14, Vector3(20, 98, 12), 1.0, 0.41)
	var hands: Array = [ScenePainter.grasp(Vector2(-15.6, -65.4), 8.0, 4, -12, 2.5, -0.2), ScenePainter.grasp(Vector2(-8.5, -82), 9.0, 4, -12, 2.5, -0.2)]
	p.person({"coat": "#5a6a7a", "trousers": "#33302f", "shoes": "#2a1c12", "skin": "#d9bfa0", "hair": "#6b3f24", "hairdo": "bald"}, 4 + reach, -12, 2.5, -0.2, 0.0, {"headless": true, "reach": hands})


## Three hundred years of letters, all with the same question.
static func _field_post(p: ScenePainter) -> void:
	p.stage("feldpost", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -14, 6, Color(0.42, 0.41, 0.37), Finish.MASONRY, 0.4)
		s.slab(0, -12, 0, Vector3(96, 22, 2), Color(0.34, 0.32, 0.29), Finish.TILES, 0.4, Vector3(-0.7, 0, 0))
		var blue: Color = Color(0.26, 0.38, 0.60)
		s.box(-22, -142, 66, 78, 6, 20, blue, Finish.METAL, 3.0)
		s.slab(11, -146, -2, Vector3(37, 7, 13), blue.lightened(0.10), Finish.METAL, 3.0)
		s.box(-14, -130, 50, 11, 7.4, 4, blue.darkened(0.3), Finish.METAL, 2.0)
		s.box(-11, -127, 44, 5, 8, 4, INK, Finish.METAL, 1.0)
		s.box(-16, -114, 54, 44, 7, 3, blue.lightened(0.05), Finish.METAL, 2.0)
		s.plate(34, -76, 8, 3, 1.2, FigureModel.BRASS)
		for i: int in 4:
			s.ball(-18 + i % 2 * 58, -138 + i / 2 * 70, 6.6, Vector3(1.8, 1.8, 1.2), STEEL, Finish.METAL)
		s.rod(-52, -176, -52, -162, -8, 1.0, INK)
		s.box(-64, -180, 24, 5, 2, 12, STEEL.darkened(0.3), Finish.METAL, 1.4))
	p.glow(-50, -140, 60, Color(1.0, 0.7, 0.3, 0.28 + 0.05 * p.sway(7.0)))
	p.thing("lantern", -52, -112, 1.6, 0.0, 0.0, Color(0.55, 0.45, 0.25))
	p.words(Language.t("Feldpost"), 11, -92, 10, ScenePainter.PAPER, 54)
	for i: int in 26:
		var at: Vector2 = Vector2(-70 + (i * 37) % 142, -10 - (i * 13) % 46 * (0.4 if i > 17 else 1.0))
		var turn: float = sin(i * 2.3) * 0.6
		p.sheet(at.x, at.y, 30, 18, turn, ScenePainter.PAPER.darkened((i % 4) * 0.08))
		p.place(at, turn)
		p.path([-14, -8, 0, 2, 14, -8], Color(0.45, 0.38, 0.28), 1.0)
		if i % 3 == 0:
			p.piece("siegel", func(s: StageModel) -> void:
				s.ball(0, 0, 0, Vector3(3, 2.8, 1.6), RED, Finish.WET), 0, 1, Vector3(4, 4, 4))
		p.place()
	p.sheet(12, -31, 80, 30, -0.08, ScenePainter.PAPER.lightened(0.05))
	p.place(Vector2(12, -30), -0.08)
	p.words(Language.t("Und, war schon was?"), 0, 2, 8, INK, 76, false)
	p.place()


## Something pale rises from the cistern where a small pet was once put.
static func _cistern(p: ScenePainter, node: String) -> void:
	p.fade(-200, 4, Color(0.05, 0.06, 0.07), Color(0.10, 0.13, 0.14))
	p.stage("zisterne", func(s: StageModel) -> void:
		var stone: Color = Color(0.36, 0.40, 0.39)
		s.box(-94, -206, 188, 150, -20, 10, stone, Finish.MASONRY, 0.6)
		s.carve(0.6)
		for i: int in 5:
			var x: float = -80.0 + i * 40.0
			s.box(x - 14, -132, 28, 80, -10, 24, INK, Finish.MASONRY, 0.4)
			s.ball(x, -132, -20, Vector3(14, 16, 14), INK, Finish.MASONRY)
		s.fresh()
		s.box(-94, -170, 188, 116, -44, 2, Color(0.08, 0.10, 0.11), Finish.MASONRY, 0.4)
		for i: int in 8:
			s.rod(-88 + i * 25, -200, -88 + i * 25 + 3, -176 + (i * 13) % 20, -16, 2.6, stone.lightened(0.1), Finish.ROCK, 0.6)
		s.slab(0, -44, -14, Vector3(96, 28, 2), Color(0.13, 0.25, 0.28), Finish.WATER, 0.4, Vector3(-0.8, 0, 0)))
	var up: float = {"futter": 1.0, "ruhig": 0.75, "leer": 0.0}.get(node, 0.45)
	if up > 0.0:
		var old: float = p.cut
		p.model("olm", StageModel.build.bind(_olm), 6, -62.0 + p.sway(0.9) * 2.0 + 58.0 * (1.0 - up), 1.0 / StageModel.SCALE, 0.0, 0.0, Vector2(70, 64) * StageModel.SCALE, false, "", Color.WHITE, -58.0 * (1.0 - up) * StageModel.SCALE)
		p.cut = old
	p.glow(6, -58, 74, Color(0.10, 0.22, 0.25, 0.5))
	for i: int in 3:
		var wide: float = fmod(p.time * 12.0 + i * 24.0, 72.0)
		p.place(Vector2(6, -58), 0.0, Vector2(1.0, 0.16))
		p.ring(0, 0, wide + 2.0, Color(0.6, 0.8, 0.85, 0.35 * (1.0 - wide / 72.0)), 2.6)
	p.place()
	p.stage("gelaender", func(s: StageModel) -> void:
		var rust: Color = Color(0.54, 0.31, 0.18)
		s.box(-94, -8, 188, 14, 20, 10, Color(0.36, 0.38, 0.36), Finish.PLASTER, 1.4)
		for i: int in 8:
			s.rod(-84 + i * 24, -44, -84 + i * 24, -4, 16, 1.8, rust)
		s.rod(-94, -45, 94, -45, 16, 2.8, rust.lightened(0.06))
		s.rod(-94, -26, 94, -26, 16, 1.4, rust))
	p.sheet(-54, -24, 48, 40, 0.06, ScenePainter.PAPER)
	p.place(Vector2(-54, -26), 0.06)
	p.words("Olmi, 6 cm", 0, -7, 8, INK, 46, false)
	for i: int in 9:
		p.line(-18 + i * 4.2, 1, -18.5 + i * 4.2, 9, INK, 1.0)
	if node in ["futter", "ruhig"]:
		p.line(-18, 12, -18.5, 20, RED, 1.6)
	p.place()


static func _olm(s: StageModel) -> void:
	var pale: Color = Color(0.90, 0.72, 0.68)
	s.ball(0, -14, -6, Vector3(42, 32, 24), pale.darkened(0.05), Finish.SKIN)
	s.melt(6.0)
	s.ball(0, -30, 6, Vector3(36, 21, 22), pale, Finish.SKIN)
	s.ball(0, -22, 18, Vector3(30, 11, 14), pale, Finish.SKIN)
	s.fresh()
	for i: int in 8: # A wide mouth, slightly offended
		var a: float = -28.0 + i * 7.0
		s.rod(a, -17 + absf(a) * -0.06, a + 7, -17 + absf(a + 7) * -0.06, 31 - absf(a + 3.5) * 0.28, 0.9, Color(0.42, 0.16, 0.16), Finish.WET)
	for side: float in [-1.0, 1.0]:
		s.ball(13 * side, -38, 22, Vector3(1.8, 1.4, 1.2), Color(0.40, 0.24, 0.24), Finish.WET)
		s.ball(4 * side, -27, 31, Vector3(1.2, 0.9, 0.8), Color(0.52, 0.28, 0.28), Finish.WET)
		for i: int in 3: # Gills like small trees
			var tip: Vector2 = Vector2((55 + i * 2) * side, -14 - i * 17)
			var root: Vector2 = Vector2(33 * side, -20 - i * 6)
			s.rod(root.x, root.y, tip.x, tip.y, 2, 3.0, Color(0.84, 0.30, 0.30), Finish.WET, 1.2)
			for k: int in 5:
				var at: Vector2 = root.lerp(tip, 0.3 + k * 0.16)
				s.rod(at.x, at.y, at.x + 3 * side, at.y - 6, 3, 1.0, Color(0.92, 0.38, 0.36), Finish.WET, 0.4)
				s.rod(at.x, at.y, at.x + 3 * side, at.y + 6, 3, 1.0, Color(0.92, 0.38, 0.36), Finish.WET, 0.4)
