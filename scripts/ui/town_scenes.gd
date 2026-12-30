class_name TownScenes
extends RefCounted

## Pictures for Ulm after SPATZ: the oath, the ballot urns and the depot of the collection service.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const LEAF: Color = ScenePainter.LEAF
const BRONZE: Color = Color(0.58, 0.44, 0.22)
const CLAY: Color = Color(0.40, 0.42, 0.48)
const WALL: Color = Color(0.82, 0.74, 0.60)
const HAY: Color = Color(0.80, 0.66, 0.30)
const VAN: Color = Color(0.30, 0.34, 0.38)
const VOTER: Dictionary = {"coat": "#4a4438", "trousers": "#2c3038", "shoes": "#2a1c12"}
const LADY: Dictionary = {"coat": "#7a6a9a", "hair": "#d8d4cc", "hairdo": "bun", "shoes": "#2a1c12"}
const MONK: Dictionary = {"kind": "person", "skin": "#e6d2a4", "hair": "#d8c690", "coat": "#c8b078", "robe": true, "glasses": true}
const HERO: Dictionary = {"kind": "person", "skin": "#c99670", "hair": "#4a3826", "wear": "coat", "coat": "#6b5238", "scarf": "#a0402c", "trousers": "#3d3830", "hatkind": "brim", "hat": "#4a3a28"}
const CANDIDATES: Dictionary = {"zunft": "steuermann", "stecker": "schwester_dunkel", "freistaat": "sekretaerin", "belegschaft": "betriebsrat"}

