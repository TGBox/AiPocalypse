class_name StuttgartScenes
extends RefCounted

## Pictures for Stuttgart: the train that is on time, the station nobody needed and the mediator in the tower.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const LEAF: Color = ScenePainter.LEAF
const WHITE: Color = Color(0.90, 0.91, 0.90)
const RED: Color = Color(0.74, 0.12, 0.13)
const BRONZE: Color = Color(0.36, 0.50, 0.42)
const SKY: Color = Color(0.98, 0.86, 0.62)
const FRIEDA: Dictionary = {"kind": "scales", "color": "#d8a0a8", "aunt": true}
const TRIP: Dictionary = {"kind": "person", "skin": "#c99670", "hair": "#4a3826", "wear": "coat", "coat": "#6b5238", "trousers": "#3d3830", "hatkind": "brim", "hat": "#4a3a28"}
const KIENZLE: Dictionary = {"coat": "#e4e2da", "hair": "#8a5a3a", "hairdo": "bob", "trousers": "#3a4a5a", "shoes": "#2a1c12"}

const IDS: Array[String] = [
	"zug_stuttgart", "zug_ulm", "saeule", "saeule_ulm", "horcher", "gleis8", "notbremse", "aufzug_stg", "kienzle", "frieda",
	"tiefbahnhof", "concordia", "zwanzig",
]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"zug_stuttgart": _train(p, node != "danach")
		"zug_ulm": _waiting(p)
		"saeule", "saeule_ulm": _pillar(p, node, id == "saeule_ulm")
		"horcher": _horn(p, node)
		"gleis8": _circle_line(p, node)
		"notbremse": _brake(p)
		"aufzug_stg": _lift(p)
		"kienzle": _bench(p, node)
		"frieda": _pod(p, node)
		"tiefbahnhof": _station(p)
		"concordia": _column(p)
		"zwanzig": _shoes(p)


# --- Trains -------------------------------------------------------------------

static func _train(p: ScenePainter, smiling: bool) -> void:
	p.town(-40)
	p.stage("zug|%s" % smiling, func(s: StageModel) -> void:
		s.box(-94, -8, 188, 10, 34, 40, Color(0.52, 0.51, 0.48), Finish.TILES, 1.0)
		for side: float in [-1.0, 1.0]:
			s.rod(30 * side, -10, 14 * side, -44, 30, 2.4, STEEL, Finish.METAL, 1.2, -60)
		s.box(-52, -162, 104, 148, 0, 50, WHITE, Finish.SHELL, 16.0)
		s.box(-52.6, -60, 105, 14, 1, 50, RED, Finish.SHELL, 2.0)
		s.box(-42, -148, 84, 58, 2, 50, INK, Finish.GLASS, 10.0)
		s.box(-26, -160, 52, 9, 1.4, 50, INK, Finish.GLASS, 2.0)
		for side: float in [-1.0, 1.0]:
			s.ball(37 * side, -40, 25, Vector3(8, 6, 4), Color(1.0, 0.95, 0.76), Finish.GLOW)
			s.hoop(37 * side, -40, 28, 9, 1.4, STEEL)
			s.rod(20 * side, -20, 20 * side, -20, 28, 5, FigureModel.DARK_STEEL, Finish.METAL, 5, 42)
			s.plate(20 * side, -20, 44, 8, 1.4, STEEL)
		for i: int in 11: # A smile instead of a coupling
			var a: float = -1.1 + i * 0.22
			var b: float = a + 0.22
			if i < 10 and smiling:
				s.rod(sin(a) * 24, -118 + cos(a) * 18, sin(b) * 24, -118 + cos(b) * 18, 28, 2.0, Color(0.55, 0.95, 0.70), Finish.GLOW)
		if smiling:
			for side: float in [-1.0, 1.0]:
				s.ball(16 * side, -126, 27, Vector3(5, 7, 2), Color(0.55, 0.95, 0.70), Finish.GLOW))
	p.words(Language.t("STUTTGART"), 0, -154, 7, Color(1.0, 0.72, 0.24), 50)
	p.somebody("zugchef", 74, -2, 1.9, -0.7, 0.0, {"eyes": "wide"} if smiling else {"mouth": 0.6})
	if smiling:
		p.glow(-37, -40, 26, Color(1.0, 0.94, 0.7, 0.35))
		p.glow(37, -40, 26, Color(1.0, 0.94, 0.7, 0.35))


