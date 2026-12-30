class_name HeirScenes
extends RefCounted

## Pictures for the family of the hero: the grave of the ancestor, one for every ending, and the quirks
## that are handed down. The graves show the face of whoever lies there.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const LEAF: Color = ScenePainter.LEAF
const PAPER: Color = ScenePainter.PAPER
const SOIL: Color = Color(0.27, 0.19, 0.12)
const ROCK: Color = Color(0.56, 0.54, 0.51)
const GOLD: Color = Color(0.82, 0.62, 0.22)
const RED: Color = Color(0.70, 0.14, 0.12)
const STRANGER: Dictionary = {"kind": "person", "skin": "#c99670", "hair": "#4a3826", "wear": "coat", "coat": "#6b5238", "trousers": "#3d3830"}
const HEIR: Dictionary = {"kind": "person", "skin": "#d8a982", "hair": "#4a3826", "wear": "suspenders", "coat": "#a86a2c", "trousers": "#3d3830"}
const ENDS: Array[String] = ["amt", "afa", "urlaub", "stecker", "gewalt", "beschluss", "anruf", "retoure", "flaschen", "doktor", "haelfte", "stelle"]
## Graves with a roof over them.
const INSIDE: Array[String] = ["amt", "stecker", "beschluss", "doktor"]

## The look of whoever lies in the grave, set before one is shown.
static var ancestor: Dictionary = STRANGER


static func ids() -> Array[String]:
	var out: Array[String] = []
	for end: String in ENDS:
		out.append(Ancestry.GRAVE + "_" + end)
	return out


static func has(id: String) -> bool:
	return id.begins_with(Ancestry.GRAVE + "_")


# --- The grave ----------------------------------------------------------------

static func draw(id: String, node: String, p: ScenePainter) -> void:
	var end: String = id.trim_prefix(Ancestry.GRAVE + "_")
	if INSIDE.has(end):
		p.room(Color(0.50, 0.42, 0.34), -58, Color(0.36, 0.29, 0.23), Finish.PLASTER, Finish.BOARDS if end == "stecker" else Finish.TILES)
	elif end in ["afa", "flaschen", "haelfte"]:
		p.country(-62)
	else:
		p.town(-56)
	var open: bool = node in ["graben", "offen"]
	p.stage("grab|%s" % open, _add_plot.bind(open))
	if end == "afa": # The fence is behind the stone.
		_keepsake(end, p)
	p.place(Vector2(0, -44), 0.05 if node != "danach" else 0.0)
	stone(p)
	p.place()
	if end != "afa":
		_keepsake(end, p)
	if open:
		p.person(ancestor, 58, -13, 1.55, 0.0, -PI / 2.0, {"blink": node == "graben" or fmod(p.time, 4.0) > 1.0})
		p.stage("grab_kante", func(s: StageModel) -> void:
			s.box(-70, -10, 142, 9, 44, 6, WOOD, Finish.BOARDS, 1.2)
			for i: int in 9:
				s.ball(-72 + i * 18, -2, 50, Vector3(12, 5, 6), SOIL.lightened(0.05 * (i % 3)), Finish.ROCK))
	match node:
		"graben":
			p.sheet(-42, -27, 58, 16, -0.08)
			p.words(Language.t("Hab ich mir gedacht."), -42, -25, 6, INK, 56)
		"offen":
			p.somebody("taube", 12, -26 - absf(p.sway(3.0)), 0.9, 0.5)
		"blumen":
			_dandelions(p)
			for i: int in 3:
				var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
				p.glow(-20 + i * 16, -14 - t * 34, 8 + t * 10, Color(0.75, 0.88, 0.45, 0.28 * (1.0 - t)))
		"wieder":
			p.stage("stiel", func(s: StageModel) -> void:
				s.rod(-22, -13, 6, -9, 46, 1.2, LEAF, Finish.CLOTH)
				s.rod(-6, -11, -2, -16, 46, 0.9, LEAF, Finish.CLOTH))
		"reden":
			p.sheet(0, -66, 84, 24, 0.02, Color(0.62, 0.60, 0.56))
			p.words(Language.t("Er hat Angst vor Rückfragen."), 0, -63, 7, INK, 82)


