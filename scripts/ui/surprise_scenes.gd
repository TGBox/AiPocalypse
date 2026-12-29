class_name SurpriseScenes
extends RefCounted

## What turns up in cupboards and pockets without being expected, see data/finds.json.
## The part of the conversation says which of the pictures it is.

const ID: String = "fund"
const ARTS: Array[String] = ["auge", "zahn", "zettel", "telefon", "faden", "dietriche", "bauch", "maus", "mann", "hand", "katze", "flinte", "schirm", "mantel", "boden", "spiegel", "gebiss", "urne", "zettel2", "puppe", "konfetti", "gurt", "wecker", "liste", "geld", "arm", "karte", "schatz"]
const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const FUR: Color = Color(0.84, 0.52, 0.22)
const INK: Color = Color(0.12, 0.10, 0.10)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const RED: Color = Color(0.74, 0.16, 0.12)
const GOLD: Color = Color(0.93, 0.74, 0.24)
const SKIN: Color = Color(0.80, 0.64, 0.50)
const DEAD: Dictionary = {"coat": "#4c5560", "trousers": "#33302f", "shoes": "#2a1c12", "hat": "#4a3a28", "hatkind": "brim"}
const SUIT: Dictionary = {"kind": "person", "coat": "#35384a", "hat": "", "skin": "#e4c8ae", "hair": "#b9b2a4", "hairdo": "long", "beard": true, "glasses": true, "wear": "tie", "trousers": "#26283a"}


static func draw(art: String, p: ScenePainter) -> void:
	match art:
		"auge", "zahn", "zettel", "telefon", "faden", "dietriche", "bauch", "maus": _body(art, p)
		"mann", "flinte", "schirm", "mantel", "spiegel": _cupboard(art, p)
		"liste", "karte", "zettel2": _paper(art, p)
		_: _box(art, p)


# --- The dead -----------------------------------------------------------------

static func _body(art: String, p: ScenePainter) -> void:
	p.room(Color(0.32, 0.31, 0.33), -46, Color(0.30, 0.26, 0.23), Finish.MASONRY, Finish.TILES, false)
	p.stage("winkel", func(s: StageModel) -> void:
		s.rod(-74, -206, -74, -40, -10, 3.6, STEEL.darkened(0.2))
		for y: float in [-170.0, -90.0]:
			s.box(-81, y, 14, 7, -6, 5, STEEL.darkened(0.1), Finish.METAL, 1.4)
		for i: int in 9:
			s.slab(-80 + i * 20, -6 - i % 3 * 7, 12, Vector3(4 + i % 3, 2, 3), [Color(0.44, 0.40, 0.36), WOOD, Color(0.52, 0.30, 0.22)][i % 3], [Finish.ROCK, Finish.WOOD, Finish.ROCK][i % 3], 1.0, Vector3(0.2, i, i * 0.8))
		for i: int in 5:
			s.rod(56 + i * 7, -204, 54 + i * 7, -186 + (i * 7) % 12, -14, 1.2, Color(0.30, 0.40, 0.20), Finish.GRASS, 0.4))
	p.shadow(0, -10, 66, 9)
	if art in ["zahn", "auge"]:
		_big_skull(art, p)
		return
	p.bones("lap", DEAD, -6, -12, 3.0, -0.3)
	match art:
		"zettel":
			var turn: float = 0.12 + 0.03 * p.sway(1.2)
			p.sheet(6, -75, 48, 38, turn, LINEN)
			p.place(Vector2(6, -76), turn)
			for i: int in 5:
				p.line(-19, -9 + i * 6, 19 - (i % 2) * 9, -9 + i * 6, INK, 1.4)
			p.place()
			p.piece("nadel", func(s: StageModel) -> void:
				s.ball(0, 0, 2, Vector3(3.2, 3.2, 2.6), RED, Finish.GLASS), 8, -92, Vector3(5, 5, 5))
		"telefon":
			var ring: float = signf(p.sway(26.0)) * 1.6 if fmod(p.time, 3.0) < 1.6 else 0.0
			p.glow(12, -66, 46, Color(0.5, 0.8, 1.0, 0.32 + absf(ring) * 0.10))
			p.piece("telefon", func(s: StageModel) -> void:
				s.box(-16, -29, 32, 58, 3, 6, INK.lightened(0.05), Finish.SHELL, 3.6)
				s.box(-12.6, -23, 25.2, 44, 3.6, 4, Color(0.62, 0.84, 0.95), Finish.GLOW, 1.0)
				s.rod(-3, -26, 3, -26, 3, 0.7, STEEL)
				s.ball(9, -26, 3, Vector3(1.2, 1.2, 0.8), Color(0.2, 0.3, 0.5), Finish.GLASS)
				s.ball(-5.4, 11, 4, Vector3(4.6, 4.6, 1.6), RED, Finish.GLASS)
				s.ball(6, 11, 4, Vector3(4.6, 4.6, 1.6), Color(0.25, 0.68, 0.32), Finish.GLASS)
				for i: int in 4:
					s.rod(13 - i * 2, -20 + i * 5, 6 - i, -13 + i * 4, 4.2, 0.3, Color(0.9, 0.96, 1.0), Finish.GLASS), 12 + ring, -66, Vector3(20, 33, 33), 1.0, 0.15)
			p.place(Vector2(12 + ring, -66), 0.15)
			p.words(Language.t("Mama"), 0, -4, 10, INK, 24)
			p.place()
		"faden":
			var tight: float = p.sway(9.0) * 0.8
			p.piece("granate", func(s: StageModel) -> void:
				var shell: Color = Color(0.32, 0.40, 0.23)
				s.ball(0, 0, 0, Vector3(15, 19, 14), shell, Finish.METAL)
				s.carve(0.8)
				for i: int in 4:
					s.hoop(0, 0, 0, 1, 1, shell)
				for i: int in 4:
					s.box(-20, -13.4 + i * 8, 40, 1.4, 30, 18, shell, Finish.METAL, 0.2)
				for i: int in 3:
					s.box(-8.6 + i * 8, -22, 1.4, 44, 30, 18, shell, Finish.METAL, 0.2)
				s.fresh()
				s.box(-6, -27, 12, 10, 5, 10, STEEL, Finish.METAL, 1.6)
				s.rod(3, -26, 15, -19, 2, 1.8, STEEL.lightened(0.1))
				s.rod(15, -19, 18, -4, 4, 1.8, STEEL.lightened(0.1))
				s.hoop(-11, -22, 4, 5.4, 1.2, GOLD), 52, -40, Vector3(24, 32, 24))
			p.path([-22, -92 + tight, 8, -74, 40, -62 + tight], Color(0.95, 0.90, 0.75), 1.5)
			p.path([-22, -91 + tight, 8, -73, 40, -61 + tight], Color(0, 0, 0, 0.35), 0.8)
		"dietriche":
			for i: int in 9:
				p.piece("dietrich|%d" % (i % 3), func(s: StageModel) -> void:
					var iron: Color = STEEL.lightened(0.25)
					s.hoop(0, 4, 0, 4.4, 1.4, [Color(0.72, 0.52, 0.26), STEEL, Color(0.60, 0.36, 0.22)][i % 3])
					s.rod(0, 0, 0, -28, 0, 1.3, iron, Finish.METAL, 1.0)
					s.rod(0, -28, 5, -31 + i % 3 * 2, 0, 1.2, iron, Finish.METAL, 0.8)
					if i % 3 == 1:
						s.rod(0, -23, 4, -23, 0, 1.0, iron)
					elif i % 3 == 2:
						s.rod(5, -27, 5, -23, 0, 0.9, iron), -52 + i * 13, -58 - 24 * absf(sin(i * 1.7)), Vector3(8, 34, 11), 1.0, -1.1 + i * 0.27)
		"bauch":
			for i: int in 7:
				var hop: float = maxf(0.0, p.sway(5.0, i * 0.8)) * 5.0
				_coin(p, -20 + (i * 13) % 34, -40 - i * 3 - hop, 6)
		"maus":
			p.stage("mausenest", func(s: StageModel) -> void:
				s.ball(2, -46, 26, Vector3(25, 12, 10), Color(0.60, 0.54, 0.42), Finish.HAIR)
				for i: int in 26: # Built from his notes
					var t: float = Painter.noise(Vector2i(i, 8))
					s.slab(-19 + i * 1.7, -46 + (t - 0.5) * 16, 34 - t * 3, Vector3(5, 1.4, 0.5), LINEN.darkened(0.25 * t), Finish.CLOTH, 0.3, Vector3(0.2, 0.3 * sin(i), i * 1.7))
				for i: int in 5:
					var x: float = -10.0 + i * 6.0
					s.ball(x, -50 + (i % 2) * 4, 36, Vector3(4, 3, 3), Color(0.90, 0.66, 0.62), Finish.SKIN)
					s.ball(x - 2.6, -51 + (i % 2) * 4, 38, Vector3(2.2, 2, 2), Color(0.92, 0.68, 0.64), Finish.SKIN))
			p.piece("maus", _mouse, 4, -58, Vector3(32, 24, 10), 1.6)