## A row of seats, each with a clean handkerchief.
static func _waiting(p: ScenePainter) -> void:
	_carriage(p, "wagen")
	p.stage("sitze", func(s: StageModel) -> void:
		for i: int in 3:
			var x: float = -56.0 + i * 56
			s.slab(x, -62, 6, Vector3(20, 34, 5), Color(0.24, 0.34, 0.50), Finish.CLOTH, 4.0, Vector3(0.1, 0, 0))
			s.slab(x, -98, 6, Vector3(13, 8, 5), Color(0.24, 0.34, 0.50), Finish.CLOTH, 4.0)
			s.slab(x, -98, 12, Vector3(11, 7, 0.6), WHITE, Finish.CLOTH, 0.6)
			s.slab(x, -28, 22, Vector3(20, 6, 18), Color(0.27, 0.38, 0.55), Finish.CLOTH, 4.0)
			s.rod(x, -22, x, -2, 20, 4.0, FigureModel.DARK_STEEL)
			s.slab(x, -35, 28, Vector3(8, 0.7, 7), WHITE, Finish.CLOTH, 0.4, Vector3(0, 0.3 * (i - 1), 0))
			s.ball(x, -37, 28, Vector3(5, 2, 4), WHITE, Finish.CLOTH))


static func _carriage(p: ScenePainter, key: String) -> void:
	p.room(Color(0.70, 0.72, 0.74), -16, Color(0.34, 0.35, 0.38), Finish.SHELL, Finish.METAL)
	p.stage(key, func(s: StageModel) -> void:
		s.box(-90, -176, 180, 62, -5, 5, STEEL, Finish.METAL, 6.0)
		s.box(-85, -171, 170, 52, -4, 5, Color(0.10, 0.11, 0.13), Finish.GLASS, 5.0)
		s.rod(-94, -186, 94, -186, 14, 2.4, FigureModel.BRASS)
		for i: int in 5:
			s.rod(-72 + i * 36, -186, -72 + i * 36, -176, 14, 1.0, INK, Finish.LEATHER)
			s.hoop(-72 + i * 36, -170, 14, 5, 1.2, FigureModel.BRASS))
	for i: int in 4: # The wall of the tunnel goes by, always the same one.
		var x: float = 100.0 - fmod(p.time * 90.0 + i * 50.0, 200.0)
		if absf(x) < 80.0:
			p.rect(x, -168, 5, 45, Color(0.9, 0.85, 0.6, 0.35))


