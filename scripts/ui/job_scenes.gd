class_name JobScenes
extends RefCounted

## Pictures for the notice board and for the work it offers: five funerals and five missing pieces.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const LEAF: Color = ScenePainter.LEAF
const PAPER: Color = ScenePainter.PAPER
const BLOOD: Color = ScenePainter.BLOOD
const SKIN: Color = Color(0.84, 0.64, 0.52)
const SOIL: Color = Color(0.28, 0.20, 0.13)
const SATIN: Color = Color(0.90, 0.88, 0.84)
const WOERZ: Dictionary = {"kind": "person", "skin": "#c8c4a8", "hair": "#8a8478", "beard": "moustache", "hatkind": "cap", "hat": "#3a4a5a", "coat": "#4a5a72", "wear": "suspenders"}
const ALFRED: Dictionary = {"kind": "person", "skin": "#e8b498", "hair": "#d8d4c8", "hairdo": "parted", "coat": "#26262a", "wear": "tie"}
const WIDOW: Dictionary = {"kind": "person", "skin": "#d8b49c", "hair": "#6a5a52", "hairdo": "bun", "coat": "#26222a", "wear": "skirt"}
const ASSISTANT: Dictionary = {"kind": "person", "skin": "#e8c0a4", "hair": "#c04a2a", "hairdo": "curls", "coat": "#a8324a", "wear": "skirt"}
const RAPP: Dictionary = {"kind": "person", "skin": "#e0b090", "hair": "#6a5038", "coat": "#5a6a4a", "beard": "stubble"}

const IDS: Array[String] = [
	"brett", "auftrag_grab_0", "auftrag_grab_1", "auftrag_grab_2", "auftrag_grab_3", "auftrag_grab_4",
	"auftrag_teil_0", "auftrag_teil_1", "auftrag_teil_2", "auftrag_teil_3", "auftrag_teil_4",
]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"brett": _board(p)
		"auftrag_grab_0": _caretaker(p, node)
		"auftrag_grab_1": _five_chairs(p, node)
		"auftrag_grab_2": _sawn_through(p, node)
		"auftrag_grab_3": _lively(p, node)
		"auftrag_grab_4": _dachshund(p, node)
		"auftrag_teil_0": _ear(p, node)
		"auftrag_teil_1": _finger(p, node)
		"auftrag_teil_2": _teeth(p, node)
		"auftrag_teil_3": _heart(p, node)
		"auftrag_teil_4": _bucket(p, node)


# --- The board ----------------------------------------------------------------

static func _board(p: ScenePainter) -> void:
	p.town(-30)
	p.stage("schwarzes_brett", func(s: StageModel) -> void:
		for x: float in [-74.0, 66.0]:
			s.box(x, -178, 9, 180, 0, 9, WOOD.darkened(0.15), Finish.WOOD, 1.4)
		s.box(-84, -166, 168, 112, 6, 8, WOOD, Finish.BOARDS, 1.4)
		s.box(-90, -178, 180, 11, 14, 20, WOOD.darkened(0.25), Finish.WOOD, 1.6)
		for i: int in 17:
			var a: float = Painter.noise(Vector2i(i, 31))
			var b: float = Painter.noise(Vector2i(i, 32))
			var x: float = -66.0 + i % 6 * 26 + a * 8
			var y: float = -148.0 + i / 6 * 32 + b * 10
			s.slab(x, y, 7.4 + a * 2, Vector3(9 + b * 5, 11 + a * 5, 0.5), PAPER.darkened(0.25 * a), Finish.PLASTER, 0.4, Vector3(0, 0, (a - 0.5) * 0.5))
			s.ball(x, y - 9 - a * 4, 10, Vector3(1.4, 1.4, 1.2), STEEL, Finish.METAL)
		s.rod(-30, -82, -30, -74, 11, 3.4, Color(0.93, 0.90, 0.80), Finish.SHELL, 1.6) # The tooth
		s.ball(-30, -83, 11, Vector3(3.6, 3, 2.4), Color(0.93, 0.90, 0.80), Finish.SHELL))
	p.sheet(8, -112, 60, 40, -0.05, Color(0.94, 0.90, 0.72))
	p.words(Language.t("SUCHE KOPF"), 8, -110, 12, Color(0.55, 0.10, 0.08), 56)
	# The body that wrote it is still waiting.
	p.person({"kind": "person", "skin": "#d8a982", "hair": "#d8a982", "hairdo": "bald", "coat": "#6a5a7a", "wear": "scarf", "scarf": "#c0a040", "build": 1.2}, 58, 2, 2.1, PI - 0.35)
	p.stage("ohne_kopf", func(s: StageModel) -> void:
		s.ball(58, -92, 46, Vector3(20, 19, 6), WOOD.darkened(0.02), Finish.BOARDS))
	p.stage("halsstumpf", func(s: StageModel) -> void:
		s.ball(58, -73, 54, Vector3(8, 3.2, 5), Color(0.72, 0.20, 0.16), Finish.WET)
		s.ball(58, -73.6, 57, Vector3(3, 1.8, 3), Color(0.92, 0.88, 0.76), Finish.SHELL))