static func _big_skull(art: String, p: ScenePainter) -> void:
	p.stage("schultern", func(s: StageModel) -> void:
		var coat: Color = Color("#4c5560")
		s.ball(0, -14, 0, Vector3(74, 34, 20), coat, Finish.CLOTH)
		s.slab(0, -26, 17, Vector3(12, 26, 3), Color(0.80, 0.76, 0.66), Finish.CLOTH, 2.0, Vector3(-0.4, 0, 0))
		for side: float in [-1.0, 1.0]:
			s.slab(17 * side, -24, 20, Vector3(9, 26, 2.4), coat.lightened(0.08), Finish.CLOTH, 1.6, Vector3(-0.4, 0, 0.35 * side)))
	p.skull({"hat": "#4a3a28", "hatkind": "brim"}, 0, -40, 6.0, 0.0)
	if art == "zahn":
		var glint: float = maxf(0.0, p.sway(2.0))
		p.piece("goldzahn", func(s: StageModel) -> void:
			s.box(-2.8, -4, 5.6, 8.4, 3, 5, GOLD, Finish.METAL, 1.6), 5.5, -52, Vector3(5, 7, 7))
		p.glow(6, -52, 16 + 12 * glint, Color(1.0, 0.85, 0.35, 0.35 + 0.3 * glint))
		p.line(6, -52 - 16 * glint, 6, -52 + 16 * glint, Color(1, 1, 0.85, glint), 1.6)
		p.line(6 - 16 * glint, -52, 6 + 16 * glint, -52, Color(1, 1, 0.85, glint), 1.6)
	elif fmod(p.time, 4.0) < 3.4:
		p.piece("glasauge", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(8.6, 8.2, 7), Color(0.95, 0.93, 0.88), Finish.GLASS)
			for i: int in 5: # Veins, painted by hand
				var way: Vector2 = Vector2.from_angle(i * 1.3 + 0.4)
				s.rod(way.x * 7.6, way.y * 7.2, way.x * 5, way.y * 5, 4.4, 0.3, RED, Finish.GLASS), 10, -70, Vector3(11, 11, 11))
		p.piece("iris", func(s: StageModel) -> void:
			s.ball(0, 0, 4, Vector3(4.4, 4.4, 3), Color(0.25, 0.50, 0.68), Finish.GLASS)
			s.ball(0, 0, 6, Vector3(2, 2, 1.6), INK, Finish.GLASS), 10 + 3 * p.sway(0.8), -70, Vector3(6, 6, 6))
	else:
		p.piece("lid", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(9.4, 8.6, 7), Color(0.70, 0.62, 0.50), Finish.LEATHER)
			s.rod(-8, 1, 8, 1, 6, 0.8, INK, Finish.HAIR), 10, -70, Vector3(12, 12, 12))