static func _circle_line(p: ScenePainter, node: String) -> void:
	p.room(WHITE.darkened(0.15), -22, Color(0.58, 0.58, 0.57), Finish.PLASTER, Finish.TILES)
	var open: float = 1.0 if node == "offen" else 0.6 if node == "hebel" else 0.0
	p.stage("ring|%.1f" % open, func(s: StageModel) -> void:
		s.box(-94, -164, 188, 138, 0, 20, WHITE, Finish.SHELL, 3.0)
		s.box(-94, -54, 188, 9, 1, 20, RED, Finish.SHELL, 1.0)
		for x: float in [-84.0, 32.0]:
			s.box(x, -140, 52, 58, 2, 20, STEEL, Finish.METAL, 5.0)
			s.box(x + 3, -137, 46, 52, 3, 20, Color(0.95, 0.86, 0.60), Finish.GLOW, 4.0)
		s.box(-26, -148, 52, 122, 2, 20, INK, Finish.METAL, 2.0)
		for side: float in [-1.0, 1.0]:
			s.box(-13 + 13 * side - 12 + open * 16 * side + (13 if side < 0.0 else -1), -146, 25, 118, 3, 20, STEEL.lightened(0.15), Finish.METAL, 2.0)
			s.box(-13 + 13 * side - 6 + open * 16 * side + (13 if side < 0.0 else -1), -134, 13, 44, 4, 20, Color(0.16, 0.18, 0.20), Finish.GLASS, 2.0))
	p.skull({}, -58, -84, 3.0, 0.1)
	p.somebody("fahrgaestin", 58, -34, 1.75, 0.0, 0.0, {"blink": true})
	p.stage("rahmen", func(s: StageModel) -> void:
		s.box(32, -84, 52, 58, 24, 4, WHITE, Finish.SHELL, 1.0)
		s.box(32, -54, 52, 9, 25, 4, RED, Finish.SHELL, 1.0)
		s.box(-94, -22, 188, 5, 30, 12, Color(0.92, 0.90, 0.84), Finish.TILES, 1.0))
	p.words(Language.t("GLEIS 8"), 0, -176, 11, INK, 90)
	if node == "hebel":
		p.piece("stange", func(s: StageModel) -> void:
			s.rod(-30, 0, 30, 0, 0, 2.6, STEEL.darkened(0.3))
			s.rod(30, 0, 36, -7, 0, 2.6, STEEL.darkened(0.3)), 14, -62, Vector3(44, 14, 8), 1.0, -0.5 + 0.04 * p.sway(5.0))
	if node == "zweiter": # The soft gloves
		p.somebody("schlichter", 6, -4, 2.0, 0.0)


static func _brake(p: ScenePainter) -> void:
	_carriage(p, "bremswagen")
	p.stage("notbremse", func(s: StageModel) -> void:
		s.box(-46, -116, 92, 88, 0, 12, WHITE, Finish.SHELL, 4.0)
		s.box(-38, -108, 76, 62, 4, 10, Color(0.22, 0.05, 0.05), Finish.METAL, 3.0)
		s.rod(-14, -98, -14, -80, 18, 2.0, STEEL)
		s.rod(14, -98, 14, -80, 18, 2.0, STEEL)
		s.rod(-24, -72, 24, -72, 24, 7.0, RED, Finish.SHELL)
		for side: float in [-1.0, 1.0]:
			s.rod(14 * side, -80, 20 * side, -72, 20, 3.0, RED, Finish.SHELL)
			s.ball(40 * side, -112, 8, Vector3(2, 2, 1.6), STEEL, Finish.METAL)
			s.ball(40 * side, -32, 8, Vector3(2, 2, 1.6), STEEL, Finish.METAL)
		for i: int in 14: # Somebody almost dared to.
			var x: float = -34.0 + i * 5
			s.rod(x, -44, x + 2, -34 - i % 3 * 2, 8, 0.6, Color(0.45, 0.42, 0.38), Finish.CLOTH))
	p.words(Language.t("Nur für den Ersten"), 0, -109, 7, INK, 90)
	p.glow(0, -74, 40, Color(1.0, 0.25, 0.2, 0.16 + 0.08 * p.sway(2.0)))


# --- The city -----------------------------------------------------------------

