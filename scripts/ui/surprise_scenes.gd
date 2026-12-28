class_name SurpriseScenes
extends RefCounted

## What turns up in cupboards and pockets without being expected, see data/finds.json.
## The part of the conversation says which of the pictures it is.

const ID: String = "fund"
const ARTS: Array[String] = ["auge", "zahn", "zettel", "telefon", "faden", "dietriche", "bauch", "maus", "mann", "hand", "katze", "flinte", "schirm", "mantel", "boden", "spiegel", "gebiss", "urne", "zettel2", "puppe", "konfetti", "gurt", "wecker", "liste", "geld", "arm", "karte", "schatz"]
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
	p.fade(-200, 2, Color(0.16, 0.15, 0.16), Color(0.34, 0.30, 0.26))
	for row: int in 6:
		for i: int in 6:
			p.frame(-104 + i * 38 + (row % 2) * 18, -200 + row * 24, 37, 23, Color(0.10, 0.09, 0.10, 0.7), 1.2)
	p.rect(-92, -46, 184, 48, Color(0.24, 0.21, 0.19))
	p.shadow(0, -10, 66, 9)
	if art in ["zahn", "auge"]:
		_big_skull(art, p)
		return
	p.bones("lap", DEAD, -6, -12, 3.0, -0.3)
	match art:
		"zettel":
			p.place(Vector2(6, -76), 0.12 + 0.03 * p.sway(1.2))
			p.rect(-24, -18, 48, 38, LINEN)
			for i: int in 5:
				p.line(-19, -11 + i * 6, 19 - (i % 2) * 9, -11 + i * 6, INK, 1.4)
			p.oval(0, -17, 3, 3, RED)
			p.place()
		"telefon":
			var ring: float = signf(p.sway(26.0)) * 1.6 if fmod(p.time, 3.0) < 1.6 else 0.0
			p.glow(12, -66, 46, Color(0.5, 0.8, 1.0, 0.22 + absf(ring) * 0.08))
			p.place(Vector2(12 + ring, -66), 0.15)
			p.rect(-15, -28, 30, 56, INK)
			p.rect(-12, -22, 24, 42, Color(0.62, 0.84, 0.95))
			p.words(Language.t("Mama"), 0, -4, 10, INK, 26)
			p.oval(-5, 10, 4, 4, RED)
			p.oval(6, 10, 4, 4, Color(0.25, 0.65, 0.30))
			p.place()
		"faden":
			var tight: float = p.sway(9.0) * 0.8
			p.path([-22, -92 + tight, 8, -72, 40, -58 + tight], Color(0.95, 0.90, 0.75), 1.5)
			p.oval(52, -40, 15, 19, Color(0.27, 0.34, 0.20))
			for i: int in 3:
				p.line(38, -48 + i * 8, 66, -48 + i * 8, Color(0.16, 0.21, 0.12), 1.6)
			p.rect(46, -66, 11, 9, ScenePainter.STEEL)
			p.ring(40, -61, 6, GOLD, 2.2)
		"dietriche":
			for i: int in 9:
				p.place(Vector2(-52 + i * 13, -58 - 24 * absf(sin(i * 1.7))), -1.1 + i * 0.27)
				p.line(0, 0, 0, -26, ScenePainter.STEEL.lightened(0.3), 2.4)
				p.line(0, -26, 5, -30, ScenePainter.STEEL.lightened(0.3), 2.4)
				p.ring(0, 4, 4, Color(0.55, 0.36, 0.19), 2.4)
			p.place()
		"bauch":
			for i: int in 7:
				var hop: float = maxf(0.0, p.sway(5.0, i * 0.8)) * 5.0
				_coin(p, -20 + (i * 13) % 34, -40 - i * 3 - hop, 6)
		"maus":
			p.oval(2, -46, 24, 12, Color(0.84, 0.80, 0.70))
			for i: int in 6:
				p.oval(-12 + i * 6, -45 + (i % 2) * 4, 4, 3, Color(0.85, 0.62, 0.58))
			_mouse(p, 4, -56, 1.6)