const IDS: Array[String] = ["schwoerglocke", "urne_muenster", "urne_fischer", "urne_neu_ulm", "urne_donautal", "liesl", "tonband", "stichprobe", "schwur", "regeln"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"schwoerglocke": _oath(p, node)
		"urne_muenster": _side_altar(p, node)
		"urne_fischer": _river(p, node)
		"urne_neu_ulm": _graves(p, node)
		"urne_donautal": _time_clock(p, node)
		"liesl": _back_of_the_van(p) if node in ["fahrt", "dame"] else _van(p, node == "frei")
		"tonband": _machine(p, node)
		"stichprobe": _spot_check(p, node)
		"schwur": _book_of_oaths(p)
		"regeln": _card_index(p)


# --- The urn ------------------------------------------------------------------

## A ballot urn: belly, lid, two handles and a slot. x and y are at its foot.
static func urn(s: StageModel, x: float, y: float, z: float, size: float, color: Color, slot: bool) -> void:
	s.drum(x, y - 2 * size, z, 7 * size, 4 * size, color.darkened(0.15), Finish.SHELL)
	s.ball(x, y - 17 * size, z, Vector3(12, 14, 12) * size, color, Finish.SHELL)
	s.melt(2.0 * size)
	s.drum(x, y - 31 * size, z, 6 * size, 6 * size, color, Finish.SHELL)
	s.fresh()
	s.drum(x, y - 34 * size, z, 9 * size, 3 * size, color.lightened(0.12), Finish.SHELL)
	s.ball(x, y - 38 * size, z, Vector3(2.6, 3, 2.6) * size, FigureModel.BRASS, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		s.hoop(x + 12.5 * side * size, y - 22 * size, z, 4 * size, 1.3 * size, FigureModel.BRASS)
	s.stain()
	s.slab(x, y - 17 * size, z + 11 * size, Vector3(11, 1.0, 4) * size, FigureModel.BRASS, Finish.METAL, 0.2)
	s.fresh()
	if slot:
		s.box(x - 5 * size, y - 27 * size, 10 * size, 2 * size, z + 9.6 * size, 3 * size, INK, Finish.METAL, 0.4)


static func _slips(s: StageModel, x: float, y: float, z: float, wide: float, count: int) -> void:
	for i: int in count:
		var a: float = Painter.noise(Vector2i(i, 41))
		var b: float = Painter.noise(Vector2i(i, 67))
		s.slab(x + (a - 0.5) * wide, y - b * 3, z + b * 16, Vector3(4, 0.4, 2.6), Color(0.90, 0.87, 0.76).darkened(0.12 * b), Finish.PLASTER, 0.1, Vector3(0.3, a * 6.0, (b - 0.5) * 0.6))


# --- The oath -----------------------------------------------------------------

static func _oath(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.30, 0.36, 0.46), Color(0.92, 0.72, 0.46), -34, Color(0.46, 0.40, 0.32))
	p.stage("schwoerhaus", func(s: StageModel) -> void:
		s.box(-94, -170, 188, 140, -20, 10, WALL, Finish.PLASTER, 1.0)
		for i: int in 5: # The gable climbs in steps.
			s.box(-62 + i * 12.4, -178 - i * 7, 124 - i * 24.8, 9, -20, 10, WALL.darkened(0.04 * (i % 2)), Finish.PLASTER, 1.0)
		for row: int in 2:
			for i: int in 4:
				var x: float = -76.0 + i * 42.0 + (0.0 if i < 2 else 6.0)
				s.box(x, -156 + row * 66, 22, 34, -12, 5, WALL.darkened(0.3), Finish.PLASTER, 1.0)
				s.box(x + 2, -154 + row * 66, 18, 30, -10, 5, Color(0.22, 0.30, 0.36), Finish.GLASS, 0.6)
				s.rod(x + 11, -154 + row * 66, x + 11, -124 + row * 66, -5, 0.9, Color(0.90, 0.88, 0.80), Finish.PLASTER))
	if node == "alle":
		_haystack(p)
		return
	if node == "tote":
		_dead_council(p)
		return
	p.stage("balkon", func(s: StageModel) -> void:
		s.box(-60, -74, 120, 7, 6, 26, WALL.darkened(0.12), Finish.PLASTER, 1.6)
		for x: float in [-46.0, 38.0]:
			s.box(x, -67, 9, 16, 2, 16, WALL.darkened(0.2), Finish.PLASTER, 2.0)
		for i: int in 11:
			s.rod(-56 + i * 11.2, -74, -56 + i * 11.2, -96, 28, 1.5, STEEL.darkened(0.35))
		s.rod(-60, -97, 60, -97, 28, 2.4, STEEL.darkened(0.25)))
	if node in ["start", "warten", "still", "danach"]:
		p.piece("schwoerglocke", func(s: StageModel) -> void:
			s.rod(0, 10, 0, 32, 0, 15, BRONZE, Finish.METAL, 20)
			s.carve(0.4)
			s.box(-40, 36, 80, 40, 30, 60, BRONZE, Finish.METAL, 0.2)
			s.fresh()
			s.drum(0, 35, 0, 22, 6, BRONZE.darkened(0.1), Finish.METAL, 2.0)
			s.fresh()
			s.stain()
			s.drum(0, 28, 0, 23, 2, BRONZE.lightened(0.25), Finish.METAL)
			s.ball(-6, 2, 9, Vector3(4, 5, 6), Color(0.88, 0.87, 0.80), Finish.WET)
			s.ball(8, 6, 8, Vector3(3, 6, 6), Color(0.88, 0.87, 0.80), Finish.WET)
			s.fresh()
			s.ball(0, 42, 0, Vector3(4.4, 5, 4.4), STEEL.darkened(0.3), Finish.METAL)
			s.box(-5, -10, 10, 9, 4, 8, WOOD, Finish.WOOD, 1.0), 0, -174, Vector3(28, 14, 50), 1.0, (0.16 if node in ["start", "danach"] else 0.02) * p.sway(2.4))
		if node != "start":
			p.somebody("ausrufer", -30, -72, 1.5, 0.3)
			p.model("taube", CreatureModel.build.bind(Content.unit("taube")["look"], {}), 36, -96, 0.9, -0.5)
			return
		p.stage("vier_urnen", func(s: StageModel) -> void:
			for i: int in 4:
				urn(s, -39 + i * 26, -98, 28, 0.62, [CLAY, Color(0.32, 0.46, 0.50), Color(0.66, 0.66, 0.72), Color(0.62, 0.42, 0.24)][i], true))
		_crowd(p, false)
		return
	if node == "konrad":
		p.stage("konrad_im_amt", func(s: StageModel) -> void:
			urn(s, 0, -76, 14, 1.7, CLAY, false)
			for i: int in 15: # The chain of office
				var a: float = PI * i / 14.0
				s.plate(-cos(a) * 21, -112 + sin(a) * 20, 30 + sin(a) * 6, 2.6, 0.8, FigureModel.BRASS)
			s.plate(0, -89, 38, 5.4, 1.0, FigureModel.BRASS.lightened(0.2)))
		p.words(Language.t("Bruder Konrad"), 0, -101, 6, INK, 40, false)
	elif node == "ich":
		p.person(HERO, 0, -72, 1.75, 0.0, 0.0, {"reach": [null, Vector3(9, 50, 6)], "mouth": 0.5})
	elif CANDIDATES.has(node):
		if node == "stecker":
			p.fade(-200, 0, Color(0.03, 0.03, 0.08, 0.62), Color(0.03, 0.03, 0.08, 0.72))
		p.somebody(CANDIDATES[node], 0, -72, 1.75, 0.0, 0.0, {"reach": [null, Vector3(9, 50, 6)], "mouth": 0.5 + 0.5 * p.sway(5.0)})
	p.stage("schwurbruestung", func(s: StageModel) -> void:
		s.rod(-60, -97, 60, -97, 28, 2.4, STEEL.darkened(0.25))
		for i: int in 11:
			s.rod(-56 + i * 11.2, -74, -56 + i * 11.2, -96, 28, 1.5, STEEL.darkened(0.35)))
	_crowd(p, node == "ich")


static func _crowd(p: ScenePainter, armed: bool) -> void:
	if armed:
		for i: int in 4:
			p.somebody(["steuermann", "schwester_dunkel", "sekretaerin", "betriebsrat"][i], -66 + i * 44, -2, 1.5, PI + 0.3 - i * 0.2)
		return
	p.somebody("mieterin", -74, 14, 1.7, PI - 0.3)
	p.somebody("zunftwache", -34, 20, 1.7, PI - 0.1)
	p.bones("sit", VOTER, 4, 14, 1.7, PI)
	p.somebody("mieter", 40, 20, 1.7, PI + 0.2)
	p.somebody("steckerwache", 76, 14, 1.7, PI + 0.3)


static func _haystack(p: ScenePainter) -> void:
	p.stage("heu", func(s: StageModel) -> void:
		s.ball(0, -8, 0, Vector3(88, 40, 30), HAY, Finish.GRASS)
		s.melt(10.0)
		s.ball(-46, -4, 10, Vector3(44, 28, 26), HAY.darkened(0.08), Finish.GRASS)
		s.ball(50, -4, 10, Vector3(42, 30, 26), HAY.darkened(0.04), Finish.GRASS)
		s.fresh()
		for i: int in 26:
			var a: float = Painter.noise(Vector2i(i, 5))
			var b: float = Painter.noise(Vector2i(i, 9))
			var x: float = (a - 0.5) * 160
			s.rod(x, -30 - b * 14, x + (b - 0.5) * 22, -46 - b * 12, 24 + a * 6, 0.7, HAY.lightened(0.15 * b), Finish.SHELL)
		s.box(-72, -28, 40, 6, 38, 18, WALL.darkened(0.12), Finish.PLASTER, 1.6, 0.4)
		s.rod(30, -20, 78, -44, 36, 2.4, STEEL.darkened(0.25)))
	var laugh: Dictionary = {"mouth": 0.5 + 0.5 * p.sway(8.0), "blink": true}
	for i: int in 4:
		var look: Dictionary = Content.unit(["steuermann", "schwester_dunkel", "sekretaerin", "betriebsrat"][i])["look"]
		p.person(look, -45 + i * 30, -6 - (i % 2) * 10, 1.7, 0.4 - i * 0.25, -0.42 + i * 0.28, laugh)
	p.stage("heu_vorn", func(s: StageModel) -> void:
		for i: int in 5:
			s.ball(-80 + i * 40, 4 - i % 2 * 5, 34, Vector3(30, 26, 14), HAY.darkened(0.05 * (i % 2)), Finish.GRASS)
			s.melt(6.0)
		s.fresh()
		for i: int in 20:
			var a: float = Painter.noise(Vector2i(i, 15))
			var b: float = Painter.noise(Vector2i(i, 19))
			s.rod((a - 0.5) * 176, -16 - b * 8, (a - 0.5) * 176 + (b - 0.5) * 20, -30 - b * 10, 48, 0.7, HAY.lightened(0.15 * b), Finish.SHELL))


static func _dead_council(p: ScenePainter) -> void:
	p.stage("klappstuehle", func(s: StageModel) -> void:
		for i: int in 4:
			var x: float = -66.0 + i * 44
			s.box(x - 13, -28, 26, 4, 4, 18, WOOD, Finish.WOOD, 1.0)
			s.box(x - 13, -58, 26, 9, -10, 3, WOOD.lightened(0.06), Finish.WOOD, 1.0)
			for side: float in [-11.0, 11.0]:
				s.rod(x + side, -58, x + side, -26, -9, 1.6, WOOD.darkened(0.15), Finish.WOOD)
				s.rod(x + side, -26, x + side, 0, 2, 1.6, WOOD.darkened(0.15), Finish.WOOD, 1.6, 14))
	p.bones("sit", VOTER, -66, -2, 2.0, 0.2)
	p.somebody("steuermann", -24, -2, 1.7, 0.1, 0.0, {"blink": true})
	p.bones("lap", LADY, 22, -2, 2.0, 0.0)
	p.bones("sit", {"coat": "#8a5a2a", "hat": "#e0b030", "hatkind": "helmet"}, 66, -2, 2.0, -0.2)
	p.sheet(-52, -112, 62, 26, -0.05)
	p.words(Language.t("Bitte leiser."), -52, -110, 9, INK, 60)


# --- Where the dead vote ------------------------------------------------------

static func _side_altar(p: ScenePainter, node: String) -> void:
	p.room(Color(0.36, 0.34, 0.36), -34, Color(0.40, 0.37, 0.34), Finish.MASONRY, Finish.TILES, false)
	p.stage("seitenaltar", func(s: StageModel) -> void:
		s.box(-20, -196, 76, 104, -6, 5, Color(0.20, 0.26, 0.42), Finish.GLASS, 1.0)
		for i: int in 5:
			s.box(-18 + i * 15, -190 + i % 2 * 12, 13, 38, -2, 3, [Color(0.60, 0.20, 0.18), Color(0.22, 0.40, 0.58), Color(0.76, 0.60, 0.24), Color(0.30, 0.50, 0.30), Color(0.50, 0.26, 0.50)][i], Finish.GLASS, 1.0)
			s.rod(-20 + i * 19, -196, -20 + i * 19, -92, 1, 1.4, INK, Finish.METAL)
		s.box(-30, -66, 118, 9, 12, 30, Color(0.70, 0.66, 0.58), Finish.PLASTER, 1.4)
		s.box(-24, -57, 106, 56, 8, 24, Color(0.60, 0.56, 0.49), Finish.MASONRY, 1.0)
		s.box(-10, -67, 60, 3, 14, 31, Color(0.88, 0.85, 0.76), Finish.CLOTH, 0.4)
		s.box(-10, -65, 60, 24, 27.5, 1, Color(0.88, 0.85, 0.76), Finish.CLOTH, 0.4))
	var gone: bool = node in ["leer", "ehrlich", "voll"]
	p.stage("zwei_urnen|%s|%s" % [gone, node == "konrad"], func(s: StageModel) -> void:
		if not gone:
			urn(s, 2, -67, 16, 1.15, CLAY, true)
		if node != "konrad":
			urn(s, 42, -67, 16, 1.0, Color(0.50, 0.40, 0.34), false)
		_slips(s, 20, -68, 8, 70, 9)
		for x: float in [-24.0, 76.0]:
			s.drum(x, -80, 14, 3, 26, Color(0.93, 0.90, 0.80), Finish.SHELL)
			s.ball(x + 3, -72, 16, Vector3(2, 7, 2), Color(0.93, 0.90, 0.80), Finish.SHELL))
	for x: float in [-24.0, 76.0]:
		p.oval(x, -98 + p.sway(6.0, x), 2.0, 5.0, Color(1.0, 0.78, 0.34))
		p.glow(x, -98, 36, Color(1.0, 0.75, 0.35, 0.34 + 0.08 * p.sway(5.0, x)))
	if not gone:
		p.words(Language.t("WAHL"), 2, -84, 6, INK, 26)
	if node != "konrad":
		p.words("Konrad", 42, -83, 5, INK, 26)
	# The returning officer, who has been sitting next to the candles for too long.
	p.person(MONK, -60, -4, 2.4, 0.35, 0.08, {"blink": true, "mouth": 0.5})
	p.stage("wachspfuetze", func(s: StageModel) -> void:
		s.ball(-58, -4, 14, Vector3(26, 3, 12), Color(0.90, 0.82, 0.60), Finish.WET)
		for i: int in 5:
			s.rod(-74 + i * 8, -50 + i % 3 * 8, -74 + i * 8, -34 + i % 2 * 10, 16, 1.8, Color(0.90, 0.82, 0.60), Finish.WET, 2.8))


static func _river(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.34, 0.42, 0.50), Color(0.84, 0.74, 0.56), -128, Color(0.10, 0.24, 0.28))
	p.stage("flussgrund", func(s: StageModel) -> void:
		s.box(-94, -128, 188, 130, -30, 6, Color(0.10, 0.27, 0.32), Finish.ROCK, 0.6)
		for i: int in 14:
			var a: float = Painter.noise(Vector2i(i, 77))
			s.ball(-90 + i * 14, -3 - a * 5, 4 + a * 10, Vector3(9 + a * 5, 5, 8), Color(0.24, 0.27, 0.24).lightened(a * 0.1), Finish.ROCK)
		for i: int in 7:
			s.rod(-84 + i * 27, -4, -80 + i * 27 + i % 2 * 6, -36 - i % 3 * 10, 2, 2.0, Color(0.16, 0.34, 0.18), Finish.LEATHER, 0.8))
	var drift: float = 3.0 * p.sway(0.9)
	for i: int in 4:
		if i == 2 and node in ["arm", "leer"]:
			continue
		p.bones("stand" if i != 2 else "hang", [VOTER, LADY, {"coat": "#2f5163"}, {"coat": "#7a4a3a", "hat": "#3a3a30", "hatkind": "brim"}][i], -58 + i * 38, -8 + (i % 2) * 4, 1.5, 0.25, 0.02 * drift)
	p.fade(-128, 0, Color(0.10, 0.34, 0.40, 0.30), Color(0.04, 0.16, 0.22, 0.62))
	p.stage("steg|%s" % (node in ["leer", "ehrlich", "voll"]), func(s: StageModel) -> void:
		s.box(-94, -144, 120, 8, 12, 30, WOOD, Finish.BOARDS, 1.0)
		for x: float in [-80.0, 14.0]:
			s.rod(x, -138, x, -40, 6, 4.0, WOOD.darkened(0.25), Finish.WOOD)
		s.drum(-6, -158, 14, 16, 26, STEEL, Finish.METAL, 1.0)
		s.ball(-6, -170, 14, Vector3(14, 2, 12), Color(0.24, 0.42, 0.48), Finish.WATER)
		if not node in ["leer", "ehrlich", "voll"]:
			urn(s, -6, -166, 14, 0.7, Color(0.32, 0.46, 0.50), true))
	p.words(Language.t("Wahllokal"), -6, -153, 6, INK, 30)
	p.path([8, -164, 22, -150, 30, -120, 18, -62], Color(0.85, 0.80, 0.66, 0.8), 1.0)
	if node == "arm":
		p.bones("sit", {"coat": "#2f5163"}, -58, -142, 1.35, 0.4)
	for i: int in 5:
		var t: float = fmod(p.time * 0.35 + i * 0.2, 1.0)
		p.ring(20 + 3 * sin(t * 9.0 + i), -58 - t * 66, 1.4 + t * 2.4, Color(0.85, 0.95, 1.0, 0.7 * (1.0 - t)), 0.9)
	for i: int in 6:
		p.line(-90 + i * 34 + drift, -128, -70 + i * 34 + drift, -128, Color(0.80, 0.92, 0.95, 0.5), 1.4)