# --- Funerals -----------------------------------------------------------------

static func _cemetery(p: ScenePainter) -> void:
	p.country(-70, Color(0.32, 0.33, 0.20))
	p.stage("friedhof", func(s: StageModel) -> void:
		for i: int in 7:
			var x: float = -84.0 + i * 28
			var tall: float = 20.0 + Painter.noise(Vector2i(i, 6)) * 14
			s.box(x - 7, -62 - tall, 15, tall + 4, -20 + i % 2 * 6, 5, Color(0.50, 0.49, 0.47).darkened(0.1 * (i % 3)), Finish.ROCK, 2.4, (i % 3 - 1) * 0.08)
			s.ball(x + 0.5, -62 - tall, -20 + i % 2 * 6, Vector3(7, 6, 3), Color(0.50, 0.49, 0.47).darkened(0.1 * (i % 3)), Finish.ROCK))


## A coffin seen from the side. The lid is shut, open or left out.
static func coffin(s: StageModel, x: float, y: float, z: float, wide: float, open: bool, color: Color = WOOD) -> void:
	s.box(x - wide / 2, y - 24, wide, 24, z + 14, 28, color, Finish.WOOD, 1.6)
	for i: int in 3:
		s.hoop(x - wide * 0.32 + i * wide * 0.32, y - 11, z + 15, 4, 1.0, FigureModel.BRASS)
	if open:
		s.carve(0.4)
		s.box(x - wide / 2 + 4, y - 30, wide - 8, 22, z + 10, 20, SATIN, Finish.CLOTH, 1.0)
		s.fresh()
		s.box(x - wide / 2, y - 62, wide, 30, z - 18, 4, color.lightened(0.05), Finish.WOOD, 1.4)
	else:
		s.slab(x, y - 26, z, Vector3(wide / 2 + 2, 3, 16), color.lightened(0.06), Finish.WOOD, 1.4)
		s.slab(x, y - 31, z, Vector3(wide / 2 - 6, 3, 9), color.lightened(0.10), Finish.WOOD, 1.4)


