class_name FindScenes
extends RefCounted

## Pictures for everything that ends up in the chronicle, named after its page in lore.json.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = Color(0.12, 0.10, 0.10)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const RED: Color = Color(0.66, 0.15, 0.12)
const BLUE: Color = Color(0.22, 0.36, 0.52)
const GOLD: Color = Color(0.86, 0.66, 0.20)
const PAPERS: Array[Color] = [Color(0.90, 0.87, 0.78), Color(0.82, 0.78, 0.67), Color(0.74, 0.70, 0.60)]
const IDS: Array[String] = ["betriebsrat", "umfrage", "turmstreit", "kreide", "zeitung", "spatzfigur", "hiller", "marschbefehl", "datal", "preissturz", "stechuhr", "fertigung", "zoll", "saeulen", "buecher", "legende", "stuhl", "tagesordnung", "uhr", "prospekt"]


static func draw(id: String, p: ScenePainter) -> void:
	match id:
		"betriebsrat": _objections(p)
		"umfrage": _mailbox(p)
		"turmstreit": _plaque(p)
		"kreide": _chalk(p)
		"zeitung": _reader(p)
		"spatzfigur": _plinth(p)
		"hiller": _poster(p)
		"marschbefehl": _predecessor(p)
		"datal": _sheet_on_wall(p)
		"preissturz": _doorman(p)
		"stechuhr": _time_clock(p)
		"fertigung": _finished_goods(p)
		"zoll": _notice(p)
		"saeulen": _columns(p)
		"buecher": _bindings(p)
		"legende": _mermaid(p)
		"stuhl": _fallen_chair(p)
		"tagesordnung": _agenda(p)
		"uhr": _clock(p)
		"prospekt": _brochures(p)


static func _lines(p: ScenePainter, x: float, y: float, wide: float, count: int, step: float = 6.0, color: Color = INK) -> void:
	for i: int in count:
		p.line(x, y + i * step, x + wide * (0.72 + 0.28 * Painter.noise(Vector2i(i, int(absf(x))))), y + i * step, Color(color, 0.7), 1.2)


static func _objections(p: ScenePainter) -> void:
	p.room(Color(0.44, 0.47, 0.44), -72, Color(0.28, 0.28, 0.28), Finish.PLASTER, Finish.TILES)
	p.board(-80, -182, 64, 48, RED, STEEL)
	p.words(Language.t("EINSPRUCH"), -48, -160, 11, LINEN, 58)
	p.words(Language.t("lohnt sich"), -48, -147, 9, LINEN, 58)
	p.stage("amtsstube", func(s: StageModel) -> void:
		s.box(16, -190, 72, 100, -8, 14, Color(0.40, 0.44, 0.42), Finish.METAL, 2.0)
		for y: int in 3: # Files up to the ceiling.
			s.box(20, -186 + y * 31, 64, 28, -7, 3, INK, Finish.METAL, 0.6)
			for i: int in 6:
				s.box(21 + i * 10.4, -184 + y * 31, 9.4, 26, -4, 6, [Color(0.36, 0.42, 0.52), Color(0.56, 0.30, 0.24), Color(0.40, 0.46, 0.34)][(i + y) % 3], Finish.CLOTH, 1.0)
				s.box(23 + i * 10.4, -178 + y * 31, 5.4, 9, -3, 6, LINEN, Finish.CLOTH, 0.4))
	p.bones("lap", {"coat": "#6a7a5a", "shirt": "#d8d0bc", "glasses": true}, 0, -18, 2.8, 0.1)
	p.stage("einsprueche", func(s: StageModel) -> void:
		s.slab(0, -50, 4, Vector3(92, 14, 2), WOOD.lightened(0.18), Finish.WOOD, 1.0, Vector3(-0.75, 0, 0))
		s.box(-94, -42, 188, 48, 16, 8, WOOD.lightened(0.04), Finish.WOOD, 1.4)
		s.box(-80, -34, 160, 34, 17.4, 4, WOOD.lightened(0.10), Finish.WOOD, 1.6)
		for pile: int in 3:
			for i: int in [17, 24, 13][pile]:
				s.box([-80.0, 38.0, -42.0][pile] + 2.5 * sin(i * 2.3 + pile), -50 - i * 3.4, 36, 3.2, 14 + sin(i * 1.7), 18, PAPERS[i % 3], Finish.CLOTH, 0.5, 0.03 * sin(i * 3.1))
		s.drum(-2, -56, 12, 5, 9, Color(0.24, 0.34, 0.40), Finish.METAL, 1.0)
		for i: int in 3:
			s.rod(-3 + i * 2, -58, -5 + i * 4, -74, 12, 0.8, [RED, GOLD, BLUE][i], Finish.SHELL))
	for i: int in 2:
		p.sheet(8 + i * 20, -46, 26, 16, 0.1 - i * 0.22, LINEN)
		p.place(Vector2(8 + i * 20, -46), 0.1 - i * 0.22)
		_lines(p, -10, -4, 18, 3, 3.0)
	p.place()
	p.sheet(56, -139, 30, 14, -0.08, Color(1, 0.94, 0.66))
	p.words("400", 56, -134, 12, RED, 40)


static func _mailbox(p: ScenePainter) -> void:
	p.town(-56)
	p.shadow(0, -6, 44)
	p.stage("briefkasten", func(s: StageModel) -> void:
		var yellow: Color = Color(0.92, 0.70, 0.10)
		s.box(-6, -72, 12, 68, -4, 12, STEEL.darkened(0.25), Finish.METAL, 1.4)
		s.box(-18, -8, 36, 6, 6, 26, Color(0.42, 0.40, 0.37), Finish.ROCK, 2.0)
		s.box(-46, -160, 90, 98, 8, 34, yellow, Finish.METAL, 4.0)
		s.slab(0, -164, -8, Vector3(48, 5, 21), yellow.lightened(0.08), Finish.METAL, 3.0)
		s.box(-39, -153, 76, 16, 9, 4, yellow.darkened(0.25), Finish.METAL, 2.0)
		s.box(-36, -150, 70, 10, 9.6, 4, INK, Finish.METAL, 1.0)
		s.box(-40, -118, 80, 52, 9.0, 3, yellow.lightened(0.04), Finish.METAL, 2.0)
		s.box(26, -80, 9, 9, 10, 3, STEEL, Finish.METAL, 2.0)
		s.hoop(-4, -88, 11, 9, 1.8, INK) # The post horn.
		s.rod(-4, -97, 16, -97, 11, 1.6, INK)
		s.rod(-12, -84, -28, -82, 11, 1.8, INK, Finish.METAL, 7.4)
		for i: int in 6:
			s.ball(-41 + i % 2 * 80, -156 + i / 2 * 45, 8.6, Vector3(1.6, 1.6, 1.2), STEEL, Finish.METAL)
		for i: int in 5: # Rust where the rain has asked questions, too.
			s.ball(-38 + i * 17, -64 - i % 2 * 4, 8, Vector3(5, 3.4, 1), Color(0.50, 0.27, 0.10), Finish.ROCK))
	for i: int in 5:
		p.sheet(-26 + i * 12, -139 + (i * 3) % 5, 14, 16 + (i * 3) % 7, -0.3 + i * 0.15, PAPERS[i % 2])
	for i: int in 6:
		p.sheet(-76 + i * 16, -8 - i % 2 * 7, 20, 12, i * 1.1, PAPERS[i % 3])
	p.sheet(45, -34, 62, 50, 0.12, LINEN)
	p.place(Vector2(46, -34), 0.12)
	p.words(Language.t("Soll ich aufhören?"), -1, -11, 7, INK, 60)
	for i: int in 2:
		p.frame(-22, -3 + i * 13, 9, 9, INK, 1.2)
		p.words([Language.t("Ja"), Language.t("Nein")][i], 6, 5 + i * 13, 9, INK, 30)
	p.path([-21, 1, -18, 5, -12, -5], RED, 2.0)
	p.place()