static func _graves(p: ScenePainter, node: String) -> void:
	p.country(-72, Color(0.30, 0.34, 0.18))
	p.stage("kreuze", func(s: StageModel) -> void:
		for i: int in 11:
			var row: int = i % 3
			var x: float = -82.0 + i * 16.5
			var y: float = -66.0 + row * 13
			var lean: float = (Painter.noise(Vector2i(i, 3)) - 0.5) * 0.4
			var size: float = 0.8 + row * 0.22
			s.slab(x, y - 15 * size, -14 + row * 9, Vector3(1.9, 16, 1.6) * size, WOOD.darkened(0.08 * row), Finish.WOOD, 0.6, Vector3(0, 0, lean))
			s.slab(x, y - 21 * size, -14 + row * 9, Vector3(8.4, 1.9, 1.6) * size, WOOD.darkened(0.08 * row), Finish.WOOD, 0.6, Vector3(0, 0, lean)))
	p.board(-42, -164, 84, 30, ScenePainter.PAPER, Color(0.35, 0.55, 0.80), -70)
	p.words(Language.t("KREUZ hier"), 0, -152, 13, INK, 80)
	p.path([-9, -145, 9, -137], Color(0.70, 0.16, 0.12), 2.2)
	p.path([9, -145, -9, -137], Color(0.70, 0.16, 0.12), 2.2)
	p.stage("wahltisch|%s" % (node in ["leer", "ehrlich", "voll"]), func(s: StageModel) -> void:
		s.box(-52, -42, 104, 4, 20, 30, WOOD, Finish.WOOD, 1.0)
		for ix: int in 8:
			for iz: int in 2:
				s.box(-52 + ix * 13, -44 + iz * 11, 13, 11 if iz == 1 else 3, 21.0 if iz == 1 else 20.0, 1.4 if iz == 1 else 30.0, Color(0.92, 0.93, 0.95) if (ix + iz) % 2 == 0 else Color(0.36, 0.58, 0.84), Finish.CLOTH, 0.3)
		for x: float in [-44.0, 40.0]:
			s.box(x, -30, 5, 30, 14, 5, WOOD.darkened(0.2), Finish.WOOD, 1.0)
		_slips(s, 28, -46, 6, 40, 7)
		if not node in ["leer", "ehrlich", "voll"]:
			urn(s, -8, -45, 10, 1.25, Color(0.66, 0.66, 0.72), true)
		s.rod(20, -48, 34, -52, 18, 1.2, Color(0.86, 0.68, 0.20), Finish.WOOD)
		s.rod(34, -52, 38, -53, 18, 1.0, INK))
	# The pencil hangs from a finger, so that nobody steals it.
	p.path([22, -48, 30, -36, 46, -30, 54, -18], Color(0.88, 0.85, 0.76), 1.2)
	p.stage("finger", func(s: StageModel) -> void:
		s.ball(62, -2, 20, Vector3(18, 5, 8), Color(0.26, 0.19, 0.12), Finish.ROCK)
		s.rod(54, -4, 53, -19, 22, 3.2, Color(0.86, 0.82, 0.70), Finish.SHELL, 2.4)
		s.ball(53.4, -12, 22, Vector3(3.0, 1.8, 3.0), Color(0.90, 0.87, 0.76), Finish.SHELL))
	p.somebody("zoellner", 74, -40, 1.5, -0.5)


