class_name RoadScenes
extends RefCounted

## What stands beside the road when somebody stops: one picture for every encounter.

const RED: Color = Color(0.62, 0.17, 0.12)
const BLUE: Color = Color(0.25, 0.38, 0.52)
const INK_SOFT: Color = Color(0.13, 0.11, 0.10)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const MOURNER: Dictionary = {"kind": "person", "coat": "#1c1b20", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "wear": "scarf", "scarf": "#38343c"}
const Finish = FigureModel.Finish
const IDS: Array[String] = ["grenzstreit", "streikposten", "bestattung", "stau", "hochsitz", "radler", "krankentransport", "telefon", "nabada", "bahn", "leichenschmaus", "probeliegen", "barcelona"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"grenzstreit": _border_dispute(p, node == "auf")
		"streikposten": _picket(p)
		"bestattung": _breakdown(p)
		"stau": _traffic_jam(p)
		"hochsitz": _raised_hide(p)
		"radler": _cyclists(p)
		"krankentransport": _stretcher(p)
		"telefon": _phone_box(p)
		"nabada": _boat_parade(p)
		"bahn": _tram(p, node == "innen")
		"leichenschmaus": _funeral_meal(p, node == "lebt")
		"probeliegen": _undertaker(p)
		"barcelona": _wanderer(p)


static func _border_dispute(p: ScenePainter, open: bool) -> void:
	p.town(-78)
	p.worn([-86, -31, 86, -53, 86, -49, -86, -26], Color(0.85, 0.80, 0.62, 0.45))
	p.stage("grenzstreit", func(s: StageModel) -> void:
		for i: int in 7: # The post belongs to both sides, that is the trouble.
			s.drum(-4, -106 + i * 9, -4, 3.4, 9, LINEN if i % 2 == 0 else Color(0.20, 0.36, 0.62), Finish.WOOD, 0.4)
		s.ball(-4, -107, -4, Vector3(4.2, 3.4, 4.2), FigureModel.BRASS, Finish.METAL)
		s.box(-22, -101, 36, 13, 1.5, 2.4, Color(0.80, 0.76, 0.62), Finish.WOOD, 0.8)
		for side: float in [-1.0, 1.0]:
			for i: int in 3:
				s.rod((24 + i * 24) * side, -44 - i * 2 * side, (24 + i * 24) * side, -66 - i * 2 * side, -10, 1.5, ScenePainter.WOOD.darkened(0.2), Finish.WOOD)
			for y: float in [-52.0, -61.0]:
				s.rod(20 * side, y, 86 * side, y - 6 * side, -10, 0.4, ScenePainter.STEEL)
		s.ball(-4, -42, -2, Vector3(9, 5, 7), Color(0.30, 0.27, 0.24), Finish.ROCK))
	p.words("ULM", -4, -91, 8, INK_SOFT, 34)
	var pull: float = p.sway(2.2) * (0.6 if open else 3.0)
	var guard: Dictionary = {"kind": "person", "coat": "#4c5f49", "hat": "#3a4a38", "hatkind": "cap", "skin": "#dcae8a", "hair": "#3a2a20", "wear": "uniform"}
	var farmer: Dictionary = {"kind": "person", "coat": "#8a6a3a", "hat": "#6a5030", "hatkind": "brim", "skin": "#d09a78", "hair": "#8a8478", "beard": "full", "wear": "suspenders"}
	p.person(guard, -58 + pull, -50, 1.75, 0.9, -0.08, {"ready": true})
	p.person(farmer, 60 + pull, -50, 1.75, -0.9, 0.08, {"ready": true})
	p.shadow(pull, -26, 52)
	p.thing("coffin_open" if open else "coffin", pull, -52, 2.2, PI / 2.0 - 0.15, p.sway(2.2) * 0.03)
	if open:
		p.head({"kind": "person", "skin": "#e0b89a", "hair": "#d8d4c8", "beard": "full"}, -28 + pull, -66, 1.7, 0.0, -1.35, {"blink": true})
		p.words("Zzz", -14 + p.sway(1.0) * 2.0, -104, 13, Color.WHITE, 60)
	var second: Dictionary = guard.duplicate()
	second["hair"] = "#a8742e"
	second["beard"] = "moustache"
	var cousin: Dictionary = farmer.duplicate()
	cousin["hat"] = ""
	cousin["coat"] = "#5a6a7a"
	p.person(second, -66 + pull, -6, 2.1, 0.9, -0.12, {"ready": true})
	p.person(cousin, 68 + pull, -6, 2.1, -0.9, 0.12, {"ready": true})


const BUS: Color = Color(0.74, 0.52, 0.14)


static func _bus_back(s: StageModel) -> void:
	s.box(-60, -148, 160, 100, -34, 4, Color(0.13, 0.12, 0.10), Finish.PLASTER, 1.0)
	for i: int in 4:
		s.box(-52 + i * 36, -112, 25, 50, -27, 5, Color(0.32, 0.17, 0.13), Finish.LEATHER, 4.0)
	s.rod(-60, -136, 100, -136, -20, 1.0, ScenePainter.STEEL)


static func _bus_front(s: StageModel) -> void:
	s.box(-62, -152, 162, 118, -2, 6, BUS, Finish.METAL, 3.0)
	s.carve(0.6)
	for i: int in 4:
		s.box(-54 + i * 36, -132, 31, 44, 4, 16, BUS.darkened(0.5), Finish.METAL, 3.0)
	for x: float in [-30.0, 62.0]:
		s.plate(x, -33, 0, 18.5, 9, INK_SOFT, Finish.LEATHER)
	s.fresh()
	s.box(-62, -76, 162, 4, -0.6, 3, INK_SOFT, Finish.METAL, 1.0)
	s.box(-62, -155, 162, 7, 1, 12, BUS.darkened(0.18), Finish.METAL, 2.6)
	for i: int in 4:
		var x: float = -54.0 + i * 36.0
		s.box(x - 1.4, -89, 34, 2.6, 0.6, 3, INK_SOFT, Finish.LEATHER, 0.8)
		s.rod(x + 1, -109, x + 30, -109, -2.6, 0.7, INK_SOFT, Finish.METAL)
		s.rod(x + 19, -128, x + 25, -106, 0.4, 0.4, INK_SOFT, Finish.METAL)
	for x: float in [-30.0, 62.0]:
		s.wheel(x, -33, -2, 15, 4, ScenePainter.STEEL)
	for i: int in 9: # Rivets, where the last strike broker went in.
		s.ball(-56 + i * 18, -70, -1.4, Vector3(0.9, 0.9, 0.6), BUS.darkened(0.35), Finish.METAL)
	s.box(-64, -44, 9, 7, 0.4, 5, ScenePainter.STEEL.darkened(0.2), Finish.METAL, 2.0)
	s.ball(-58, -56, -1, Vector3(3.4, 3.4, 1.6), Color(0.92, 0.84, 0.60), Finish.GLASS)
	s.box(2, -170, 76, 19, 2, 9, INK_SOFT, Finish.METAL, 2.0)


static func _picket(p: ScenePainter) -> void:
	p.town(-70)
	p.shadow(18, -20, 96, 9)
	var hum: float = p.sway(1.4)
	p.place(Vector2(0, hum))
	p.stage("bus_back", _bus_back)
	for i: int in 4:
		p.bones("sit", {"coat": "#c06a1e", "hat": "#d8a020", "hatkind": "helmet"}, -39.0 + i * 36.0, -52 + 1.2 * p.sway(1.4, i), 1.4, -0.4)
	p.stage("bus_front", _bus_front)
	p.words(Language.t("FRÜHSCHICHT"), 40, -156, 11, Color(1.0, 0.72, 0.2), 74)
	p.place()
	var monk: Dictionary = {"kind": "person", "coat": "#5a4028", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "robe": true, "hairdo": "bald"}
	var step: float = 2.0 * p.sway(3.0)
	p.board(-62, -144 + step, 58, 27, ScenePainter.PAPER, ScenePainter.WOOD, -44 + step)
	p.words(Language.t("STECKER"), -33, -133 + step, 10, RED, 56)
	p.words(Language.t("RAUS"), -33, -122 + step, 10, RED, 56)
	for i: int in 3:
		var one: Dictionary = monk.duplicate()
		one["skin"] = ["#d8a982", "#e2b594", "#b07a58"][i]
		one["beard"] = ["full", "", "goatee"][i]
		p.person(one, -56.0 + i * 50.0, -2 + 2.0 * p.sway(3.0, i * 2.0), 1.75, [0.5, -0.1, -0.6][i], 0.0, {"reach": [null, ScenePainter.grasp(Vector2(-33, -52), 6.0, -56, -2, 1.75, 0.5)]} if i == 0 else {})


static func _breakdown(p: ScenePainter) -> void:
	p.country(-74)
	p.stage("panne", func(s: StageModel) -> void:
		s.slab(0, -34, -4, Vector3(94, 25, 2), ScenePainter.ASPHALT.lightened(0.1), Finish.ROCK, 0.6, Vector3(-0.35, 0, 0.09))
		for i: int in 4:
			s.slab(-66 + i * 42, -31 - i * 4, 0, Vector3(11, 1.0, 1.4), Color(0.72, 0.68, 0.56), Finish.PLASTER, 0.4, Vector3(-0.35, 0, 0.09))
		# The hearse has been open for quite a while.
		s.box(38, -112, 62, 34, -14, 24, RED.darkened(0.15), Finish.METAL, 5.0)
		s.box(54, -126, 46, 18, -17, 18, RED.darkened(0.25), Finish.METAL, 5.0)
		s.box(60, -122, 16, 11, -15.5, 4, Color(0.10, 0.13, 0.15), Finish.GLASS, 1.6)
		s.box(80, -122, 16, 11, -15.5, 4, Color(0.10, 0.13, 0.15), Finish.GLASS, 1.6)
		s.slab(43, -122, -20, Vector3(2, 14, 11), RED.darkened(0.1), Finish.METAL, 1.4, Vector3(0, 0, 0.5))
		s.ball(41, -100, -13, Vector3(2.4, 2.4, 1.6), Color(0.90, 0.82, 0.58), Finish.GLASS)
		s.wheel(56, -78, -13, 9.4, 3)
		s.rod(38, -86, 100, -86, -12, 1.3, ScenePainter.STEEL)
		s.box(-86, -8, 16, 8, 10, 12, Color(0.24, 0.32, 0.24), Finish.METAL, 2.0)
		s.rod(-82, -8, -74, -8, 5, 0.8, INK_SOFT)
		s.ball(-62, -2, 8, Vector3(6, 2.6, 4), Color(0.40, 0.37, 0.30), Finish.ROCK))
	for i: int in 4:
		p.glow(46 + i * 4, -122 - i * 11 + 2 * p.sway(1.2, i), 9 + i * 4, Color(0.62, 0.60, 0.58, 0.36))
	p.deck_chair(-18, -14, 2.3, BLUE)
	p.bones("deck", {"coat": "#6a5a44", "trousers": "#3f4348"}, -18, -14, 2.3, 1.15)
	p.piece("handy", func(s: StageModel) -> void:
		s.box(-4.6, -8, 9.2, 16, 1, 2.4, INK_SOFT, Finish.SHELL, 1.2)
		s.box(-3.7, -6.2, 7.4, 12.4, 1.5, 1, Color(0.16, 0.34, 0.31), Finish.GLASS, 0.4), 0.5, -50.5, Vector3(8, 11, 11))
	if fmod(p.time, 2.0) < 1.6:
		p.rect(-3, -56, 7, 11, Color(0.45, 0.85, 0.75))
	p.words("14 %", 0.5, -49, 4, INK_SOFT, 12)
	p.glow(0, -50, 18, Color(0.4, 0.9, 0.8, 0.25))
	p.board(-84, -118, 58, 30, ScenePainter.PAPER, ScenePainter.WOOD, -4)
	p.words(Language.t("Bin gleich|Schild"), -55, -105, 10, INK_SOFT, 56)
	p.words(Language.t("dran."), -55, -93, 10, INK_SOFT, 56)
	p.shadow(66, -5, 20, 3)
	p.piece("dreieck", StageProps.warning_triangle, 66, -4, Vector3(20, 32, 4))


static func _car(p: ScenePainter, x: float, y: float, grow: float, color: Color, look: Dictionary) -> void:
	p.shadow(x, y, 38 * grow, 6 * grow)
	p.piece("car_back|" + color.to_html(), StageProps.car_back.bind(color), x, y, Vector3(38, 68, 4), grow)
	p.bones("wheel", look, x + 5 * grow, y - 9 * grow, 1.12 * grow, 0.0)
	p.piece("car_front|" + color.to_html(), StageProps.car_front.bind(color), x, y, Vector3(40, 64, 6), grow)
	p.words("UL", x, y - 4.4 * grow, int(4.4 * grow), INK_SOFT, 20)
	p.shape([x - 19 * grow, y - 33 * grow, x - 13 * grow, y - 53 * grow, x - 4 * grow, y - 53 * grow, x - 10 * grow, y - 33 * grow], Color(1, 1, 1, 0.07))


static func _traffic_jam(p: ScenePainter) -> void:
	p.country(-112)
	p.stage("autobahn", func(s: StageModel) -> void:
		s.slab(4, -54, -8, Vector3(86, 64, 2), ScenePainter.ASPHALT.lightened(0.10), Finish.ROCK, 0.6, Vector3(-0.35, 0, 0))
		s.box(-94, -116, 62, 112, -2, 10, Color(0.30, 0.28, 0.16), Finish.GRASS, 6.0, 0.42)
		for i: int in 6: # A queue up to the horizon.
			var color: Color = [RED, BLUE, LINEN, Color(0.5, 0.5, 0.3), Color(0.3, 0.4, 0.3), BUS][i].darkened(0.25)
			s.box(-26 + i * 9.4, -120 - i % 2 * 3, 8, 6, -16, 8, color, Finish.METAL, 1.4)
			s.box(-24.6 + i * 9.4, -123.6 - i % 2 * 3, 5.2, 4.4, -17, 6, color.darkened(0.3), Finish.GLASS, 1.2)
		for i: int in 6:
			s.box(-50 - i * 7, -104 + i * 17, 2.4 + i * 0.4, 12 + i, 6, 2, ScenePainter.STEEL, Finish.METAL, 0.6)
		s.rod(-46, -102, -90, 4, 7, 2.2, ScenePainter.STEEL)
		s.rod(-54, -178, -54, -40, -1, 2.0, ScenePainter.STEEL.darkened(0.2))
		s.box(-86, -180, 64, 38, 1, 3, LINEN, Finish.METAL, 2.6)
		s.box(-84, -178, 60, 34, 1.8, 3, Color(0.12, 0.28, 0.55), Finish.METAL, 2.0))
	p.words("A 8", -54, -160, 13, LINEN, 56)
	p.words(Language.t("leider"), -54, -149, 8, LINEN, 56)
	_car(p, 30, -84, 0.72, Color(0.34, 0.46, 0.34), {"coat": "#5a4a3a"})
	_car(p, -28, -66, 0.86, RED.lightened(0.05), {"coat": "#8a7a5a", "hair": "#b8a888", "hairdo": "bun"})
	_car(p, 18, -6, 1.7, Color(0.28, 0.42, 0.56), {"coat": "#4a4a52", "shirt": "#d8d0bc", "hat": "#6a5a3a", "hatkind": "cap"})
	for i: int in 3:
		var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
		p.words("♪", 46 + 18 * t + 4 * p.sway(3.0, i), -106 - 60 * t, 14, Color(1.0, 0.85, 0.5, 1.0 - t), 30, false)


## A spruce that has seen better times.
static func _tree(s: StageModel, x: float, high: float) -> void:
	var green: Color = Color(0.20, 0.25, 0.13)
	s.rod(x, -52, x, -56 - high, -20, 2.2, Color(0.26, 0.18, 0.12), Finish.WOOD, 0.6)
	for i: int in 5:
		var wide: float = 17.0 - i * 3.0
		s.m.skirt(Vector3(x, 62 + i * high * 0.17, -20), wide, high * 0.13, wide * 0.25, 1.4, green.lightened(0.04 * i), Finish.GRASS)


static func _raised_hide(p: ScenePainter) -> void:
	p.country(-58)
	p.stage("wald", func(s: StageModel) -> void:
		for i: int in 6:
			_tree(s, -84.0 + i * 33.0, 84.0 + (i * 17) % 30))
	var dark: Color = ScenePainter.WOOD.darkened(0.15)
	p.stage("hochsitz_hinten", func(s: StageModel) -> void:
		for x: float in [-1.0, 1.0]:
			s.rod(-42 + 27 * x, -58, -42 + 21 * x, -168, -22, 2.4, dark.darkened(0.2), Finish.WOOD)
		s.box(-78, -108, 72, 4, 6, 34, dark, Finish.WOOD, 0.8)
		for i: int in 5:
			s.slab(-42, -174 - i * 4.4, 4 - i * 8, Vector3(46, 1.0, 5.6), dark.lightened(0.04 * (i % 2)), Finish.WOOD, 0.4, Vector3(0.5, 0, 0.03 * (i % 3 - 1))))
	p.bones("aim", {"coat": "#4a5a38", "trousers": "#4a4030", "hat": "#3c4a2c", "hatkind": "brim"}, -44, -92, 1.75, 0.95)
	# The gun lies along the line between the two of them.
	p.stage("hochsitz_vorn", func(s: StageModel) -> void:
		s.rod(-42, -138, -24, -130.6, 8, 2.8, ScenePainter.WOOD, Finish.WOOD, 1.8)
		s.rod(-32, -135, 18, -116, 8, 1.3, FigureModel.DARK_STEEL)
		s.rod(-28, -138, -14, -132.6, 8, 1.6, FigureModel.BLACK, Finish.SHELL)
		for i: int in 5:
			s.box(-78 + i * 14.6, -107 + i % 2, 13.4, 24 - i % 3, 13, 3, ScenePainter.WOOD.darkened(0.06 * (i % 3)), Finish.WOOD, 0.8)
		s.box(-80, -109, 77, 4, 15, 4, dark, Finish.WOOD, 1.0)
		for x: float in [-1.0, 1.0]:
			s.rod(-42 + 34 * x, 0, -42 + 27 * x, -104, 10, 3.0, dark, Finish.WOOD, 2.6)
			s.rod(-42 + 34 * x, -108, -42 + 34 * x, -170, 10, 1.8, dark, Finish.WOOD)
		s.rod(-74, -10, -14, -82, 8, 1.6, dark.darkened(0.1), Finish.WOOD)
		for i: int in 7:
			s.rod(-64 + i, -10 - i * 13.4, -20 - i, -10 - i * 13.4, 13, 1.7, dark.lightened(0.06), Finish.WOOD)
		s.box(-86, -176, 90, 4, 14, 4, dark, Finish.WOOD, 1.0))
	p.shadow(44, -8, 38)
	p.thing("deer", 46, -8, 1.8, -0.95)
	p.stage("rehflinte", func(s: StageModel) -> void:
		s.rod(-12, -74, 26, -50, 20, 1.3, FigureModel.DARK_STEEL)
		s.rod(22, -53, 42, -40, 20, 1.7, ScenePainter.WOOD, Finish.WOOD, 3.0)
		for i: int in 9:
			var x: float = 8.0 + i * 9.0
			for k: int in 3:
				s.rod(x + k, -1, x - 3 + k * 4, -9 - (i + k) % 3 * 3, 22, 0.7, Color(0.36, 0.36, 0.17), Finish.GRASS, 0.15))


static func _bike(p: ScenePainter, x: float, y: float, s: float, color: Color, look: Dictionary, salt: float) -> void:
	y += p.sway(9.0, salt) * 0.8
	for wheel: float in [-17.0, 17.0]:
		p.piece("rad", StageProps.bike_wheel, x + wheel * s, y - 11 * s, Vector3(13, 13, 13), s, fmod(p.time * 5.0 + wheel, TAU))
	p.piece("fahrrad|" + color.to_html(), StageProps.bike.bind(color), x, y, Vector3(32, 42, 4), s)
	p.bones("ride", look, x - 4 * s, y - 6 * s, 1.15 * s, 1.35)
	p.piece("rucksack|" + color.to_html(), func(m: StageModel) -> void:
		m.box(-6, -9, 11, 16, 4, 8, color.darkened(0.35), Finish.CLOTH, 4.0)
		m.box(-5, -2, 9, 7, 6, 3, color.darkened(0.25), Finish.CLOTH, 2.0)
		m.rod(3, -8, 9, -1, 3, 1.0, INK_SOFT, Finish.LEATHER)
		m.rod(-5, -10, 4, -11, 2, 2.2, Color(0.62, 0.56, 0.40), Finish.CLOTH), x - 9 * s, y - 40 * s, Vector3(12, 15, 12), s, 0.45)


static func _cyclists(p: ScenePainter) -> void:
	p.country(-92)
	p.stage("radweg", func(s: StageModel) -> void:
		s.slab(0, -36, -2, Vector3(94, 36, 2), Color(0.42, 0.38, 0.30), Finish.ROCK, 0.6, Vector3(-0.35, 0, 0))
		for i: int in 16:
			s.rod(-88 + i * 12, -70, -90 + i * 12 + i % 3 * 2, -79 - i % 4 * 2, 0, 0.9, Color(0.36, 0.36, 0.18), Finish.GRASS, 0.2))
	for i: int in 5:
		var x: float = 86.0 - fmod(p.time * 70.0 + i * 44.0, 220.0)
		p.worn([x, -8, x + 26, -8, x + 25, -4.6, x - 1, -4.6], Color(0.72, 0.66, 0.50))
	p.shadow(30, -57, 40, 4)
	_bike(p, 30, -58, 1.25, Color(0.30, 0.55, 0.50), {"coat": "#c23a6a", "trousers": "#22242a", "hat": "#e0dcd0", "hatkind": "helmet", "hair": "#a8742e"}, 0.0)
	p.shadow(-14, -12, 60)
	_bike(p, -16, -14, 1.9, Color(0.72, 0.60, 0.16), {"coat": "#2f8a9a", "trousers": "#22242a", "hat": "#c8d038", "hatkind": "helmet", "glasses": true}, 1.6)
	if fmod(p.time, 2.4) < 0.7:
		p.words(Language.t("KLING!"), 52, -118 - 6 * fmod(p.time, 2.4), 13, Color(1, 0.9, 0.5), 70)


static func _stretcher(p: ScenePainter) -> void:
	p.town(-72)
	p.somebody("aussendienst", -46, -40, 2.0, 0.35)
	p.somebody("aussendienst", 48, -40, 2.0, -0.35)
	p.shadow(0, -8, 82, 8)
	p.stage("trage", func(s: StageModel) -> void:
		for z: float in [-14.0, 14.0]:
			s.rod(-78, -46, 78, -46, z, 1.8, ScenePainter.STEEL)
			for x: float in [-1.0, 1.0]:
				s.rod(54 * x, -46, 38 * x, -12, z, 1.5, ScenePainter.STEEL.darkened(0.15))
				s.plate(38 * x, -8, z, 6, 1.6, INK_SOFT, Finish.LEATHER)
				s.plate(38 * x, -8, z + 1, 2.4, 1.6, ScenePainter.STEEL)
				s.rod(76 * x, -46, 82 * x, -46, z, 2.6, INK_SOFT, Finish.LEATHER)
		s.box(-68, -58, 136, 11, 15, 30, LINEN.darkened(0.06), Finish.CLOTH, 4.5)
		s.stain()
		for i: int in 7: # Whoever lay here has already been delivered.
			s.ball(18 + i * 5 - i % 3 * 7, -58 + i % 3 * 3, 12 - i % 2 * 8, Vector3(6.5 - i * 0.6, 3.4, 6), Color(0.44, 0.07, 0.06), Finish.CLOTH)
		s.fresh()
		s.ball(-52, -61, 2, Vector3(14, 5.6, 11), Color(0.95, 0.93, 0.88), Finish.CLOTH)
		for x: float in [-30.0, 26.0]:
			s.box(x, -60, 7, 14, 16.4, 32, INK_SOFT, Finish.LEATHER, 2.0)
			s.box(x - 1, -54, 9, 6, 17.4, 2, ScenePainter.STEEL, Finish.METAL, 1.0)
		s.rod(58, -56, 60, -112, -10, 1.1, ScenePainter.STEEL) # The drip is still running.
		s.rod(52, -112, 68, -112, -10, 0.9, ScenePainter.STEEL)
		s.box(49, -110, 9, 14, -8, 4, Color(0.72, 0.30, 0.28), Finish.GLASS, 2.6)
		s.rod(53, -96, 44, -58, -7, 0.6, Color(0.72, 0.30, 0.28), Finish.GLASS))
	p.board(-46, -41, 92, 22, ScenePainter.PAPER, RED)
	p.words(Language.t("Krankentransport"), 0, -26, 11, RED, 90)


static func _phone_back(s: StageModel) -> void:
	var yellow: Color = Color(0.82, 0.62, 0.10)
	s.box(-42, -182, 84, 174, -18, 4, yellow.darkened(0.5), Finish.METAL, 1.0)
	s.box(-35, -158, 70, 144, -15, 3, Color(0.17, 0.20, 0.20), Finish.METAL, 1.0)
	s.box(-42, -14, 84, 8, 16, 36, yellow.darkened(0.3), Finish.METAL, 1.4)
	s.box(10, -114, 24, 42, -8, 7, Color(0.36, 0.38, 0.40), Finish.METAL, 2.0)
	for i: int in 9:
		s.box(14 + i % 3 * 5.6, -96 + i / 3 * 5.2, 4.2, 3.8, -7, 1.6, Color(0.78, 0.78, 0.74), Finish.SHELL, 0.8)
	s.box(13, -110, 18, 9, -7.2, 2, Color(0.22, 0.32, 0.22), Finish.GLASS, 1.0)
	s.box(15, -78, 8, 2, -7, 2, INK_SOFT, Finish.METAL, 0.6)
	s.box(-32, -96, 22, 3, -4, 12, Color(0.40, 0.42, 0.42), Finish.METAL, 0.8) # A shelf for the book nobody calls from.
	s.box(-30, -102, 17, 6, -5, 9, Color(0.78, 0.66, 0.24), Finish.CLOTH, 1.0)
	s.rod(-14, -152, 14, -152, -8, 1.8, Color(1.0, 0.94, 0.72), Finish.GLOW)


static func _phone_front(s: StageModel) -> void:
	var yellow: Color = Color(0.82, 0.62, 0.10)
	s.box(-44, -188, 88, 182, 18, 5, yellow, Finish.METAL, 3.0)
	s.carve(0.6)
	s.box(-34, -156, 68, 141, 24, 16, yellow.darkened(0.5), Finish.METAL, 2.0)
	s.fresh()
	s.box(-46, -192, 92, 7, 21, 40, yellow.darkened(0.08), Finish.METAL, 2.6)
	s.box(-40, -184, 80, 25, 19.4, 2, yellow.lightened(0.12), Finish.METAL, 1.4)
	for i: int in 3:
		s.rod(-34, -120 + i * 36, 34, -120 + i * 36, 16, 0.9, yellow.darkened(0.25))
	s.rod(30, -92, 30, -72, 21, 1.5, ScenePainter.STEEL)
	for x: float in [-1.0, 1.0]:
		for y: float in [-182.0, -12.0]:
			s.ball(39 * x, y, 19, Vector3(1.2, 1.2, 0.8), ScenePainter.STEEL, Finish.METAL)


static func _phone_box(p: ScenePainter) -> void:
	p.town(-64)
	var ring: bool = fmod(p.time, 3.0) < 1.6
	var x: float = p.sway(60.0) * 0.8 if ring else 0.0
	p.shadow(0, -6, 56, 8)
	p.place(Vector2(x, 0))
	p.stage("telefon_hinten", _phone_back)
	p.bones("phone", {"coat": "#5a4a5a", "trousers": "#38343a", "shoes": "#2a2018", "hat": "#4a3a2a", "hatkind": "brim"}, -8, -16, 2.45, 0.15)
	p.thing("receiver", 12, -106, 1.25, 0.5, 0.15, Color(0.12, 0.12, 0.13))
	p.path([14, -106, 20, -78, 28, -84, 30, -96], INK_SOFT, 1.6)
	p.glow(0, -150, 60, Color(1.0, 0.9, 0.6, 0.25))
	p.shape([-34, -156, -10, -156, -34, -90], Color(1, 1, 1, 0.09))
	p.shape([4, -14, 34, -64, 34, -30, 22, -14], Color(1, 1, 1, 0.06))
	p.stage("telefon_vorn", _phone_front)
	p.words(Language.t("TELEFON"), 0, -164, 14, INK_SOFT, 80)
	p.place()
	if ring:
		for side: float in [-1.0, 1.0]:
			for i: int in 3:
				p.line((50 + i * 4) * side, -150 + i * 16, (62 + i * 6) * side, -156 + i * 18, Color(1.0, 0.88, 0.5), 2.4)


static func _boat(p: ScenePainter, x: float, y: float, s: float, color: Color, back: bool = false) -> void:
	p.piece("boot|%s|%s" % [color.to_html(), back], StageProps.boat.bind(color, back), x, y, Vector3(42, 26, 6), s)


static func _boat_parade(p: ScenePainter) -> void:
	p.town(-104)
	p.stage("donau", func(s: StageModel) -> void:
		s.slab(0, -50, -2, Vector3(94, 56, 2), Color(0.20, 0.27, 0.27), Finish.WATER, 0.4, Vector3(-0.35, 0, 0))
		s.box(-94, -110, 188, 8, -6, 6, Color(0.36, 0.32, 0.28), Finish.MASONRY, 0.6))
	for i: int in 14:
		var y: float = -96.0 + i * 7.0
		var x: float = -90.0 + fmod(i * 53.0 + p.time * 6.0, 180.0)
		p.line(x, y, x + 10 + i * 1.4, y, Color(0.80, 0.72, 0.58, 0.22), 1.2)
	var row: float = p.sway(3.0)
	var yellow: Color = Color(0.75, 0.58, 0.14)
	var green: Color = Color(0.25, 0.46, 0.36)
	_boat(p, 48, -76, 0.78, yellow, true)
	p.cut = 10.0
	p.bones("sit", {"coat": "#7a6a4a", "hat": "#d8d0bc", "hatkind": "cone"}, 40, -74, 0.95, -0.5, 0.18)
	p.bones("sit", {"coat": "#4a5a6a"}, 60, -74, 0.95, -0.5, -0.12)
	_boat(p, 48, -76, 0.78, yellow)
	_boat(p, -42, -54, 1.0, green, true)
	p.cut = 22.0
	p.person({"kind": "person", "coat": "#c8c0a8", "hat": "#d8a020", "hatkind": "helmet", "skin": "#c88a6a", "beard": "full", "hair": "#8a5a2a"}, -52, -38, 1.15, -0.4, row * 0.05, {"ready": true})
	p.person({"kind": "person", "coat": "#6a4a7a", "hat": "", "skin": "#e2b594", "hair": "#b88a3a", "hairdo": "long"}, -30, -38, 1.15, -0.4, row * 0.05, {"ready": true})
	_boat(p, -42, -54, 1.0, green)
	_boat(p, 16, -4, 1.75, RED.lightened(0.05), true)
	var stroke: float = snappedf(row, 0.5)
	var lean: float = 0.15 + stroke * 0.15
	var hands: Array = []
	for along: float in [10.0, -17.0]:
		hands.append(ScenePainter.grasp(Vector2(-21, -42) + Vector2(0, along).rotated(lean), 9.0, 0, 26, 2.1, -0.2, stroke * 0.07))
	p.person({"kind": "person", "coat": "#2f7a8a", "hat": "#e8e4d8", "hatkind": "cone", "skin": "#d8a982", "hair": "#4a3826", "beard": "moustache", "wear": "vest"}, 0, 26, 2.1, -0.2, stroke * 0.07, {"mouth": 0.9, "reach": hands})
	p.person({"kind": "person", "coat": "#a8402c", "hat": "#d8c070", "hatkind": "brim", "skin": "#e2b594", "hair": "#7a5230"}, 40, 28, 2.0, -0.3, row * 0.07, {"ready": true})
	p.cut = -14.0
	_boat(p, 16, -4, 1.75, RED.lightened(0.05))
	p.piece("ruder", StageProps.oar, -21, -42, Vector3(9, 45, 61), 1.0, lean)
	if fmod(p.time, 3.0) < 1.6:
		p.words("NABADA!", -14, -128, 18, Color(1, 0.9, 0.55), 130)


const CREAM: Color = Color(0.80, 0.75, 0.64)


static func _tram_front(s: StageModel) -> void:
	s.box(-73, -168, 172, 150, 4, 8, CREAM, Finish.METAL, 8.0)
	s.carve(0.6)
	s.box(-64, -146, 62, 70, 10, 24, CREAM.darkened(0.5), Finish.METAL, 4.0)
	s.box(8, -148, 58, 130, 10, 24, CREAM.darkened(0.5), Finish.METAL, 2.0)
	s.fresh()
	for x: float in [-73.0, 67.0]:
		s.box(x, -76, 80 if x < 0.0 else 32, 21, 5, 4, RED, Finish.METAL, 1.0)
		s.box(x, -79, 80 if x < 0.0 else 32, 2.4, 6, 4, CREAM.lightened(0.15), Finish.METAL, 0.8)
	s.box(-75, -172, 176, 8, 7, 30, CREAM.darkened(0.35), Finish.METAL, 3.0)
	s.box(-62, -166, 64, 18, 6, 4, INK_SOFT, Finish.METAL, 1.6)
	for x: float in [-58.0, -16.0]:
		s.plate(x, -38, 5, 7, 1.4, ScenePainter.STEEL)
		s.ball(x, -38, 6, Vector3(5.4, 5.4, 2.0), Color(0.95, 0.88, 0.64) if x < -30.0 else Color(0.55, 0.52, 0.44), Finish.GLASS)
	s.rod(-52, -79, -28, -118, 7, 0.7, INK_SOFT)
	s.box(-73, -22, 78, 6, 8, 5, FigureModel.DARK_STEEL, Finish.METAL, 2.0)
	for x: float in [5.0, 66.0]: # Doors, pushed aside for good.
		s.box(x, -148, 5, 130, 6, 10, Color(0.56, 0.53, 0.46), Finish.METAL, 1.2)
	s.rod(12, -100, 12, -50, 9, 1.2, Color(0.90, 0.72, 0.16), Finish.METAL)
	s.box(8, -20, 58, 5, 8, 14, FigureModel.DARK_STEEL, Finish.METAL, 1.0)
	s.rod(-76, -120, -84, -128, 4, 1.0, INK_SOFT)
	s.box(-88, -132, 7, 14, 5, 3, INK_SOFT, Finish.METAL, 1.6)


static func _tram(p: ScenePainter, inside: bool) -> void:
	if inside:
		p.room(Color(0.46, 0.44, 0.36), -40, Color(0.24, 0.22, 0.20), Finish.METAL, Finish.LEATHER)
		p.fade(-162, -92, Color(0.24, 0.20, 0.18), Color(0.72, 0.52, 0.30))
		p.stage("bahn_innen", func(s: StageModel) -> void:
			s.box(-92, -172, 184, 92, -8, 6, CREAM.darkened(0.25), Finish.METAL, 1.0)
			s.carve(0.6)
			for i: int in 3:
				s.box(-80 + i * 56, -160, 48, 66, 0, 22, CREAM.darkened(0.5), Finish.METAL, 5.0)
			s.fresh()
			for i: int in 3:
				s.box(-82 + i * 56, -95, 52, 3.4, -4, 5, INK_SOFT, Finish.LEATHER, 1.2)
				s.box(-76 + i * 56, -72, 40, 30, 0, 10, Color(0.34, 0.16, 0.14), Finish.LEATHER, 5.0)
				s.box(-76 + i * 56, -46, 40, 9, 10, 20, Color(0.40, 0.19, 0.16), Finish.LEATHER, 4.0)
			s.rod(-90, -174, 90, -174, 6, 2.0, ScenePainter.STEEL)
			for i: int in 5:
				s.rod(-72 + i * 36, -173, -72 + i * 36, -160, 6, 0.8, INK_SOFT, Finish.LEATHER)
				s.hoop(-72 + i * 36, -155, 6, 4.6, 0.9, Color(0.84, 0.80, 0.70), Finish.SHELL)
			for x: float in [-26.0, 30.0]:
				s.rod(x, -174, x, -30, 8, 1.6, Color(0.90, 0.72, 0.16), Finish.METAL))
		for i: int in 6:
			var look: Dictionary = {"coat": ["#5a4a3a", "#3a4a5a", "#6a3a3a", "#4a5a3a", "#7a6a4a", "#443a50"][i], "trousers": "#2f2d30"}
			if i % 2 == 0:
				look["hat"] = "#4a3a2a"
				look["hatkind"] = ["cap", "beanie", "brim"][i / 2]
			p.bones("stand" if i % 3 != 1 else "lean", look, -70.0 + i * 28.0, -30 + (i % 2) * 14, 2.3 + (i % 2) * 0.25, 0.7 - i * 0.28, 0.06 * p.sway(1.1, i))
		p.shadow(0, 0, 38, 4)
		p.stage("koffer", func(s: StageModel) -> void:
			s.box(-32, -27, 64, 28, 12, 18, Color(0.42, 0.25, 0.14), Finish.LEATHER, 4.0)
			for x: float in [-20.0, 14.0]:
				s.box(x, -28, 6, 29, 13, 20, Color(0.24, 0.14, 0.08), Finish.LEATHER, 1.0)
				s.box(x - 0.6, -20, 7.2, 6, 14.4, 2, FigureModel.BRASS, Finish.METAL, 1.0)
			s.rod(-9, -27, -7, -35, 4, 1.6, Color(0.24, 0.14, 0.08), Finish.LEATHER)
			s.rod(-7, -35, 7, -35, 4, 1.8, Color(0.24, 0.14, 0.08), Finish.LEATHER)
			s.rod(9, -27, 7, -35, 4, 1.6, Color(0.24, 0.14, 0.08), Finish.LEATHER)
			for x: float in [-1.0, 1.0]:
				s.ball(30 * x, -25, 10, Vector3(3.4, 3.4, 3.4), FigureModel.BRASS.darkened(0.2), Finish.METAL))
		p.thing("hand", 2, -29, 1.1, 0.2, 0.05, ScenePainter.BONE)
		return
	p.town(-60)
	p.stage("bahn_hinten", func(s: StageModel) -> void:
		s.rod(-90, -178, 90, -188, -10, 0.6, INK_SOFT)
		s.rod(10, -170, 28, -178, -10, 1.0, ScenePainter.STEEL)
		s.rod(28, -178, 10, -184, -10, 1.0, ScenePainter.STEEL)
		s.rod(-2, -184, 22, -185.6, -10, 1.0, ScenePainter.STEEL)
		s.box(-66, -162, 160, 140, -22, 4, Color(0.15, 0.14, 0.12), Finish.METAL, 1.0)
		for y: float in [-14.0, -6.0]:
			s.rod(-92, y, 92, y, 2, 1.3, ScenePainter.STEEL)
		for i: int in 8:
			s.box(-88 + i * 23, -13, 9, 9, -1, 3, ScenePainter.WOOD.darkened(0.35), Finish.WOOD, 0.8))
	p.bones("wheel", {"coat": "#2f4660", "hat": "#22344a", "hatkind": "cap"}, -34, -48, 2.35, -0.25)
	for i: int in 5:
		p.bones("stand" if i % 2 == 0 else "lean", {"coat": ["#5a4a3a", "#3a4a5a", "#7a3a3a", "#5a6a3a", "#6a5a7a"][i], "hat": "#4a3a2a" if i == 2 else "", "hatkind": "cap"}, 18.0 + (i % 3) * 17.0, -22 - (i / 3) * 14, 1.8, 0.4 - (i % 3) * 0.4, 0.03 * p.sway(1.0, i))
	p.stage("bahn_vorn", _tram_front)
	p.words(Language.t("1 Friedhof"), -30, -152, 10, Color(1.0, 0.72, 0.20), 58)
	p.glow(-58, -38, 34, Color(1.0, 0.9, 0.6, 0.45))


static func _funeral_meal(p: ScenePainter, alive: bool) -> void:
	p.town(-96)
	# The long table runs away from the viewer, the guest of honour sits at its far end.
	var napkin_look: Dictionary = {"kind": "person", "coat": "#2b2c34", "hat": "", "skin": "#c8c2a4", "hair": "#c8c4b8", "hairdo": "bald", "wear": "tie", "scarf": "#e8e4d8"}
	p.stage("ehrenstuhl", func(s: StageModel) -> void:
		s.box(-19, -156, 38, 66, -12, 5, ScenePainter.WOOD.darkened(0.2), Finish.WOOD, 3.0)
		s.box(-14, -150, 28, 54, -10.6, 4, Color(0.42, 0.12, 0.12), Finish.LEATHER, 3.0)
		for x: float in [-1.0, 1.0]:
			s.ball(17 * x, -158, -13, Vector3(3.4, 4.4, 3.4), ScenePainter.WOOD.darkened(0.1), Finish.WOOD))
	p.person(napkin_look, 0, -68, 1.55, 0.0, 0.05, {} if alive and fmod(p.time, 4.0) < 2.6 else {"blink": true})
	p.stage("serviette", func(s: StageModel) -> void:
		s.slab(0, -112, 0, Vector3(8.4, 9, 1), Color(0.95, 0.93, 0.88), Finish.CLOTH, 0.8, Vector3(-0.15, 0, 0.04))
		s.ball(0, -121, 0.4, Vector3(4, 2, 1.6), Color(0.95, 0.93, 0.88), Finish.CLOTH))
	p.cut = 18.0
	for i: int in 3:
		var y: float = -58.0 + i * 24.0
		var s: float = 1.15 + i * 0.28
		var x: float = 40.0 + i * 13.0
		for side: float in [-1.0, 1.0]:
			var look: Dictionary = MOURNER.duplicate()
			look["skin"] = ["#d8a982", "#e2b594", "#b07a58"][(i + int(side > 0)) % 3]
			look["hair"] = ["#8a8478", "#4a3826", "#b88a3a"][(i * 2 + int(side > 0)) % 3]
			look["hairdo"] = ["bun", "", "bald", "long", "", "bob"][i * 2 + int(side > 0)]
			if side < 0.0 and i == 1:
				look["hat"] = "#141318"
				look["hatkind"] = "top"
			p.person(look, x * side, y + 26 + p.sway(3.4, i * 2.0 + side) * 1.0, s, -0.75 * side, 0.0, {"mouth": maxf(0.0, p.sway(5.0, i + side)) * 0.8})
	p.cut = -14.0
	p.worn([-26, -92, 26, -92, 54, 4, -54, 4], LINEN)
	p.shape([-26, -92, -21, -92, -45, 4, -54, 4], Color(0, 0, 0, 0.12))
	p.stage("leichenschmaus", func(s: StageModel) -> void:
		for i: int in 6:
			var y: float = -78.0 + i * 13.0
			var k: float = 0.7 + i * 0.13
			for side: float in [-1.0, 1.0]:
				var x: float = (15.0 + i * 4.3) * side
				s.ball(x, y, i * 4, Vector3(8.4, 2.6, 6) * k, Color(0.82, 0.83, 0.80), Finish.GLASS)
				s.slab(x, y - 3.4 * k, i * 4 + 2, Vector3(4.6, 2.2, 3.4) * k, Color(0.78, 0.54, 0.24), Finish.LEATHER, 1.6)
				s.ball(x + 1.0 * side, y - 6.0 * k, i * 4 + 3, Vector3(2.0, 1.0, 1.6) * k, Color(0.94, 0.90, 0.80), Finish.SHELL)
				if i % 2 == 0:
					s.drum(x - 9 * side * k, y - 6 * k, i * 4, 1.8 * k, 6 * k, Color(0.52, 0.10, 0.14), Finish.GLASS, 0.4)
		# The cake was meant for him.
		s.drum(0, -36, 24, 15, 9, Color(0.40, 0.23, 0.13), Finish.LEATHER, 2.0)
		s.drum(0, -39, 24, 13, 4, Color(0.94, 0.90, 0.82), Finish.CLOTH, 1.8)
		for i: int in 5:
			s.ball(-9 + i * 4.5, -39.6 - (1.6 if i % 4 != 0 else 0.0), 32 - absf(i - 2) * 2, Vector3(1.4, 1.4, 1.4), Color(0.70, 0.10, 0.12), Finish.GLASS)
		s.drum(0, -70, 2, 2, 20, Color(0.92, 0.90, 0.82), Finish.SHELL, 0.6)
		s.drum(0, -52, 3, 5, 3, FigureModel.BRASS, Finish.METAL))
	p.oval(0, -74 + p.sway(9.0) * 0.4, 1.6, 4.2, Color(1.0, 0.86, 0.5))
	p.glow(0, -74, 24, Color(1.0, 0.75, 0.3, 0.5))


static func _undertaker(p: ScenePainter) -> void:
	p.town(-78)
	for i: int in 3:
		var x: float = 14.0 + i * 24.0
		p.shadow(x + 4, -20 + i * 14, 30, 6)
		p.thing(["coffin", "coffin_open", "coffin"][i], x, -46 + i * 17, 1.95, -0.6, 0.0, [ScenePainter.WOOD, Color(0.30, 0.18, 0.12), Color(0.62, 0.58, 0.50)][i])
	p.board(8, -128, 70, 32, ScenePainter.PAPER, INK_SOFT, -52)
	p.words(Language.t("PROBELIEGEN"), 43, -114, 10, INK_SOFT, 68)
	p.words(Language.t("kostenlos"), 43, -102, 9, RED, 68)
	p.shadow(-40, -6, 28)
	p.person({"kind": "person", "coat": "#1c1b20", "hat": "#141318", "hatkind": "top", "skin": "#dcc0a4", "hair": "#2a2420", "beard": "handlebar", "wear": "coat", "scarf": "#6a1c1c", "extra": "flower"}, -42, -6, 2.7, 0.35, 0.04 * p.sway(1.2), {"mouth": maxf(0.0, p.sway(7.0)) if p.talking else 0.0, "ready": true})


static func _wanderer(p: ScenePainter) -> void:
	p.town(-62)
	p.stage("zollstock", func(s: StageModel) -> void:
		for i: int in 8: # Two metres of folding rule, his only map.
			var a: Vector2 = Vector2(14.0 + i * 8.0, -58.0 - i * 9.0 + (7.0 if i % 2 == 0 else -7.0))
			var b: Vector2 = Vector2(22.0 + i * 8.0, -67.0 - i * 9.0 + (-7.0 if i % 2 == 0 else 7.0))
			s.box((a.x + b.x) / 2.0 - a.distance_to(b) / 2.0 - 1.5, (a.y + b.y) / 2.0 - 3.0, a.distance_to(b) + 3.0, 6.0, 12 + i % 2 * 1.6, 1.4, Color(0.88, 0.72, 0.20), Finish.WOOD, 0.5, (b - a).angle())
			s.stain()
			for k: int in 3:
				var at: Vector2 = a.lerp(b, 0.25 + k * 0.25)
				s.box(at.x - 0.4, at.y - 1, 0.8, 5, 16, 6, INK_SOFT, Finish.WOOD, 0.0, (b - a).angle())
			s.fresh()
			s.ball(a.x, a.y, 14, Vector3(2.0, 2.0, 1.2), ScenePainter.STEEL, Finish.METAL))
	p.person({"kind": "person", "coat": "#c8a050", "hat": "#d8c070", "hatkind": "brim", "skin": "#d0583c", "hair": "#2a1c14", "beard": "full", "wear": "rags", "trousers": "#7a6a4a", "glasses": "sun", "mark": "plaster"}, -14, 26, 3.4, -0.25, 0.02 * p.sway(1.3), {"reach": [null, ScenePainter.grasp(Vector2(18, -63), 7.0, -14, 26, 3.4, -0.25)], "mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