static func _plaque(p: ScenePainter) -> void:
	p.stage("gedenktafel", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -8, 6, Color(0.56, 0.50, 0.41), Finish.MASONRY, 0.4)
		var bronze: Color = Color(0.40, 0.29, 0.15)
		s.box(-68, -170, 136, 122, 0, 6, bronze.lightened(0.08), Finish.METAL, 3.0)
		s.box(-62, -164, 124, 110, 1.4, 6, bronze.darkened(0.15), Finish.METAL, 2.0)
		for i: int in 4:
			s.ball(-63 + i % 2 * 126, -165 + i / 2 * 112, 1, Vector3(3.4, 3.4, 2.4), GOLD, Finish.METAL)
		# The Minster as it was, in relief.
		s.box(-39, -84, 22, 25, 3.6, 3, GOLD, Finish.METAL, 0.8)
		s.box(-35, -102, 14, 20, 4.2, 3, GOLD, Finish.METAL, 0.8)
		s.rod(-28, -100, -28, -130, 2, 4.4, GOLD, Finish.METAL, 0.4)
		for x: float in [-37.0, -19.0]:
			s.rod(x, -82, x, -94, 2.4, 1.6, GOLD, Finish.METAL, 0.3)
		s.box(-50, -72, 12, 13, 3.2, 3, GOLD.darkened(0.1), Finish.METAL, 0.8)
		s.rod(-54, -136, 54, -151, 3, 0.9, Color(0.86, 0.84, 0.76), Finish.ROCK)
		s.slab(0, -4, 6, Vector3(94, 12, 3), Color(0.40, 0.37, 0.33), Finish.TILES, 0.6, Vector3(-0.6, 0, 0)))
	for side: float in [0.0, 1.0]:
		p.words(Language.t("HÖCHSTER KIRCHTURM"), 0.6 * (1.0 - side), -145.4 - 0.6 * side, 11, INK if side == 0.0 else GOLD.lightened(0.1), 122)
		p.words(Language.t("DER WELT"), 0.6 * (1.0 - side), -132.4 - 0.6 * side, 11, INK if side == 0.0 else GOLD.lightened(0.1), 122)
		p.words("161,53", 22.6 - 0.6 * side, -101.4 - 0.6 * side, 18, INK if side == 0.0 else GOLD.lightened(0.1), 80)
		p.words("1890 - 2025", 22.6 - 0.6 * side, -85.4 - 0.6 * side, 10, INK if side == 0.0 else GOLD.lightened(0.1), 80)
	p.line(-54, -136, 54, -151, Color(0.86, 0.84, 0.76, 0.8), 1.4)
	p.words(Language.t("wir reden nicht darüber"), 22, -68, 7, Color(0.92, 0.90, 0.84), 82, false)
	for i: int in 5:
		_grave_light(p, -58 + i * 29, -8 - i % 2 * 5)


static func _grave_light(p: ScenePainter, x: float, y: float) -> void:
	p.shadow(x, y, 9, 2.5)
	p.piece("grablicht", func(s: StageModel) -> void:
		s.drum(0, -17, 0, 6.4, 17, Color(0.80, 0.13, 0.10), Finish.GLASS, 1.6)
		s.drum(0, -2, 0, 7, 3, GOLD.darkened(0.2), Finish.METAL, 1.0)
		s.drum(0, -21, 0, 7, 4, GOLD.darkened(0.1), Finish.METAL, 1.2)
		s.rod(0, -21, 0, -26, 0, 3.4, GOLD.darkened(0.1), Finish.METAL, 1.4)
		s.hoop(0, -28, 0, 2.4, 0.7, GOLD), x, y, Vector3(9, 33, 4))
	p.glow(x, y - 10, 18, Color(1.0, 0.45, 0.15, 0.45))
	p.oval(x, y - 8, 2, 4 + p.sway(9.0, x), Color(1.0, 0.80, 0.40))


static func _chalk(p: ScenePainter) -> void:
	p.stage("tatort", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -8, 6, Color(0.42, 0.40, 0.39), Finish.MASONRY, 0.4)
		for i: int in 20: # Pebbles and glass
			s.ball(-88 + (i * 53) % 176, -196 + (i * 71) % 190, -2, Vector3(2.4, 1.8, 1.8) * (0.5 + 0.7 * Painter.noise(Vector2i(i, 1))), Color(0.50, 0.47, 0.44), Finish.ROCK))
	var white: Color = Color(0.94, 0.93, 0.88)
	p.place(Vector2(8, -116), 0.25)
	for i: int in 2:
		var tone: Color = Color(white, 0.35 if i == 0 else 0.9)
		p.ring(0, -52, 12, tone, 5.0 - i * 2.4)
		p.path([-5, -41, -10, -36, -34, -46, -40, -38, -14, -22, -12, 4, -26, 42, -18, 48, 0, 14, 16, 46, 26, 42, 12, 4, 12, -22, 34, -58, 28, -64, 8, -38, 5, -41], tone, 5.0 - i * 2.4)
	p.place()
	p.oval(4, -128, 17, 11, Color(ScenePainter.BLOOD.darkened(0.3), 0.55))
	# He had been sweeping.
	p.piece("besen", _broom, 48, -110, Vector3(18, 80, 80), 1.0, 0.13)
	p.stage("spurensicherung", func(s: StageModel) -> void:
		s.slab(-72, -34, 6, Vector3(14, 9, 2), BLUE.lightened(0.1), Finish.METAL, 1.4, Vector3(-0.5, 0, 0.1))
		s.box(-86, -44, 28, 5, 6, 5, BLUE.darkened(0.1), Finish.METAL, 1.4, -0.1)
		s.rod(-60, -40, -42, -53, 8, 2.4, BLUE.darkened(0.2), Finish.METAL, 1.8)
		for i: int in 9:
			s.ball(-78 + (i * 5) % 16, -36 + (i * 7) % 9, 11, Vector3(2.6, 1.4, 1.4), ScenePainter.LEAF, Finish.LEATHER)
		for i: int in 2:
			var x: float = 46.0 + i * 24.0
			var y: float = -16.0 - i * 12.0
			s.slab(x, y - 8, 10, Vector3(9, 11, 1.2), GOLD, Finish.SHELL, 1.0, Vector3(-0.35, 0, -0.1 + i * 0.2))
			s.slab(x, y - 7, 3, Vector3(9, 11, 1.2), GOLD.darkened(0.3), Finish.SHELL, 1.0, Vector3(0.4, 0, -0.1 + i * 0.2)))
	for i: int in 2:
		p.words(str(i + 1), 46.0 + i * 24.0, -19.0 - i * 12.0, 14, INK, 18)


static func _broom(s: StageModel) -> void:
	s.rod(0, -74, 0, 40, 0, 2.0, WOOD.lightened(0.22), Finish.WOOD)
	s.box(-13, 38, 26, 7, 3, 7, WOOD.lightened(0.1), Finish.WOOD, 1.6)
	for i: int in 14:
		s.rod(-12 + i * 1.85, 44, -14 + i * 2.2, 62 + i % 3, i % 3 * 1.6 - 1, 1.3, Color(0.76, 0.60, 0.26).darkened(0.08 * (i % 3)), Finish.HAIR, 1.0)


static func _reader(p: ScenePainter) -> void:
	p.town(-74)
	p.shadow(0, -8, 74, 8)
	p.piece("parkbank|kurier", StageProps.bench.bind(WOOD.lightened(0.14)), 0, -6, Vector3(82, 90, 8), 1.0)
	p.bones("lap", {"coat": "#6a5a44", "trousers": "#3c3a3e", "shoes": "#2a1c12", "hat": "#4a3a28", "hatkind": "cap", "glasses": true}, 0, -8, 2.9, 0.0)
	var rustle: float = p.sway(1.6) * 1.2
	p.shape([-49, -84 + rustle, 3, -78, 53, -85 - rustle, 53, -21, 3, -15, -49, -21], Color(0, 0, 0, 0.35))
	p.worn([-52, -88 + rustle, -26, -86.5, 0, -82, 0, -20, -28, -24.5, -50, -26 + rustle], LINEN.darkened(0.02))
	p.worn([52, -88 - rustle, 26, -86.5, 0, -82, 0, -20, 28, -24.5, 50, -26 - rustle], LINEN.darkened(0.12))
	p.shape([-6, -83, 0, -82, 0, -20, -6, -21], Color(0, 0, 0, 0.16))
	p.shape([4, -82.6, 0, -82, 0, -20, 4, -20.6], Color(1, 1, 1, 0.20))
	p.path([-51, -56 + rustle, -24, -55, 0, -51, 24, -55, 51, -56 - rustle], Color(0, 0, 0, 0.22), 1.2)
	p.words(Language.t("Südwest-Kurier"), -25, -73, 8, INK, 50)
	p.rect(-46, -68, 20, 17, Color(0.45, 0.44, 0.40))
	p.ring(-36, -60, 5.5, Color(0.20, 0.30, 0.18), 3.0)
	_lines(p, -22, -66, 18, 4, 4.0)
	_lines(p, -46, -46, 42, 5, 4.0)
	for i: int in 6:
		var at: Vector2 = Vector2(5 + (i % 2) * 22, -77 + (i / 2) * 18)
		p.frame(at.x, at.y, 19, 15, INK, 1.4)
		p.words("✝", at.x + 9.5, at.y + 9, 8, INK, 18, false)
		p.line(at.x + 4, at.y + 12, at.x + 15, at.y + 12, INK, 0.8)
	p.stage("lesefinger", func(s: StageModel) -> void:
		for side: float in [-1.0, 1.0]:
			for i: int in 4:
				s.rod(54 * side, -54 + i * 4.4, 46 * side, -54.4 + i * 4.4, 20, 1.5, ScenePainter.BONE, Finish.SHELL)
				s.rod(46 * side, -54.4 + i * 4.4, 40 * side, -52.6 + i * 4.4, 21, 1.3, ScenePainter.BONE, Finish.SHELL, 1.0)
				s.ball(46 * side, -54.4 + i * 4.4, 21, Vector3(1.8, 1.8, 1.6), ScenePainter.BONE, Finish.SHELL))