# --- Cupboards ----------------------------------------------------------------


# --- Cupboards ----------------------------------------------------------------

static func _cupboard(art: String, p: ScenePainter) -> void:
	p.room(Color(0.42, 0.44, 0.41), -30, Color(0.30, 0.27, 0.23), Finish.PLASTER, Finish.TILES)
	p.shadow(0, -12, 80, 8)
	p.piece("spind", StageProps.locker, 0, -6, Vector3(88, 200, 8), 1.0)
	match art:
		"mann":
			p.person(SUIT, 0, -20 + 0.6 * p.sway(1.6), 2.5, 0.05, 0.0)
			p.words(Language.t("Pst"), 30, -160, 13, LINEN, 40)
		"flinte":
			p.stage("flinte", func(s: StageModel) -> void:
				s.box(-46, -78, 92, 5, -2, 18, Color(0.46, 0.52, 0.55), Finish.METAL, 1.0)
				for i: int in 5:
					s.box(-32 + i % 2 * 2, -85 - i * 7, 64, 7, 0 - i % 2, 14, LINEN.darkened(0.06 * (i % 2)), Finish.CLOTH, 2.6))
			p.piece("doppelflinte", func(s: StageModel) -> void:
				var iron: Color = STEEL.darkened(0.15)
				for y: float in [-2.6, 2.6]:
					s.rod(-46, y, 20, y, 0, 2.5, iron)
					s.rod(-47, y, -44, y, 1.6, 1.6, INK)
				s.rod(-46, 0, 20, 0, 1.6, 0.8, iron.darkened(0.2))
				s.box(14, -6, 14, 13, 4, 7, iron.lightened(0.08), Finish.METAL, 2.0)
				s.rod(-14, 5, 10, 6, 1, 3.4, Color(0.52, 0.31, 0.16), Finish.WOOD, 3.8)
				s.rod(26, 1, 36, 6, 0, 3.6, Color(0.52, 0.31, 0.16), Finish.WOOD, 4.0)
				s.melt(2.0)
				s.slab(46, 10, 0, Vector3(11, 7.4, 3.2), Color(0.52, 0.31, 0.16), Finish.WOOD, 2.4, Vector3(0, 0, -0.25))
				s.fresh()
				s.hoop(22, 11, 0, 5.4, 1.0, STEEL)
				s.rod(22, 7, 20, 12, 0, 0.9, STEEL)
				for i: int in 2:
					s.rod(24 - i * 4, -6, 27 - i * 4, -11, 0, 1.4, STEEL, Finish.METAL, 1.0), 0, -122, Vector3(62, 24, 24), 1.0, -0.42)
			var swing: float = 0.1 * p.sway(1.5)
			p.place(Vector2(16, -112), swing)
			p.line(0, 0, 0, 16, LINEN, 1.2)
			p.sheet(0, 23, 36, 15, 0.0, LINEN)
			p.words(Language.t("Für Besuch"), 0, 26, 6, INK, 34)
			p.place()
		"schirm":
			p.piece("kleiderstange", _rail, 0, -174, Vector3(46, 6, 6))
			p.piece("schirm", func(s: StageModel) -> void:
				var cloth: Color = Color(0.19, 0.18, 0.23)
				var way: Array[Vector2] = [Vector2(0, 14), Vector2(0, 4), Vector2(3, -2), Vector2(9, -2), Vector2(12, 4)]
				for i: int in 4:
					s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 0, 2.4, Color(0.62, 0.40, 0.21), Finish.WOOD)
					s.melt(0.6)
				s.fresh()
				s.rod(0, 14, 0, 26, 0, 1.6, STEEL)
				s.rod(0, 30, 0, 116, 0, 11, cloth, Finish.CLOTH, 3.6)
				for i: int in 5: # Folds, badly wound
					s.rod(-9 + i * 4.6, 26, -3 + i * 1.6, 118, 7 - absf(i - 2.0) * 2.6, 2.6, cloth.lightened(0.05 * (i % 2)), Finish.CLOTH, 1.0)
				s.hoop(0, 74, 0, 1, 1, cloth)
				s.box(-9.4, 70, 18.8, 5, 10, 18, cloth.lightened(0.14), Finish.LEATHER, 2.0)
				s.rod(0, 116, 0, 148, 0, 1.5, STEEL.lightened(0.35), Finish.METAL, 0.4), -6, -164, Vector3(20, 10, 154), 1.0, 0.05 * p.sway(1.1))
			p.stage("spirale", func(s: StageModel) -> void:
				for i: int in 7:
					s.hoop(24, -30 - i * 2.2, 0, 4.0 + i * 1.7, 1.1, GOLD.darkened(0.08 * (i % 2))))
		"mantel":
			p.piece("kleiderstange", _rail, 0, -174, Vector3(46, 6, 6))
			p.piece("bademantel", func(s: StageModel) -> void:
				var towel: Color = Color(0.94, 0.93, 0.89)
				s.hoop(0, -3, 0, 3.4, 0.8, STEEL)
				s.rod(0, 0, 0, 8, 0, 0.8, STEEL)
				s.ball(0, 20, 0, Vector3(27, 13, 8), towel, Finish.CLOTH)
				s.melt(5.0)
				s.m.skirt(Vector3(0, -76, 0), 25, 50, 20, 0.45, towel, Finish.CLOTH)
				for side: float in [-1.0, 1.0]:
					s.rod(24 * side, 22, 33 * side, 82, 0, 7.4, towel, Finish.CLOTH, 6.6)
				s.fresh()
				for side: float in [-1.0, 1.0]:
					s.rod(33 * side, 76, 33.6 * side, 86, 0, 7.6, towel.darkened(0.08), Finish.CLOTH)
					s.rod(9 * side, 8, 1 * side, 62, 10, 4.0, towel.darkened(0.06), Finish.CLOTH, 3.4)
					for i: int in 2:
						s.rod((8 + i * 8) * side, 74, (9 + i * 9) * side, 124, 9 - i * 3, 1.8, towel, Finish.CLOTH, 2.6)
				s.box(-23, 62, 46, 8, 13, 24, towel.darkened(0.10), Finish.CLOTH, 3.0)
				s.ball(4, 66, 13, Vector3(5, 5, 4), towel.darkened(0.08), Finish.CLOTH)
				s.rod(4, 68, 8, 92, 13, 2.2, towel.darkened(0.08), Finish.CLOTH), 0, -170, Vector3(46, 10, 132), 1.0, 0.03 * p.sway(1.0))
			p.place(Vector2(0, -170), 0.03 * p.sway(1.0))
			p.words("RIP", 15, 46, 9, GOLD.darkened(0.35), 24)
			p.place()
		"spiegel":
			p.stage("spiegel", func(s: StageModel) -> void:
				s.box(-40, -180, 80, 158, 2, 5, GOLD.darkened(0.12), Finish.METAL, 3.0)
				s.box(-32, -172, 64, 142, 3, 5, Color(0.36, 0.46, 0.51), Finish.GLASS, 1.0)
				for i: int in 4:
					s.ball(-36 + i % 2 * 72, -176 + i / 2 * 150, 3, Vector3(7, 7, 4), GOLD, Finish.METAL)
				for i: int in 3:
					s.ball(-10 + i * 10, -182 - (4 if i == 1 else 0), 2, Vector3(6, 5, 3), GOLD, Finish.METAL))
			p.person({"kind": "person", "coat": "#5a5248", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "wear": "coat"}, 0, -32, 2.1, 0.0, 0.0, {}, "pistol")
			p.shape([-31, -171, -8, -171, -31, -120], Color(1, 1, 1, 0.20))
			p.shape([-2, -171, 5, -171, -31, -98, -31, -112], Color(1, 1, 1, 0.12))
			p.path([10, -171, 4, -140, 16, -122, 8, -96], Color(0.90, 0.96, 1.0, 0.8), 1.2)
			p.path([4, -140, -10, -130, -14, -112], Color(0.90, 0.96, 1.0, 0.6), 0.9)