static func _caretaker(p: ScenePainter, node: String) -> void:
	_cemetery(p)
	for i: int in 4:
		p.somebody(["mieter", "mieterin", "theres", "kraemer"][i], -70 + i * 46, -44, 1.75, 0.3 - i * 0.2, 0.0, {"mouth": 0.5 if node == "wahr" and int(p.time * 3.0 + i) % 2 == 0 else 0.0})
	p.stage("woerz|%s" % (node == "dritte"), func(s: StageModel) -> void: coffin(s, 0, -8, 10, 150, node == "dritte"))
	if node == "dritte":
		p.person(WOERZ, 62, -30, 1.9, 0.0, -PI / 2.0, {"eyes": "wide"})
		p.stage("woerz_wand", func(s: StageModel) -> void: s.box(-75, -22, 150, 16, 40, 5, WOOD, Finish.WOOD, 1.6))
		p.thing("hand", -10, -46 + p.sway(1.2) * 2, 1.2, 0.3, -PI / 2.0, Color(0.78, 0.76, 0.66))
	else:
		p.sheet(6, -20, 60, 16, 0.03)
		p.words(Language.t("Hier keine Fahrräder"), 6, -18, 5, INK, 58)
	if node == "wahr":
		p.words(Language.t("POCH"), 40, -52 - 3 * p.sway(6.0), 14, Color(1.0, 0.9, 0.6), 50)


static func _five_chairs(p: ScenePainter, node: String) -> void:
	_cemetery(p)
	p.stage("elfriede", func(s: StageModel) -> void:
		coffin(s, 0, -52, -10, 120, false, Color(0.62, 0.44, 0.50))
		for i: int in 5:
			var x: float = -72.0 + i * 36
			s.box(x - 12, -34, 24, 4, 8, 16, WOOD.darkened(0.1), Finish.WOOD, 1.0)
			s.box(x - 12, -62, 24, 26, -5, 3, WOOD.darkened(0.05), Finish.WOOD, 1.0)
			for side: float in [-10.0, 10.0]:
				s.rod(x + side, -32, x + side, -4, 5, 2.0, WOOD.darkened(0.2), Finish.WOOD))
	var suits: Array[Dictionary] = [{"coat": "#2a2a34"}, {"coat": "#3a2a24", "hat": "#2a2a2a", "hatkind": "brim"}, {}, {"coat": "#2c3a34"}, {"coat": "#4a4a54", "hair": "#c0a060", "hairdo": "parted"}]
	for i: int in 5:
		if i != 2:
			p.bones("lap" if i % 2 == 0 else "sit", suits[i], -72 + i * 36, -10, 1.75, 0.2 - i * 0.1)
	if node == "luege":
		p.person(WIDOW, 0, -10, 1.6, 0.0, 0.0, {"blink": true})
	p.stage("ragout", func(s: StageModel) -> void:
		s.ball(0, -10, 40, Vector3(24, 8, 12), Color(0.86, 0.84, 0.78), Finish.SHELL)
		s.ball(0, -15, 40, Vector3(20, 4, 9), Color(0.42, 0.26, 0.14), Finish.WET)
		for i: int in 5:
			s.rod(-12 + i * 6, -16, -12 + i * 6, -21, 42 + i % 2 * 4, 2.0, Color(0.88, 0.84, 0.72), Finish.SHELL)
			s.ball(-12 + i * 6, -22, 42 + i % 2 * 4, Vector3(4.4, 2.6, 3.6), Color(0.76, 0.20, 0.14) if i % 2 == 0 else Color(0.60, 0.44, 0.28), Finish.WET))
	for i: int in 3:
		var t: float = fmod(p.time * 0.3 + i / 3.0, 1.0)
		p.glow(-8 + i * 8, -20 - t * 40, 9 + t * 9, Color(0.7, 0.9, 0.5, 0.26 * (1.0 - t)))