static func _big_skull(art: String, p: ScenePainter) -> void:
	p.oval(0, -20, 78, 40, Color(0.22, 0.24, 0.30))
	p.skull({"hat": "#4a3a28", "hatkind": "brim"}, 0, -40, 6.0, 0.0)
	if art == "zahn":
		var glint: float = maxf(0.0, p.sway(2.0))
		p.rect(3, -56, 5, 8, GOLD)
		p.glow(6, -52, 16 + 12 * glint, Color(1.0, 0.85, 0.35, 0.35 + 0.3 * glint))
		p.line(6, -52 - 16 * glint, 6, -52 + 16 * glint, Color(1, 1, 0.85, glint), 1.6)
		p.line(6 - 16 * glint, -52, 6 + 16 * glint, -52, Color(1, 1, 0.85, glint), 1.6)
	else:
		var open: float = 1.0 if fmod(p.time, 4.0) < 3.4 else 0.1
		p.oval(10, -70, 9, 8 * open, Color(0.95, 0.93, 0.88))
		p.oval(10 + 3 * p.sway(0.8), -70, 4.4, 4.4 * open, Color(0.25, 0.45, 0.60))
		p.oval(10 + 3 * p.sway(0.8), -70, 2, 2 * open, INK)


# --- Cupboards ----------------------------------------------------------------

static func _cupboard(art: String, p: ScenePainter) -> void:
	p.room(Color(0.36, 0.38, 0.36), -30, Color(0.24, 0.21, 0.18))
	p.shadow(0, -12, 72, 8)
	p.rect(-50, -188, 100, 176, Color(0.28, 0.33, 0.36))
	p.rect(-43, -181, 86, 162, Color(0.05, 0.05, 0.06))
	for side: float in [-1.0, 1.0]:
		p.shape([side * 50, -188, side * 86, -198, side * 86, -2, side * 50, -12], Color(0.36, 0.42, 0.45) if side < 0.0 else Color(0.31, 0.37, 0.40))
		for i: int in 3:
			p.line(side * 60, -170 + i * 6, side * 76, -173 + i * 6, INK, 1.6)
	match art:
		"mann":
			p.person(SUIT, 0, -20 + 0.6 * p.sway(1.6), 2.5, 0.05, 0.0)
			p.words(Language.t("Pst"), 30, -160, 13, LINEN, 40)
		"flinte":
			p.rect(-43, -78, 86, 5, Color(0.40, 0.45, 0.47))
			for i: int in 5:
				p.rect(-32, -84 - i * 6, 64, 5, LINEN.darkened(0.06 * (i % 2)))
			p.place(Vector2(0, -122), -0.42)
			p.rect(-46, -5, 66, 5, ScenePainter.STEEL.darkened(0.2))
			p.rect(-46, 1, 66, 5, ScenePainter.STEEL.darkened(0.35))
			p.shape([20, -6, 52, 2, 54, 18, 38, 14, 20, 8], Color(0.46, 0.27, 0.13))
			p.ring(20, 11, 6, ScenePainter.STEEL, 2.0)
			p.place(Vector2(16, -112), 0.1 * p.sway(1.5))
			p.line(0, 0, 0, 16, LINEN, 1.2)
			p.rect(-18, 16, 36, 15, LINEN)
			p.words(Language.t("Für Besuch"), 0, 26, 6, INK, 36)
			p.place()
		"schirm":
			p.rect(-40, -174, 80, 4, ScenePainter.STEEL)
			p.place(Vector2(-6, -168), 0.05 * p.sway(1.1))
			p.path([0, 0, 0, 12, 7, 18, 12, 10], Color(0.55, 0.36, 0.19), 4.0)
			p.shape([0, 16, 13, 26, 5, 118, 0, 128, -5, 118, -13, 26], Color(0.13, 0.12, 0.15))
			p.line(0, 22, 0, 118, Color(0.25, 0.24, 0.29), 1.5)
			p.line(0, 126, 0, 146, ScenePainter.STEEL.lightened(0.4), 2.6)
			p.place()
			for i: int in 9:
				p.ring(24, -52, 4.0 + i * 1.4, GOLD.darkened(0.1 * (i % 2)), 1.4)
		"mantel":
			p.rect(-40, -174, 80, 4, ScenePainter.STEEL)
			p.place(Vector2(0, -170), 0.03 * p.sway(1.0))
			p.shape([-10, 6, 10, 6, 32, 26, 38, 84, 26, 86, 24, 128, -24, 128, -26, 86, -38, 84, -32, 26], Color(0.93, 0.92, 0.88))
			p.shape([-10, 6, 0, 62, 10, 6, 4, 6, 0, 30, -4, 6], Color(0.80, 0.78, 0.73))
			p.rect(-25, 62, 50, 7, Color(0.82, 0.80, 0.75))
			p.words("RIP", 14, 46, 9, GOLD.darkened(0.2), 24)
			p.place()
		"spiegel":
			p.rect(-36, -176, 72, 150, GOLD.darkened(0.35))
			p.rect(-31, -171, 62, 140, Color(0.34, 0.42, 0.46))
			p.person({"kind": "person", "coat": "#5a5248", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "wear": "coat"}, 0, -32, 2.1, 0.0, 0.0, {}, "pistol")
			p.shape([-31, -171, -8, -171, -31, -120], Color(1, 1, 1, 0.16))
			p.path([10, -171, 4, -140, 16, -122, 8, -96], Color(0.85, 0.92, 0.95, 0.7), 1.2)