static func _rail(s: StageModel) -> void:
	s.rod(-44, 0, 44, 0, 0, 2.2, STEEL.lightened(0.1))


# --- Chests, drawers, letter boxes --------------------------------------------


# --- Chests, drawers, letter boxes --------------------------------------------

static func _box(art: String, p: ScenePainter) -> void:
	p.room(Color(0.34, 0.31, 0.31), -44, Color(0.30, 0.25, 0.21), Finish.MASONRY, Finish.WOOD, false)
	p.shadow(0, -6, 82, 9)
	p.piece("truhe_hinten", StageProps.chest, 0, -12, Vector3(82, 112, 6))
	if art == "schatz":
		p.glow(0, -78, 90, Color(1.0, 0.82, 0.35, 0.45 + 0.08 * p.sway(2.0)))
	_inside(art, p)
	p.piece("truhe", StageProps.chest_front, 0, -8, Vector3(82, 58, 8))
	if art == "gebiss":
		for i: int in 3:
			p.piece("tropfen", func(s: StageModel) -> void:
				s.ball(0, 0, 0, Vector3(2.8, 4.4, 1.8), RED.darkened(0.15), Finish.WET), -30 + i * 6, -38 + i * 10, Vector3(5, 6, 6))


static func _inside(art: String, p: ScenePainter) -> void:
	match art:
		"hand", "arm":
			var wave: float = 0.22 * p.sway(3.0)
			p.thing("hand", 0, -92, 3.4, 0.0, wave - PI / 2.0, SKIN if art == "hand" else STEEL.lightened(0.2))
			if art == "arm":
				p.stage("lumpen", func(s: StageModel) -> void:
					for i: int in 7:
						s.ball(-54 + i * 18, -58 - i % 2 * 5, -4, Vector3(14, 10, 10), Color(0.86, 0.83, 0.74).darkened(0.12 * (i % 3)), Finish.CLOTH))
		"katze":
			var breath: float = 0.3 * p.sway(1.5)
			p.piece("katze_schwanz", func(s: StageModel) -> void:
				s.rod(0, 0, 9, -6, 0, 2.2, FUR, Finish.HAIR)
				s.melt(1.0)
				s.rod(9, -6, 8, -13, 0, 2.2, FUR.darkened(0.2), Finish.HAIR, 1.4), 40, -66, Vector3(14, 18, 4), 2.2, 0.15 * p.sway(1.8))
			p.piece("kistenkatze|%s" % (fmod(p.time, 5.0) < 4.6), StageProps.cat.bind(FUR, fmod(p.time, 5.0) < 4.6), 2, -58 - breath, Vector3(36, 30, 10), 2.4)
		"boden":
			p.stage("doppelboden", func(s: StageModel) -> void:
				for i: int in 3:
					s.slab(0, -66 - i * 15, -8 - i * 5, Vector3(58 - i * 7, 1.8, 9), Color(0.64, 0.46, 0.28).darkened(0.10 * i), Finish.WOOD, 0.8, Vector3(0.35, 0, 0)))
			for i: int in 6:
				_bill(p, -30 + i * 12, -80 - (i % 2) * 5, -0.3 + i * 0.13)
			p.thing("hand", 32, -108, 1.8, 0.4, 1.2, SKIN.darkened(0.2))
		"gebiss":
			var bite: float = maxf(0.0, p.sway(7.0)) * 15.0
			for jaw: int in 2:
				p.piece("kiefer|%d" % jaw, func(s: StageModel) -> void:
					var up: float = 1.0 if jaw == 0 else -1.0
					for i: int in 8:
						var a: float = -1.2 + i * 2.4 / 7.0
						var b: float = -1.2 + (i + 1) * 2.4 / 7.0
						s.rod(sin(a) * 36, -7 * up, sin(b) * 36, -7 * up, cos(a) * 18, 6.4, Color(0.90, 0.42, 0.44), Finish.WET, 6.4, cos(b) * 18)
						s.melt(1.0)
					s.fresh()
					for i: int in 10:
						var a: float = -1.25 + i * 2.5 / 9.0
						s.slab(sin(a) * 36, 0, cos(a) * 19 + 3, Vector3(3.7, 5.6, 2.4), GOLD if i in [2, 6] and jaw == 0 else Color(0.96, 0.94, 0.86), Finish.METAL if i in [2, 6] and jaw == 0 else Finish.SHELL, 1.6, Vector3(0, a, 0)), -6, -98 - bite if jaw == 0 else -78.0, Vector3(46, 18, 18), 1.0, -0.12)
			p.stage("feder", func(s: StageModel) -> void:
				for i: int in 2:
					s.rod(-6 + 32 * (i * 2 - 1), -98, -6 + 32 * (i * 2 - 1), -76, -4, 1.2, STEEL))
		"urne":
			p.stage("urne", func(s: StageModel) -> void:
				var glaze: Color = Color(0.32, 0.48, 0.56)
				s.ball(0, -94, 4, Vector3(29, 27, 20), glaze, Finish.GLASS)
				s.melt(5.0)
				s.drum(0, -124, 4, 14, 12, glaze, Finish.GLASS, 3.0)
				s.drum(0, -70, 4, 18, 8, glaze, Finish.GLASS, 3.0)
				s.fresh()
				s.drum(0, -128, 4, 16, 5, GOLD, Finish.METAL, 1.6)
				s.ball(0, -130, 4, Vector3(12, 6, 11), glaze.lightened(0.05), Finish.GLASS)
				s.ball(0, -138, 4, Vector3(4.6, 4.6, 4.6), GOLD, Finish.METAL)
				s.stain()
				s.fresh()
				for side: float in [-1.0, 1.0]:
					s.hoop(30 * side, -100, 4, 7, 2.0, GOLD)
				s.slab(0, -94, 24, Vector3(21, 11, 1.4), LINEN, Finish.CLOTH, 0.8))
			p.words("Theo", 0, -89, 12, INK, 40)
			for i: int in 3:
				p.glow(-10 + i * 9 + 4 * p.sway(1.4, i), -150 - i * 8, 13, Color(0.9, 0.88, 0.84, 0.35))
		"puppe":
			p.piece("stoffpuppe", _doll, 0, -66, Vector3(46, 86, 24), 1.0, 0.05 * p.sway(1.3))
		"konfetti":
			_jester(p)
		"gurt":
			p.stage("patronen", func(s: StageModel) -> void:
				for i: int in 5:
					s.rod(-43 + i * 21, -104, -43 + i * 21, -130, -6, 7, RED.darkened(0.12 * (i % 2)), Finish.SHELL)
					s.drum(-43 + i * 21, -106, -6, 8, 9, GOLD, Finish.METAL, 1.0)
				for i: int in 16:
					var y: float = -82.0 + 6 * sin(i * 0.8)
					s.rod(-60 + i * 8, y + 8, -60 + i * 8, y - 9, 6, 3.2, GOLD.darkened(0.06 * (i % 2)), Finish.METAL, 3.0)
					s.rod(-60 + i * 8, y - 9, -60 + i * 8, y - 17, 6, 2.7, Color(0.78, 0.46, 0.27), Finish.METAL, 0.5)
					s.box(-64 + i * 8, y - 3, 8.4, 7, 10, 3, Color(0.42, 0.36, 0.20), Finish.CLOTH, 1.0))
		"wecker":
			var shake: float = p.sway(40.0) * 2.4 if fmod(p.time, 4.0) < 2.4 else 0.0
			p.piece("wecker", _alarm_clock, shake, -92, Vector3(40, 52, 40), 1.0, shake * 0.02)
			if shake != 0.0:
				p.place(Vector2(shake, -92), shake * 0.02)
				for side: float in [-1.0, 1.0]:
					for i: int in 3:
						p.path([side * (38 + i * 9), -40 - i * 5, side * (43 + i * 9), -28, side * (38 + i * 9), -16 + i * 5], Color(1, 0.9, 0.6, 0.6 - i * 0.15), 2.0)
				p.place()
		"geld":
			for i: int in 22:
				var up: float = fmod(p.time * 60.0 + i * 31.0, 110.0)
				_coin(p, (-1.0 if i % 2 == 0 else 1.0) * up * (0.15 + (i % 7) * 0.09), -66 - up * 1.7 + up * up * 0.012, 5.5)
		"schatz":
			p.stage("goldhaufen", func(s: StageModel) -> void:
				s.ball(0, -54, -4, Vector3(60, 26, 12), GOLD.darkened(0.3), Finish.METAL)
				for i: int in 70:
					var t: float = Painter.noise(Vector2i(i, 1)) * 2.0 - 1.0
					var u: float = Painter.noise(Vector2i(i, 2))
					s.m.disc(Vector3(t * 58, 54 + u * 28 * sqrt(1.0 - t * t), 4 + 8 * (1.0 - u)), 7, 1.0, 0.5, GOLD.darkened(0.14 * (i % 3)), Finish.METAL, FigureModel.Join.NEW, Basis.from_euler(Vector3(0.6 + sin(i * 1.0) * 0.6, i, cos(i * 2.0) * 0.5)))
				s.ball(-30, -88, 6, Vector3(6, 6, 5), Color(0.80, 0.12, 0.18), Finish.GLASS)
				s.ball(14, -90, 6, Vector3(5, 5, 5), Color(0.16, 0.62, 0.40), Finish.GLASS)
				for i: int in 9:
					s.ball(-14 + i * 5, -76 + 5 * sin(i * 0.8), 17, Vector3(2.6, 2.6, 2.6), LINEN.lightened(0.3), Finish.GLASS))
			for i: int in 3:
				_bill(p, -34 + i * 20, -98 - i * 3, -0.4 + i * 0.3)
			p.thing("hand", 36, -92, 2.4, -0.3, 0.35 + 0.05 * p.sway(2.0), SKIN.darkened(0.15))