static func _sawn_through(p: ScenePainter, node: String) -> void:
	p.room(Color(0.34, 0.10, 0.14), -40, Color(0.40, 0.28, 0.18), Finish.CLOTH, Finish.BOARDS, false)
	p.stage("vorhang", func(s: StageModel) -> void:
		for i: int in 14:
			s.rod(-91 + i * 14, -204, -91 + i * 14, -42, -2 + i % 2 * 5, 14, Color(0.52, 0.12, 0.16).darkened(0.12 * (i % 2)), Finish.CLOTH))
	p.glow(0, -90, 110, Color(1.0, 0.92, 0.7, 0.30))
	p.person(ASSISTANT, 0, -30, 2.2, 0.0, 0.0, {"reach": [null, Vector3(11, 30, 10)]})
	var gone: bool = node == "luege"
	p.stage("zaubertisch|%s" % gone, func(s: StageModel) -> void:
		for half: float in [-1.0, 1.0]:
			if not gone:
				s.box(43 * half - 35, -66, 70, 32, 26, 32, Color(0.14, 0.18, 0.42), Finish.WOOD, 1.6)
				for i: int in 4:
					s.ball(43 * half - 24 + i * 16, -58 + i % 2 * 14, 26.6, Vector3(2.8, 2.8, 0.8), Color(0.95, 0.82, 0.32), Finish.METAL)
				s.ball(8.5 * half, -50, 18, Vector3(1.2, 11, 9), BLOOD, Finish.WET)
				for z: float in [12.0, 22.0]:
					s.ball(83 * half, -54, z, Vector3(7, 5, 4.4), Color(0.16, 0.13, 0.12), Finish.LEATHER)
			s.box(43 * half - 32, -34, 64, 4, 28, 34, STEEL, Finish.METAL, 1.0)
			s.rod(43 * half - 28, -30, 43 * half - 28, -4, 22, 2.0, STEEL.darkened(0.15))
			s.rod(43 * half + 28, -30, 43 * half + 28, -4, 22, 2.0, STEEL.darkened(0.15)))
	if gone:
		p.stage("falltuer", func(s: StageModel) -> void: s.box(-24, -14, 48, 14, 34, 3, INK, Finish.WOOD, 1.0))
		for i: int in 9:
			p.glow(-50 + i * 13, -56 + 10 * sin(i * 2.1 + p.time), 15, Color(0.92, 0.92, 1.0, 0.22))
		return
	p.piece("saege", func(s: StageModel) -> void:
		s.slab(0, 0, 0, Vector3(30, 5, 0.8), STEEL.lightened(0.25), Finish.METAL, 0.2)
		for i: int in 12:
			s.slab(-27 + i * 5, 5.6, 0, Vector3(1.8, 1.8, 0.7), STEEL.lightened(0.25), Finish.METAL, 0.1, Vector3(0, 0, PI / 4.0))
		s.box(28, -9, 14, 17, 2, 4, WOOD, Finish.WOOD, 3.0), 24 + 3 * p.sway(3.0), -80, Vector3(46, 14, 12), 1.0, 0.12)
	if node == "dritte":
		p.head({"kind": "person", "skin": "#c8c4b0", "hair": "#1c1a1a", "beard": "goatee", "hatkind": "brim", "hat": "#1a1a1e"}, 0, -48, 1.7, 0.0, 0.0, {"eyes": "wide"})


static func _lively(p: ScenePainter, node: String) -> void:
	_cemetery(p)
	p.person(WIDOW, 66, -30, 2.1, -0.4)
	p.stage("schaufel", func(s: StageModel) -> void:
		s.rod(46, -92, 40, -22, 14, 2.4, WOOD, Finish.WOOD)
		s.slab(39, -14, 14, Vector3(8, 10, 1.2), STEEL, Finish.METAL, 1.6))
	if node == "dritte":
		p.stage("grube", func(s: StageModel) -> void:
			s.ball(-16, -4, 20, Vector3(66, 9, 20), SOIL.darkened(0.3), Finish.ROCK)
			s.ball(56, -8, 30, Vector3(28, 16, 14), SOIL, Finish.ROCK)
			for i: int in 7:
				s.ball(-60 + i * 14, -8 - i % 3 * 3, 26, Vector3(8, 5, 6), SOIL.lightened(0.08 * (i % 3)), Finish.ROCK))
		p.words(Language.t("Etwas lauter bitte!"), -20, -44 - 2 * p.sway(2.0), 9, PAPER, 110)
		return
	p.stage("alfreds_sarg", func(s: StageModel) -> void: coffin(s, -14, -6, 12, 144, true))
	var talks: Dictionary = {"mouth": 0.5 + 0.5 * p.sway(4.0)} if node != "luege" else {"blink": true, "mouth": 0.0}
	p.person(ALFRED, 44, -28, 1.85, 0.0, -PI / 2.0, talks)
	if node == "luege":
		p.person(WIDOW, 40, -14, 1.8, 0.0, -PI / 2.0, {"blink": true})
	p.stage("sargwand", func(s: StageModel) -> void: s.box(-86, -20, 144, 16, 40, 5, WOOD, Finish.WOOD, 1.6))