# --- Chests, drawers, letter boxes --------------------------------------------

static func _box(art: String, p: ScenePainter) -> void:
	p.fade(-200, -44, Color(0.17, 0.16, 0.19), Color(0.33, 0.29, 0.27))
	p.rect(-92, -44, 184, 46, Color(0.24, 0.20, 0.17))
	p.shadow(0, -8, 76, 9)
	var wood: Color = Color(0.45, 0.30, 0.17)
	p.shape([-66, -72, 66, -72, 74, -134, -74, -134], wood.darkened(0.35))
	p.shape([-60, -76, 60, -76, 67, -128, -67, -128], wood.darkened(0.55))
	p.rect(-66, -74, 132, 12, Color(0.06, 0.05, 0.05))
	if art == "schatz":
		p.glow(0, -78, 78, Color(1.0, 0.82, 0.35, 0.28 + 0.06 * p.sway(2.0)))
	_inside(art, p)
	p.rect(-68, -64, 136, 56, wood)
	for i: int in 3:
		p.line(-68, -46 + i * 14, 68, -46 + i * 14, wood.darkened(0.3), 1.6)
	for x: float in [-60.0, 50.0]:
		p.rect(x, -64, 10, 56, ScenePainter.STEEL.darkened(0.3))
	p.rect(-9, -66, 18, 18, GOLD.darkened(0.25))
	p.oval(0, -58, 2.6, 3.4, INK)
	if art == "gebiss":
		for i: int in 3:
			p.oval(-34 + i * 7, -34 + i * 11, 2.6, 4.0, RED)