static func _add_plot(s: StageModel, open: bool) -> void:
	if open:
		s.box(-76, -38, 152, 36, 18, 20, SOIL.darkened(0.45), Finish.ROCK, 3.0)
		s.box(-70, -34, 142, 28, 20, 10, Color(0.80, 0.76, 0.70), Finish.CLOTH, 2.0) # The lining has seen better days, too.
		for i: int in 12:
			s.ball(-86 + i % 4 * 9, -8 - i / 4 * 9, 32 - i % 3 * 6, Vector3(10, 7, 8), SOIL.lightened(0.06 * (i % 3)), Finish.ROCK)
	else:
		s.ball(0, -12, 24, Vector3(62, 14, 20), SOIL, Finish.ROCK)
		s.melt(4.0)
		for i: int in 11:
			s.ball(-52 + i * 10.5, -9 - i % 3 * 5, 36, Vector3(9, 5, 7), SOIL.lightened(0.05 * (i % 3)), Finish.ROCK)
		s.fresh()
	for i: int in 9: # Border stones, no two from the same house
		s.ball(-72 + i * 18, -1, 52, Vector3(7, 4, 5), ROCK.darkened(0.12 * (i % 3)), Finish.ROCK)


## A headstone with an oval photograph. The origin is at the middle of its foot.
static func stone(p: ScenePainter) -> void:
	var coat: Color = Color(str(ancestor.get("coat", "#6b5238")))
	p.stage("grabstein|" + coat.to_html(), func(s: StageModel) -> void:
		s.box(-38, -8, 76, 10, 6, 18, ROCK.darkened(0.18), Finish.ROCK, 2.0)
		s.box(-30, -74, 60, 68, 2, 11, ROCK, Finish.ROCK, 2.4)
		s.melt(3.0)
		s.ball(0, -74, -3.5, Vector3(30, 22, 6), ROCK, Finish.ROCK)
		s.fresh()
		s.ball(0, -58, 2.6, Vector3(17, 21, 1.6), Color(0.78, 0.70, 0.54), Finish.PLASTER)
		s.ball(0, -41, 4, Vector3(12, 7, 2.4), coat, Finish.CLOTH)
		for i: int in 14: # The frame of the photograph
			var a: float = i * TAU / 14.0
			var b: float = (i + 1) * TAU / 14.0
			s.rod(sin(a) * 18, -58 + cos(a) * 22, sin(b) * 18, -58 + cos(b) * 22, 4, 1.5, GOLD, Finish.METAL)
		for i: int in 3:
			s.rod(-20 + i * 4, -26 + i * 6, 20 - i * 4, -26 + i * 6, 3, 0.9, ROCK.darkened(0.45), Finish.ROCK)
		for i: int in 7: # Moss climbs up on the side where it rains.
			s.ball(-30 + i % 2 * 3, -8 - i * 9, 4, Vector3(4 - i * 0.3, 5, 3), Color(0.32, 0.40, 0.20), Finish.GRASS)
		s.rod(22, -80, 14, -66, 3, 0.5, INK, Finish.ROCK)
		s.rod(14, -66, 19, -56, 3, 0.4, INK, Finish.ROCK))
	p.head(ancestor, 0, -46, 2.0, -0.12, 0.0, {})


static func _dandelions(p: ScenePainter) -> void:
	p.stage("loewenzahn", func(s: StageModel) -> void:
		for i: int in 7:
			var x: float = -24.0 + i * 6.4
			s.rod(-2, -10, x, -28 - i % 3 * 5, 48, 1.0, LEAF, Finish.CLOTH)
			s.ball(x, -30 - i % 3 * 5, 48, Vector3(5, 3.4, 5), Color(0.94, 0.78, 0.16), Finish.HAIR)
		s.rod(-6, -13, 2, -13, 50, 2.0, RED, Finish.CLOTH))