static func _dachshund(p: ScenePainter, node: String) -> void:
	_cemetery(p)
	for i: int in 3:
		p.somebody(["mieter", "theres", "basti"][i], -56 + i * 52, -40, 1.8, 0.3 - i * 0.25, 0.0, {"mouth": 1.0} if node == "luege" and i == 0 else {})
	p.stage("waldis_sarg", func(s: StageModel) -> void:
		s.box(-94, -30, 188, 20, 22, 20, Color(0.46, 0.28, 0.16), Finish.WOOD, 2.0)
		s.slab(0, -32, 12, Vector3(97, 2.6, 12), Color(0.54, 0.34, 0.20), Finish.WOOD, 1.2)
		for i: int in 6:
			s.hoop(-78 + i * 31, -20, 23, 3.4, 0.9, FigureModel.BRASS)
		s.rod(30, -30, 44, -4, 24, 1.6, Color(0.70, 0.16, 0.14), Finish.LEATHER)
		s.rod(44, -4, 66, -2, 26, 1.6, Color(0.70, 0.16, 0.14), Finish.LEATHER)
		s.hoop(72, -4, 27, 5, 1.6, Color(0.70, 0.16, 0.14), Finish.LEATHER)
		s.rod(-14, -40, 14, -40, 12, 4, Color(0.92, 0.89, 0.78), Finish.SHELL)
		for x: float in [-15.0, 15.0]:
			for y: float in [-42.6, -37.4]:
				s.ball(x, y, 12, Vector3(3.4, 3.2, 3.2), Color(0.92, 0.89, 0.78), Finish.SHELL))
	if node == "wahr":
		p.words(Language.t("GRRR"), 0, -58 - p.sway(14.0), 16, Color(1.0, 0.85, 0.5), 70)
	if node == "dritte":
		var t: float = fmod(p.time * 0.5, 1.0)
		p.piece("stoeckchen", func(s: StageModel) -> void:
			s.rod(-14, 2, 13, -2, 0, 2.6, WOOD, Finish.WOOD)
			s.rod(2, 0, 7, -8, 0, 1.6, WOOD, Finish.WOOD), -50 + t * 110, -40 - sin(t * PI) * 90, Vector3(18, 12, 8), 1.0, t * 12.0)


# --- Missing pieces -----------------------------------------------------------