static func _plinth(p: ScenePainter) -> void:
	p.town(-60)
	p.shadow(0, -6, 58, 8)
	p.stage("sockel", func(s: StageModel) -> void:
		var stone: Color = Color(0.66, 0.61, 0.53)
		s.box(-54, -18, 108, 16, 18, 40, stone.darkened(0.12), Finish.PLASTER, 2.0)
		s.box(-46, -27, 92, 11, 14, 34, stone.darkened(0.04), Finish.PLASTER, 2.4)
		s.box(-35, -110, 70, 86, 10, 28, stone, Finish.PLASTER, 1.6)
		s.box(-40, -115, 80, 7, 13, 34, stone.lightened(0.03), Finish.PLASTER, 2.4)
		s.box(-45, -122, 90, 9, 16, 40, stone.lightened(0.06), Finish.PLASTER, 2.4)
		s.box(-30, -94, 60, 38, 11.4, 3, GOLD.darkened(0.15), Finish.METAL, 1.4)
		for i: int in 4:
			s.ball(-26.6 + i % 2 * 53, -90.6 + i / 2 * 31, 12, Vector3(1.4, 1.4, 1), INK, Finish.METAL)
		# Where he used to be, there are only two feet.
		for side: float in [-1.0, 1.0]:
			s.rod(10 * side, -123, 10 * side + 1.4, -133, 2, 2.0, GOLD, Finish.METAL, 1.6)
			for i: int in 3:
				s.rod(10 * side, -123, 10 * side + (i - 1) * 7, -121, 2, 1.7, GOLD, Finish.METAL, 1.0, 10)
			s.rod(10 * side, -123, 10 * side - 1, -124, 2, 1.6, GOLD, Finish.METAL, 1.0, -5)
		for i: int in 5: # What a landing leaves behind
			s.ball(-22 + i * 11, -122 + i % 2 * 5, 15, Vector3(3.4, 2.2 + i % 2 * 2, 2), Color(0.90, 0.89, 0.84), Finish.WET))
	p.words(Language.t("DER ULMER SPATZ"), 0, -78, 8, INK, 54)
	p.words(Language.t("bitte nicht füttern"), 0, -67, 6, INK, 54)
	# His outline, for those who remember him.
	p.model("umriss", ThingModel.build.bind("sparrow", Color(0.95, 0.90, 0.75)), 0, -120, 2.4, -0.7, 0.0, Vector2(34, 50), false, "", Color(1.0, 0.92, 0.7, 0.20 + 0.06 * p.sway(1.5)))
	p.words("?", 0, -146, 26, Color(1.0, 0.9, 0.6, 0.6 + 0.2 * p.sway(1.5)), 50)
	for i: int in 3:
		p.piece("goldfeder", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(6.4, 2.2, 0.8), GOLD, Finish.METAL)
			s.rod(-9, 0, 5, 0, 0.8, 0.5, GOLD.lightened(0.2), Finish.METAL, 0.2), -62 + i * 14, -14 + i % 2 * 6, Vector3(11, 4, 4), 1.0, i * 0.8)


static func _poster(p: ScenePainter) -> void:
	p.stage("plakatwand", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -12, 6, Color(0.50, 0.38, 0.30), Finish.MASONRY, 0.4)
		s.box(-78, -194, 156, 168, -4, 8, WOOD.darkened(0.1), Finish.WOOD, 2.0)
		s.box(-71, -187, 142, 154, -3, 4, WOOD.darkened(0.35), Finish.BOARDS, 0.6)
		s.drum(-44, -18, 8, 13, 16, Color(0.40, 0.44, 0.46), Finish.METAL, 1.4)
		for i: int in 5:
			s.rod(-44, -16, -58 + i * 8, -34 - i % 2 * 5, 10, 0.8, Color(0.28, 0.40, 0.20), Finish.GRASS)
			for k: int in 5:
				var way: Vector2 = Vector2.from_angle(k * TAU / 5.0) * 3.2
				s.ball(-58 + i * 8 + way.x, -36 - i % 2 * 5 + way.y, 12, Vector3(2.4, 2.4, 1.4), [RED, GOLD, LINEN, Color(0.55, 0.34, 0.66), RED][i], Finish.CLOTH))
	p.worn([-66, -182, 66, -182, 66, -62, 48, -38, -66, -38], LINEN)
	p.worn([-66, -182, 66, -182, 66, -148, -66, -148], INK)
	p.words("HILLER & SÖHNE", 0, -160, 16, GOLD, 128)
	p.thing("coffin", 14, -72, 2.2, -0.75, 0.0, WOOD)
	p.person({"kind": "person", "coat": "#1c1b20", "hat": "#141318", "hatkind": "top", "skin": "#dcc0a4", "hair": "#2a2420", "beard": "moustache", "wear": "tie", "scarf": "#6a1c1c"}, -44, -62, 1.55, 0.3)
	p.words(Language.t("Sie liegen uns am Herzen."), -4, -48, 9, INK, 118)
	p.piece("stoerer", func(s: StageModel) -> void:
		for i: int in 12:
			s.slab(cos(i * TAU / 12.0) * 17, sin(i * TAU / 12.0) * 13, 0, Vector3(4.4, 4.4, 1), RED, Finish.SHELL, 0.8, Vector3(0, 0, PI / 4.0 - i * TAU / 12.0))
			s.melt(0.5)
		s.ball(0, 0, 0, Vector3(20, 15, 2), RED, Finish.SHELL), 40, -134, Vector3(26, 22, 22), 1.0, 0.2)
	p.place(Vector2(40, -134), 0.2)
	p.words(Language.t("NUR NOCH"), 0, -2, 7, LINEN, 40)
	p.words("3", 0, 10, 13, LINEN, 40)
	p.place()
	p.worn([66, -62, 48, -38, 46, -58], Color(0.72, 0.68, 0.58))
	p.line(46, -58, 66, -62, LINEN.lightened(0.3), 0.8)