## What tells everybody how this life ended.
static func _keepsake(end: String, p: ScenePainter) -> void:
	match end:
		"amt": # Not allowed among the dead, so it stands next to the bathroom.
			p.stage("ahn_amt", func(s: StageModel) -> void:
				s.box(-88, -150, 40, 96, -34, 5, Color(0.40, 0.46, 0.40), Finish.WOOD, 1.0)
				s.ball(-54, -100, -28, Vector3(2.4, 2.4, 2.4), GOLD, Finish.METAL)
				s.ball(72, -40, 10, Vector3(13, 6, 12), Color(0.92, 0.91, 0.87), Finish.SHELL)
				s.rod(72, -38, 72, -26, 6, 8, Color(0.92, 0.91, 0.87), Finish.SHELL, 10)
				s.box(60, -70, 24, 30, -2, 8, Color(0.92, 0.91, 0.87), Finish.SHELL, 3.0))
			p.sheet(-68, -112, 24, 14, 0.04)
			p.words("00", -68, -108, 12, INK, 24)
		"afa":
			p.stage("ahn_afa", func(s: StageModel) -> void:
				for i: int in 7:
					s.rod(-94 + i * 31, -120, -94 + i * 31, -58, -30, 1.6, STEEL.darkened(0.4))
				s.rod(-94, -112, 94, -112, -30, 1.6, STEEL.darkened(0.4))
				s.ball(62, -34, 36, Vector3(5, 7, 4), Color(0.93, 0.90, 0.80), Finish.SHELL) # The residual value
				s.rod(59, -30, 58, -22, 36, 1.8, Color(0.93, 0.90, 0.80), Finish.SHELL, 1.0)
				s.rod(65, -30, 66, -22, 36, 1.8, Color(0.93, 0.90, 0.80), Finish.SHELL, 1.0))
			p.thing("deer", -68, -52, 1.0, 0.5)
		"urlaub":
			p.deck_chair(68, -30, 0.75, Color(0.72, 0.30, 0.24))
			p.stage("ahn_urlaub", func(s: StageModel) -> void:
				s.rod(-70, -104, -62, -30, 20, 1.4, WOOD, Finish.WOOD)
				for i: int in 6:
					var a: float = -1.35 + i * 0.54
					s.rod(-70, -106, -70 + sin(a) * 30, -94 - cos(a) * 6, 20 + i % 2 * 5, 5.0, RED if i % 2 == 0 else PAPER, Finish.CLOTH, 4.0)
				s.ball(-52, -14, 50, Vector3(6, 2.4, 4), Color(0.86, 0.46, 0.34), Finish.SHELL))
		"stecker":
			p.piece("ahn_kabel", func(s: StageModel) -> void:
				s.rod(-20, 0, 8, 2, 0, 1.8, INK, Finish.LEATHER)
				s.ball(12, 2, 0, Vector3(8, 5.4, 5), INK, Finish.SHELL)
				for y: float in [-1.0, 4.0]:
					s.rod(18, y, 26, y, 0, 1.2, STEEL), 58, -40, Vector3(32, 12, 8), 1.1, -0.2 + 0.05 * p.sway(1.3))
			p.stage("ahn_vorhang", func(s: StageModel) -> void:
				for side: float in [-1.0, 1.0]:
					for i: int in 5:
						s.rod((94 - i * 6) * side, -200, (94 - i * 5) * side, -56, 4 + i % 2 * 4, 5.4, RED.darkened(0.12 * (i % 2)), Finish.CLOTH, 6.0)
				for i: int in 9:
					s.ball(-80 + i * 20, -196, 14, Vector3(13, 14, 6), RED, Finish.CLOTH))
		"gewalt":
			p.stage("ahn_treppe", func(s: StageModel) -> void:
				for i: int in 5: # The one opponent nobody had on the list
					s.box(46 + i * 10, -36 - i * 13, 60, 13, 8 - i * 7, 22, Color(0.52, 0.50, 0.46), Finish.MASONRY, 0.8)
				s.rod(-66, -52, -66, -30, 24, 3.0, GOLD, Finish.METAL, 7.0)
				s.ball(-66, -58, 24, Vector3(11, 9, 11), GOLD, Finish.METAL)
				for side: float in [-1.0, 1.0]:
					s.hoop(-66 + 12 * side, -58, 24, 5, 1.2, GOLD))
		"beschluss":
			p.stage("ahn_schuh", func(s: StageModel) -> void:
				s.ball(70, -30, 26, Vector3(22, 9, 12), Color(0.30, 0.18, 0.11), Finish.LEATHER)
				s.melt(3.0)
				s.rod(54, -34, 54, -56, 24, 11, Color(0.30, 0.18, 0.11), Finish.LEATHER, 10)
				s.fresh()
				s.ball(54, -60, 26, Vector3(9, 7, 8), ROCK, Finish.ROCK)
				for i: int in 4:
					s.rod(60 + i * 5, -42 + i * 2, 66 + i * 5, -36 + i * 2, 38, 0.8, PAPER, Finish.CLOTH)
				for x: float in [-84.0, 88.0]:
					s.drum(x, -50, 6, 8, 5, GOLD, Finish.METAL)
					s.rod(x, -84, x, -52, 6, 2.0, GOLD, Finish.METAL)
					s.ball(x, -86, 6, Vector3(4, 4, 4), GOLD, Finish.METAL)
				s.rod(-84, -78, -36, -70, 8, 2.2, RED, Finish.CLOTH)
				s.rod(36, -70, 88, -78, 8, 2.2, RED, Finish.CLOTH))
		"anruf":
			var ring: bool = fmod(p.time, 3.0) < 1.2
			p.stage("ahn_telefon", func(s: StageModel) -> void:
				s.box(48, -132, 42, 98, -14, 14, Color(0.76, 0.62, 0.16), Finish.METAL, 3.0)
				s.box(53, -124, 32, 82, -12, 13, Color(0.20, 0.24, 0.24), Finish.GLASS, 2.0)
				s.box(58, -104, 22, 32, 0, 6, INK, Finish.SHELL, 2.0)
				for i: int in 9:
					s.ball(63 + i % 3 * 6, -88 + i / 3 * 5, 1, Vector3(1.8, 1.6, 1), PAPER, Finish.SHELL))
			p.thing("receiver", 69, -100 - (absf(p.sway(30.0)) * 2.0 if ring else 0.0), 1.0, 0.0, 0.1 * p.sway(26.0) if ring else 0.0, INK)
			if ring:
				p.words(Language.t("RING"), 64, -140, 13, Color(1.0, 0.86, 0.5), 50)
		"retoure":
			p.stage("ahn_paket", func(s: StageModel) -> void:
				s.box(44, -62, 50, 34, 24, 26, Color(0.66, 0.50, 0.32), Finish.BOARDS, 1.4)
				s.box(66, -62.4, 7, 35, 24.6, 27, Color(0.80, 0.70, 0.46), Finish.SHELL, 0.4)
				s.box(-92, -52, 34, 24, 20, 20, Color(0.60, 0.46, 0.30), Finish.BOARDS, 1.4)
				s.box(-86, -72, 24, 20, 14, 16, Color(0.70, 0.54, 0.35), Finish.BOARDS, 1.4)
				s.rod(80, -62, 84, -74, 18, 3.0, Color(0.82, 0.64, 0.50), Finish.SKIN, 2.6)) # Badly packed
			p.sheet(58, -44, 26, 13, -0.1, Color(0.92, 0.74, 0.70))
			p.words(Language.t("ZURÜCK"), 58, -42, 7, RED, 25)
		"flaschen":
			p.stage("ahn_flaschen", func(s: StageModel) -> void:
				for i: int in 13:
					var side: float = -1.0 if i % 2 == 0 else 1.0
					var x: float = (46.0 + i / 2 * 8) * side
					var color: Color = [Color(0.22, 0.46, 0.28, 0.9), Color(0.46, 0.28, 0.12), Color(0.56, 0.70, 0.72)][i % 3]
					s.rod(x, -46 + i % 4 * 5, x, -26 + i % 4 * 5, 14 + i % 4 * 8, 4.6, color, Finish.GLASS)
					s.rod(x, -58 + i % 4 * 5, x, -48 + i % 4 * 5, 14 + i % 4 * 8, 1.7, color, Finish.GLASS, 2.6))
			for i: int in 2: # The wind plays on them, badly.
				p.words("♪", -58 + i * 112, -74 - 5 * p.sway(1.6, i), 14, PAPER, 20)
		"doktor":
			p.bones("stand", {"coat": "#e4e2da", "wear": "coat"}, 68, -40, 1.7, -0.3)
			p.stage("ahn_doktor", func(s: StageModel) -> void:
				s.slab(68, -153, 12, Vector3(18, 2, 15), INK, Finish.CLOTH, 0.6, Vector3(0, 0.6, 0.08))
				s.rod(68, -150, 68, -145, 10, 9, INK, Finish.CLOTH)
				s.rod(80, -152, 84, -138, 20, 0.7, GOLD, Finish.CLOTH)
				for i: int in 4:
					s.box(-90, -58 - i * 6, 30 - i * 3, 6, 8, 20, [RED, LEAF, GOLD, INK][i], Finish.LEATHER, 0.8))
		"haelfte":
			p.stage("ahn_haelfte", func(s: StageModel) -> void: # The bill for the other half is still open.
				for i: int in 12:
					s.rod(33 + i % 2 * 3, -112 + i * 7, 36 - i % 2 * 3, -105 + i * 7, 16, 1.0, INK, Finish.CLOTH)
				s.rod(64, -92, 50, -34, 28, 2.4, WOOD, Finish.WOOD)
				for i: int in 9:
					s.rod(88 - i * 3.6, -96 + i * 6.4, 91 - i * 3.6, -93 + i * 6.4, 29, 1.2, STEEL)
				s.slab(76, -68, 28, Vector3(5, 34, 1), STEEL, Finish.METAL, 0.5, Vector3(0, 0, 0.5)))
		"stelle":
			p.stage("ahn_stelle", func(s: StageModel) -> void:
				s.box(50, -58, 44, 5, 12, 26, WOOD, Finish.WOOD, 1.0)
				for x: float in [54.0, 90.0]:
					s.rod(x, -54, x, -28, 14, 2.4, WOOD.darkened(0.2), Finish.WOOD)
				s.rod(64, -68, 64, -59, 18, 5, PAPER, Finish.SHELL)
				s.hoop(70, -64, 18, 3, 1.0, PAPER)
				s.ball(64, -68, 18, Vector3(4, 1, 4), Color(0.22, 0.13, 0.08), Finish.WET)
				s.box(74, -74, 16, 13, 10, 10, STEEL.darkened(0.3), Finish.METAL, 1.4)
				s.box(76, -72, 12, 9, 11, 10, Color(0.30, 0.80, 0.52), Finish.GLOW, 1.0))
			for i: int in 2: # Still warm
				p.glow(64, -78 - fmod(p.time * 8.0 + i * 9, 18.0), 6, Color(1, 1, 1, 0.18))