static func _ear(p: ScenePainter, node: String) -> void:
	p.room(Color(0.50, 0.46, 0.38), -34, Color(0.32, 0.30, 0.28), Finish.PLASTER, Finish.TILES)
	var shiver: float = p.sway(9.0) * 0.03
	p.piece("ohr", func(s: StageModel) -> void:
		s.ball(0, -4, 0, Vector3(25, 34, 7), SKIN, Finish.SKIN)
		s.melt(5.0)
		s.ball(-5, 26, 1, Vector3(13, 14, 6), SKIN, Finish.SKIN)
		for i: int in 9: # The rim
			var a: float = -2.4 + i * 0.42
			var b: float = a + 0.42
			s.rod(cos(a) * 23, -6 + sin(a) * 31, cos(b) * 23, -6 + sin(b) * 31, 6, 7.0, SKIN.lightened(0.05), Finish.SKIN)
		s.carve(2.0)
		s.ball(-4, -2, 11, Vector3(10, 16, 8), SKIN.darkened(0.25), Finish.SKIN)
		s.fresh()
		s.rod(-1, -20, 9, 4, 5, 5, SKIN.darkened(0.03), Finish.SKIN, 4)
		s.ball(-13, 6, 6, Vector3(5, 7, 4), SKIN, Finish.SKIN)
		s.ball(-6, 0, 2.4, Vector3(5, 7, 2), INK, Finish.SKIN)
		s.ball(-6, 34, 8, Vector3(3, 3, 2), FigureModel.BRASS, Finish.METAL)
		for i: int in 5:
			s.rod(-6 + i, -2, -10 + i * 3, -9 - i % 2 * 3, 6, 0.6, Color(0.42, 0.36, 0.30), Finish.HAIR), 0, -100, Vector3(38, 50, 50), 1.25, shiver, 0.25)
	for i: int in 3:
		var t: float = fmod(p.time * 0.5 + i / 3.0, 1.0)
		p.ring(-60, -100, 6 + t * 34, Color(0.95, 0.90, 0.75, 0.5 * (1.0 - t)), 1.6)
	if node == "lauschen":
		p.head(RAPP, 58, -76, 2.4, -1.2, 0.0, {"eyes": "wide"})
	p.words(Language.t("„… im Keller, sag ich doch …“"), -34, -36, 7, Color(0.95, 0.92, 0.80, 0.8), 110, false)


static func _finger(p: ScenePainter, node: String) -> void:
	p.room(Color(0.36, 0.44, 0.38), -84, Color(0.42, 0.34, 0.26), Finish.PLASTER, Finish.BOARDS)
	p.stage("tafel", func(s: StageModel) -> void:
		s.box(-84, -192, 168, 92, 0, 5, WOOD, Finish.WOOD, 1.4)
		s.box(-79, -187, 158, 82, 1, 5, Color(0.12, 0.22, 0.17), Finish.PLASTER, 0.6)
		s.box(-60, -102, 60, 4, 8, 9, WOOD.darkened(0.1), Finish.WOOD, 1.0)
		s.rod(-44, -104, -34, -104, 6, 2.0, Color(0.94, 0.94, 0.90), Finish.PLASTER))
	p.words(Language.t("ICH HATTE RECHT"), 0, -150, 15, Color(0.92, 0.94, 0.88, 0.9), 150)
	for i: int in 3:
		p.line(-58, -134 + i * 9, 20 + i * 14, -134 + i * 9, Color(0.92, 0.94, 0.88, 0.35), 1.4)
	var bend: float = 0.5 + 0.5 * p.sway(2.0) if node == "beichte" else 0.0
	p.piece("finger|%.1f" % snappedf(bend, 0.25), func(s: StageModel) -> void:
		var lift: float = snappedf(bend, 0.25) * 22
		s.rod(-56, 4, -20, -2, 0, 18, SKIN, Finish.SKIN, 17)
		s.melt(3.0)
		s.rod(-20, -2, 14, -4, 2, 17, SKIN, Finish.SKIN, 15)
		s.rod(14, -4, 42, -6 - lift, 4, 14, SKIN.lightened(0.03), Finish.SKIN, 11)
		s.fresh()
		s.ball(-57, 4, 0, Vector3(3, 9.6, 9.6), BLOOD, Finish.WET)
		s.ball(-59, 4, 0, Vector3(3, 4, 4), Color(0.93, 0.90, 0.80), Finish.SHELL)
		s.ball(41, -9 - lift, 14.5, Vector3(8, 6, 3.4), Color(0.98, 0.88, 0.82), Finish.SHELL)
		for x: float in [-20.0, 13.0]:
			for i: int in 3:
				s.rod(x - 3 + i * 3, -8, x - 2 + i * 3, 3, 18.5, 1.0, SKIN.darkened(0.3), Finish.SKIN)
		s.box(-46, -8, 9, 23, 11, 22, Color(0.86, 0.80, 0.30), Finish.METAL, 3.0), 4, -36, Vector3(66, 40, 20), 1.15, 0.05 * p.sway(1.4) - 0.12)
	if node == "ducken":
		p.stage("kachel", func(s: StageModel) -> void:
			s.box(52, -78, 30, 30, 8, 5, INK, Finish.TILES, 0.6)
			s.ball(67, -56, 14, Vector3(12, 9, 6), Color(0.60, 0.50, 0.32), Finish.CLOTH)
			for i: int in 3:
				s.rod(60 + i * 6, -62, 61 + i * 6, -70, 16, 3, Color(0.75, 0.18, 0.14), Finish.SHELL))