static func _predecessor(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.05, 0.05, 0.05), Color(0.20, 0.17, 0.14))
	p.stage("stollen", func(s: StageModel) -> void:
		var rock: Color = Color(0.34, 0.29, 0.24)
		s.slab(0, -20, 0, Vector3(96, 34, 2), rock.darkened(0.1), Finish.ROCK, 0.4, Vector3(-0.7, 0, 0))
		for i: int in 20: # The tunnel, getting smaller towards the back.
			var a: float = PI + 0.25 + i % 10 * (PI - 0.5) / 9.0
			var near: bool = i < 10
			s.ball(cos(a) * (92.0 if near else 70.0), -80 + sin(a) * (112.0 if near else 88.0), -10 if near else -40, Vector3(28, 24, 22), rock if near else rock.darkened(0.35), Finish.ROCK)
		for x: float in [-74.0, 74.0]:
			s.rod(x, -172, x * 1.04, 4, 6, 6, WOOD.darkened(0.08), Finish.WOOD)
			s.rod(x, -140, x * 0.74, -170, 6, 3.4, WOOD.darkened(0.16), Finish.WOOD)
		s.rod(-90, -174, 90, -178, 6, 6.6, WOOD.darkened(0.02), Finish.WOOD)
		s.rod(-52, -150, -44, -40, -26, 4, WOOD.darkened(0.4), Finish.WOOD)
		s.rod(54, -150, 48, -40, -26, 4, WOOD.darkened(0.4), Finish.WOOD)
		s.rod(-58, -152, 60, -152, -26, 4, WOOD.darkened(0.4), Finish.WOOD)
		s.rod(66, -6, 78, -66, 14, 1.8, WOOD.lightened(0.15), Finish.WOOD) # A spade, worn down to the handle.
		s.slab(65, -2, 15, Vector3(8, 9, 1.4), STEEL.darkened(0.1), Finish.METAL, 1.2, Vector3(0, 0, -0.2)))
	p.fade(-200, -100, Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.0))
	p.glow(-40, -40, 80, Color(1.0, 0.7, 0.3, 0.28 + 0.04 * p.sway(8.0)))
	p.shadow(10, -10, 50, 8)
	p.bones("lap", {"coat": "#5a6a4a", "trousers": "#4a4438", "shoes": "#7a4a22", "hat": "#d8a020", "hatkind": "helmet"}, 12, -10, 2.7, -0.35)
	p.thing("lantern", -46, -8, 2.0, 0.3, 0.0, Color(0.36, 0.32, 0.26))
	p.sheet(-2, -61, 30, 22, -0.16, LINEN)
	p.place(Vector2(-2, -62), -0.16)
	_lines(p, -11, -5, 21, 4, 4.0)
	p.place()
	if fmod(p.time, 6.0) < 5.0:
		p.glow(50, -146, 9, Color(1.0, 0.95, 0.7, 0.4))
		p.oval(50, -146, 1.6, 1.6, Color(1.0, 0.96, 0.8))


static func _sheet_on_wall(p: ScenePainter) -> void:
	p.room(Color(0.54, 0.63, 0.61), -36, Color(0.34, 0.35, 0.35), Finish.PLASTER, Finish.TILES)
	p.words("Data-AL", 34, -176, 16, Color(0.12, 0.34, 0.34), 90)
	p.stage("teekueche", func(s: StageModel) -> void:
		s.box(-94, -46, 188, 6, 14, 30, Color(0.74, 0.58, 0.40), Finish.WOOD, 1.6)
		s.box(-90, -40, 180, 44, 8, 20, Color(0.80, 0.82, 0.80), Finish.SHELL, 1.0)
		for i: int in 4:
			s.box(-86 + i * 44, -36, 40, 40, 9.4, 3, Color(0.86, 0.88, 0.86), Finish.SHELL, 1.6)
			s.rod(-72 + i * 44, -30, -60 + i * 44, -30, 11, 1.2, STEEL)
		var phone: Color = Color(0.92, 0.92, 0.88)
		s.box(42, -136, 38, 56, -6, 12, phone, Finish.SHELL, 4.0)
		s.box(46, -114, 30, 30, -5, 4, phone.darkened(0.12), Finish.SHELL, 2.0)
		for i: int in 12:
			s.box(47.4 + (i % 3) * 9.4, -112 + (i / 3) * 6.8, 7.4, 5, -3.4, 3, INK.lightened(0.12), Finish.SHELL, 1.0)
		s.rod(48, -128, 74, -128, 2, 3.4, INK.lightened(0.05), Finish.SHELL)
		for x: float in [48.0, 74.0]:
			s.ball(x, -126, 1, Vector3(5.6, 5, 5), INK.lightened(0.05), Finish.SHELL)
		var way: Array[Vector2] = [Vector2(76, -92), Vector2(82, -74), Vector2(72, -60), Vector2(80, -46)]
		for i: int in 3:
			s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 0, 1.2, INK, Finish.LEATHER)
		for i: int in 6:
			_mug_at(s, -70 + i * 20, -47, [LINEN, Color(0.18, 0.62, 0.62), RED][i % 3]))
	p.sheet(-17, -112, 98, 112, -0.04, Color(0.97, 0.96, 0.90))
	p.place(Vector2(-14, -108), -0.04)
	p.words(Language.t("Tag neun."), -2, -42, 13, BLUE, 92, false)
	p.words(Language.t("2300 Praxen erreicht."), -2, -28, 8, BLUE, 92, false)
	p.words(Language.t("Verratet dem Spatz nicht,"), -2, -14, 8, RED, 94, false)
	p.words(Language.t("wo es wehtut."), -2, -4, 8, RED, 94, false)
	_lines(p, -42, 10, 78, 5, 8.0, BLUE)
	p.place()
	for x: float in [-60.0, 24.0]:
		p.piece("reisszwecke", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(3.4, 3.4, 2.4), RED, Finish.GLASS), x, -164 if x < 0.0 else -167, Vector3(5, 5, 5))


static func _mug_at(s: StageModel, x: float, y: float, color: Color) -> void:
	s.drum(x, y - 16, 6, 7, 16, color, Finish.GLASS, 1.6)
	s.drum(x, y - 16.6, 6, 5.8, 1.4, Color(0.22, 0.13, 0.07), Finish.GLASS, 0.4)
	s.hoop(x + 8, y - 8, 6, 4, 1.2, color, Finish.GLASS)


static func _doorman(p: ScenePainter) -> void:
	p.room(Color(0.52, 0.57, 0.57), -30, Color(0.32, 0.33, 0.33), Finish.PLASTER, Finish.TILES)
	p.stage("empfang", func(s: StageModel) -> void:
		s.box(-76, -192, 70, 166, -9, 8, LINEN, Finish.WOOD, 2.0)
		s.box(-69, -185, 56, 160, -7, 7, Color(0.06, 0.07, 0.08), Finish.CLOTH, 0.6)
		s.slab(-60, -103, 4, Vector3(15, 80, 2), Color(0.72, 0.56, 0.38), Finish.WOOD, 1.0, Vector3(0, 0.9, 0))
		for y: float in [-138.0, -66.0]:
			s.slab(-59, y, 6.6, Vector3(10, 26, 1.4), Color(0.66, 0.50, 0.33), Finish.WOOD, 1.0, Vector3(0, 0.9, 0))
		s.ball(-49, -98, -4, Vector3(3, 3, 3), FigureModel.BRASS, Finish.METAL)
		s.slab(16, -14, 14, Vector3(36, 9, 1.4), Color(0.42, 0.20, 0.18), Finish.CLOTH, 1.0, Vector3(-0.7, 0, 0))
		s.box(58, -188, 26, 26, -10, 4, Color(0.24, 0.42, 0.34), Finish.METAL, 1.4)
		s.rod(66, -170, 76, -178, -6, 1.6, LINEN, Finish.SHELL))
	p.shadow(16, -12, 32)
	p.thing("robot", 18, -12, 3.3, -0.15, 0.0, Color(0.86, 0.87, 0.86))
	for i: int in 4:
		p.path([12 + i * 5, -166 + i * 4, 28 + i * 6, -152 + i * 2, 44 + i * 3, -164], Color(0.85, 0.85, 0.85, 0.35), 0.8)
	p.piece("preisschild", func(s: StageModel) -> void:
		s.box(-26, -15, 52, 30, 2, 3, Color(0.97, 0.82, 0.18), Finish.SHELL, 1.4)
		s.slab(-26, 0, 0.5, Vector3(10.4, 10.4, 1.5), Color(0.97, 0.82, 0.18), Finish.SHELL, 1.4, Vector3(0, 0, PI / 4.0))
		s.hoop(-33, 0, 2.6, 2.6, 0.8, STEEL)
		s.rod(-34, -1, -40, -14, 3, 0.5, LINEN, Finish.CLOTH), 56, -92, Vector3(44, 24, 24), 1.0, 0.18)
	p.place(Vector2(56, -92), 0.18)
	p.words("19,90", 0, 3, 14, RED, 50)
	p.words(Language.t("mit Akkuschrauber"), 0, 11, 5, INK, 50)
	p.place()
	if fmod(p.time, 4.0) < 0.12:
		p.oval(20, -146, 3, 3, Color(0.4, 0.9, 1.0))