static func _doll(s: StageModel) -> void:
	var sack: Color = Color(0.82, 0.68, 0.48)
	s.ball(0, -16, 0, Vector3(18, 20, 12), Color(0.42, 0.39, 0.36), Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		s.rod(15 * side, -28, 34 * side, -16, 2, 5, Color(0.42, 0.39, 0.36), Finish.CLOTH, 4.4)
		s.ball(35 * side, -15, 2, Vector3(5, 5, 4.4), sack, Finish.CLOTH)
		s.rod(8 * side, 0, 12 * side, 15, 6, 6, Color(0.28, 0.28, 0.36), Finish.CLOTH)
		s.ball(12 * side, 17, 9, Vector3(6, 4, 7), INK.lightened(0.05), Finish.LEATHER)
	for i: int in 3:
		s.ball(0, -26 + i * 9, 12, Vector3(2, 2, 1.4), [RED, LINEN, RED][i], Finish.SHELL)
	s.ball(0, -52, 1, Vector3(18, 18, 14), sack, Finish.CLOTH)
	for i: int in 9:
		s.rod(-14 + i * 3.5, -66 + absf(i - 4.0) * 0.8, -17 + i * 4.3, -77 + absf(i - 4.0) * 1.4, 3, 1.4, Color(0.40, 0.26, 0.15), Finish.HAIR, 1.0)
	for side: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]:
			s.rod(7 * side - 3, -56 - 3 * k, 7 * side + 3, -56 + 3 * k, 14, 0.9, INK, Finish.HAIR)
	for i: int in 6:
		s.rod(-8 + i * 3.2, -44, -8 + i * 3.2, -40.4, 14 - absf(i - 2.5) * 0.6, 0.6, RED, Finish.HAIR)
	s.rod(-9, -42, 9, -42, 14, 0.7, RED, Finish.HAIR)
	for i: int in 4: # The seam at the neck and a patch
		s.rod(-6 + i * 4, -36, -5 + i * 4, -32, 12, 0.6, INK, Finish.HAIR)
	s.slab(-9, -12, 12, Vector3(5, 5, 0.8), Color(0.62, 0.30, 0.24), Finish.CLOTH, 0.6, Vector3(0, -0.4, 0.2))
	for at: Vector4 in [Vector4(9, -10, 34, -34), Vector4(-6, -20, -26, -48)]:
		s.rod(at.x, at.y, at.z, at.w, 12, 0.6, STEEL.lightened(0.4), Finish.METAL, 0.6, 22)
		s.ball(at.z, at.w, 22, Vector3(3.6, 3.6, 3.6), RED, Finish.GLASS)