static func _time_clock(p: ScenePainter, node: String) -> void:
	p.room(Color(0.42, 0.44, 0.42), -36, Color(0.34, 0.35, 0.35), Finish.PLASTER, Finish.TILES)
	p.stage("stechuhr_wahl", func(s: StageModel) -> void:
		s.box(-84, -168, 46, 78, 2, 14, Color(0.40, 0.46, 0.42), Finish.METAL, 3.0)
		s.plate(-61, -146, 4, 16, 1.4, Color(0.92, 0.90, 0.82), Finish.SHELL)
		s.hoop(-61, -146, 5, 16.4, 1.6, STEEL)
		for i: int in 12:
			var a: float = TAU * i / 12.0
			s.ball(-61 + cos(a) * 12.6, -146 + sin(a) * 12.6, 6, Vector3(0.9, 0.9, 0.6), INK, Finish.METAL)
		s.box(-76, -118, 30, 5, 5, 6, INK, Finish.METAL, 0.8)
		s.box(-70, -108, 18, 12, 5, 6, Color(0.70, 0.16, 0.12), Finish.SHELL, 2.0)
		s.box(-24, -170, 112, 92, -2, 5, Color(0.34, 0.30, 0.26), Finish.WOOD, 1.0)
		for row: int in 4:
			for i: int in 8:
				s.box(-20 + i * 13.4, -166 + row * 22, 9, 17, 1, 3, Color(0.90, 0.86, 0.72).darkened(0.05 * ((i + row) % 4)), Finish.PLASTER, 0.3))
	p.line(-61, -146, -61, -156, INK, 1.6)
	p.line(-61, -146, -61, -138, INK, 2.2)
	p.words(Language.t("Kommen"), -61, -100, 5, ScenePainter.PAPER, 20)
	var gone: bool = node in ["leer", "ehrlich", "voll"]
	p.stage("rollwagen|%s" % gone, func(s: StageModel) -> void:
		s.box(-34, -48, 92, 4, 18, 28, STEEL, Finish.METAL, 1.0)
		s.box(-34, -18, 92, 4, 18, 28, STEEL.darkened(0.15), Finish.METAL, 1.0)
		for x: float in [-31.0, 55.0]:
			s.rod(x, -48, x, -8, 16, 1.6, STEEL.darkened(0.2))
			s.wheel(x, -6, 16, 6, 1.6)
		s.rod(58, -48, 72, -76, 6, 1.8, STEEL.darkened(0.1))
		for x: float in [-22.0, 44.0]:
			s.ball(x, -52, 8, Vector3(12, 11, 12), Color(0.88, 0.70, 0.18), Finish.SHELL)
			s.slab(x, -49, 12, Vector3(13, 1.4, 14), Color(0.80, 0.62, 0.14), Finish.SHELL, 1.0)
		if not gone:
			urn(s, 11, -48, 8, 1.35, Color(0.62, 0.42, 0.24), true)
		_slips(s, 11, -19, 6, 66, 8))
	p.bones("stand", {"coat": "#c07a2e", "hat": "#e0b030", "hatkind": "helmet"}, 78, -8, 2.1, -0.5)