# --- Quirks that run in the family --------------------------------------------
# Space: 240 wide, 130 high, the origin at the middle of the lower edge.

static func quirk(id: String, p: ScenePainter) -> void:
	match id:
		"erb_finger": _finger(p)
		"erb_gesicht": _wanted(p)
		"erb_heilig": _halo(p)
		"erb_ohrwurm": _earworm(p)
		"erb_zweiter": _second(p)
		"erb_magen": _stomach(p)
		"erb_knie": _knee(p)


static func _wall(p: ScenePainter, color: Color, finish: Finish = Finish.PLASTER) -> void:
	p.stage("erbwand|%s|%d" % [color.to_html(), finish], func(s: StageModel) -> void:
		s.box(-124, -136, 248, 112, -40, 6, color, finish)
		s.slab(0, -12, -14, Vector3(124, 20, 2), color.darkened(0.35), Finish.BOARDS, 0.2, Vector3(-0.5, 0, 0))
		s.box(-124, -30, 248, 7, -36, 4, color.darkened(0.25), Finish.WOOD, 0.8))


static func _finger(p: ScenePainter) -> void:
	_wall(p, Color(0.42, 0.36, 0.30))
	var twitch: float = 0.12 * signf(p.sway(17.0)) if fmod(p.time, 2.0) < 0.7 else 0.0
	p.stage("erb_flinte", func(s: StageModel) -> void:
		s.rod(-112, -74, 34, -70, 6, 5.0, STEEL.darkened(0.25))
		s.rod(-112, -64, 0, -60, 6, 3.0, STEEL.darkened(0.4))
		s.box(6, -80, 50, 26, 0, 14, STEEL.darkened(0.15), Finish.METAL, 4.0)
		s.slab(88, -58, 6, Vector3(38, 13, 6), WOOD, Finish.WOOD, 4.0, Vector3(0, 0, 0.22))
		s.hoop(32, -44, 6, 12, 1.8, STEEL)
		for i: int in 9: # One notch each
			s.rod(66 + i * 5, -64 + i * 1.4, 64 + i * 5, -54 + i * 1.4, 13, 0.7, INK, Finish.WOOD))
	p.piece("erb_hand", func(s: StageModel) -> void:
		s.ball(20, 12, 0, Vector3(20, 17, 12), Color(0.80, 0.60, 0.46), Finish.SKIN)
		s.melt(3.0)
		s.rod(12, 4, -10, -4, 6, 5.4, Color(0.80, 0.60, 0.46), Finish.SKIN, 4.6)
		s.rod(-10, -4, -20, 3, 6, 4.6, Color(0.80, 0.60, 0.46), Finish.SKIN, 3.6)
		for i: int in 3:
			s.rod(10 + i, 14 + i * 7, -8 + i * 2, 14 + i * 7, 8, 4.8, Color(0.78, 0.57, 0.44), Finish.SKIN, 4.4)
		s.fresh()
		s.ball(-20, 1, 10, Vector3(3, 2.6, 1.4), Color(0.92, 0.78, 0.68), Finish.SHELL)
		for i: int in 8: # Sewn on by an amateur
			s.rod(4 - i % 2 * 2, -6 + i * 1.8, 8 - i % 2 * 2, -5 + i * 1.8, 12, 0.6, INK, Finish.CLOTH)
		s.rod(38, 18, 72, 34, 0, 13, Color(0.34, 0.42, 0.52), Finish.CLOTH, 15), 46, -46, Vector3(80, 50, 26), 1.0, twitch)
	if twitch != 0.0:
		p.glow(-114, -74, 26, Color(1.0, 0.76, 0.32, 0.7))