static func _teeth(p: ScenePainter, node: String) -> void:
	p.town(-60)
	p.stage("reifen", func(s: StageModel) -> void:
		s.hoop(48, -30, 0, 30, 5, FigureModel.RUBBER, Finish.LEATHER)
		for i: int in 8:
			var a: float = TAU * i / 8.0
			s.rod(48, -30, 48 + cos(a) * 28, -30 + sin(a) * 28, 0, 0.7, STEEL))
	var gape: float = snappedf(0.5 + 0.5 * p.sway(1.3 if node == "fuettern" else 7.0), 0.25)
	p.piece("gebiss|%.2f" % gape, func(s: StageModel) -> void:
		for jaw: float in [-1.0, 1.0]:
			var y: float = jaw * (5.0 + gape * 13.0)
			for i: int in 9:
				var a: float = PI * i / 8.0
				var x: float = cos(a) * 34
				var z: float = sin(a) * 26
				if i < 8:
					var b: float = PI * (i + 1) / 8.0
					s.rod(x, y + jaw * 8, cos(b) * 34, y + jaw * 8, z, 11, Color(0.82, 0.36, 0.38), Finish.WET, 11, sin(b) * 26)
				s.box(x - 4.5, y - 7 - jaw * 4, 9, 14, z + 6, 8, Color(0.94, 0.91, 0.80) if i != 5 else FigureModel.BRASS, Finish.SHELL, 2.0), -22, -46, Vector3(50, 44, 40), 1.1, 0.05 * p.sway(7.0), 0.35)
	if node == "greifen":
		p.thing("hand", -20, -44, 1.7, 0.3, 0.2, SKIN)
		p.oval(-14, -20 + fmod(p.time * 20, 16), 2, 3, BLOOD)
	else:
		p.words(Language.t("Was gucksch?"), -20, -118, 13, PAPER, 100)