# --- The depot ----------------------------------------------------------------

static func _depot(p: ScenePainter) -> void:
	p.room(Color(0.30, 0.32, 0.36), -44, Color(0.27, 0.28, 0.29), Finish.MASONRY, Finish.PLASTER, false)
	p.stage("garage", func(s: StageModel) -> void:
		for i: int in 3:
			s.box(-90 + i * 62, -168, 54, 126, -10, 6, Color(0.36, 0.40, 0.42).darkened(0.06 * i), Finish.METAL, 1.0)
			for k: int in 9:
				s.rod(-88 + i * 62, -160 + k * 14, -38 + i * 62, -160 + k * 14, -3, 0.9, Color(0.24, 0.27, 0.29))
		for i: int in 4:
			s.box(-88 + i * 46, -190, 34, 5, 0, 8, STEEL.lightened(0.1), Finish.METAL, 1.0)
			s.box(-86 + i * 46, -185.6, 30, 2, 0, 6, Color(1.0, 0.96, 0.82), Finish.GLOW, 0.4))
	p.glow(0, -180, 130, Color(0.9, 0.95, 1.0, 0.16))


static func _van(p: ScenePainter, happy: bool) -> void:
	_depot(p)
	p.shadow(0, -10, 74, 8)
	p.stage("liesl", func(s: StageModel) -> void:
		for side: float in [-1.0, 1.0]:
			s.box(52 * side - 9, -26, 18, 26, 14, 30, FigureModel.RUBBER, Finish.LEATHER, 4.0)
		s.box(-60, -150, 120, 106, -4, 40, VAN, Finish.METAL, 9.0)
		s.box(-64, -62, 128, 40, 14, 60, VAN.lightened(0.05), Finish.METAL, 7.0)
		s.box(-50, -136, 100, 54, 0.6, 6, INK, Finish.GLASS, 6.0)
		s.box(-47, -133, 94, 48, 2.0, 6, Color(0.28, 0.38, 0.42), Finish.GLASS, 5.0)
		s.box(-30, -52, 60, 18, 16, 6, INK, Finish.METAL, 3.0)
		for i: int in 5:
			s.rod(-27, -49 + i * 3.4, 27, -49 + i * 3.4, 18, 0.8, STEEL)
		s.box(-66, -28, 132, 8, 20, 10, STEEL, Finish.METAL, 3.0)
		s.box(-17, -29, 34, 9, 21.4, 3, Color(0.92, 0.90, 0.82), Finish.SHELL, 0.8)
		for side: float in [-1.0, 1.0]:
			s.plate(47 * side, -44, 16, 12, 2.0, STEEL.lightened(0.15))
			s.ball(47 * side, -44, 17, Vector3(9.6, 9.6, 3), Color(0.92, 0.86, 0.62), Finish.GLASS)
			s.rod(62 * side, -100, 74 * side, -104, 4, 1.6, INK)
			s.box(74 * side - 6, -122, 12, 26, 6, 5, VAN.darkened(0.2), Finish.METAL, 2.0)
		s.ball(0, -156, -6, Vector3(16, 6, 8), Color(0.62, 0.52, 0.80), Finish.GLASS)
		s.hoop(0, -72, 17, 14, 3.4, LEAF.darkened(0.2), Finish.LEATHER)
		for i: int in 8:
			var a: float = TAU * i / 8.0
			s.ball(cos(a) * 14, -72 + sin(a) * 14, 20, Vector3(3.4, 3.4, 2.4), Color(0.92, 0.90, 0.84) if i % 2 == 0 else Color(0.76, 0.40, 0.52), Finish.CLOTH))
	p.words("LIESL 9", 0, -22, 7, INK, 32)
	if happy:
		p.bones("sit", LADY, 24, -92, 1.0, 0.0)
	var wink: bool = fmod(p.time, 3.4) > 3.0
	p.glow(-47, -44, 38, Color(1.0, 0.92, 0.62, 0.5))
	if wink:
		p.stage("zwinkern", func(s: StageModel) -> void:
			s.ball(47, -45, 19, Vector3(10.4, 9.6, 3), VAN.lightened(0.1), Finish.METAL))
	else:
		p.glow(47, -44, 38, Color(1.0, 0.92, 0.62, 0.5))
	p.glow(0, -156, 40, Color(0.7, 0.55, 1.0, 0.2 + 0.2 * p.sway(5.0)))