static func _wanted(p: ScenePainter) -> void:
	_wall(p, Color(0.44, 0.33, 0.27), Finish.MASONRY)
	var coats: Array[Color] = [Color(0.30, 0.26, 0.22), Color(0.36, 0.22, 0.30), Color(0.62, 0.40, 0.18)]
	for i: int in 3: # Three generations, one expression
		var x: float = -78.0 + i * 78
		p.sheet(x, -76, 62, 86, 0.04 * (i - 1), Color(0.86, 0.78, 0.58).darkened(0.1 * (2 - i)))
		p.words(Language.t("GESUCHT"), x, -105, 13, RED, 60)
		p.piece("erb_schultern|%d" % i, func(s: StageModel) -> void: s.ball(0, 0, 0, Vector3(17, 8, 3), coats[i], Finish.CLOTH), x, -55, Vector3(20, 11, 5))
		p.head(HEIR.merged([{"hatkind": "brim", "hat": "#2a2622", "beard": "full"}, {"hairdo": "bun", "coat": "#5a3a4a", "glasses": true}, {}][i], true), x, -59, 2.1, 0.0, 0.0, {"mouth": 0.0})
		p.words(["2118", "2148", "2178"][i], x, -39, 9, INK, 50)
	p.stage("erb_naegel", func(s: StageModel) -> void:
		for i: int in 3:
			s.ball(-78 + i * 78, -116, 8, Vector3(2.2, 2.2, 1.6), STEEL, Finish.METAL)
		s.box(96, -30, 20, 24, 10, 8, GOLD.darkened(0.2), Finish.METAL, 3.0)
		s.hoop(106, -32, 8, 8, 2.0, STEEL))