static func _inside(art: String, p: ScenePainter) -> void:
	match art:
		"hand", "arm":
			var wave: float = 0.22 * p.sway(3.0)
			p.thing("hand", 0, -96, 3.4, 0.0, wave - PI / 2.0, SKIN if art == "hand" else ScenePainter.STEEL.lightened(0.2))
			if art == "arm":
				for i: int in 5:
					p.oval(-46 + i * 23, -70 - i % 2 * 5, 9, 7, Color(0.86, 0.83, 0.74).darkened(0.08 * (i % 3)))
		"katze":
			_cat(p, 0, -66)
		"boden":
			for i: int in 3:
				p.shape([-54 + i * 7, -72 - i * 17, 54 - i * 7, -72 - i * 17, 58 - i * 7, -78 - i * 17, -58 + i * 7, -78 - i * 17], Color(0.56, 0.40, 0.24).darkened(0.12 * i))
			for i: int in 6:
				_bill(p, -30 + i * 12, -84 - (i % 2) * 5, -0.3 + i * 0.13)
			p.thing("hand", 32, -108, 1.8, 0.4, 1.2, SKIN.darkened(0.2))
		"gebiss":
			var bite: float = maxf(0.0, p.sway(7.0)) * 15.0
			p.place(Vector2(-6, -88), -0.12)
			for jaw: int in 2:
				var y: float = -9.0 - bite if jaw == 0 else 9.0
				p.shape([-32, y - 8, 32, y - 8, 34, y + 6, -34, y + 6], Color(0.82, 0.38, 0.40))
				for i: int in 8:
					p.rect(-30 + i * 7.6, y + 4 if jaw == 0 else y - 13, 6.6, 10, GOLD if i in [2, 5] and jaw == 0 else Color(0.95, 0.93, 0.85))
			p.place()
		"urne":
			p.shape([-20, -64, -30, -92, -22, -118, -12, -124, 12, -124, 22, -118, 30, -92, 20, -64], Color(0.30, 0.42, 0.48))
			p.rect(-15, -132, 30, 8, GOLD.darkened(0.15))
			p.oval(0, -135, 6, 4, GOLD)
			p.rect(-21, -104, 42, 22, LINEN)
			p.words("Theo", 0, -90, 11, INK, 40)
			for i: int in 3:
				p.path([-8 + i * 8, -140, -11 + i * 8 + 3 * p.sway(2.0, i), -152, -6 + i * 8, -166], Color(0.9, 0.88, 0.84, 0.4), 2.2)
		"puppe":
			p.place(Vector2(0, -68), 0.05 * p.sway(1.3))
			p.shape([-15, 0, 15, 0, 18, -34, -18, -34], Color(0.35, 0.32, 0.29))
			for side: float in [-1.0, 1.0]:
				p.line(side * 16, -30, side * 34, -16, Color(0.78, 0.66, 0.48), 8.0)
				p.line(side * 7, 2, side * 11, 18, Color(0.24, 0.24, 0.30), 9.0)
			p.oval(0, -50, 18, 18, Color(0.82, 0.70, 0.52))
			for i: int in 7:
				p.line(-14 + i * 4.6, -64, -17 + i * 5.6, -74, Color(0.30, 0.20, 0.12), 3.0)
			for side: float in [-1.0, 1.0]:
				p.line(side * 7 - 3, -55, side * 7 + 3, -49, INK, 2.0)
				p.line(side * 7 + 3, -55, side * 7 - 3, -49, INK, 2.0)
			p.path([-8, -41, 0, -38, 8, -41], RED, 1.8)
			p.line(12, -4, 38, -34, ScenePainter.STEEL.lightened(0.5), 1.8)
			p.oval(39, -35, 4, 4, RED)
			p.place()
		"konfetti":
			var bob: float = 8.0 * p.sway(4.0)
			for i: int in 7:
				p.line(-9, -66 - i * (7.0 + bob * 0.1), 9, -70 - i * (7.0 + bob * 0.1), ScenePainter.STEEL, 2.4)
			var top: float = -122.0 - bob * 0.7
			p.oval(0, top, 18, 19, Color(0.92, 0.72, 0.56))
			p.shape([-19, top - 9, -30, top - 34, -2, top - 18, 2, top - 40, 8, top - 18, 32, top - 32, 19, top - 9], RED)
			for tip: Vector2 in [Vector2(-30, -34), Vector2(2, -40), Vector2(32, -32)]:
				p.oval(tip.x, top + tip.y, 4, 4, GOLD)
			for side: float in [-1.0, 1.0]:
				p.oval(side * 6.5, top - 3, 2.6, 3.6, INK)
			p.path([-9, top + 6, 0, top + 12, 9, top + 6], RED, 2.6)
			for i: int in 26:
				var fall: float = fmod(p.time * (14.0 + i % 5 * 5.0) + i * 37.0, 150.0)
				p.place(Vector2(-86 + (i * 47) % 172, -198 + fall), p.time * 2.0 + i)
				p.rect(-2.5, -1.5, 5, 3, [RED, GOLD, Color(0.3, 0.6, 0.8), Color(0.4, 0.7, 0.35)][i % 4])
			p.place()
		"gurt":
			for i: int in 15:
				p.rect(-58 + i * 8, -92 + 6 * sin(i * 0.8), 6, 22, GOLD.darkened(0.12 * (i % 2)))
				p.shape([-58 + i * 8, -92 + 6 * sin(i * 0.8), -55 + i * 8, -101 + 6 * sin(i * 0.8), -52 + i * 8, -92 + 6 * sin(i * 0.8)], Color(0.72, 0.42, 0.24))
			p.path([-60, -82, -20, -74, 20, -86, 62, -80], Color(0.36, 0.30, 0.16), 4.0)
			for i: int in 5:
				p.rect(-50 + i * 21, -128, 14, 26, RED.darkened(0.1 * (i % 2)))
				p.rect(-50 + i * 21, -106, 14, 6, GOLD)
		"wecker":
			var shake: float = p.sway(40.0) * 2.4 if fmod(p.time, 4.0) < 2.4 else 0.0
			p.place(Vector2(shake, -96), shake * 0.02)
			for side: float in [-1.0, 1.0]:
				p.oval(side * 19, -31, 13, 10, GOLD)
				p.line(side * 16, 24, side * 24, 34, ScenePainter.STEEL, 5.0)
				if shake != 0.0:
					for i: int in 3:
						p.path([side * (36 + i * 9), -40 - i * 5, side * (41 + i * 9), -28, side * (36 + i * 9), -16 + i * 5], Color(1, 0.9, 0.6, 0.6 - i * 0.15), 2.0)
			p.oval(0, 0, 33, 33, RED.darkened(0.1))
			p.oval(0, 0, 27, 27, LINEN)
			for i: int in 12:
				p.line(23 * cos(i * TAU / 12), 23 * sin(i * TAU / 12), 26 * cos(i * TAU / 12), 26 * sin(i * TAU / 12), INK, 1.8)
			p.line(0, 0, 0, -18, INK, 3.0)
			p.line(0, 0, 12, 7, INK, 3.0)
			p.place()
		"geld":
			for i: int in 22:
				var up: float = fmod(p.time * 60.0 + i * 31.0, 110.0)
				_coin(p, (-1.0 if i % 2 == 0 else 1.0) * up * (0.15 + (i % 7) * 0.09), -74 - up * 1.7 + up * up * 0.012, 5.5)
		"schatz":
			for i: int in 24:
				_coin(p, -52 + (i * 29) % 106, -72 - (i % 4) * 7, 8)
			for i: int in 3:
				_bill(p, -34 + i * 20, -100 - i * 3, -0.4 + i * 0.3)
			p.thing("hand", 36, -92, 2.4, -0.3, 0.35 + 0.05 * p.sway(2.0), SKIN.darkened(0.15))