static func _time_clock(p: ScenePainter) -> void:
	p.room(Color(0.47, 0.50, 0.45), -20, Color(0.28, 0.28, 0.27), Finish.PLASTER, Finish.TILES)
	p.stage("stechuhr", func(s: StageModel) -> void:
		var case: Color = Color(0.38, 0.44, 0.44)
		s.box(-46, -186, 80, 120, 0, 20, case, Finish.METAL, 4.0)
		s.plate(-6, -152, 1, 27, 2, FigureModel.BRASS)
		s.plate(-6, -152, 2, 24.6, 2, LINEN, Finish.SHELL)
		for i: int in 12:
			var way: Vector2 = Vector2.from_angle(i * TAU / 12.0)
			s.rod(-6 + way.x * 19, -152 + way.y * 19, -6 + way.x * 22, -152 + way.y * 22, 4, 0.8, INK)
		for i: int in 2:
			s.box(-36 + i * 32, -120, 30, 21, 2, 6, [Color(0.24, 0.56, 0.30), RED][i], Finish.SHELL, 3.0)
		s.box(-34, -92, 56, 10, 2, 5, STEEL, Finish.METAL, 2.0)
		s.box(-30, -89.4, 48, 4, 3, 5, INK, Finish.METAL, 0.8)
		for i: int in 4:
			s.ball(-42 + i % 2 * 72, -182 + i / 2 * 112, 0.6, Vector3(1.8, 1.8, 1.4), STEEL, Finish.METAL)
		for y: int in 3:
			for x: int in 9:
				s.box(-82 + x * 19, -58 + y * 18, 15, 16, -7 + y, 2, [Color(0.94, 0.86, 0.64), Color(0.86, 0.76, 0.54)][(x + y) % 2], Finish.CLOTH, 0.4)
			s.box(-86, -48 + y * 18, 174, 7, -3 + y, 6, STEEL.darkened(0.2), Finish.METAL, 1.2))
	for y: int in 3:
		for x: int in 9:
			p.line(-80 + x * 19, -53 + y * 18, -70 + x * 19, -53 + y * 18, BLUE, 1.2)
	p.words(Language.t("KOMMEN"), -21, -107, 6, LINEN, 26)
	p.words(Language.t("GEHEN"), 11, -107, 6, LINEN, 26)
	# There is a cover on one of them. It is locked.
	p.rect(-6, -122, 34, 25, Color(0.85, 0.95, 1.0, 0.25))
	p.frame(-6, -122, 34, 25, Color(0.95, 1.0, 1.0, 0.7), 1.0)
	p.path([-3, -119, 7, -113, 2, -101], Color(1, 1, 1, 0.8), 1.4)
	p.line(-6, -152, -18, -160, INK, 2.6)
	p.line(-6, -152, -6 + 2 * p.sway(3.0), -170, INK, 1.8)
	p.sheet(-6, -76, 28, 24, 0.0, Color(0.94, 0.86, 0.64))
	p.words(Language.t("KOMMEN"), -6, -70, 6, BLUE, 28)
	p.bones("stand", {"coat": "#4a6078"}, 66, -18, 2.4, -0.7)


static func _finished_goods(p: ScenePainter) -> void:
	p.room(Color(0.38, 0.38, 0.35), -70, Color(0.24, 0.23, 0.22), Finish.MASONRY)
	p.stage("band", func(s: StageModel) -> void:
		s.slab(-42, -118, 0, Vector3(54, 7, 9), INK.lightened(0.06), Finish.LEATHER, 5.0, Vector3(0, 0, -0.2))
		s.slab(-42, -112, 10, Vector3(54, 4, 1.4), STEEL.darkened(0.15), Finish.METAL, 1.0, Vector3(0, 0, -0.2))
		for i: int in 6:
			s.plate(-82 + i * 17, -120 + i * 3.4, 12, 4.4, 1.2, STEEL)
			s.ball(-82 + i * 17, -120 + i * 3.4, 13.4, Vector3(1.4, 1.4, 1.2), INK, Finish.METAL)
		s.rod(-70, -112, -70, -60, -4, 3, STEEL.darkened(0.25))
		s.rod(-94, -180, 94, -180, -10, 5, STEEL.darkened(0.3))
		s.box(24, -186, 40, 26, 0, 14, Color(0.72, 0.50, 0.14), Finish.METAL, 3.0)
		s.rod(44, -160, 44, -136, -6, 3, STEEL)
		s.rod(44, -136, 36, -126, -6, 2, STEEL, Finish.METAL, 1.4)
		s.rod(44, -136, 52, -126, -6, 2, STEEL, Finish.METAL, 1.4))
	var slide: float = fmod(p.time * 10.0, 60.0)
	_small_belt(p, -74 + slide, -134 + slide * 0.2, 0.8, 0.2)
	p.shadow(8, -6, 76, 8)
	p.stage("karton_hinten", func(s: StageModel) -> void:
		var board: Color = Color(0.72, 0.54, 0.32)
		s.box(-54, -100, 126, 60, -20, 2, board.darkened(0.35), Finish.CLOTH, 0.4)
		s.slab(8, -106, -26, Vector3(62, 12, 1), board, Finish.CLOTH, 0.6, Vector3(0.7, 0, 0)))
	for i: int in 7:
		_small_belt(p, -40 + i * 16, -90 - (i * 5) % 9, 1.0, -0.5 + i * 0.17)
	p.stage("karton", func(s: StageModel) -> void:
		var board: Color = Color(0.72, 0.54, 0.32)
		s.box(-58, -84, 126, 82, 16, 3, board, Finish.CLOTH, 1.0)
		s.slab(72, -46, 0, Vector3(1.6, 41, 17), board.darkened(0.12), Finish.CLOTH, 0.6)
		s.slab(5, -78, 24, Vector3(62, 11, 1), board.lightened(0.08), Finish.CLOTH, 0.6, Vector3(-0.9, 0, 0))
		s.box(-4, -72, 18, 70, 17, 2, Color(0.84, 0.70, 0.46), Finish.SHELL, 0.4)
		for i: int in 5:
			s.rod(-50 + i * 25, -4, -46 + i * 25, -12 - i % 2 * 5, 16.6, 0.5, board.darkened(0.35), Finish.CLOTH))
	p.words(Language.t("FERTIGWARE"), 5, -34, 18, INK, 120)
	p.words("⬆ ⬆", 46, -12, 13, INK, 40, false)


static func _small_belt(p: ScenePainter, x: float, y: float, s: float, turn: float) -> void:
	p.piece("bandl", func(m: StageModel) -> void:
		m.box(-17, -5, 34, 9, 5, 10, INK.lightened(0.08), Finish.LEATHER, 4.4)
		for i: int in 3:
			m.plate(-10 + i * 10, -0.6, 5.4, 2.8, 1, STEEL)
		for side: float in [-1.0, 1.0]:
			m.rod(10 * side, 3, 11 * side, 11, 3, 1.3, STEEL.darkened(0.1))
			m.rod(10 * side, 3, 11 * side, 11, -3, 1.3, STEEL.darkened(0.2)), x, y, Vector3(20, 14, 14), s, turn)


static func _notice(p: ScenePainter) -> void:
	p.room(Color(0.50, 0.46, 0.37), -30, Color(0.30, 0.27, 0.22), Finish.PLASTER, Finish.WOOD)
	p.stage("anschlag", func(s: StageModel) -> void:
		s.box(-82, -190, 100, 142, -6, 8, WOOD.darkened(0.05), Finish.WOOD, 2.4)
		s.box(-75, -183, 86, 128, -5, 4, Color(0.62, 0.44, 0.27), Finish.GRASS, 0.6)
		s.box(18, -66, 68, 8, 16, 34, WOOD.lightened(0.15), Finish.WOOD, 2.0)
		s.box(22, -58, 60, 62, 12, 26, WOOD, Finish.WOOD, 1.4)
		s.box(26, -52, 52, 30, 13.4, 3, WOOD.lightened(0.1), Finish.WOOD, 1.4)
		s.box(26, -18, 52, 20, 13.4, 3, WOOD.lightened(0.06), Finish.WOOD, 1.4)
		s.ball(52, -9, 14, Vector3(3, 2.4, 2), FigureModel.BRASS, Finish.METAL)
		for x: float in [-88.0, 46.0]:
			s.rod(x, -176, x, -176, -10, 2, FigureModel.BRASS, Finish.METAL, 2, -4)
		s.box(34, -182, 4, 40, -12, 3, STEEL, Finish.METAL, 1.0)
		s.rod(36, -178, 36, -178, -10, 1.6, FigureModel.BRASS, Finish.METAL, 1.6, 0)
		s.box(26, -176, 52, 30, -10, 6, Color(0.30, 0.42, 0.34), Finish.CLOTH, 6.0))
	p.sheet(-32, -119, 76, 118, 0.0, LINEN)
	p.shape([-32, -172, -44, -166, -42, -154, -32, -148, -22, -154, -20, -166], Color(0.20, 0.42, 0.72))
	p.shape([-32, -172, -38, -164, -32, -156, -26, -164], Color.WHITE)
	p.words(Language.t("Der Staat besteht"), -32, -136, 8, INK, 74)
	p.words(Language.t("weiter."), -32, -126, 8, INK, 74)
	_lines(p, -62, -114, 60, 5, 6.0)
	p.words(Language.t("Mütze: heute Huber"), -32, -72, 8, BLUE, 74, false)
	p.skull({"hat": "#2f4a3a", "hatkind": "cap"}, 50, -64, 3.6, -0.3)
	p.words("Meier", 52, -31, 11, GOLD, 60)