static func _halo(p: ScenePainter) -> void:
	p.fade(-130, 0, Color(0.10, 0.09, 0.16), Color(0.30, 0.22, 0.20))
	var flicker: float = 0.35 if fmod(p.time, 3.1) < 0.12 else 1.0
	p.glow(0, -104, 80, Color(1.0, 0.86, 0.45, 0.45 * flicker))
	p.person(HEIR, 0, 46, 2.6, 0.0, 0.0, {"blink": p.sway(0.7) > 0.6})
	p.piece("erb_heiligenschein", func(s: StageModel) -> void:
		for i: int in 18:
			var a: float = i * TAU / 18.0
			var b: float = (i + 1) * TAU / 18.0
			s.rod(sin(a) * 30, cos(a) * 8, sin(b) * 30, cos(b) * 8, cos(a) * 14, 2.6, Color(1.0, 0.88, 0.50), Finish.GLOW, 2.6, cos(b) * 14)
		s.rod(24, -6, 34, -14, -8, 1.0, INK, Finish.LEATHER)
		s.rod(34, -14, 52, -12, -8, 1.0, INK, Finish.LEATHER), 0, -98 + p.sway(1.6), Vector3(58, 22, 20), 1.0, 0.08)
	for i: int in 3:
		var t: float = fmod(p.time * 0.6 + i * 0.37, 1.0)
		p.oval(-26 + i * 24, -106 + t * 90, 1.6, 2.6, Color(1.0, 0.85, 0.42, 1.0 - t))
	for i: int in 4: # Moths are believers too.
		var a: float = p.time * (1.3 + i * 0.3) + i * 1.7
		var at: Vector2 = Vector2(sin(a) * (50 + i * 8), -96 + cos(a * 1.4) * 20)
		p.oval(at.x - 2.4, at.y, 3, 1.4 + absf(p.sway(18.0, i)) * 1.6, Color(0.70, 0.64, 0.52))
		p.oval(at.x + 2.4, at.y, 3, 1.4 + absf(p.sway(18.0, i)) * 1.6, Color(0.70, 0.64, 0.52))