static func _jester(p: ScenePainter) -> void:
	var bob: float = 8.0 * p.sway(4.0)
	var top: float = -122.0 - bob * 0.7
	for i: int in 8:
		p.piece("windung", func(s: StageModel) -> void:
			s.m.ring(Vector3(0, 0, 0), 9, 1.4, STEEL.lightened(0.1), Finish.METAL, FigureModel.Join.NEW, Basis(Vector3(0, 0, 1), 0.2)), 0, lerpf(-58.0, top + 16.0, i / 7.0), Vector3(13, 8, 8))
	p.piece("kasper", func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(18, 19, 15), Color(0.93, 0.73, 0.57), Finish.SKIN)
		s.ball(0, 2, 15, Vector3(4, 4, 5), RED, Finish.SHELL)
		for side: float in [-1.0, 1.0]:
			s.ball(6.6 * side, -4, 13, Vector3(3.6, 4.6, 2.4), LINEN.lightened(0.3), Finish.GLASS)
			s.ball(6.0 * side, -3.6, 15, Vector3(1.6, 2.2, 1.2), INK, Finish.GLASS)
			s.rod(3 * side, -11, 11 * side, -12, 12, 1.0, INK, Finish.HAIR)
			s.ball(11 * side, 5, 10, Vector3(4, 3, 2.4), Color(0.93, 0.42, 0.36), Finish.SKIN)
			s.rod(16 * side, -10, 31 * side, -31, 0, 8, RED if side < 0.0 else GOLD, Finish.CLOTH, 2.0)
			s.ball(32 * side, -33, 0, Vector3(4.6, 4.6, 4.6), GOLD, Finish.METAL)
		s.rod(0, -13, 2, -38, 0, 10, Color(0.26, 0.50, 0.70), Finish.CLOTH, 2.0)
		s.ball(2, -41, 0, Vector3(4.6, 4.6, 4.6), GOLD, Finish.METAL)
		for i: int in 7:
			s.ball(-18 + i * 6, -11 - (3 - absf(i - 3.0)) * 0.8, 10 - absf(i - 3.0) * 2.4, Vector3(4, 3.4, 4), LINEN, Finish.CLOTH)
		for i: int in 5:
			var a: float = 0.5 + i * (PI - 1.0) / 5.0
			var b: float = 0.5 + (i + 1) * (PI - 1.0) / 5.0
			s.rod(cos(a) * 11, 5 + sin(a) * 6, cos(b) * 11, 5 + sin(b) * 6, 13, 1.2, RED.darkened(0.2), Finish.WET)
		for i: int in 5:
			s.ball(-12 + i * 6, 19 + i % 2, 5, Vector3(5, 4, 6), LINEN if i % 2 == 0 else RED, Finish.CLOTH), 0, top, Vector3(40, 48, 26), 1.0, 0.06 * p.sway(3.0))
	for i: int in 26:
		var fall: float = fmod(p.time * (14.0 + i % 5 * 5.0) + i * 37.0, 150.0)
		p.place(Vector2(-86 + (i * 47) % 172, -198 + fall), p.time * 2.0 + i)
		p.rect(-2.5, -1.5, 5, 3, [RED, GOLD, Color(0.3, 0.6, 0.8), Color(0.4, 0.7, 0.35)][i % 4])
	p.place()