static func _heart(p: ScenePainter, node: String) -> void:
	p.room(Color(0.44, 0.24, 0.30), -90, Color(0.36, 0.24, 0.18), Finish.PLASTER, Finish.WOOD)
	p.stage("pralinen|%s" % (node == "praline"), func(s: StageModel) -> void:
		s.box(-82, -178, 164, 82, -6, 6, Color(0.76, 0.18, 0.26), Finish.SHELL, 6.0)
		s.rod(-82, -137, 82, -137, 2, 3.0, Color(0.95, 0.80, 0.40), Finish.CLOTH)
		s.slab(0, -44, 0, Vector3(86, 46, 6), Color(0.68, 0.14, 0.22), Finish.SHELL, 5.0)
		s.slab(0, -44, 4, Vector3(80, 40, 5), Color(0.94, 0.88, 0.76), Finish.PLASTER, 2.0)
		for i: int in 15:
			var x: float = -64.0 + i % 5 * 32
			var y: float = -70.0 + i / 5 * 26
			if i == 7 or i == 6 and node == "praline":
				continue
			s.ball(x, y, 9, Vector3(13, 11, 2.4), Color(0.80, 0.66, 0.36), Finish.SHELL)
			var brown: Color = [Color(0.28, 0.16, 0.10), Color(0.44, 0.26, 0.15), Color(0.88, 0.80, 0.66)][i % 3]
			if i % 2 == 0:
				s.ball(x, y, 14, Vector3(9.4, 8.6, 6), brown, Finish.WET)
			else:
				s.slab(x, y, 14, Vector3(8.6, 7.6, 5), brown, Finish.WET, 2.4)
			s.rod(x - 5, y - 2, x + 5, y + 2, 19, 1.0, brown.lightened(0.35), Finish.SHELL))
	var beat: float = 1.0 + 0.09 * maxf(0.0, p.sway(5.0)) + 0.05 * maxf(0.0, p.sway(5.0, 1.4))
	p.piece("herz|%s" % (node == "kleben"), func(s: StageModel) -> void:
		var red: Color = Color(0.70, 0.12, 0.14)
		s.ball(-9, -4, 0, Vector3(14, 14, 11), red, Finish.WET)
		s.melt(6.0)
		s.ball(9, -5, 0, Vector3(13, 13, 11), red, Finish.WET)
		s.rod(0, 0, 3, 20, 0, 21, red, Finish.WET, 6)
		s.fresh()
		s.rod(-5, -14, -9, -29, 0, 8, Color(0.62, 0.20, 0.24), Finish.WET, 7)
		s.rod(5, -15, 11, -27, 0, 7, Color(0.28, 0.32, 0.56), Finish.WET, 6)
		s.stain()
		var crack: Array[Vector2] = [Vector2(0, -16), Vector2(-4, -8), Vector2(3, -1), Vector2(-3, 7), Vector2(2, 18)]
		for i: int in 4:
			s.rod(crack[i].x, crack[i].y, crack[i + 1].x, crack[i + 1].y, 11, 2.0, INK, Finish.WET)
		s.fresh()
		if node == "kleben":
			for turn: float in [-0.7, 0.7]:
				s.slab(0, 0, 13, Vector3(16, 4, 1), Color(0.90, 0.74, 0.58), Finish.CLOTH, 1.0, Vector3(0, 0, turn)), 0, -46, Vector3(32, 40, 32), 1.25 * beat)
	p.glow(0, -46, 48, Color(1.0, 0.3, 0.3, 0.16 + 0.12 * maxf(0.0, p.sway(5.0))))


static func _bucket(p: ScenePainter, node: String) -> void:
	p.town(-46)
	p.shadow(0, -8, 44, 8)
	if node != "deckel":
		p.head(RAPP.merged({"hair": "#3a2a1c", "beard": "moustache", "skin": "#d0a488"}, true), 0, -92, 3.6, 0.25 * p.sway(0.8), 0.0, {"mouth": 0.5 + 0.5 * p.sway(5.0)})
	p.stage("eimer|%s" % (node == "deckel"), func(s: StageModel) -> void:
		for i: int in 10:
			s.drum(0, -68 + i * 6.4, 0, 45.0 - i * 1.3, 6.8, STEEL.darkened(0.04 * (i % 2)), Finish.METAL, 0.8)
		s.drum(0, -71, 0, 47, 3, STEEL.lightened(0.18), Finish.METAL, 1.4)
		for side: float in [-1.0, 1.0]:
			s.ball(45 * side, -58, 6, Vector3(4, 5, 5), STEEL.lightened(0.1), Finish.METAL)
			s.rod(45 * side, -58, 38 * side, -26, 22, 2.4, STEEL.lightened(0.05), Finish.METAL, 2.4, 40)
		s.rod(-38, -26, 38, -26, 40, 2.4, STEEL.lightened(0.05), Finish.METAL, 2.4, 40)
		if node == "deckel":
			s.drum(0, -76, 0, 49, 7, STEEL.lightened(0.05), Finish.METAL, 1.6)
			s.ball(0, -86, 0, Vector3(7, 4, 5), WOOD, Finish.WOOD))
	p.words(Language.t("MÜLL"), 0, -44, 14, INK, 50)
	if node == "deckel":
		p.words(Language.t("Au."), 40, -106 - 3 * p.sway(3.0), 14, PAPER, 40)