# --- Papers -------------------------------------------------------------------

static func _paper(art: String, p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.24, 0.16, 0.10), Color(0.30, 0.20, 0.12))
	for i: int in 5:
		p.line(-92, -170 + i * 42, 92, -174 + i * 42, Color(0.18, 0.12, 0.08), 2.0)
	p.place(Vector2(2, -102), -0.06 if art != "karte" else 0.05)
	p.rect(-62, -78, 130, 164, Color(0, 0, 0, 0.35))
	p.shape([-66, -84, 20, -86, 64, -82, 66, 20, 62, 80, -20, 82, -64, 79], Color(0.86, 0.79, 0.62))
	match art:
		"karte":
			p.path([-56, 40, -28, 28, 4, 38, 40, 22, 60, 30], Color(0.30, 0.45, 0.58), 6.0)
			p.shape([-40, -20, -40, -50, -33, -72, -26, -50, -14, -50, -14, -20], Color(0.42, 0.36, 0.30))
			for i: int in 4:
				p.frame(6 + (i % 2) * 24, -66 + (i / 2) * 24, 18, 16, Color(0.42, 0.36, 0.30), 1.8)
			for i: int in 8:
				p.oval(-26 + i * 8, -8 + 8 * sin(i * 0.9), 2, 2, INK)
			p.line(32, -18, 50, 4, RED, 5.0)
			p.line(50, -18, 32, 4, RED, 5.0)
			p.oval(-34, 58, 13, 9, Color(0.50, 0.12, 0.10, 0.6))
		"liste":
			for i: int in 9:
				var wide: float = 58.0 + (i * 23) % 34
				p.line(-50, -66 + i * 14, -50 + wide, -66 + i * 14, INK, 3.4)
				p.line(-54, -65 + i * 14, -44 + wide, -67 + i * 14, RED, 1.6)
			p.words(Language.t("Du"), -34, 68, 13, INK, 60)
			p.shape([-10, 60, 58, 50, 60, 60, -8, 70], GOLD)
			for i: int in 8:
				p.line(-4 + i * 8, 61 - i * 1.2, -3 + i * 8, 65 - i * 1.2, INK, 1.0)
		"zettel2":
			for i: int in 6:
				p.path([-50, -58 + i * 15, -28, -62 + i * 15, -4, -57 + i * 15, 24, -61 + i * 15, 30 + (i % 3) * 8, -58 + i * 15], Color(0.14, 0.18, 0.40), 2.2)
			p.words(Language.t("NICHT links!"), 0, 56, 14, RED, 110)
			p.line(-6, 66, -46, 66, RED, 3.0)
			p.shape([-46, 58, -58, 66, -46, 74], RED)
	p.place()