static func _earworm(p: ScenePainter) -> void:
	_wall(p, Color(0.30, 0.36, 0.40))
	p.person(HEIR, -30, 62, 3.0, 0.5, 0.0, {"mouth": 0.2})
	p.thing("sparrow", 44, -69 + p.sway(3.0), 1.3, 2.3)
	p.stage("erb_draht", func(s: StageModel) -> void:
		s.rod(96, -66, 26, -66, -4, 1.6, WOOD, Finish.WOOD)
		s.box(94, -92, 26, 62, -10, 12, STEEL.darkened(0.3), Finish.METAL, 2.0)
		for i: int in 6:
			s.ball(100 + i % 2 * 10, -84 + i / 2 * 12, 3, Vector3(2.4, 2.4, 1.4), [RED, GOLD, Color(0.3, 0.8, 0.5)][i % 3], Finish.GLOW))
	for i: int in 3:
		var t: float = fmod(p.time * 0.45 + i / 3.0, 1.0)
		p.words("♪", 28 - t * 38, -82 - sin(t * PI) * 24, 16, Color(1.0, 0.92, 0.6, 1.0 - t * 0.6), 20)
	p.words(Language.t("Du bist tot."), 66, -112, 11, PAPER, 90)


static func _second(p: ScenePainter) -> void:
	_wall(p, Color(0.46, 0.40, 0.32))
	p.stage("erb_tuer", func(s: StageModel) -> void:
		s.box(30, -122, 62, 100, -34, 6, WOOD.darkened(0.2), Finish.WOOD, 1.6)
		s.box(36, -116, 50, 94, -30, 4, INK, Finish.METAL, 1.0)
		for i: int in 7: # Whatever is in there has teeth.
			s.rod(40 + i * 7, -116, 40 + i * 7, -98 + i % 2 * 5, -24, 3.4, Color(0.92, 0.89, 0.78), Finish.SHELL, 0.4)
			s.rod(40 + i * 7, -24, 40 + i * 7, -40 - i % 2 * 5, -24, 3.4, Color(0.92, 0.89, 0.78), Finish.SHELL, 0.4))
	var walk: float = clampf(fmod(p.time * 0.35, 1.6), 0.0, 1.0)
	if walk < 1.0:
		p.person(STRANGER, -4 + walk * 64, -8, 1.5 - walk * 0.15, -0.9, 0.0, {"walk": fmod(p.time * 6.0, TAU)})
	else:
		p.thing("hat", 60, -40 + fmod(p.time * 0.35, 1.6) * 6, 1.2, 0.2, 0.0, Color(0.30, 0.24, 0.18))
	p.person(HEIR, -66, -4, 1.7, -0.7, 0.0, {"reach": [null, Vector3(8, 34, 18)]})
	p.words(Language.t("Nach Ihnen."), -44, -116, 12, PAPER, 90)