static func _pillar(p: ScenePainter, node: String, in_ulm: bool) -> void:
	p.town(-34)
	if in_ulm: # The queue gets shorter at the back.
		for i: int in 4:
			if i < 3 or fmod(p.time, 5.0) < 3.0:
				p.somebody(["mieter", "theres", "kurt", "mieterin"][i], 40 + i * 15, -26 - i * 7, 1.6 - i * 0.12, -1.1)
	var dead: bool = node in ["stumm", "stecker"]
	p.stage("saeule|%s" % dead, func(s: StageModel) -> void:
		s.drum(-8, -10, 14, 34, 10, STEEL.darkened(0.2))
		s.rod(-8, -150, -8, -14, 14, 25, WHITE, Finish.SHELL, 27)
		s.drum(-8, -168, 14, 28, 5, RED, Finish.SHELL)
		s.ball(-8, -170, 14, Vector3(24, 9, 24), WHITE, Finish.SHELL)
		s.slab(-8, -128, 37, Vector3(17, 15, 3), INK, Finish.GLASS, 4.0)
		s.plate(-8, -78, 40, 15, 2.4, STEEL)
		s.plate(-8, -78, 43, 11, 3, RED if not dead else RED.darkened(0.5), Finish.SHELL, 2.0)
		for i: int in 5:
			s.box(-20, -54 + i * 4, 24, 1.6, 38, 3, STEEL.darkened(0.4), Finish.METAL, 0.3)
		if not dead:
			for side: float in [-1.0, 1.0]:
				s.ball(-8 + 7 * side, -133, 41, Vector3(2.2, 3, 1.2), Color(0.55, 0.95, 0.70), Finish.GLOW)
			for i: int in 6:
				var a: float = -1.0 + i * 0.4
				s.ball(-8 + sin(a) * 9, -128 + cos(a) * 7, 41, Vector3(1.5, 1.3, 1), Color(0.55, 0.95, 0.70), Finish.GLOW)
		else:
			s.rod(18, -20, 58, -6, 20, 1.8, INK, Finish.LEATHER)
			s.box(56, -11, 10, 8, 18, 8, INK, Finish.LEATHER, 1.0))
	p.words(Language.t("Streit?"), -8, -98, 10, RED, 60)
	p.words(Language.t("Hier drücken"), -8, -57, 6, INK, 60)
	if not in_ulm:
		p.stage("schuhe|%s" % (node in ["kehr", "recht", "selbst"]), func(s: StageModel) -> void:
			for i: int in 2: # One of them ran away.
				s.ball(48 + i * 9, -5, 40, Vector3(4, 3, 8), Color(0.24, 0.15, 0.10), Finish.LEATHER)
				s.rod(48 + i * 9, -6, 48 + i * 9, -11, 35, 4, Color(0.24, 0.15, 0.10), Finish.LEATHER, 3.6)
			if node in ["kehr", "recht", "selbst"]:
				s.ball(58, -4, 24, Vector3(30, 5, 14), INK, Finish.ROCK)
				s.slab(80, -20, 22, Vector3(1.6, 16, 13), STEEL, Finish.METAL, 0.6, Vector3(0, 0, 0.4)))
	if node in ["kehr", "recht", "selbst"]:
		p.thing("hat", 58, -34 - absf(p.sway(1.4)) * 14, 1.4, 0.2, 0.3 * p.sway(1.1), Color(0.28, 0.22, 0.18))


static func _horn(p: ScenePainter, node: String) -> void:
	p.town(-34)
	var turn: float = snappedf(0.10 * p.sway(0.8), 0.02) if node == "start" else 0.5 if node == "wein" else 0.0
	p.stage("horchmast", func(s: StageModel) -> void:
		s.drum(0, -8, 0, 22, 8, STEEL.darkened(0.3))
		s.rod(0, -84, 0, -8, 0, 5, STEEL, Finish.METAL, 7)
		s.rod(4, -70, 30, -4, 6, 1.4, INK, Finish.LEATHER))
	p.piece("horn|%s" % node, _add_horn.bind(node), 0, -124, Vector3(56, 56, 50), 1.0, turn, -0.45 + turn)
	if node == "start":
		for i: int in 3:
			var t: float = fmod(p.time * 0.5 + i / 3.0, 1.0)
			p.ring(66 - t * 30, -112, 4 + (1.0 - t) * 16, Color(0.95, 0.9, 0.7, 0.5 * t), 1.6)
	elif node == "wein":
		p.words("Zzz", 40, -168 - 3 * p.sway(1.4), 16, ScenePainter.PAPER, 60)