# --- Small things -------------------------------------------------------------

static func _coin(p: ScenePainter, x: float, y: float, radius: float) -> void:
	p.oval(x, y, radius, radius * 0.8, GOLD.darkened(0.3))
	p.oval(x, y - 1.5, radius, radius * 0.8, GOLD)
	p.oval(x, y - 1.5, radius * 0.55, radius * 0.42, GOLD.darkened(0.15))


static func _bill(p: ScenePainter, x: float, y: float, turn: float) -> void:
	p.place(Vector2(x, y), turn)
	p.rect(-15, -8, 30, 16, Color(0.55, 0.66, 0.46))
	p.frame(-12, -5, 24, 10, Color(0.30, 0.42, 0.24), 1.2)
	p.oval(0, 0, 3.6, 3.6, Color(0.30, 0.42, 0.24))
	p.place()


static func _mouse(p: ScenePainter, x: float, y: float, s: float) -> void:
	var fur: Color = Color(0.52, 0.48, 0.46)
	p.path([x + 12 * s, y, x + 22 * s, y - 4 * s, x + 27 * s, y + 3 * s * p.sway(3.0)], Color(0.80, 0.58, 0.55), 1.8)
	p.oval(x + 4 * s, y - 3 * s, 10 * s, 7 * s, fur)
	p.oval(x - 6 * s, y - 8 * s, 6 * s, 6 * s, fur)
	for i: int in 2:
		p.oval(x - 9 * s + i * 7 * s, y - 14 * s, 3.4 * s, 3.4 * s, fur.darkened(0.15))
		p.oval(x - 9 * s + i * 7 * s, y - 14 * s, 2 * s, 2 * s, Color(0.85, 0.62, 0.58))
	p.oval(x - 8 * s, y - 9 * s, 1.1 * s, 1.1 * s, INK)
	p.oval(x - 12 * s, y - 7 * s, 1.2 * s, 1.0 * s, Color(0.85, 0.50, 0.50))


static func _cat(p: ScenePainter, x: float, y: float) -> void:
	var fur: Color = Color(0.78, 0.48, 0.20)
	var breath: float = 1.4 * p.sway(1.5)
	p.path([x + 40, y - 8, x + 58, y - 20, x + 54, y - 36 + 5 * p.sway(1.8)], fur, 8.0)
	p.oval(x + 8, y - 14 - breath * 0.5, 44, 20 + breath, fur)
	for i: int in 4:
		p.path([x + 2 + i * 11, y - 32 - breath, x + 5 + i * 11, y - 20], fur.darkened(0.3), 3.4)
	p.oval(x - 28, y - 32, 21, 18, fur)
	p.shape([x - 47, y - 38, x - 46, y - 62, x - 31, y - 48], fur)
	p.shape([x - 26, y - 49, x - 11, y - 62, x - 9, y - 38], fur)
	var open: float = 1.0 if fmod(p.time, 5.0) < 4.6 else 0.12
	for side: float in [-1.0, 1.0]:
		p.oval(x - 28 + side * 8, y - 34, 5, 5 * open, Color(0.80, 0.90, 0.35))
		p.oval(x - 28 + side * 8, y - 34, 1.5, 4.4 * open, INK)
		for i: int in 2:
			p.line(x - 28 + side * 9, y - 25 + i * 3, x - 28 + side * 29, y - 28 + i * 6, LINEN, 1.0)
	p.shape([x - 31, y - 28, x - 25, y - 28, x - 28, y - 24], Color(0.85, 0.50, 0.50))
	p.oval(x - 38, y - 4, 9, 5, fur.lightened(0.15))
	p.oval(x - 18, y - 4, 9, 5, fur.lightened(0.15))