static func _back_of_the_van(p: ScenePainter) -> void:
	p.room(VAN.darkened(0.2), -40, VAN.darkened(0.35), Finish.METAL, Finish.METAL, false)
	p.stage("ladeflaeche", func(s: StageModel) -> void:
		for i: int in 6:
			s.box(-92 + i * 36, -196, 4, 156, 0, 5, VAN.lightened(0.08), Finish.METAL, 1.0)
		s.box(-40, -160, 80, 46, 1, 5, INK, Finish.GLASS, 4.0)
		s.box(-37, -157, 74, 40, 2, 5, Color(0.50, 0.42, 0.36), Finish.GLASS, 3.0)
		for x: float in [-1.0, 1.0]:
			s.rod(24 * x, -160, 30 * x, -114, 6, 7, Color(0.62, 0.36, 0.44), Finish.CLOTH, 10)
			s.box(46 * x - 40, -44, 80, 8, 24, 40, Color(0.86, 0.84, 0.78), Finish.CLOTH, 3.0)
			s.rod(46 * x - 40, -36, 46 * x - 40, 0, 20, 1.8, STEEL)
			s.rod(46 * x + 40, -36, 46 * x + 40, 0, 20, 1.8, STEEL)
		s.rod(-92, -186, 92, -186, 6, 1.4, STEEL)
		for i: int in 4:
			s.rod(56 + i * 7, -186, 56 + i * 7, -166 + i % 2 * 5, 6, 1.6, Color(0.52, 0.40, 0.70), Finish.GRASS, 3.0))
	p.bones("lap", LADY, -44, -18, 2.4, 0.35, 0.03 * p.sway(3.0))
	p.person(HERO, 82, -47, 1.75, 0.0, -PI / 2.0, {"blink": fmod(p.time, 4.0) < 3.4})
	for i: int in 3:
		p.line(-34 + i * 25 - fmod(p.time * 40.0, 25.0) + 25, -140, -26 + i * 25 - fmod(p.time * 40.0, 25.0) + 25, -140, Color(1.0, 0.9, 0.7, 0.5), 2.0)