static func _add_horn(s: StageModel, node: String) -> void:
	for i: int in 7: # A bell made of rings that get wider
		s.plate(0, 0, -24 + i * 7.0, 9 + i * i * 1.05, 4.2, FigureModel.BRASS.darkened(0.05 * (i % 2)), Finish.METAL, 1.6)
	s.carve(0.3)
	s.ball(0, 0, 28, Vector3(40, 40, 24), FigureModel.BRASS.darkened(0.35), Finish.METAL)
	s.fresh()
	s.hoop(0, 0, 22, 47, 2.6, FigureModel.BRASS.lightened(0.15))
	s.ball(0, 0, 4, Vector3(8, 11, 4), Color(0.80, 0.58, 0.48), Finish.SKIN)
	match node:
		"stopfen":
			s.slab(-8, -4, 14, Vector3(24, 9, 9), Color(0.72, 0.50, 0.26), Finish.CLOTH, 5.0, Vector3(0, 0, 0.3))
			s.slab(4, 9, 16, Vector3(22, 6, 7), Color(0.72, 0.34, 0.32), Finish.WET, 4.0, Vector3(0, 0, -0.2))
			s.rod(-14, 16, 20, 20, 18, 6, Color(0.34, 0.50, 0.22), Finish.WET)
		"wein":
			s.ball(0, 16, 14, Vector3(26, 12, 8), Color(0.62, 0.12, 0.18), Finish.WET)
		"musik":
			for i: int in 5:
				s.rod(-26 + i * 13, -20, -26 + i * 13, 20, 20, 0.7, STEEL.lightened(0.3))


## High above everybody who could not agree. Her head is at the bottom.
static func _column(p: ScenePainter) -> void:
	p.sky(Color(0.40, 0.42, 0.50), SKY, -26, Color(0.44, 0.42, 0.36))
	p.stage("concordia", func(s: StageModel) -> void:
		s.box(-86, -62, 172, 38, -40, 14, Color(0.78, 0.70, 0.54), Finish.MASONRY, 1.4)
		for i: int in 11:
			s.box(-80 + i * 15.6, -52, 7, 16, -32, 10, INK, Finish.GLASS, 1.0)
		for i: int in 3:
			s.box(-34 + i * 6, -24 + -i * 8, 68 - i * 12, 9, 26 - i * 5, 40 - i * 8, Color(0.62, 0.58, 0.52), Finish.MASONRY, 1.0)
		s.rod(0, -118, 0, -44, 2, 8.5, Color(0.70, 0.66, 0.60), Finish.ROCK, 11)
		for i: int in 5:
			s.rod(-7 + i * 3.5, -114, -9 + i * 4.5, -48, 8.4 - absf(i - 2.0), 0.6, Color(0.50, 0.47, 0.43), Finish.ROCK)
		s.box(-15, -126, 30, 8, 14, 28, Color(0.70, 0.66, 0.60), Finish.MASONRY, 1.4)
		s.rod(0, -150, 0, -128, 2, 7, BRONZE, Finish.METAL, 11)
		s.melt(2.0)
		s.rod(-3, -164, 3, -164, 2, 6, BRONZE, Finish.METAL)
		s.fresh()
		s.rod(7, -164, 20, -178, 4, 2.6, BRONZE, Finish.METAL, 2.0) # She still holds up a wreath.
		s.hoop(23, -184, 4, 6, 1.6, FigureModel.BRASS)
		s.rod(-7, -164, -15, -150, 5, 2.6, BRONZE, Finish.METAL, 2.0)
		s.rod(0, -170, 0, -172, 2, 3.4, FigureModel.BRASS, Finish.ROCK)
		for side: float in [-1.0, 1.0]: # Wings
			for i: int in 4:
				s.rod(3 * side, -162, (14 + i * 4) * side, -172 + i * 9, -4, 2.0, BRONZE.lightened(0.08), Finish.METAL, 0.8))
	p.piece("kopf_concordia", func(s: StageModel) -> void: ItemIcon.model(s, "bust"), 56, -18, Vector3(24, 28, 24), 1.0, 1.1 + 0.03 * p.sway(1.0))
	p.somebody("taube", 0, -176 - 2 * absf(p.sway(3.0)), 1.1, 0.5)