static func _alarm_clock(s: StageModel) -> void:
	var paint: Color = RED.lightened(0.03)
	for side: float in [-1.0, 1.0]:
		s.ball(19 * side, -31, 0, Vector3(13, 11, 9), GOLD, Finish.METAL, Vector3(0, 0, -0.5 * side))
		s.rod(17 * side, 24, 25 * side, 36, 0, 3, STEEL, Finish.METAL, 2.4)
	s.rod(0, -30, 0, -42, 0, 1.6, STEEL)
	s.ball(0, -43, 0, Vector3(5, 4, 4), STEEL.lightened(0.1), Finish.METAL)
	s.plate(0, 0, 4, 33, 9, paint, Finish.METAL, 3.6)
	s.hoop(0, 0, 13, 28.4, 1.8, GOLD)
	s.plate(0, 0, 11, 27, 2.4, LINEN, Finish.SHELL)
	for i: int in 12:
		var way: Vector2 = Vector2.from_angle(i * TAU / 12.0)
		s.rod(way.x * 21, way.y * 21, way.x * 24.4, way.y * 24.4, 13.6, 1.2 if i % 3 == 0 else 0.7, INK)
	s.rod(0, 0, 0, -19, 15, 1.5, INK, Finish.METAL, 0.8)
	s.rod(0, 0, 12, 7, 15, 1.7, INK, Finish.METAL, 1.0)
	s.ball(0, 0, 15, Vector3(2.6, 2.6, 2), GOLD, Finish.METAL)


# --- Papers -------------------------------------------------------------------


# --- Papers -------------------------------------------------------------------

static func _paper(art: String, p: ScenePainter) -> void:
	p.stage("dielen", func(s: StageModel) -> void:
		for i: int in 5:
			s.box(-94, -206 + i * 43, 188, 42.2, -8, 6, Color(0.42, 0.28, 0.18).lightened(0.03 * (i % 2)), Finish.WOOD, 1.4)
		for i: int in 8:
			s.ball(-86 + i % 2 * 170, -196 + i / 2 * 43, -7.6, Vector3(1.8, 1.8, 1), STEEL, Finish.METAL)
		s.drum(70, -14, 4, 12, 16, Color(0.74, 0.72, 0.62), Finish.METAL, 1.6)
		s.rod(-78, -186, -86, -120, -4, 1.8, INK, Finish.SHELL, 1.4))
	p.place(Vector2(2, -102), -0.06 if art != "karte" else 0.05)
	p.shape([-62, -80, 26, -82, 70, -78, 72, 24, 68, 85, -16, 87, -60, 84], Color(0, 0, 0, 0.35))
	p.worn([-66, -84, 20, -86, 64, -82, 66, 20, 62, 80, -20, 82, -64, 79], Color(0.90, 0.83, 0.66))
	for x: float in [-22.0, 22.0]: # Folded and opened too often
		p.line(x, -84, x - 1, 80, Color(0.60, 0.50, 0.34, 0.6), 1.4)
		p.line(x + 1.4, -84, x + 0.4, 80, Color(1.0, 0.96, 0.82, 0.6), 1.0)
	p.line(-65, -4, 65, -5, Color(0.60, 0.50, 0.34, 0.6), 1.4)
	p.line(-65, -2.8, 65, -3.8, Color(1.0, 0.96, 0.82, 0.6), 1.0)
	match art:
		"karte":
			for i: int in 3:
				p.path([-56, 40, -28, 28, 4, 38, 40, 22, 60, 30], [Color(0.26, 0.38, 0.50), Color(0.40, 0.56, 0.68), Color(0.52, 0.68, 0.78)][i], 9.0 - i * 3.4)
			p.worn([-40, -20, -40, -50, -33, -72, -26, -50, -14, -50, -14, -20], Color(0.52, 0.42, 0.32))
			p.path([-40, -20, -40, -50, -33, -72, -26, -50, -14, -50, -14, -20, -40, -20], INK, 1.2)
			for i: int in 3:
				p.line(-37 + i * 4, -46, -37 + i * 4, -24, INK, 0.7)
			for i: int in 4:
				var at: Vector2 = Vector2(6 + (i % 2) * 24, -66 + (i / 2) * 24)
				p.worn([at.x, at.y + 5, at.x + 9, at.y - 3, at.x + 18, at.y + 5, at.x + 18, at.y + 16, at.x, at.y + 16], Color(0.62, 0.44, 0.32))
				p.path([at.x, at.y + 5, at.x + 9, at.y - 3, at.x + 18, at.y + 5, at.x + 18, at.y + 16, at.x, at.y + 16, at.x, at.y + 5, at.x + 18, at.y + 5], INK, 1.0)
			for i: int in 8:
				p.oval(-26 + i * 8, -8 + 8 * sin(i * 0.9), 2, 2, INK)
			p.line(32, -18, 50, 4, RED, 5.0)
			p.line(50, -18, 32, 4, RED, 5.0)
			p.piece("kompass", func(s: StageModel) -> void:
				s.plate(0, 0, 2, 15, 3, GOLD, Finish.METAL, 1.6)
				s.plate(0, 0, 3.4, 12.4, 2.4, LINEN, Finish.SHELL)
				s.rod(0, 0, 4, -9, 6.4, 1.8, RED, Finish.SHELL, 0.3)
				s.rod(0, 0, -4, 9, 6.4, 1.8, STEEL, Finish.SHELL, 0.3)
				s.ball(0, 0, 6.6, Vector3(1.8, 1.8, 1.4), GOLD, Finish.METAL), -44, 62, Vector3(19, 19, 19))
		"liste":
			for i: int in 9:
				var wide: float = 58.0 + (i * 23) % 34
				p.line(-50, -66 + i * 14, -50 + wide, -66 + i * 14, INK, 3.4)
				p.line(-54, -65 + i * 14, -44 + wide, -67 + i * 14, RED, 1.6)
			p.words(Language.t("Du"), -34, 68, 13, INK, 60)
			p.piece("bleistift", func(s: StageModel) -> void:
				s.rod(-26, 0, 30, 0, 3, 4.4, GOLD, Finish.SHELL)
				s.rod(-26, 0, -38, 0, 3, 4.4, Color(0.86, 0.68, 0.46), Finish.WOOD, 1.2)
				s.rod(-37, 0, -41, 0, 3, 1.4, INK, Finish.SHELL, 0.4)
				s.rod(31, 0, 36, 0, 3, 4.6, STEEL)
				s.rod(37, 0, 41, 0, 3, 4.2, Color(0.88, 0.50, 0.50), Finish.LEATHER), 26, 60, Vector3(46, 8, 8), 0.9, -0.15)
		"zettel2":
			for i: int in 6:
				p.path([-50, -58 + i * 15, -28, -62 + i * 15, -4, -57 + i * 15, 24, -61 + i * 15, 30 + (i % 3) * 8, -58 + i * 15], Color(0.14, 0.18, 0.40), 2.2)
			p.words(Language.t("NICHT links!"), 0, 56, 14, RED, 110)
			p.line(-6, 66, -46, 66, RED, 3.0)
			p.shape([-46, 58, -58, 66, -46, 74], RED)
	p.place()