static func _machine(p: ScenePainter, node: String) -> void:
	p.room(Color(0.52, 0.48, 0.36), -48, Color(0.36, 0.30, 0.24), Finish.PLASTER, Finish.BOARDS)
	p.sheet(-52, -160, 58, 38, -0.04)
	p.words(Language.t("Wir holen jeden ab."), -52, -158, 6, INK, 56)
	var broken: bool = node == "kaputt"
	p.stage("schreibtisch|%s" % broken, func(s: StageModel) -> void:
		s.box(-92, -60, 184, 8, 24, 48, WOOD, Finish.WOOD, 1.2)
		s.box(-86, -52, 56, 52, 18, 40, WOOD.darkened(0.12), Finish.WOOD, 1.2)
		for i: int in 3:
			s.box(-82, -48 + i * 16, 48, 13, 19, 40, WOOD.darkened(0.04), Finish.WOOD, 1.0)
			s.ball(-58, -42 + i * 16, 20, Vector3(2, 2, 1.6), FigureModel.BRASS, Finish.METAL)
		s.box(78, -52, 8, 52, 16, 8, WOOD.darkened(0.2), Finish.WOOD, 1.0)
		# The plant that is declared dead every day.
		s.drum(64, -70, 4, 12, 20, Color(0.62, 0.34, 0.22), Finish.SHELL, 1.6)
		s.drum(64, -81, 4, 13.4, 4, Color(0.68, 0.38, 0.25), Finish.SHELL, 1.0)
		for i: int in 6:
			var way: float = -1.1 + i * 0.44
			s.rod(64, -82, 64 + sin(way) * 20, -100 - cos(way) * 16, 4, 1.3, LEAF, Finish.LEATHER, 0.8)
			s.ball(64 + sin(way) * 22, -102 - cos(way) * 16, 5, Vector3(6.4, 3.4, 2.4), LEAF.lightened(0.06 * i), Finish.LEATHER, Vector3(0, 0, way))
		if broken:
			for i: int in 16:
				var a: float = Painter.noise(Vector2i(i, 21))
				var b: float = Painter.noise(Vector2i(i, 22))
				s.slab(-56 + i * 6.4, -64 - b * 5, 4 + a * 14, Vector3(6 * a + 2, 1.4, 4 * b + 1.6), Color(0.22, 0.22, 0.24).lightened(a * 0.2), Finish.SHELL, 0.4, Vector3(a * 2, b * 5, a - b))
			return
		s.box(-52, -86, 88, 26, 16, 34, Color(0.24, 0.24, 0.26), Finish.SHELL, 4.0)
		s.box(-46, -92, 46, 8, 8, 24, Color(0.20, 0.20, 0.22), Finish.SHELL, 2.0)
		s.box(-42, -90, 38, 5, 9, 14, Color(0.55, 0.60, 0.62), Finish.GLASS, 1.0)
		for x: float in [-32.0, -14.0]:
			s.hoop(x, -87, 11, 3.4, 1.2, Color(0.92, 0.90, 0.84), Finish.SHELL)
		s.rod(8, -100, 8, -88, 4, 5, Color(0.18, 0.18, 0.20), Finish.SHELL)
		s.rod(32, -100, 32, -88, 4, 5, Color(0.18, 0.18, 0.20), Finish.SHELL)
		s.rod(4, -101, 36, -101, 6, 6, Color(0.18, 0.18, 0.20), Finish.SHELL)
		for i: int in 4:
			s.box(-44 + i * 12, -76, 9, 7, 18, 5, Color(0.70, 0.70, 0.68), Finish.SHELL, 1.4)
		s.box(8, -78, 22, 11, 18, 5, Color(0.80, 0.14, 0.10), Finish.SHELL, 2.4))
	if broken:
		p.path([-30, -66, -12, -86, 8, -58, 22, -92, 40, -70, 52, -98, 70, -90, 60, -112, 78, -100], Color(0.30, 0.20, 0.12), 2.2)
		p.path([-6, -60, -20, -34, 6, -20, -8, -4], Color(0.30, 0.20, 0.12), 2.2)
		return
	var ready: bool = node == "fertig"
	var lit: bool = ready or fmod(p.time, 1.0) < 0.55
	p.oval(-46, -81, 2.4, 2.4, (Color(0.4, 1.0, 0.45) if ready else Color(1.0, 0.25, 0.18)) if lit else Color(0.25, 0.10, 0.10))
	if lit:
		p.glow(-46, -81, 24, Color(0.4, 1.0, 0.45, 0.4) if ready else Color(1.0, 0.25, 0.18, 0.5))
	if node in ["neu", "selbst", "keiner", "ich"]:
		p.thing("hand", 40, -48, 1.6, 0.3, -1.1, Color(0.80, 0.60, 0.48))
	if node in ["hoeren", "knopf", "ton", "start"]:
		for i: int in 3:
			var t: float = fmod(p.time * 0.6 + i / 3.0, 1.0)
			p.ring(20, -104, 8 + t * 40, Color(1.0, 0.92, 0.70, 0.4 * (1.0 - t)), 1.4)
	if node == "ich":
		p.fade(-200, -90, Color(0.4, 0.0, 0.0, 0.35), Color(0.4, 0.0, 0.0, 0.0))