## 630,000 people went, their shoes stayed.
static func _shoes(p: ScenePainter) -> void:
	p.town(-60)
	p.stage("schuhberg", func(s: StageModel) -> void:
		for i: int in 62:
			var a: float = Painter.noise(Vector2i(i, 3))
			var b: float = Painter.noise(Vector2i(i, 5))
			var row: int = i / 13
			var x: float = -82.0 + (i % 13) * 13.6 + row * 5 + a * 6
			var y: float = -6.0 - row * 12 - b * 5 - maxf(0.0, 20.0 - absf(x) * 0.4)
			if absf(x) > 92.0 - row * 14:
				continue
			var color: Color = [Color(0.24, 0.15, 0.10), Color(0.62, 0.16, 0.16), Color(0.18, 0.20, 0.26), Color(0.72, 0.62, 0.44), Color(0.20, 0.36, 0.34)][i % 5]
			s.ball(x, y, 30 - row * 9 + a * 5, Vector3(9 + a * 2, 4, 4.4), color, Finish.LEATHER, Vector3(0, b * 2.0, (a - 0.5) * 0.9))
			s.rod(x - 5, y - 1, x - 6, y - 7, 30 - row * 9 + a * 5, 4, color, Finish.LEATHER, 3.6))
	p.sheet(0, -128, 116, 32, -0.03)
	p.words(Language.t("630.000"), 0, -132, 14, INK, 110)
	var left: int = maxi(1, int(20.0 - fmod(p.time * 2.5, 20.0)))
	for i: int in 20:
		p.oval(-47 + i * 5, -119, 1.6, 1.6, RED if i < left else Color(0.7, 0.67, 0.6))


static func _station(p: ScenePainter) -> void:
	p.room(WHITE.darkened(0.10), -24, Color(0.70, 0.70, 0.68), Finish.PLASTER, Finish.TILES, false)
	p.stage("kelche", func(s: StageModel) -> void:
		for i: int in 3:
			var x: float = -62.0 + i * 62
			var z: float = -30.0 + (i % 2) * 34
			s.rod(x, -70, x, -14, z, 8, WHITE, Finish.PLASTER, 12)
			s.melt(9.0)
			for n: int in 7: # The column opens like a flower.
				s.drum(x, -84 - n * 13, z, 10 + n * n * 1.0, 13, WHITE.lightened(0.02 * n), Finish.PLASTER, 5.0)
			s.fresh()
			s.ball(x, -184, z + 14, Vector3(18, 5, 12), Color(1.0, 0.95, 0.80), Finish.GLOW)
		s.box(-94, -22, 188, 6, 34, 20, Color(0.92, 0.90, 0.84), Finish.TILES, 1.0)
		for y: float in [-9.0, -3.0]:
			s.rod(-94, y, 94, y, 40, 1.6, STEEL)
		s.box(12, -50, 56, 28, 24, 14, Color(0.60, 0.58, 0.54), Finish.MASONRY, 2.0) # The foundation stone
		s.ball(58, -22, 38, Vector3(9, 5, 5), Color(0.92, 0.74, 0.16), Finish.SHELL))
	for i: int in 6: # The opening dates, all but the last one crossed out
		var at: Vector2 = Vector2(23 + i % 3 * 17, -38 + i / 3 * 11)
		p.words(["2019", "2025", "2026", "2031", "2044", "2071"][i], at.x, at.y, 8, INK, 16)
		if i < 5:
			p.line(at.x - 7, at.y - 3, at.x + 7, at.y - 4, RED, 1.4)
	for i: int in 3:
		p.glow(-62 + i * 62, -180, 50, Color(1.0, 0.95, 0.8, 0.25))


# --- The tower ----------------------------------------------------------------

static func _tower(s: StageModel, x: float, foot: float, tall: float) -> void:
	s.rod(x, foot - tall * 0.72, x, foot, -20, tall * 0.030, Color(0.74, 0.73, 0.70), Finish.PLASTER, tall * 0.055)
	for i: int in 4:
		s.drum(x, foot - tall * (0.72 + 0.045 * i), -20, tall * (0.09 + 0.012 * i), tall * 0.036, STEEL.lightened(0.1) if i % 2 == 0 else INK, Finish.METAL if i % 2 == 0 else Finish.GLASS, 1.0)
	s.rod(x, foot - tall * 0.88, x, foot - tall * 1.12, -20, tall * 0.016, RED, Finish.METAL, tall * 0.006)
	for i: int in 3:
		s.rod(x, foot - tall * (0.92 + 0.07 * i), x, foot - tall * (0.945 + 0.07 * i), -19.6, tall * 0.0165, WHITE, Finish.METAL, tall * 0.014)