static func _columns(p: ScenePainter) -> void:
	p.stage("saeulenhalle", func(s: StageModel) -> void:
		var wall: Color = Color(0.80, 0.70, 0.54)
		s.box(-94, -206, 188, 170, -40, 6, wall, Finish.PLASTER, 0.4)
		s.slab(0, -16, 0, Vector3(96, 32, 2), Color(0.60, 0.46, 0.32), Finish.TILES, 0.4, Vector3(-0.7, 0, 0))
		s.box(-94, -206, 188, 14, -20, 16, wall.lightened(0.1), Finish.PLASTER, 3.0)
		for i: int in 2:
			s.ball(-32 + i * 62, -128, -36, Vector3(15, 24, 3), Color(0.46, 0.60, 0.70), Finish.CLOTH)
			s.hoop(-32 + i * 62, -128, -36, 1, 1, GOLD)
		for i: int in 3:
			var x: float = [-66.0, 62.0, -4.0][i]
			var size: float = [0.72, 0.72, 1.25][i]
			var foot: float = [-34.0, -34.0, -4.0][i]
			var z: float = -20.0 if i < 2 else 8.0
			var marble: Color = Color(0.80, 0.50, 0.42)
			s.rod(x, foot - 148 * size, x, foot - 10 * size, z, 18 * size, marble, Finish.GLASS, 20 * size)
			s.stain()
			for v: int in 9: # The veins are painted on.
				var y: float = foot - 140.0 * size + v * 15.0 * size
				s.slab(x + 5 * sin(v * 2.0), y, z + 16 * size, Vector3(17 * size, 1.1 * size, 14), Color(0.96, 0.86, 0.80), Finish.GLASS, 0.0, Vector3(0, 0, 0.5 - v % 3 * 0.45))
			s.fresh()
			s.drum(x, foot - 8 * size, z, 27 * size, 8 * size, GOLD, Finish.METAL, 2.0)
			s.drum(x, foot - 13 * size, z, 23 * size, 6 * size, GOLD, Finish.METAL, 2.4)
			s.drum(x, foot - 154 * size, z, 22 * size, 8 * size, GOLD, Finish.METAL, 2.0)
			s.box(x - 27 * size, foot - 163 * size, 54 * size, 9 * size, z + 26 * size, 50 * size, GOLD, Finish.METAL, 2.0)
			for side: float in [-1.0, 1.0]:
				s.hoop(x + 21 * size * side, foot - 151 * size, z + 20 * size, 5.4 * size, 2.0 * size, GOLD.lightened(0.1))
		# Somebody knocked. It is wood.
		s.slab(-3, -88, 30, Vector3(15, 19, 6), WOOD.lightened(0.16), Finish.WOOD, 4.0, Vector3(0, 0, 0.2))
		s.ball(-4, -86, 36, Vector3(3.4, 5, 1.6), WOOD.darkened(0.3), Finish.WOOD)
		for i: int in 5:
			s.slab([-20.0, 14.0, -12.0, 10.0, 16.0][i], [-98.0, -104.0, -66.0, -70.0, -86.0][i], 30, Vector3(4.6, 3.4, 1.2), Color(0.80, 0.50, 0.42), Finish.SHELL, 0.8, Vector3(0.4, 0.5, i * 1.1))
		s.drum(40, -26, 26, 10, 20, STEEL, Finish.METAL, 1.4)
		s.drum(40, -27, 26, 8.6, 2, Color(0.80, 0.50, 0.42), Finish.WET, 0.4)
		s.rod(42, -24, 56, -54, 26, 1.6, WOOD.lightened(0.2), Finish.WOOD))


static func _bindings(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.24, 0.17, 0.12), Color(0.32, 0.23, 0.16))
	p.stage("bibliothek", func(s: StageModel) -> void:
		var covers: Array[Color] = [Color(0.56, 0.20, 0.16), Color(0.22, 0.38, 0.30), Color(0.24, 0.30, 0.50), Color(0.62, 0.43, 0.20), Color(0.42, 0.25, 0.37)]
		s.box(-94, -206, 188, 212, -22, 4, Color(0.24, 0.16, 0.11), Finish.BOARDS, 0.4)
		for y: int in 3:
			var x: float = -84.0
			for i: int in 12:
				var wide: float = 10.0 + Painter.noise(Vector2i(i, y)) * 6.0
				var high: float = 36.0 + Painter.noise(Vector2i(i, y + 5)) * 13.0
				if x + wide > 86.0:
					break
				var cover: Color = covers[(i * 3 + y) % 5]
				s.box(x, -150 + y * 60 - high, wide, high, 4, 18, cover, Finish.LEATHER, 2.6)
				s.stain()
				for k: int in 2:
					s.box(x - 1, [-142.0, -159.0][k] + y * 60 - (high if k == 0 else 0.0), wide + 2, 3 - k, 9, 8, GOLD, Finish.METAL, 0.0)
				# Hollow: only two covers and a spine, with the dark between them.
				s.box(x + 2, -152 + y * 60 - high, wide - 4, 5, 9, 30, INK, Finish.LEATHER, 0.0)
				s.fresh()
				x += wide + 1.0
			s.box(-94, -150 + y * 60, 188, 8, 8, 30, WOOD.lightened(0.10), Finish.WOOD, 1.6)
		s.rod(-94, -202, 94, -202, 6, 5, WOOD.lightened(0.10), Finish.WOOD))
	p.sheet(25, -56, 82, 88, 0.05, LINEN)
	p.place(Vector2(26, -58), 0.05)
	p.words(Language.t("LESELISTE"), -1, -28, 12, INK, 80)
	var people: Array = [Language.t("Faust: Bruder Jörg"), Language.t("Atlas: Schwester Rut"), Language.t("Kochbuch: Emil"), Language.t("Krimi: verstorben")]
	for i: int in 4:
		p.words(people[i], -1, -12 + i * 14, 8, INK if i < 3 else RED, 80, false)
	p.line(-34, 27, 32, 27, RED, 1.2)
	p.place()