# --- Small things -------------------------------------------------------------


# --- Small things -------------------------------------------------------------

static func _coin(p: ScenePainter, x: float, y: float, radius: float) -> void:
	p.piece("muenze", func(s: StageModel) -> void:
		s.m.disc(Vector3.ZERO, 10, 1.6, 0.6, GOLD, Finish.METAL, FigureModel.Join.NEW, Basis(Vector3.RIGHT, 0.95))
		s.m.disc(Vector3(0, 0.8, 0.8), 7, 1.6, 0.6, GOLD.darkened(0.18), Finish.METAL, FigureModel.Join.NEW, Basis(Vector3.RIGHT, 0.95))
		s.ball(0, -1.8, 1.8, Vector3(3.4, 3, 1.4), GOLD.lightened(0.1), Finish.METAL), x, y, Vector3(12, 12, 12), radius / 10.0)


static func _bill(p: ScenePainter, x: float, y: float, turn: float) -> void:
	p.sheet(x, y, 30, 16, turn, Color(0.62, 0.74, 0.52))
	p.place(Vector2(x, y), turn)
	p.frame(-12, -5, 24, 10, Color(0.30, 0.42, 0.24), 1.2)
	p.oval(0, 0, 3.6, 3.6, Color(0.30, 0.42, 0.24))
	p.oval(0, -0.6, 1.5, 1.8, Color(0.62, 0.74, 0.52))
	p.place()


static func _mouse(s: StageModel) -> void:
	var fur: Color = Color(0.56, 0.52, 0.50)
	var pink: Color = Color(0.90, 0.64, 0.60)
	s.rod(12, 1, 20, -3, 0, 0.9, pink, Finish.SKIN)
	s.rod(20, -3, 26, 2, 0, 0.8, pink, Finish.SKIN, 0.4)
	s.ball(4, -4, 0, Vector3(10, 7.4, 7), fur, Finish.HAIR)
	s.melt(2.0)
	s.ball(-6, -8, 2, Vector3(6.4, 5.8, 5.6), fur, Finish.HAIR)
	s.ball(-11, -6.4, 3, Vector3(3.6, 3, 3), fur.lightened(0.1), Finish.HAIR)
	s.fresh()
	s.ball(-14, -6.6, 4, Vector3(1.4, 1.2, 1.2), pink, Finish.WET)
	for i: int in 2:
		s.ball(-8 + i * 7, -14, 2 - i * 2, Vector3(3.8, 3.8, 1.4), fur.darkened(0.1), Finish.HAIR)
		s.ball(-8 + i * 7, -13.8, 3 - i * 2, Vector3(2.5, 2.5, 1.2), pink, Finish.SKIN)
		s.rod(-12, -5.6, -19, -7 + i * 4, 5, 0.2, LINEN, Finish.SHELL)
		s.ball(-6 + i * 11, 2, 5, Vector3(3.2, 1.4, 2), pink, Finish.SKIN)
	s.ball(-8.4, -9.4, 6.6, Vector3(1.3, 1.4, 1.0), Color(0.03, 0.02, 0.02), Finish.GLASS)