static func _bench(p: ScenePainter, node: String) -> void:
	p.country(-44, Color(0.30, 0.34, 0.20))
	p.stage("turm", func(s: StageModel) -> void:
		_tower(s, 58, -46, 128)
		s.box(-60, -40, 100, 5, 14, 24, WOOD, Finish.BOARDS, 1.0)
		for i: int in 3:
			s.box(-60, -78 + i * 11, 100, 7, -6, 3, WOOD, Finish.WOOD, 1.0)
		for x: float in [-50.0, 30.0]:
			s.rod(x, -38, x, -4, 20, 2.6, STEEL.darkened(0.3))
			s.rod(x, -80, x, -4, -8, 2.6, STEEL.darkened(0.3)))
	p.bones("lap", KIENZLE, -14, -8, 2.3, 0.15)
	p.stage("rekorder", func(s: StageModel) -> void:
		s.hoop(-14, -98, 14, 15, 1.4, INK)
		for side: float in [-1.0, 1.0]:
			s.ball(-14 + 15 * side, -94, 18, Vector3(4, 6, 6), INK, Finish.LEATHER)
		s.box(-34, -64, 40, 24, 36, 12, Color(0.36, 0.38, 0.42), Finish.METAL, 2.0)
		s.box(-30, -60, 32, 12, 37, 12, INK, Finish.GLASS, 1.0)
		s.rod(2, -90, 0, -62, 30, 0.8, INK, Finish.LEATHER)
		for i: int in 4:
			s.box(-29 + i * 8, -46, 6, 4, 38, 12, RED if i == 0 else WHITE, Finish.SHELL, 0.6))
	var turn: float = p.time * 2.0 if node == "band" else 0.0
	for side: float in [-1.0, 1.0]:
		p.ring(-14 + 8 * side, -54, 4, WHITE, 1.2)
		p.line(-14 + 8 * side, -54, -14 + 8 * side + cos(turn) * 4, -54 + sin(turn) * 4, WHITE, 1.2)
	if node == "band":
		p.glow(58, -150, 20 + 4 * p.sway(3.0), Color(1.0, 0.5, 0.55, 0.45))


static func _lift(p: ScenePainter) -> void:
	p.room(Color(0.56, 0.54, 0.50), -20, Color(0.40, 0.36, 0.32), Finish.PLASTER, Finish.TILES)
	p.stage("aufzug", func(s: StageModel) -> void:
		s.box(-52, -170, 104, 152, 0, 8, STEEL.darkened(0.2), Finish.METAL, 2.0)
		s.box(-44, -162, 88, 144, 1, 8, Color(0.62, 0.48, 0.56), Finish.CLOTH, 1.0)
		for i: int in 9: # Quilted, so that nobody hurts himself on the way
			for j: int in 6:
				s.ball(-38 + j * 15.2, -154 + i * 16, 6, Vector3(1.2, 1.2, 1), FigureModel.BRASS, Finish.METAL)
		for side: float in [-1.0, 1.0]:
			s.box(48 * side - (14 if side > 0.0 else 0), -162, 14, 144, 9, 6, STEEL, Finish.METAL, 1.0)
		s.box(60, -110, 20, 34, 0, 6, FigureModel.BRASS, Finish.METAL, 1.4)
		s.plate(70, -101, 7, 5, 1, Color(1.0, 0.85, 0.5), Finish.GLOW)
		s.plate(70, -86, 7, 5, 1, INK)
		s.rod(-30, -24, -8, -24, 22, 3, Color(0.50, 0.30, 0.62), Finish.LEATHER) # Lavender
		for i: int in 5:
			s.rod(-28 + i * 5, -26, -30 + i * 6, -44, 22, 0.8, LEAF, Finish.CLOTH)
			s.ball(-30 + i * 6, -46, 22, Vector3(1.8, 5, 1.8), Color(0.52, 0.40, 0.72), Finish.CLOTH)
		for i: int in 2:
			s.ball(14 + i * 10, -22, 24, Vector3(4, 3, 8), INK, Finish.LEATHER))
	p.words(Language.t("150 m"), 0, -174, 10, SKY, 80)
	p.words("▲", 70, -98, 7, INK, 20)