static func _stomach(p: ScenePainter) -> void:
	_wall(p, Color(0.36, 0.40, 0.36), Finish.TILES)
	p.stage("erb_topf", func(s: StageModel) -> void:
		s.box(-60, -20, 184, 14, 10, 40, WOOD, Finish.BOARDS, 1.2)
		s.drum(24, -60, 12, 38, 42, STEEL.darkened(0.35))
		s.drum(24, -62, 12, 40, 5, STEEL)
		s.ball(24, -60, 12, Vector3(35, 9, 30), Color(0.44, 0.20, 0.10), Finish.WET)
		for side: float in [-1.0, 1.0]:
			s.hoop(24 + 40 * side, -46, 12, 7, 2.0, STEEL)
		s.rod(10, -66, 8, -84, 22, 3.0, Color(0.82, 0.64, 0.50), Finish.SKIN, 2.6)
		s.ball(8, -86, 24, Vector3(2.2, 2.6, 1.4), Color(0.92, 0.78, 0.68), Finish.SHELL)
		s.ball(40, -66, 26, Vector3(8, 6, 7), Color(0.92, 0.91, 0.86), Finish.SHELL) # It looks back.
		s.ball(41, -66, 32, Vector3(3.6, 3.4, 2.4), Color(0.26, 0.44, 0.56), Finish.WET)
		s.ball(41, -66, 34, Vector3(1.6, 1.6, 1), INK, Finish.WET)
		for i: int in 3:
			s.rod(-34 - i * 8, -24, -34 - i * 8, -30, 24, 6, PAPER.darkened(0.1 * i), Finish.SHELL, 7))
	p.person(HEIR, -88, 14, 2.0, 0.6, 0.0, {"mouth": 0.7 if p.sway(4.0) > 0.0 else 0.1})
	for i: int in 4:
		var t: float = fmod(p.time * 0.35 + i / 4.0, 1.0)
		p.glow(4 + i * 14, -74 - t * 46, 9 + t * 12, Color(0.72, 0.80, 0.42, 0.34 * (1.0 - t)))


static func _knee(p: ScenePainter) -> void:
	_wall(p, Color(0.44, 0.42, 0.48))
	p.stage("erb_schirm", func(s: StageModel) -> void:
		s.box(66, -122, 46, 46, -34, 4, STEEL.darkened(0.2), Finish.METAL, 1.0)
		s.box(70, -118, 38, 38, -32, 3, Color(0.42, 0.50, 0.62), Finish.GLASS, 1.0)
		for i: int in 5:
			s.rod(74 + i * 7, -112 + i % 2 * 8, 72 + i * 7, -96 + i % 2 * 8, -28, 0.6, Color(0.8, 0.88, 0.95), Finish.WET))
	p.stage("erb_bein", func(s: StageModel) -> void:
		s.box(-120, -40, 80, 14, 0, 40, WOOD, Finish.WOOD, 2.0)
		s.rod(-118, -56, -18, -64, 14, 17, Color(0.34, 0.30, 0.28), Finish.CLOTH, 15)
		s.melt(4.0)
		s.rod(-16, -64, -4, -64, 14, 14, Color(0.84, 0.62, 0.48), Finish.SKIN, 16)
		s.ball(0, -62, 14, Vector3(18, 18, 16), Color(0.88, 0.52, 0.42), Finish.SKIN)
		s.rod(2, -54, 12, -12, 14, 13, Color(0.84, 0.62, 0.48), Finish.SKIN, 10)
		s.fresh()
		s.ball(22, -4, 18, Vector3(20, 7, 10), Color(0.24, 0.16, 0.10), Finish.LEATHER)
		for side: float in [-1.0, 1.0]: # Everybody in the family sees a face in it.
			s.ball(-1 + 6 * side, -66, 29, Vector3(2.4, 1.8, 1.6), INK, Finish.SKIN)
			s.rod(-6 + 6 * side + 5, -72, 6 * side, -71 - side, 28, 0.8, Color(0.60, 0.30, 0.24), Finish.SKIN)
		s.rod(-7, -54, 5, -56, 29, 1.0, Color(0.55, 0.24, 0.20), Finish.SKIN)
		for i: int in 5:
			s.rod(8 + i * 2, -44 + i * 7, 14 + i * 2, -46 + i * 7, 24, 0.4, Color(0.36, 0.24, 0.16), Finish.HAIR))
	var crack: bool = fmod(p.time, 2.4) < 0.7
	if crack:
		p.words(Language.t("KNACK"), 34, -84, 18, Color(1.0, 0.88, 0.5), 70)
		for i: int in 3:
			p.line(20 + i * 3, -74 + i * 7, 32 + i * 5, -80 + i * 8, Color(1.0, 0.88, 0.5), 1.6)