static func _mermaid(p: ScenePainter) -> void:
	p.country(-80, Color(0.22, 0.28, 0.18))
	p.stage("blautopf", func(s: StageModel) -> void:
		var blue: Color = Color(0.10, 0.42, 0.66)
		for i: int in 3:
			s.m.disc(Vector3(0, 40 - i * 0.6, 0), 88 - i * 24, 3, 0.6, blue.lightened(0.14 * i), Finish.WATER, FigureModel.Join.NEW, Basis(Vector3.RIGHT, 0.22))
		for i: int in 22: # Stones all around
			var way: Vector2 = Vector2.from_angle(i * TAU / 22.0)
			s.ball(way.x * 88, -40 + way.y * 33, way.y * 20, Vector3(9, 5, 6) * (0.7 + 0.5 * Painter.noise(Vector2i(i, 2))), Color(0.48, 0.46, 0.40), Finish.ROCK)
		for x: float in [-49.0, 47.0]:
			s.box(x - 4, -166, 8, 146, 6, 8, WOOD, Finish.WOOD, 1.4)
		for side: float in [-1.0, 1.0]:
			s.slab(39 * side, -184, 4, Vector3(42, 3.4, 13), Color(0.46, 0.26, 0.16), Finish.TILES, 1.0, Vector3(0, 0, -0.24 * side))
		s.box(-70, -178, 140, 100, 8, 5, WOOD.lightened(0.14), Finish.WOOD, 2.0)
		s.box(-62, -170, 124, 86, 9.4, 4, Color(0.80, 0.84, 0.76), Finish.PLASTER, 0.6)
		# The lady of the spring, who does not think any of it is funny.
		s.box(-62, -112, 124, 28, 11, 3, Color(0.28, 0.60, 0.72), Finish.WATER, 0.6)
		var scale: Color = Color(0.24, 0.58, 0.44)
		var tail: Array[Vector2] = [Vector2(-32, -104), Vector2(-18, -96), Vector2(-4, -100), Vector2(8, -95), Vector2(17, -101)]
		for i: int in 4:
			s.rod(tail[i].x, tail[i].y, tail[i + 1].x, tail[i + 1].y, 13, 6.0 - i, scale, Finish.TILES, 5.0 - i)
			s.melt(1.0)
		s.fresh()
		s.rod(17, -101, 27, -110, 13, 1.6, scale, Finish.TILES, 3.4)
		s.rod(17, -101, 28, -95, 13, 1.6, scale, Finish.TILES, 3.4)
		s.ball(-34, -136, 11, Vector3(12, 16, 4), Color(0.16, 0.36, 0.27), Finish.HAIR)
		for side: float in [-1.0, 1.0]:
			s.rod(-34 + 10 * side, -134, -34 + 13 * side, -108, 12, 3.6, Color(0.16, 0.36, 0.27), Finish.HAIR, 2.4)
			s.rod(-34 + 7 * side, -119, -34 + 1.0 * side, -108, 17, 2.2, Color(0.82, 0.86, 0.75), Finish.SKIN, 1.8)
		s.ball(-34, -112, 13, Vector3(8.6, 11, 5), Color(0.32, 0.62, 0.54), Finish.CLOTH)
		s.ball(-34, -136, 14, Vector3(7.6, 9.4, 5), Color(0.84, 0.88, 0.77), Finish.SKIN))
	for side: float in [-1.0, 1.0]:
		p.line(-34 + 3.4 * side - 1.6, -138, -34 + 3.4 * side + 1.6, -138, INK, 1.3)
	p.canvas.draw_arc(Vector2(-34, -128), 3, PI + 0.3, TAU - 0.3, 8, INK, 1.3)
	p.words(Language.t("DIE SCHÖNE LAU"), 20, -152, 10, INK, 72)
	p.words(Language.t("Bisher gelacht:"), 20, -138, 7, INK, 72)
	p.words("|| / 5", 20, -124, 11, RED, 72)
	for i: int in 3:
		var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
		p.ring(-12 + i * 14, -36 - 5 * t, 2 + 3 * t, Color(0.8, 0.95, 1.0, 0.7 * (1.0 - t)), 1.0)


static func _fallen_chair(p: ScenePainter) -> void:
	p.room(Color(0.32, 0.27, 0.27), -92, Color(0.36, 0.19, 0.17), Finish.WOOD, Finish.CLOTH)
	p.stage("vorstand", func(s: StageModel) -> void:
		s.box(-90, -190, 180, 70, -10, 4, INK, Finish.METAL, 1.0)
		s.box(-86, -186, 172, 62, -9, 3, Color(0.72, 0.52, 0.32), Finish.GLASS, 0.4)
		for i: int in 14: # What is left of the view
			var high: float = 10.0 + Painter.noise(Vector2i(i, 8)) * 22.0
			s.box(-86 + i * 12.3, -124 - high, 11.6, high, -8, 3, Color(0.34, 0.24, 0.18).lightened(0.05 * (i % 3)), Finish.PLASTER, 0.4)
		for i: int in 4:
			s.box(-90 + i * 58.4, -190, 5, 70, -5, 4, INK.lightened(0.1), Finish.METAL, 1.0))
	for i: int in 3:
		p.thing("chair", -58 + i * 34, -84, 1.35, 0.1, 0.0, Color(0.20, 0.14, 0.12))
		p.bones("lap", {"coat": ["#2c3038", "#3a3430", "#30363a"][i], "shirt": "#d8d0bc"}, -58 + i * 34, -72, 1.35, 0.1)
	p.stage("konferenz", func(s: StageModel) -> void:
		s.slab(-14, -86, 0, Vector3(74, 13, 2), Color(0.46, 0.25, 0.14), Finish.WOOD, 1.2, Vector3(-0.8, 0, 0))
		s.box(-94, -76, 154, 11, 12, 6, Color(0.32, 0.17, 0.10), Finish.WOOD, 2.0)
		s.box(24, -66, 12, 34, 2, 10, Color(0.26, 0.14, 0.09), Finish.WOOD, 1.4)
		for i: int in 4:
			s.drum(-74 + i * 34, -98, 2, 3, 9, Color(0.72, 0.86, 0.90), Finish.GLASS, 0.8)
			s.slab(-60 + i * 34, -88, 6, Vector3(8, 5, 0.8), LINEN, Finish.CLOTH, 0.4, Vector3(-0.8, 0.2 * (i - 1), 0)))
	p.shadow(24, -12, 60, 9)
	p.thing("chair", 62, -26, 2.5, 0.5, -1.45, Color(0.24, 0.15, 0.12))
	p.stage("anzug_leer", func(s: StageModel) -> void:
		var suit: Color = Color(0.27, 0.31, 0.38)
		s.slab(-20, -32, 6, Vector3(22, 24, 4), suit, Finish.CLOTH, 4.0, Vector3(-0.3, 0, 0.12))
		s.melt(4.0)
		s.rod(-40, -46, -54, -14, 8, 6, suit, Finish.CLOTH, 5)
		s.rod(-2, -52, 10, -26, 8, 6, suit, Finish.CLOTH, 5)
		s.fresh()
		s.slab(-19, -46, 11, Vector3(5, 13, 1.4), LINEN, Finish.CLOTH, 1.0, Vector3(-0.3, 0, 0.12))
		s.slab(-19, -45, 13, Vector3(2, 12, 1), RED, Finish.CLOTH, 0.8, Vector3(-0.3, 0, 0.12))
		for side: float in [-1.0, 1.0]:
			s.slab(-19 + 7 * side, -46, 12, Vector3(3, 13, 1.4), suit.lightened(0.10), Finish.CLOTH, 1.0, Vector3(-0.3, 0, 0.12 + 0.3 * side))
			s.rod(-20 + 9 * side, -8, -22 + 16 * side, 6, 8, 7, suit.darkened(0.2), Finish.CLOTH))
	p.sheet(-17, -25, 37, 24, 0.2, Color(0.98, 0.95, 0.76))
	p.place(Vector2(-18, -26), 0.2)
	p.words(Language.t("Bin gleich"), 1, -1, 7, BLUE, 36, false)
	p.words(Language.t("zurück."), 1, 8, 7, BLUE, 36, false)
	p.place()


static func _agenda(p: ScenePainter) -> void:
	p.stage("tischplatte", func(s: StageModel) -> void:
		for i: int in 5:
			s.box(-94, -206 + i * 43, 188, 42.4, -6, 6, Color(0.48, 0.28, 0.17).lightened(0.03 * (i % 2)), Finish.WOOD, 1.2)
		s.plate(62, -160, -2, 20, 2, LINEN, Finish.GLASS)
		s.plate(62, -160, 0, 15, 5, Color(0.92, 0.92, 0.88), Finish.GLASS, 2.0)
		s.plate(62, -160, 1.4, 13, 4, Color(0.26, 0.15, 0.08), Finish.GLASS)
		s.hoop(79, -160, 3, 4, 1.6, LINEN, Finish.GLASS)
		s.rod(-70, -176, -40, -196, -1, 2.0, INK, Finish.SHELL)
		s.rod(-40, -196, -36, -198.6, -1, 1.6, GOLD, Finish.METAL, 0.3))
	p.sheet(-6, -111, 108, 150, -0.06, LINEN)
	p.place(Vector2(-4, -104), -0.06)
	p.words(Language.t("TAGESORDNUNG"), -2, -64, 12, INK, 104)
	p.words("2. 2. 2071", -2, -53, 8, INK, 104)
	var points: Array = [Language.t("1. Begrüßung"), Language.t("2. Mittagessen"), Language.t("3. Untergrenze für das Leid"), Language.t("4. Parkplätze")]
	for i: int in 4:
		p.words(points[i], -2, -34 + i * 15, 8, INK if i != 2 else RED, 106, false)
	p.ring(30, 34, 13, Color(0.42, 0.24, 0.10, 0.35), 3.0)
	p.place()
	# A lower jaw makes a good paperweight.
	p.stage("unterkiefer", func(s: StageModel) -> void:
		var way: Array[Vector2] = [Vector2(-37, -62), Vector2(-34, -42), Vector2(-20, -30), Vector2(-5, -25), Vector2(10, -29), Vector2(24, -39), Vector2(29, -60)]
		for i: int in 6:
			s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 6, 5.4, ScenePainter.BONE, Finish.SHELL, 5.4)
			s.melt(2.0)
		s.ball(-38, -66, 6, Vector3(6, 4.4, 5), ScenePainter.BONE, Finish.SHELL)
		s.ball(30, -64, 6, Vector3(6, 4.4, 5), ScenePainter.BONE, Finish.SHELL)
		s.fresh()
		for i: int in 11:
			var t: float = i / 10.0
			s.box(-34.4 + 58 * t - 2.4, -54 + 21.0 * sin(t * PI) - 7, 4.8, 9.6, 14, 8, Color(0.96, 0.93, 0.82) if i != 7 else GOLD, Finish.SHELL if i != 7 else Finish.METAL, 1.6))