## The restaurant turns slowly, and so does everybody who disagrees.
static func _pod(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.34, 0.36, 0.50), SKY, -52, Color(0.32, 0.36, 0.24))
	p.stage("kessel", func(s: StageModel) -> void:
		for i: int in 34: # The city in its basin
			var a: float = Painter.noise(Vector2i(i, 8))
			var x: float = -92.0 + i * 5.6
			s.box(x, -62 - a * 14 + absf(x) * -0.12, 6, 20 + a * 14, -70 + i % 3 * 5, 6, Color(0.60, 0.50, 0.42).darkened(a * 0.4), Finish.PLASTER, 0.4)
		s.ball(-70, -44, -80, Vector3(50, 34, 10), Color(0.30, 0.36, 0.22), Finish.HAIR)
		s.ball(74, -44, -80, Vector3(46, 38, 10), Color(0.30, 0.36, 0.22), Finish.HAIR))
	p.stage("korb", func(s: StageModel) -> void:
		s.box(-94, -196, 188, 14, 0, 14, Color(0.50, 0.36, 0.34), Finish.WOOD, 1.0)
		s.box(-94, -52, 188, 54, 40, 90, Color(0.50, 0.34, 0.24), Finish.BOARDS, 1.0)
		for x: float in [-88.0, -34.0, 34.0, 88.0]:
			s.rod(x, -184, x, -52, -2, 2.6, STEEL))
	var ends: bool = node in ["selbst", "ulm"]
	var hit: Dictionary = {"strike": 2} if node == "unrecht" else {}
	p.model("frieda|%s|%d" % [node == "unrecht", int(p.time * 1.6) % 8], func() -> FigureModel: return CreatureModel.build(FRIEDA, hit.merged({"idle": (int(p.time * 1.6) % 8) * PI / 4.0})), 0 if not ends else 16, -12, 2.5, -0.22 if node != "selbst" else 0.9, 0.0, Vector2(30, 64), false, "frieda")
	if node == "lernt" or node == "schreibt":
		p.sheet(-52, -40, 58, 26, -0.08)
		p.words(Language.t("Es tut mir leid. Mir auch."), -52, -39, 6, INK, 54)
	if node == "schreibt":
		p.stage("stapel", func(s: StageModel) -> void:
			for i: int in 26:
				s.slab(70 + sin(i * 1.7) * 2.4, -10 - i * 5.4, 30, Vector3(16, 2.5, 11), WHITE.darkened(0.06 * (i % 3)), Finish.PLASTER, 0.5, Vector3(0, sin(i * 2.3) * 0.2, 0)))
	if node == "ulm":
		p.stage("koffer", func(s: StageModel) -> void:
			s.box(-78, -42, 52, 36, 40, 16, Color(0.52, 0.30, 0.18), Finish.LEATHER, 3.0)
			for x: float in [-68.0, -40.0]:
				s.box(x, -43, 5, 38, 41, 17, FigureModel.BRASS.darkened(0.2), Finish.METAL, 0.6)
			s.rod(-60, -47, -44, -47, 34, 2.4, INK, Finish.LEATHER)
			s.ball(-34, -46, 36, Vector3(6, 5, 5), Color(0.80, 0.22, 0.30), Finish.CLOTH))
	if node == "unrecht":
		p.person(TRIP, -66, -30, 1.35, 0.4, -0.5 + 0.1 * p.sway(6.0), {"eyes": "wide", "mouth": 1.0})
	p.glow(0, -120, 60, Color(1.0, 0.7, 0.75, 0.12))