static func _spot_check(p: ScenePainter, node: String) -> void:
	p.town(-44)
	p.somebody("mahner", -58, -20, 1.5, 0.7)
	p.somebody("mahner", 62, -20, 1.5, -0.7)
	p.stage("bahre", func(s: StageModel) -> void:
		for z: float in [2.0, 24.0]:
			s.rod(-62, -44, 62, -44, z, 2.0, WOOD, Finish.WOOD)
		s.box(-42, -46, 84, 5, 24, 22, Color(0.86, 0.84, 0.78), Finish.CLOTH, 2.0)
		s.ball(-30, -51, 13, Vector3(11, 4.4, 8), Color(0.92, 0.90, 0.86), Finish.CLOTH)
		for i: int in 3:
			s.rod(-8 + i * 16, -47, -8 + i * 16, -38, 25, 1.4, FigureModel.LEATHER, Finish.LEATHER))
	if node == "huepfen":
		p.person(HERO, 0, -4 - absf(p.sway(4.0)) * 22, 2.0, 0.0, 0.0, {"mouth": 0.5})
		p.somebody("mieter", -34, 0 - absf(p.sway(4.0, 1.0)) * 16, 1.6, 0.2)
	elif node == "petzen":
		p.somebody("mieterin", 4, -48, 1.3, 0.0, -PI / 2.0, {"mouth": 1.0})
	elif node == "beruf":
		p.person(HERO, 4, 2, 2.2, 0.2, 0.0, {"mouth": 0.0})
	else:
		p.person(HERO, 4, 4, 2.2, PI - 0.2)
		p.words(Language.t("TOT?"), -58, -128, 15, Color(1.0, 0.45, 0.35, 0.75 + 0.25 * p.sway(3.0)), 40)


# --- Pages of the chronicle ---------------------------------------------------

static func _book_of_oaths(p: ScenePainter) -> void:
	p.room(Color(0.40, 0.28, 0.20), -120, Color(0.30, 0.20, 0.13), Finish.BOARDS, Finish.WOOD)
	p.stage("eidbuch", func(s: StageModel) -> void:
		s.slab(0, -62, -6, Vector3(82, 58, 5), Color(0.44, 0.14, 0.12), Finish.LEATHER, 3.0)
		for i: int in 5:
			s.slab(0, -62 - i * 0.6, -1 + i * 1.6, Vector3(77 - i, 53 - i, 1.4), Color(0.90, 0.86, 0.72).darkened(0.05 * (i % 2)), Finish.PLASTER, 1.0)
		s.rod(0, -112, 0, -12, 7, 1.6, Color(0.60, 0.54, 0.42), Finish.CLOTH)
		for i: int in 4:
			s.ball(-78 + i % 2 * 156, -116 + i / 2 * 108, 2, Vector3(6, 6, 3), FigureModel.BRASS, Finish.METAL)
		s.rod(6, -70, 12, 2, 8, 3.0, Color(0.70, 0.16, 0.14), Finish.CLOTH, 2.0)
		s.drum(76, -146, 0, 11, 16, Color(0.20, 0.26, 0.32), Finish.GLASS, 1.4)
		s.rod(76, -150, 58, -190, 2, 1.4, Color(0.92, 0.90, 0.84), Finish.SHELL)
		for i: int in 6:
			s.rod(70 - i * 2.6, -162 - i * 5, 60 - i * 2.6, -164 - i * 5, 2, 2.0, Color(0.92, 0.90, 0.84), Finish.CLOTH, 0.6))
	for side: float in [-1.0, 1.0]:
		for i: int in 8 if side < 0.0 else 3:
			p.line(38 * side - 28, -100 + i * 9, 38 * side + 14 + 14 * Painter.noise(Vector2i(i, 8)), -100 + i * 9, Color(INK, 0.6), 1.2)
	p.words(Language.t("Reichen und Armen"), -38, -106, 7, Color(0.60, 0.14, 0.12), 66)
	p.words(Language.t("Ich schwöre, das geht wieder weg."), 40, -62, 5, INK, 72, false)
	p.words("12.3.2071", 38, -48, 6, INK, 66, false)
	p.oval(56, -32, 7, 5, Color(0.10, 0.10, 0.20))
	p.glow(-60, -150, 70, Color(1.0, 0.8, 0.45, 0.28))


static func _card_index(p: ScenePainter) -> void:
	p.room(Color(0.36, 0.40, 0.42), -20, Color(0.26, 0.27, 0.28), Finish.PLASTER, Finish.TILES)
	p.stage("kartei", func(s: StageModel) -> void:
		s.box(-90, -196, 180, 190, -14, 14, Color(0.36, 0.42, 0.40), Finish.METAL, 3.0)
		for row: int in 4:
			for i: int in 4:
				if row == 2 and i in [1, 2]:
					continue
				s.box(-85 + i * 43, -190 + row * 46, 41, 42, -12, 15, Color(0.42, 0.49, 0.46), Finish.METAL, 2.0)
				s.box(-76 + i * 43, -182 + row * 46, 23, 10, -10.6, 15, Color(0.90, 0.87, 0.76), Finish.PLASTER, 0.6)
				s.rod(-72 + i * 43, -160 + row * 46, -56 + i * 43, -160 + row * 46, 5, 1.8, STEEL.lightened(0.2))
		s.box(-42, -80, 84, 40, 40, 46, Color(0.46, 0.53, 0.50), Finish.METAL, 2.0)
		s.rod(-14, -58, 14, -58, 42, 2.4, STEEL.lightened(0.2))
		for i: int in 15:
			s.slab(0, -88 - (i % 4) * 1.6 - (12 if i == 9 else 0), 34 - i * 2.4, Vector3(37, 18, 0.5), Color(0.90, 0.86, 0.72).darkened(0.05 * (i % 3)), Finish.PLASTER, 0.4, Vector3(-0.12, 0, 0.01 * (i % 3 - 1))))
	p.sheet(0, -122, 72, 34, 0.03)
	p.words(Language.t("TOT"), -16, -126, 14, Color(0.72, 0.14, 0.12), 36)
	p.words(Language.t("Beschwerden: ja, laut"), 0, -112, 6, INK, 68, false)
	p.somebody("sauger", 66, -6, 1.6, -0.6)