static func _clock(p: ScenePainter) -> void:
	p.stage("astronomisch", func(s: StageModel) -> void:
		var night: Color = Color(0.17, 0.23, 0.44)
		s.box(-94, -206, 188, 212, -14, 6, Color(0.68, 0.42, 0.30), Finish.PLASTER, 0.4)
		for i: int in 5:
			s.box(-88 + i * 38, -28, 26, 32, -8, 8, Color(0.78, 0.60, 0.34), Finish.PLASTER, 2.0)
			s.ball(-75 + i * 38, -30, -8, Vector3(13, 9, 5), Color(0.78, 0.60, 0.34), Finish.PLASTER)
		s.plate(0, -106, -8, 80, 3, GOLD, Finish.METAL, 1.6)
		s.plate(0, -106, -6, 76, 3, night, Finish.SHELL, 0.6)
		s.hoop(0, -106, -2.6, 60, 1.1, GOLD)
		s.plate(0, -106, -5.4, 58, 3, night.darkened(0.25), Finish.SHELL, 0.6)
		s.hoop(8, -98, -2, 34, 0.9, Color(0.84, 0.74, 0.42))
		for i: int in 24:
			var way: Vector2 = Vector2.from_angle(i * TAU / 24.0)
			s.ball(way.x * 78, -106 + way.y * 78, -4, Vector3(1.6, 1.6, 1.4), GOLD.lightened(0.1), Finish.METAL)
		for i: int in 16:
			s.ball(-44 + (i * 31) % 88, -146 + (i * 23) % 80, -2.4, Vector3(1.4, 1.4, 1), LINEN, Finish.GLOW)
		for i: int in 4: # Angels, or somebody else who has time
			s.ball(-76 + i % 2 * 152, -184 + i / 2 * 150, -6, Vector3(10, 10, 4), GOLD.darkened(0.1), Finish.METAL)
			s.ball(-76 + i % 2 * 152, -184 + i / 2 * 150, -2, Vector3(5, 5.4, 4), LINEN, Finish.SHELL)
		s.box(-54, -28, 108, 24, 4, 6, INK.lightened(0.05), Finish.METAL, 2.0))
	for i: int in 12:
		var way: Vector2 = Vector2.from_angle(i * TAU / 12.0 - PI / 2.0)
		p.words(["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"][i], way.x * 68, -102 + way.y * 68, 9, GOLD, 24)
	p.piece("sonnenzeiger", func(s: StageModel) -> void:
		s.rod(0, 14, 0, -58, 0, 1.6, GOLD)
		for i: int in 12:
			var way: Vector2 = Vector2.from_angle(i * TAU / 12.0)
			s.rod(way.x * 9, -46 + way.y * 9, way.x * 15, -46 + way.y * 15, 1, 1.8, GOLD, Finish.METAL, 0.3)
		s.ball(0, -46, 2, Vector3(10, 10, 4), Color(1.0, 0.80, 0.28), Finish.METAL), 0, -106, Vector3(64, 64, 64), 1.0, p.time * 0.05)
	p.piece("mondzeiger", func(s: StageModel) -> void:
		s.rod(0, 10, 0, -52, 0, 1.3, STEEL.lightened(0.2))
		s.ball(0, -40, 1, Vector3(8, 8, 4), Color(0.88, 0.90, 0.93), Finish.SHELL)
		s.stain()
		s.ball(5, -41, 1, Vector3(7, 8, 9), Color(0.14, 0.17, 0.30), Finish.SHELL), 0, -106, Vector3(56, 56, 56), 1.0, 2.2 + p.time * 0.02)
	# The third hand shows how long you have got.
	p.piece("dritter", func(s: StageModel) -> void:
		s.rod(0, 18, 0, -50, 2, 1.8, RED, Finish.SHELL)
		s.rod(0, -46, 0, -62, 2, 6, RED, Finish.SHELL, 0.3)
		s.ball(0, 0, 3, Vector3(5, 5, 3), GOLD, Finish.METAL), 0, -106, Vector3(64, 64, 64), 1.0, -0.75 + 0.03 * p.sway(6.0))
	p.skull({}, 0, -92, 2.0, 0.0)
	p.words(Language.t("Noch: kommt drauf an"), 0, -12, 9, GOLD, 102)


static func _brochures(p: ScenePainter) -> void:
	p.room(Color(0.60, 0.61, 0.57), -26, Color(0.36, 0.35, 0.34), Finish.PLASTER, Finish.TILES)
	p.shadow(0, -10, 58, 7)
	p.stage("prospektstaender", func(s: StageModel) -> void:
		for x: float in [-48.0, 48.0]:
			s.rod(x, -192, x, -10, 0, 2.4, STEEL)
			s.rod(x, -8, x, -10, -12, 2.4, STEEL, Finish.METAL, 2.4, 14)
			s.ball(x, -194, 0, Vector3(3.4, 3.4, 3.4), INK, Finish.SHELL)
		s.rod(-48, -190, 48, -190, 0, 1.8, STEEL)
		for y: int in 3:
			s.box(-48, -188 + y * 56, 96, 52, -3, 2, STEEL.darkened(0.35), Finish.METAL, 1.0)
			for x: int in 2:
				if x == 1 and y == 2:
					continue
				for k: int in 3:
					s.box(-42 + x * 44 + k * 0.8, -186 + y * 56 - k * 1.4, 38, 46, 2 - k, 1, Color(0.96, 0.83, 0.38).darkened(0.08 * k), Finish.CLOTH, 0.4)
				var at: Vector2 = Vector2(-42 + x * 44, -186 + y * 56)
				s.ball(at.x + 17, at.y + 32, 3, Vector3(8, 6.6, 1.8), Color(0.56, 0.36, 0.19), Finish.HAIR)
				s.ball(at.x + 24, at.y + 26, 3.4, Vector3(5, 4.8, 1.8), Color(0.56, 0.36, 0.19), Finish.HAIR)
				s.rod(at.x + 28, at.y + 26, at.x + 33, at.y + 27.4, 4, 1.4, GOLD.darkened(0.3), Finish.SHELL, 0.3)
				s.ball(at.x + 26, at.y + 25, 5, Vector3(1, 1, 0.8), INK, Finish.GLASS)
			s.box(-50, -148 + y * 56, 100, 12, 6, 2, Color(0.74, 0.82, 0.85), Finish.GLASS, 0.8)
			s.box(-50, -136 + y * 56, 100, 3, 7, 10, STEEL, Finish.METAL, 1.0))
	for y: int in 3:
		for x: int in 2:
			if x == 1 and y == 2:
				continue
			p.words("SPATZ", -23 + x * 44, -174 + y * 56, 9, INK, 36)
			p.words(Language.t("und Sie"), -23 + x * 44, -166 + y * 56, 7, INK, 36)
	p.sheet(37, -41, 66, 70, 0.24, LINEN)
	p.place(Vector2(34, -42), 0.24)
	p.words(Language.t("Ihre Anregung:"), 3, -20, 8, INK, 62)
	p.frame(-24, -14, 54, 42, INK, 1.2)
	p.words(Language.t("Bitte einen"), 3, 0, 9, BLUE, 52, false)
	p.words(Language.t("Ausschalter."), 3, 12, 9, BLUE, 52, false)
	p.place()
