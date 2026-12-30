class_name HomeScenes
extends RefCounted

## Pictures for the rooms of the fortress and for what its people have to decide.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const BLOOD: Color = ScenePainter.BLOOD
const LEAF: Color = ScenePainter.LEAF
const RED: Color = Color(0.70, 0.18, 0.13)
const STONE: Color = Color(0.50, 0.46, 0.39)
const LINEN: Color = Color(0.86, 0.83, 0.74)
const SOIL: Color = Color(0.27, 0.19, 0.12)
const SNOW: Color = Color(0.84, 0.88, 0.93)
const DEAD_MAN: Dictionary = {"coat": "#4a4438", "trousers": "#2c3038", "shoes": "#2a1c12"}
const POSTMAN: Dictionary = {"coat": "#2a4a7a", "trousers": "#22304a", "shoes": "#2a1c12", "hat": "#2a4a7a", "hatkind": "cap"}

const IDS: Array[String] = ["bau_krank", "bau_werk", "bau_garten", "bau_kammer", "krankenbett", "werkbank", "beet", "kammer", "suppentopf", "burgrat", "postbote"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"bau_krank": _rubble_with_patient(p) if node == "start" else _infirmary(p, false)
		"bau_werk": _under_the_tarpaulin(p) if node == "start" else _workbench(p, false)
		"bau_garten": _dead_corner(p) if node == "start" else _beds(p, false)
		"bau_kammer": _wall(p) if node == "start" else _set_table(p)
		"krankenbett": _infirmary(p, node in ["op", "ausbau"])
		"werkbank": _workbench(p, node in ["scharf", "ausbau"])
		"beet": _beds(p, true)
		"kammer": _scratches(p) if node == "wand" else _bunks(p)
		"suppentopf": _pot(p, node == "zeh")
		"burgrat": _council(p, node)
		"postbote": _postman(p, node)


# --- Backgrounds --------------------------------------------------------------

## A casemate: thick walls, a round arch and a flagstone floor.
static func vault(p: ScenePainter, floor_line: float = -40.0, light: Color = Color(1.0, 0.8, 0.5, 0.20)) -> void:
	p.room(STONE.darkened(0.42), floor_line, Color(0.36, 0.32, 0.27), Finish.MASONRY, Finish.TILES, false)
	p.stage("gewoelbe", func(s: StageModel) -> void:
		for x: float in [-86.0, 86.0]:
			s.box(x - 12, -150, 24, 122, 0, 16, STONE.darkened(0.12), Finish.MASONRY, 2.0)
			s.box(x - 14, -156, 28, 8, 2, 18, STONE.lightened(0.05), Finish.PLASTER, 1.6)
		for i: int in 11:
			var turn: float = PI * i / 10.0
			s.slab(-cos(turn) * 84, -152 - sin(turn) * 40, -4, Vector3(8, 11, 8), STONE.darkened(0.08 + 0.07 * (i % 2)), Finish.PLASTER, 1.6, Vector3(0, 0, -(PI / 2.0 - turn))))
	p.glow(0, -130, 110, light)


static func yard(p: ScenePainter, ground_line: float, cold: bool) -> void:
	p.sky(Color(0.36, 0.40, 0.46) if cold else Color(0.40, 0.34, 0.26), Color(0.72, 0.75, 0.78) if cold else Color(0.76, 0.62, 0.42), ground_line, SNOW.darkened(0.2) if cold else Color(0.40, 0.35, 0.27))
	p.stage("burghof|%.0f|%s" % [ground_line, cold], func(s: StageModel) -> void:
		s.box(-94, ground_line - 74, 188, 76, -16, 8, STONE.darkened(0.12), Finish.MASONRY, 0.6)
		s.carve(0.5)
		for i: int in 3:
			s.box(-70 + i * 54, ground_line - 48, 22, 50, -8, 12, INK, Finish.MASONRY, 0.4)
			s.plate(-59 + i * 54, ground_line - 48, -10, 11, 8, INK)
		s.fresh()
		for i: int in 9:
			s.box(-92 + i * 21.6, ground_line - 86, 12, 14, -14, 10, STONE.darkened(0.06), Finish.MASONRY, 1.0)
			if cold:
				s.box(-93 + i * 21.6, ground_line - 88, 14, 3.4, -13, 11, SNOW, Finish.PLASTER, 1.6)
		s.box(-94, ground_line - 1, 188, -ground_line + 6, -9, 4, SNOW.darkened(0.06) if cold else Color(0.45, 0.39, 0.30), Finish.PLASTER if cold else Finish.GRASS, 0.6))


# --- Building sites -----------------------------------------------------------

static func _stones(s: StageModel, x: float, y: float, wide: float, count: int, salt: int) -> void:
	for i: int in count:
		var a: float = Painter.noise(Vector2i(i, salt))
		var b: float = Painter.noise(Vector2i(i, salt + 7))
		var high: float = (1.0 - absf(a * 2.0 - 1.0)) * 34.0 * b
		s.slab(x + (a * 2.0 - 1.0) * wide, y - high, 6 + b * 14, Vector3(6 + b * 5, 4 + a * 4, 5), STONE.darkened(0.25 * b), Finish.ROCK, 1.4, Vector3(a, b * 3.0, a - b))


static func _rubble_with_patient(p: ScenePainter) -> void:
	vault(p)
	p.stage("schutt", func(s: StageModel) -> void:
		StageProps.bed(s, STEEL.darkened(0.2), LINEN.darkened(0.35))
		_stones(s, 10, -26, 82, 22, 3)
		s.rod(34, -40, 70, -128, 8, 2.6, WOOD, Finish.WOOD)
		s.rod(-60, -46, 6, -112, 2, 3.0, WOOD.darkened(0.1), Finish.WOOD))
	p.bones("flat", DEAD_MAN, -8, -44, 2.2, 0.0)
	p.sheet(52, -58, 34, 18, 0.12)
	p.words(Language.t("Bitte nüchtern bleiben"), 52, -58, 5, INK, 34, false)
	p.piece("kelle", func(s: StageModel) -> void:
		s.rod(0, 0, 14, -6, 0, 1.8, WOOD.lightened(0.2), Finish.WOOD)
		s.slab(-10, 4, 0, Vector3(10, 1, 7), STEEL.lightened(0.2), Finish.METAL, 0.4, Vector3(0, 0, 0.4)), -58, -8, Vector3(24, 14, 10), 1.2)


static func _under_the_tarpaulin(p: ScenePainter) -> void:
	vault(p)
	p.stage("plane", func(s: StageModel) -> void:
		s.ball(0, -30, 0, Vector3(66, 44, 24), Color(0.30, 0.38, 0.30), Finish.CLOTH)
		s.melt(8.0)
		s.ball(-34, -52, 4, Vector3(20, 22, 14), Color(0.30, 0.38, 0.30), Finish.CLOTH)
		s.ball(30, -58, 2, Vector3(16, 26, 12), Color(0.30, 0.38, 0.30), Finish.CLOTH)
		s.fresh()
		for i: int in 5:
			s.rod(-56 + i * 26, -26, -44 + i * 24, -60 - i % 2 * 12, 22, 1.2, Color(0.20, 0.27, 0.21), Finish.CLOTH)
		s.rod(38, -82, 58, -132, 0, 3.0, WOOD.lightened(0.1), Finish.WOOD)
		s.box(48, -146, 24, 16, 6, 10, STEEL.darkened(0.1), Finish.METAL, 2.0)
		s.rod(-60, -60, -80, -118, -4, 2.2, STEEL)
		s.hoop(-82, -126, -4, 9, 2.4, STEEL)
		for i: int in 6:
			s.box(-86 + i * 5, -12 + i % 3 * 3, 26, 4, 24 + i, 6, WOOD.darkened(0.08 * i), Finish.WOOD, 0.8, 0.1 * i)
		s.rod(18, -10, 46, -6, 30, 6.0, Color(0.26, 0.28, 0.34), Finish.CLOTH) # A leg nobody has missed yet.
		s.rod(46, -6, 54, -6, 31, 5.0, Color(0.80, 0.74, 0.62), Finish.SKIN)
		s.ball(62, -10, 32, Vector3(8, 9, 6), Color(0.30, 0.18, 0.10), Finish.LEATHER)
		s.box(52, -4, 22, 4, 37, 12, INK, Finish.LEATHER, 1.0))
	p.oval(62, -28 + 2 * p.sway(2.0), 1.4, 1.0, INK)
	p.oval(68, -34 + 3 * p.sway(2.6, 2.0), 1.4, 1.0, INK)


static func _dead_corner(p: ScenePainter) -> void:
	yard(p, -74, false)
	p.stage("tote_ecke", func(s: StageModel) -> void:
		s.box(-80, -44, 160, 34, 6, 10, SOIL.lightened(0.16), Finish.ROCK, 2.0)
		s.stain()
		for i: int in 9:
			s.rod(-76 + i * 18, -40 + i % 3 * 10, -64 + i * 18, -28 + (i + 1) % 3 * 8, 16, 0.9, SOIL.darkened(0.4), Finish.ROCK)
		s.fresh()
		s.rod(-34, -30, -36, -52, 18, 0.9, Color(0.55, 0.48, 0.26), Finish.CLOTH)
		s.rod(-36, -52, -28, -58, 18, 0.7, Color(0.55, 0.48, 0.26), Finish.CLOTH))
	p.board(34, -92, 46, 24, ScenePainter.PAPER, WOOD, -30)
	p.words(Language.t("Schnittlauch"), 57, -83, 7, INK, 44)
	p.words("2139 – 2139", 57, -74, 6, INK, 44, false)
	p.somebody("gustl", -56, -14, 2.0, 0.4)


static func _wall(p: ScenePainter) -> void:
	vault(p)
	p.stage("zugemauert", func(s: StageModel) -> void:
		s.box(-44, -140, 88, 104, 4, 14, WOOD.darkened(0.3), Finish.WOOD, 2.0)
		s.box(-38, -134, 76, 98, 7, 14, Color(0.56, 0.32, 0.24), Finish.MASONRY, 1.0)
		s.carve(0.6)
		s.ball(14, -100, 10, Vector3(12, 9, 20), INK, Finish.MASONRY)
		s.fresh()
		_stones(s, 20, -30, 26, 7, 11)
		for i: int in 5: # Hands that were in a hurry
			var x: float = -24.0 + i * 9.0
			var y: float = -72.0 + (i % 2) * 17
			s.ball(x, y, 8, Vector3(4.2, 4.6, 0.9), Color(0.72, 0.68, 0.60), Finish.PLASTER)
			for k: int in 4:
				s.rod(x - 3 + k * 2, y - 3, x - 4 + k * 2.6, y - 9, 8, 0.9, Color(0.72, 0.68, 0.60), Finish.PLASTER))
	if fmod(p.time, 5.0) < 4.6: # Somebody is looking back, unless they blink.
		for x: float in [10.0, 18.0]:
			p.oval(x, -100, 2.2, 1.5, Color(0.95, 0.92, 0.80))
			p.oval(x + 0.6 * p.sway(0.7), -100, 0.9, 1.0, INK)
	p.words(Language.t("Es ist gemütlich."), 14, -84, 6, Color(0.85, 0.80, 0.68, 0.8), 40, false)


static func _set_table(p: ScenePainter) -> void:
	vault(p, -40, Color(1.0, 0.75, 0.4, 0.28))
	for i: int in 8:
		p.line(-66 + i * 5.0, -118, -65 + i * 5.0, -104, Color(0.86, 0.82, 0.70, 0.8), 1.4)
	p.stage("gedeckt", func(s: StageModel) -> void:
		s.slab(0, -52, 8, Vector3(56, 3, 18), WOOD, Finish.WOOD, 1.0)
		for x: float in [-48.0, 48.0]:
			s.box(x - 3, -50, 6, 48, 20, 6, WOOD.darkened(0.15), Finish.WOOD, 1.0)
		s.slab(0, -56, 12, Vector3(36, 0.7, 15), LINEN, Finish.CLOTH, 0.3)
		s.ball(0, -58, 14, Vector3(17, 1.8, 10), Color(0.94, 0.93, 0.89), Finish.SHELL)
		s.ball(0, -59, 14, Vector3(11, 1.4, 6.4), Color(0.86, 0.85, 0.81), Finish.SHELL)
		s.rod(-25, -58, -21, -58, 22, 0.7, STEEL.lightened(0.3), Finish.METAL, 0.7, 6)
		s.rod(23, -58, 25, -58, 22, 0.7, STEEL.lightened(0.3), Finish.METAL, 0.7, 6)
		s.ball(4, -60, 15, Vector3(5, 0.5, 2.2), Color(0.36, 0.44, 0.22), Finish.LEATHER)
		s.box(-40, -78, 7, 22, 6, 7, Color(0.92, 0.88, 0.76), Finish.SKIN, 2.0)
		s.box(-82, -66, 26, 5, 4, 20, WOOD.darkened(0.1), Finish.WOOD, 1.0)
		s.box(-82, -110, 4, 46, 2, 18, WOOD.darkened(0.1), Finish.WOOD, 1.0)
		for x: float in [-79.0, -60.0]:
			s.box(x, -62, 4, 60, 14, 4, WOOD.darkened(0.2), Finish.WOOD, 0.8))
	p.oval(-36.5, -84 + p.sway(6.0), 2.2, 5, Color(1.0, 0.75, 0.3))
	p.glow(-36, -86, 34, Color(1.0, 0.75, 0.35, 0.35 + 0.08 * p.sway(5.0)))


# --- Rooms in use -------------------------------------------------------------

static func _infirmary(p: ScenePainter, operating: bool) -> void:
	vault(p, -40, Color(0.9, 0.95, 1.0, 0.24))
	if operating:
		p.stage("op", func(s: StageModel) -> void:
			s.rod(0, -200, 0, -164, 4, 1.8, STEEL)
			s.ball(0, -156, 4, Vector3(34, 9, 18), STEEL.lightened(0.15), Finish.METAL)
			for i: int in 5:
				s.plate(-24 + i * 12, -149, 14 - absf(i - 2) * 2, 4.4, 1.2, Color(1.0, 0.97, 0.82), Finish.GLOW)
			s.slab(0, -52, 4, Vector3(70, 3, 18), Color(0.68, 0.70, 0.70), Finish.METAL, 1.4)
			s.carve(0.4)
			s.slab(4, -56, 14, Vector3(60, 1.6, 2), BLOOD, Finish.METAL, 0.6)
			s.fresh()
			s.rod(66, -52, 70, -20, 18, 1.0, BLOOD, Finish.WET, 1.4)
			for x: float in [-52.0, 52.0]:
				s.box(x - 4, -49, 8, 47, 10, 10, STEEL, Finish.METAL, 1.4)
			s.drum(74, -9, 18, 8, 16, STEEL.lightened(0.1))
			for i: int in 5:
				s.rod(-60 + i * 7, -57, -58 + i * 7, -57, 20, 0.7, STEEL.lightened(0.35), Finish.METAL, 0.4, 8))
		p.words(Language.t("Schulter    Bug    Hachse"), 0, -46, 6, INK, 110)
		for i: int in 3:
			p.line(-30 + i * 30, -51, -30 + i * 30, -41, Color(0.1, 0.1, 0.1, 0.6), 1.0)
		p.somebody("agathe", 30, -10, 2.4, -0.5)
		p.fade(-146, -56, Color(1.0, 0.97, 0.85, 0.16), Color(1.0, 0.97, 0.85, 0.02))
		return
	p.stage("krankenstube", func(s: StageModel) -> void:
		s.rod(-92, -176, 92, -176, -4, 1.2, STEEL)
		for i: int in 9:
			s.rod(-88 + i * 8, -174, -87 + i * 8, -48 + i % 2 * 3, -3 + i % 2 * 3, 5.2, Color(0.62, 0.70, 0.64).darkened(0.06 * (i % 3)), Finish.CLOTH)
		s.box(48, -84, 30, 42, 0, 14, WOOD.lightened(0.05), Finish.WOOD, 1.4)
		s.box(51, -78, 24, 14, 1, 14, WOOD.darkened(0.1), Finish.WOOD, 1.0)
		s.ball(63, -71, 8.4, Vector3(1.6, 1.6, 1.2), STEEL, Finish.METAL)
		s.rod(55, -86, 66, -88, 4, 0.9, Color(0.92, 0.95, 0.97), Finish.GLASS)
		s.plate(70, -86, 5, 4, 0.7, FigureModel.BRASS))
	p.stage("krankenbett", func(s: StageModel) -> void:
		StageProps.bed(s, Color(0.80, 0.80, 0.76), LINEN)
		s.stain()
		s.ball(16, -38, 14, Vector3(20, 7, 14), Color(0.62, 0.42, 0.26), Finish.CLOTH)
		s.ball(28, -34, 16, Vector3(9, 5, 10), Color(0.66, 0.48, 0.32), Finish.CLOTH)
		s.fresh())
	p.sheet(12, -132, 34, 40, 0.03)
	p.path([-2, -126, 4, -138, 9, -122, 15, -144, 20, -130, 26, -129], RED, 1.6)
	p.words(Language.t("steigt"), 12, -117, 6, INK, 30, false)


static func _workbench(p: ScenePainter, sparks: bool) -> void:
	vault(p, -40, Color(1.0, 0.75, 0.4, 0.26))
	p.stage("werkbank", func(s: StageModel) -> void:
		s.box(-72, -150, 100, 56, -2, 4, WOOD.darkened(0.25), Finish.BOARDS, 1.0)
		s.rod(-60, -142, -60, -112, 4, 1.6, WOOD.lightened(0.2), Finish.WOOD)
		s.box(-68, -146, 17, 8, 7, 6, STEEL.darkened(0.1), Finish.METAL, 1.4)
		s.slab(-34, -126, 3, Vector3(4, 18, 0.8), STEEL.lightened(0.2), Finish.METAL, 0.3, Vector3(0, 0, 0.1))
		s.rod(-34, -108, -34, -102, 4, 2.6, WOOD, Finish.WOOD)
		s.hoop(-10, -136, 3, 6, 1.6, STEEL)
		s.rod(-10, -130, -10, -106, 3, 2.0, STEEL)
		s.rod(10, -142, 14, -108, 3, 1.4, RED, Finish.SHELL)
		s.rod(18, -142, 12, -108, 3, 1.4, RED, Finish.SHELL)
		s.box(-86, -62, 172, 8, 20, 36, WOOD.lightened(0.08), Finish.WOOD, 1.2)
		for x: float in [-78.0, 70.0]:
			s.box(x, -56, 9, 54, 16, 9, WOOD.darkened(0.12), Finish.WOOD, 1.2)
		s.box(-82, -28, 164, 5, 12, 20, WOOD.darkened(0.2), Finish.WOOD, 1.0)
		s.box(-72, -86, 13, 24, 18, 14, STEEL.darkened(0.25), Finish.METAL, 2.0)
		s.box(-54, -86, 10, 24, 18, 14, STEEL.darkened(0.15), Finish.METAL, 2.0)
		s.rod(-46, -72, -32, -72, 14, 1.6, STEEL.lightened(0.2))
		s.rod(-32, -82, -32, -62, 14, 1.2, STEEL.lightened(0.2))
		s.box(-58.6, -86, 5, 11, 15, 8, Color(0.80, 0.62, 0.50), Finish.SKIN, 1.4) # Something is still in the vice.
		s.drum(56, -76, 12, 10, 26, Color(0.70, 0.78, 0.74), Finish.GLASS)
		s.drum(56, -91, 12, 10.6, 4, RED, Finish.METAL)
		for i: int in 7:
			s.rod(49 + i * 2.3, -68 - i % 3 * 3, 50 + i * 2.1, -80 - i % 2 * 3, 21, 1.7, Color(0.84, 0.64, 0.52), Finish.SKIN))
	p.sheet(56, -76, 18, 9, 0.0)
	p.words(Language.t("Zum Nachzählen"), 56, -76, 4, INK, 18, false)
	if not sparks:
		p.somebody("litze", 14, -4, 2.2, -0.3)
		return
	p.piece("schleifstein", func(s: StageModel) -> void:
		s.plate(0, 0, 0, 30, 5, Color(0.60, 0.58, 0.53), Finish.ROCK, 1.4)
		s.stain()
		for i: int in 9:
			var way: Vector2 = Vector2.from_angle(i * 0.42 - 2.6) * 20.0
			s.slab(way.x, way.y, 5, Vector3(1.6, 3.2, 3), Color(0.32, 0.30, 0.28), Finish.ROCK, 0.0, Vector3(0, 0, -way.angle() - PI / 2.0))
		s.fresh()
		s.ball(0, 0, 5, Vector3(4, 4, 3), STEEL, Finish.METAL)
		s.rod(0, 0, 11, 0, 8, 1.6, STEEL.lightened(0.2)), 8, -44, Vector3(34, 34, 34), 1.0, fposmod(p.time * 3.0, TAU))
	p.stage("schleifbock", func(s: StageModel) -> void:
		for x: float in [-22.0, 38.0]:
			s.rod(x, 0, 8, -44, 14, 3.0, WOOD, Finish.WOOD)
		s.slab(-28, -46, 17, Vector3(24, 2.4, 1), STEEL.lightened(0.3), Finish.METAL, 0.3, Vector3(0, 0, 0.12))
		s.rod(-52, -49, -68, -52, 17, 2.8, WOOD.darkened(0.2), Finish.LEATHER))
	for i: int in 14:
		var t: float = fmod(p.time * 1.7 + i * 0.13, 1.0)
		p.oval(-20 - t * (34 + i * 3), -46 - sin(i * 2.0) * 16 * t + t * t * 46, 1.3, 1.3, Color(1.0, 0.85 - t * 0.4, 0.4, 1.0 - t))
	p.glow(-22, -48, 26, Color(1.0, 0.8, 0.4, 0.35 + 0.15 * p.sway(17.0)))


static func _beds(p: ScenePainter, grown: bool) -> void:
	yard(p, -78, false)
	p.stage("beete|%s" % grown, func(s: StageModel) -> void:
		for row: int in 2:
			var y: float = -42.0 + row * 28
			var z: float = -2.0 + row * 20
			s.box(-86, y - 4, 172, 18, z, 14, SOIL.lightened(0.05), Finish.ROCK, 4.0)
			s.box(-88, y + 6, 176, 8, z + 3, 3, WOOD.darkened(0.12), Finish.WOOD, 1.2)
			for i: int in 7:
				var x: float = -74.0 + i * 24.6 + row * 6
				if not grown:
					s.rod(x, y - 4, x + 1, y - 9, z, 0.9, LEAF.lightened(0.15), Finish.LEATHER)
					s.ball(x + 2.4, y - 10, z, Vector3(2.6, 1.2, 1.4), LEAF.lightened(0.2), Finish.LEATHER)
				elif (i + row) % 3 == 0:
					s.ball(x, y - 9, z, Vector3(9, 8, 8), LEAF, Finish.LEATHER)
					s.ball(x + 1, y - 11, z + 3, Vector3(6, 5.4, 6), LEAF.lightened(0.3), Finish.LEATHER)
				else:
					s.ball(x, y - 5, z, Vector3(5.4, 5, 5), Color(0.66, 0.28, 0.40) if row == 0 else Color(0.82, 0.68, 0.52), Finish.SKIN)
					for k: int in 3:
						s.rod(x, y - 9, x - 5 + k * 5, y - 22 + absf(k - 1.0) * 4, z, 1.0, LEAF.lightened(0.1), Finish.LEATHER, 1.8))
	p.board(-86, -92, 40, 18, ScenePainter.PAPER, WOOD, -40)
	p.words(Language.t("Ruhe sanft"), -66, -83, 7, INK, 38)
	p.board(48, -92, 38, 18, ScenePainter.PAPER, WOOD, -40)
	p.words(Language.t("Zwiebeln"), 67, -83, 7, INK, 36)
	if grown:
		p.somebody("naegele", -14, -46, 1.6, 0.3)
		p.thing("hand", 26, -26 + p.sway(1.2), 1.5, 0.3, -PI / 2.0, Color(0.72, 0.62, 0.52))
		p.oval(25, -58 + p.sway(1.2), 4.4, 4.4, Color(0.80, 0.16, 0.24))
		p.path([25, -62, 21, -72, 25, -62, 29, -73], LEAF.lightened(0.15), 1.8)
	else:
		p.somebody("gustl", 6, -44, 1.6, -0.2)


static func _bunks(p: ScenePainter) -> void:
	vault(p)
	p.stage("stockbett", func(s: StageModel) -> void:
		for x: float in [-70.0, 70.0]:
			for z: float in [-10.0, 18.0]:
				s.box(x - 3, -172, 6, 172, z, 6, WOOD.darkened(0.12), Finish.WOOD, 1.2)
		for i: int in 3:
			var y: float = -34.0 - i * 50
			s.box(-70, y, 140, 6, 18, 32, WOOD, Finish.WOOD, 1.0)
			s.box(-66, y - 11, 132, 13, 16, 28, [Color(0.48, 0.28, 0.24), Color(0.32, 0.42, 0.36), Color(0.34, 0.34, 0.48)][i], Finish.CLOTH, 5.0)
			s.ball(-50, y - 14, 6, Vector3(15, 6, 10), LINEN, Finish.CLOTH)
		for i: int in 7:
			s.rod(48, -18 - i * 22, 64, -18 - i * 22, 22, 1.8, WOOD.lightened(0.15), Finish.WOOD)
		s.drum(30, -6, 24, 9, 12, Color(0.86, 0.86, 0.82), Finish.SHELL)
		s.hoop(41, -7, 24, 4, 1.2, Color(0.86, 0.86, 0.82), Finish.SHELL))
	var sleep: Dictionary = {"blink": true}
	p.head(Content.unit("frau_kern")["look"], -38, -52, 1.6, 0.0, -PI / 2.0, sleep)
	p.head(Content.unit("emil")["look"], -38, -102, 1.6, 0.0, -PI / 2.0, sleep)
	p.head(Content.unit("dauerstudent")["look"], -38, -152, 1.6, 0.0, -PI / 2.0, {"blink": true, "mouth": 0.5 + 0.5 * p.sway(1.6)})
	for i: int in 3:
		var t: float = fmod(p.time * 0.3 + i * 0.33, 1.0)
		p.words("z", -26 + t * 26 + i * 4, -168 - t * 22, 9 + i * 2, Color(0.9, 0.9, 0.8, 1.0 - t), 20)


static func _scratches(p: ScenePainter) -> void:
	p.room(STONE.darkened(0.2), -14, Color(0.36, 0.32, 0.27), Finish.MASONRY, Finish.TILES, false)
	var cut: Color = Color(0.90, 0.86, 0.74, 0.9)
	for i: int in 8:
		p.path([-66 + i * 11, -160, -65 + i * 11, -134, -67 + i * 11, -122], cut, 2.2)
	p.path([0, -44, -34, -76, -30, -100, -12, -102, 0, -88, 12, -102, 30, -100, 34, -76, 0, -44], cut, 2.6)
	p.words("Z", -13, -72, 22, cut, 30)
	p.stage("tiefes_s", func(s: StageModel) -> void:
		s.box(3, -94, 24, 34, 2, 3, STONE.darkened(0.12), Finish.ROCK, 2.0)
		s.carve(0.4)
		var way: Array[Vector2] = [Vector2(21, -88), Vector2(13, -91), Vector2(8, -86), Vector2(12, -79), Vector2(19, -75), Vector2(20, -68), Vector2(14, -64), Vector2(7, -67)]
		for i: int in 7:
			s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 3, 2.6, STONE.darkened(0.6), Finish.ROCK)
		s.fresh()
		_stones(s, 14, -8, 14, 5, 5))
	p.glow(40, -120, 90, Color(1.0, 0.8, 0.5, 0.18 + 0.04 * p.sway(4.0)))


# --- The pot ------------------------------------------------------------------

static func big_pot(s: StageModel, stew: Color) -> void:
	var iron: Color = Color(0.20, 0.20, 0.22)
	for i: int in 6:
		s.rod(-46 + i * 18, -2, -20 + i * 8, -10, 16 - i % 2 * 8, 3.4, WOOD.darkened(0.45), Finish.WOOD)
	s.ball(0, -52, 0, Vector3(56, 44, 36), iron, Finish.METAL)
	s.carve(0.4)
	s.box(-70, -120, 140, 44, 50, 100, iron, Finish.METAL, 0.2)
	s.fresh()
	s.ball(0, -76, 0, Vector3(48, 4, 28), stew, Finish.WET)
	for i: int in 14:
		var a: float = TAU * i / 14.0
		var b: float = TAU * (i + 1) / 14.0
		s.rod(cos(a) * 51, -77 + sin(a) * 1.0, cos(b) * 51, -77 + sin(b) * 1.0, sin(a) * 30, 3.0, iron.lightened(0.12), Finish.METAL, 3.0, sin(b) * 30)
	for x: float in [-1.0, 1.0]:
		s.hoop(56 * x, -60, 8, 9, 2.0, iron.lightened(0.2))


static func _pot(p: ScenePainter, toe: bool) -> void:
	yard(p, -84, false)
	p.somebody("hedwig", -58, -18, 2.3, 0.6)
	p.stage("topf", big_pot.bind(Color(0.44, 0.25, 0.12)))
	for i: int in 6:
		var high: float = 13 + 5 * p.sway(7.0, i * 1.7)
		p.shape([-44 + i * 15, -4, -38 + i * 15, -4 - high, -32 + i * 15, -4], Color(1.0, 0.5 + 0.06 * i, 0.12, 0.85))
	p.stage("einlage", func(s: StageModel) -> void:
		s.ball(-22, -80, 16, Vector3(8, 1.2, 3.6), Color(0.36, 0.45, 0.22), Finish.LEATHER)
		s.rod(-30, -80, -14, -80, 18, 0.5, Color(0.26, 0.34, 0.16), Finish.LEATHER)
		s.ball(12, -80, 18, Vector3(6, 3, 5), Color(0.86, 0.50, 0.20), Finish.SKIN)
		s.plate(28, -80, 14, 4.2, 0.9, Color(0.86, 0.82, 0.70), Finish.SHELL)
		s.stain()
		for i: int in 4:
			s.ball(26.6 + i % 2 * 2.8, -81.4 + i / 2 * 2.8, 15, Vector3(0.6, 0.6, 1.2), INK, Finish.CLOTH)
		s.fresh())
	for i: int in 5:
		var t: float = fmod(p.time * 0.6 + i * 0.21, 1.0)
		p.ring(-28 + i * 13, -78 + 3 * sin(i * 2.4), 1.5 + t * 4, Color(0.66, 0.44, 0.24, 1.0 - t), 1.2)
	for i: int in 4:
		var t: float = fmod(p.time * 0.25 + i * 0.25, 1.0)
		p.glow(-20 + i * 14 + 6 * p.sway(1.0, i), -92 - t * 60, 12 + t * 16, Color(0.9, 0.88, 0.84, 0.24 * (1.0 - t)))
	if toe:
		p.stage("zeh", func(s: StageModel) -> void:
			s.rod(84, -178, 40, -124, 24, 13, Color(0.30, 0.33, 0.40), Finish.CLOTH, 10)
			s.rod(40, -124, 24, -106, 25, 7.4, Color(0.82, 0.62, 0.50), Finish.SKIN, 6.4)
			s.melt(3.0)
			s.ball(10, -98, 28, Vector3(15, 6, 7), Color(0.82, 0.62, 0.50), Finish.SKIN)
			s.fresh()
			for i: int in 4:
				s.ball(-3 + i * 1.6, -94 + i * 1.4, 34 - i * 3.6, Vector3(3.2, 2.4, 2.0), Color(0.82, 0.62, 0.50), Finish.SKIN)
			s.ball(-6, -90, 37, Vector3(2.4, 2.2, 2.4), BLOOD, Finish.WET))
		p.oval(-7, -86 + fmod(p.time * 0.9, 1.0) * 10, 1.4, 2.4, BLOOD.lightened(0.15))


# --- Decisions ----------------------------------------------------------------

static func _council(p: ScenePainter, node: String) -> void:
	var winter: bool = node.begins_with("w")
	yard(p, -82, winter)
	match node:
		"r1", "r1a", "r1b", "r1c": _guest(p, node == "r1c")
		"r2", "r2a", "r2b", "r2c": _well(p, node)
		"r3", "r3a", "r3b", "r3c", "r3d": _stretchers(p)
		"r4", "r4a", "r4b", "r4c": _strangers(p, node)
		"r5", "r5a", "r5b", "r5c": _funeral_of_maier(p)
		"w_los": _straws(p)
		"w_wels": _catfish(p)
		"w_teig": _dough(p)
		"w_tote", "w_krautter": _recipe(p, node == "w_tote")
		"w_ich": _straws(p)
		_:
			_circle(p, winter)
	if winter:
		p.snow(34)


## People with their backs to the viewer, and a bell or an empty pot in the middle.
static func _circle(p: ScenePainter, winter: bool) -> void:
	for i: int in 5:
		p.somebody(["kurt", "vroni", "praktikum", "kerstin", "hedwig"][i], -68 + i * 34, -62 + absf(i - 2) * 6, 1.5, 0.3 - i * 0.15)
	if winter:
		p.piece("umgedreht", func(s: StageModel) -> void:
			s.ball(0, -20, 0, Vector3(36, 32, 24), Color(0.20, 0.20, 0.22), Finish.METAL)
			s.carve(0.4)
			s.box(-50, -4, 100, 40, 50, 100, INK, Finish.METAL, 0.2)
			s.fresh()
			s.hoop(0, -52, 0, 6, 1.6, STEEL)
			s.box(-38, -8, 76, 5, 23, 40, Color(0.26, 0.26, 0.28), Finish.METAL, 2.0), 0, -18, Vector3(42, 60, 12), 1.0)
		p.piece("lorbeer", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(7, 1, 3), Color(0.38, 0.46, 0.24), Finish.LEATHER)
			s.rod(-8, 0, 8, 0, 1, 0.4, Color(0.26, 0.32, 0.16), Finish.LEATHER), 46, -14, Vector3(10, 6, 6), 1.2, 0.2)
	else:
		p.thing("bell", 0, -34, 2.6, 0.0, 0.12 * p.sway(3.0), FigureModel.BRASS)
	for i: int in 3:
		p.person([{"coat": "#4a4438", "hair": "#8a8478"}, {"coat": "#5a3a34", "hair": "#4a3020", "hairdo": "bun"}, {"coat": "#3a4a48", "hat": "#3a3a3a", "hatkind": "cap"}][i], -66 + i * 66, 26, 2.2, PI + (i - 1) * 0.3)


static func _guest(p: ScenePainter, scarecrow: bool) -> void:
	var pale: Dictionary = {"coat": "#5a5244", "skin": "#a9ab98", "hair": "#8a8478", "beard": true, "wear": "tie", "hat": "#4a3a2a", "hatkind": "brim"}
	if scarecrow:
		p.stage("stange", func(s: StageModel) -> void:
			s.rod(0, 0, 0, -118, -6, 2.8, WOOD, Finish.WOOD)
			s.rod(-60, -92, 60, -92, -6, 2.6, WOOD, Finish.WOOD)
			for i: int in 7:
				s.ball(-78 + i * 26, -7, 14, Vector3(9, 8, 8), LEAF.lightened(0.1 * (i % 2)), Finish.LEATHER))
		p.person(pale, 0, -14, 2.5, 0.0, 0.04 * p.sway(0.8), {"reach": [Vector3(-20, 34, 0), Vector3(20, 34, 0)], "blink": true})
		p.piece("kraehe", func(s: StageModel) -> void:
			s.ball(0, -6, 0, Vector3(9, 6, 5), INK, Finish.HAIR)
			s.ball(8, -12, 1, Vector3(4.4, 4, 4), INK, Finish.HAIR)
			s.rod(12, -12, 18, -10, 1, 1.4, STEEL, Finish.SHELL, 0.4)
			s.rod(-8, -5, -18, -2, 0, 3, INK, Finish.HAIR, 1.4)
			s.ball(9.6, -13, 4.4, Vector3(0.9, 0.9, 0.6), Color(0.95, 0.9, 0.6), Finish.GLASS), 58, -118 + 2 * p.sway(2.0), Vector3(22, 20, 6), 1.0, 0.0, 0.0, true)
		return
	p.person({"coat": "#6a4a3a", "hair": "#6a5a4a", "hairdo": "bun", "wear": "skirt"}, -52, -26, 1.9, 0.2)
	p.person({"coat": "#7a5a6a", "hair": "#8a5a34", "hairdo": "tail", "size": 0.8}, 52, -26, 1.9, -0.3)
	p.stage("tischgast", func(s: StageModel) -> void:
		s.box(-16, -72, 32, 50, -4, 4, WOOD.darkened(0.1), Finish.WOOD, 1.0))
	p.person(pale, 0, -14, 2.1, 0.0, 0.10, {"blink": true, "dead": true})
	p.stage("tischchen", func(s: StageModel) -> void:
		s.slab(0, -40, 16, Vector3(40, 2.6, 12), WOOD, Finish.WOOD, 1.0)
		for x: float in [-34.0, 34.0]:
			s.box(x - 2.4, -38, 5, 38, 22, 5, WOOD.darkened(0.15), Finish.WOOD, 1.0)
		s.ball(0, -44, 20, Vector3(13, 2, 8), Color(0.92, 0.91, 0.86), Finish.SHELL)
		s.ball(0, -46, 20, Vector3(9, 2.4, 5.4), Color(0.50, 0.30, 0.14), Finish.WET)
		s.rod(18, -43, 30, -44, 22, 0.9, STEEL.lightened(0.2)))


static func _well(p: ScenePainter, node: String) -> void:
	p.stage("brunnen", func(s: StageModel) -> void:
		for x: float in [-52.0, 52.0]:
			s.box(x - 4, -166, 8, 120, 0, 8, WOOD, Finish.WOOD, 1.4)
		s.rod(-58, -152, 58, -152, 0, 4.4, WOOD.lightened(0.1), Finish.WOOD)
		for i: int in 5:
			s.hoop(-10 + i * 5, -152, 0, 5.2, 1.2, Color(0.72, 0.62, 0.44), Finish.CLOTH)
		s.slab(-30, -176, 2, Vector3(36, 3, 20), Color(0.46, 0.22, 0.16), Finish.TILES, 1.0, Vector3(0, 0, 0.35))
		s.slab(30, -176, 2, Vector3(36, 3, 20), Color(0.46, 0.22, 0.16), Finish.TILES, 1.0, Vector3(0, 0, -0.35))
		s.ball(0, -58, 0, Vector3(58, 9, 26), Color(0.03, 0.03, 0.04), Finish.CLOTH)
		for ring: int in 3:
			for i: int in 9:
				var a: float = PI * (i + 0.5 * (ring % 2)) / 9.0
				s.slab(-cos(a) * 58, -10 - ring * 15, sin(a) * 26, Vector3(10.6, 7, 5), STONE.darkened(0.1 * ((i + ring) % 3)), Finish.ROCK, 2.0, Vector3(0, cos(a) * 1.1, 0)))
	if node == "r2a":
		p.person({"coat": "#4a5a4a", "skin": "#cfd2c0", "hair": "#c8c4b4", "beard": "long", "hairdo": "long", "wear": "rags"}, 0, -30, 2.3, 0.0, 0.0, {"mouth": 0.5})
		p.stage("brunnenrand", func(s: StageModel) -> void:
			for ring: int in 3:
				for i: int in 7:
					var a: float = PI * (i + 1.0 + 0.5 * (ring % 2)) / 9.0
					s.slab(-cos(a) * 58, -10 - ring * 15, 26 + sin(a) * 8, Vector3(10.6, 7, 5), STONE.darkened(0.1 * ((i + ring) % 3)), Finish.ROCK, 2.0, Vector3(0, cos(a) * 1.1, 0)))
		return
	for x: float in [-8.0, 8.0]:
		if fmod(p.time, 4.0) < 3.7:
			p.oval(x, -62, 3.2, 2.2, Color(0.95, 0.93, 0.70))
			p.oval(x + p.sway(0.8), -62, 1.3, 1.6, INK)
	if node == "r2c":
		p.piece("eimer", func(s: StageModel) -> void:
			s.drum(0, 0, 0, 15, 24, STEEL.darkened(0.1))
			for i: int in 9:
				s.plate(-9 + i * 2.4, -13 - i % 3 * 2, 4 + i % 4 * 2, 3.6, 0.7, FigureModel.BRASS)
			s.ball(2, -19, 8, Vector3(2.6, 3.4, 2.4), Color(0.95, 0.93, 0.86), Finish.SHELL), 0, -104 + 2 * p.sway(1.4), Vector3(20, 26, 18), 1.0, 0.05 * p.sway(1.4))
	p.line(0, -148, 0, -120 if node == "r2c" else -66, Color(0.72, 0.62, 0.44), 1.8)
	p.words(Language.t("„Ja.“") if node == "r2" else "", 0, -92, 13, Color(0.95, 0.93, 0.80, 0.6 + 0.4 * p.sway(1.2)), 60)


static func _stretchers(p: ScenePainter) -> void:
	for i: int in 2:
		var x: float = -2.0 if i == 0 else 4.0
		var y: float = -62.0 if i == 0 else -14.0
		p.place(Vector2(x, y), 0.0, Vector2.ONE * (0.85 if i == 0 else 1.0))
		p.piece("trage", func(s: StageModel) -> void:
			for z: float in [-12.0, 12.0]:
				s.rod(-88, -18, 88, -18, z, 2.2, WOOD.lightened(0.1), Finish.WOOD)
			s.box(-70, -20, 140, 4, 12, 24, Color(0.42, 0.44, 0.34), Finish.CLOTH, 1.0)
			for k: float in [-60.0, 60.0]:
				s.rod(k, -17, k, 0, 12, 1.6, WOOD, Finish.WOOD)
			s.ball(-54, -24, 0, Vector3(16, 6, 11), LINEN, Finish.CLOTH)
			s.ball(10, -28, 0, Vector3(52, 12, 13), Color(0.52, 0.30, 0.26), Finish.CLOTH)
			s.stain()
			for k: int in 5:
				s.slab(-26 + k * 18, -30, 4, Vector3(2, 16, 14), Color(0.80, 0.68, 0.44), Finish.CLOTH, 0.0)
			s.fresh(), 0, 0, Vector3(92, 46, 8))
		p.place()
	p.head({"hair": "#a8742e", "hairdo": "tail", "skin": "#eac0b0"}, -30, -84, 1.7, 0.0, -PI / 2.0 + 0.2, {"blink": true})
	p.head({"hair": "#d9d6cc", "hairdo": "bun", "skin": "#d8b8a4", "glasses": true}, -30, -40, 2.0, 0.0, -PI / 2.0 + 0.3, {"mouth": 0.5 + 0.5 * p.sway(3.0)})
	p.piece("dosis", func(s: StageModel) -> void:
		s.drum(0, -9, 0, 5.4, 16, Color(0.62, 0.78, 0.84), Finish.GLASS)
		s.drum(0, -19, 0, 3.8, 5, RED, Finish.METAL)
		s.box(-5, -13, 10, 7, 6, 1, LINEN, Finish.CLOTH, 0.4), 60, -100 + 2 * p.sway(1.4), Vector3(10, 26, 4), 1.4)
	p.glow(60, -114, 30, Color(0.7, 0.9, 1.0, 0.26))


static func _strangers(p: ScenePainter, node: String) -> void:
	var looks: Array[Dictionary] = [{"coat": "#5a4a3a", "hair": "#c8c4b4", "beard": "long", "hat": "#4a3a2a", "hatkind": "brim"}, {"coat": "#6a4a4a", "hair": "#4a3020", "hairdo": "bun", "wear": "scarf"}, {"coat": "#4a5a5a", "hair": "#8a5a34", "size": 0.8}, {"coat": "#6a6048", "hair": "#2a221c", "beard": "stubble", "wear": "scarf"}, {"coat": "#4a4a5a", "hair": "#a8742e", "hairdo": "tail", "size": 0.74}]
	if node == "r4b":
		for i: int in 5:
			p.bones("sit", {"coat": looks[i]["coat"], "trousers": "#2c3038", "shoes": "#2a1c12"}, -70 + i * 32, -24 + i % 2 * 5, 1.7, 0.0)
		p.snow(24)
	else:
		for i: int in 5:
			p.person(looks[i], -70 + i * 31, -34 + i % 2 * 7, 1.75, 0.3 - i * 0.12)
	p.piece("ziege", func(s: StageModel) -> void:
		var fur: Color = Color(0.86, 0.84, 0.76)
		s.ball(0, -26, 0, Vector3(20, 11, 9), fur, Finish.HAIR)
		s.melt(3.0)
		s.rod(-16, -32, -24, -48, 0, 6, fur, Finish.HAIR, 4.4)
		s.ball(-30, -52, 0, Vector3(9.6, 6, 5.4), fur, Finish.HAIR, Vector3(0, 0, 0.4))
		s.fresh()
		for x: float in [-13.0, -7.0, 9.0, 15.0]:
			s.rod(x, -20, x + 1, 0, 5 if int(absf(x)) % 2 == 1 else -5, 2.0, fur.darkened(0.1), Finish.HAIR, 1.6)
			s.ball(x + 1, -1, 5, Vector3(2.4, 1.8, 2.4), INK, Finish.SHELL)
		for z: float in [-2.0, 3.0]:
			s.rod(-26, -57, -18, -68, z, 1.6, Color(0.56, 0.50, 0.40), Finish.SHELL, 0.6)
			s.rod(-24, -54, -17, -52, z * 2.0, 2.0, fur.darkened(0.12), Finish.HAIR, 1.0)
		s.ball(-32, -54, 5, Vector3(1.5, 1.2, 0.9), Color(0.86, 0.72, 0.30), Finish.GLASS)
		s.box(-33.4, -54.4, 2.8, 0.9, 6.2, 0.6, INK, Finish.GLASS, 0.2)
		s.rod(-36, -48, -37, -38, 0, 2.0, fur.lightened(0.05), Finish.HAIR, 0.5)
		s.rod(19, -32, 25, -38, 0, 2.2, fur, Finish.HAIR, 1.0), 60, -6, Vector3(42, 72, 6), 0.95)
	if node == "r4c":
		p.thing("coffin_open", -36, 2, 2.4, 0.9, 0.0, WOOD)
	else:
		p.piece("handwagen", func(s: StageModel) -> void:
			s.box(-34, -36, 68, 16, 10, 22, WOOD, Finish.BOARDS, 1.0)
			s.wheel(-20, -12, 14, 12, 1.4, WOOD.darkened(0.2))
			s.wheel(20, -12, 14, 12, 1.4, WOOD.darkened(0.2))
			s.rod(34, -28, 56, -42, 4, 1.8, WOOD.lightened(0.1), Finish.WOOD)
			s.box(-26, -52, 34, 17, 4, 14, WOOD.darkened(0.2), Finish.WOOD, 1.0)
			s.ball(18, -42, 4, Vector3(14, 9, 9), Color(0.50, 0.42, 0.30), Finish.CLOTH), -34, -2, Vector3(62, 58, 6), 0.95)


static func _funeral_of_maier(p: ScenePainter) -> void:
	p.stage("maiers_grab", func(s: StageModel) -> void:
		s.ball(0, -10, 6, Vector3(70, 17, 22), SOIL.lightened(0.05), Finish.ROCK)
		for i: int in 9:
			var x: float = -56.0 + i * 14
			s.rod(x, -20, x + 2, -34, 20, 0.8, LEAF, Finish.LEATHER)
			s.ball(x + 2, -36, 20, Vector3(4, 4, 3), [RED, Color(0.92, 0.80, 0.36), Color(0.86, 0.60, 0.72)][i % 3], Finish.CLOTH)
			s.ball(x + 2, -36, 23, Vector3(1.5, 1.5, 1), FigureModel.BRASS, Finish.CLOTH))
	p.somebody("emma", -56, -40, 2.0, 0.5, 0.0, {"mouth": 0.5 + 0.5 * p.sway(5.0)})
	p.person({"coat": "#2a2a2e", "hair": "#4a3020", "size": 0.72, "hat": "#1e1e22", "hatkind": "brim"}, 54, -42, 2.0, -0.4)
	p.person({"coat": "#2a2a2e", "hair": "#c08a3a", "hairdo": "tail", "size": 0.68, "hat": "#1e1e22", "hatkind": "brim"}, 78, -36, 2.0, -0.5)
	var maier: Dictionary = Content.unit("maier")["look"]
	p.head(maier, 0, -26, 2.5, 0.0, 0.0, {"blink": fmod(p.time, 3.0) < 1.8})


static func _straws(p: ScenePainter) -> void:
	p.stage("halme", func(s: StageModel) -> void:
		var skin: Color = Color(0.80, 0.60, 0.48)
		s.rod(6, 10, 2, -46, 4, 15, Color(0.34, 0.30, 0.26), Finish.CLOTH, 12)
		s.rod(2, -44, 0, -64, 6, 9, skin, Finish.SKIN, 8)
		for i: int in 9:
			var high: float = 46.0 if i == 6 else 78.0 + i % 3 * 5
			s.rod(-18 + i * 4.4, -84, -34 + i * 8.4, -84 - high, 6, 1.7, Color(0.86, 0.74, 0.40).lightened(0.06 * (i % 3)), Finish.SHELL, 1.4)
		s.ball(0, -80, 6, Vector3(21, 18, 12), skin, Finish.SKIN)
		for i: int in 4:
			s.rod(-20, -92 + i * 9, 13, -94 + i * 9, 16, 5.0, skin.lightened(0.03 * (i % 2)), Finish.SKIN, 4.2)
			s.ball(-19, -92 + i * 9, 20, Vector3(2.6, 3, 1.2), Color(0.90, 0.78, 0.68), Finish.SHELL)
		s.rod(16, -68, 4, -100, 20, 5.0, skin.darkened(0.04), Finish.SKIN, 4.2))
	p.glow(16, -122, 26, Color(1.0, 0.35, 0.25, 0.22 + 0.10 * p.sway(3.0)))


static func _catfish(p: ScenePainter) -> void:
	p.stage("welsschlitten", func(s: StageModel) -> void:
		var hide: Color = Color(0.32, 0.36, 0.33)
		for z: float in [-4.0, 22.0]:
			s.rod(-86, -4, 80, -4, z, 2.4, WOOD, Finish.WOOD)
			s.rod(80, -4, 92, -18, z, 2.4, WOOD, Finish.WOOD)
		for i: int in 5:
			s.rod(-74 + i * 36, -5, -74 + i * 36, -14, 20, 2.0, WOOD.darkened(0.1), Finish.WOOD)
		s.ball(-36, -44, 4, Vector3(52, 28, 24), hide, Finish.WET)
		s.melt(8.0)
		s.ball(26, -36, 2, Vector3(48, 18, 16), hide.darkened(0.06), Finish.WET)
		s.rod(60, -32, 90, -48, 0, 9, hide, Finish.WET, 3)
		s.fresh()
		s.ball(-60, -26, 18, Vector3(30, 7, 12), Color(0.66, 0.60, 0.50), Finish.SKIN)
		s.ball(-66, -34, 22, Vector3(23, 3, 7), INK, Finish.WET)
		for x: float in [-1.0, 1.0]:
			s.rod(-74 + 14 * x, -40, -70 + 30 * x, -76, 20, 1.6, hide.lightened(0.1), Finish.WET, 0.6)
		s.ball(-56, -58, 22, Vector3(4.4, 4.4, 3), Color(0.90, 0.88, 0.76), Finish.GLASS)
		s.rod(-60, -62, -52, -54, 26, 0.8, INK)
		s.rod(-52, -62, -60, -54, 26, 0.8, INK)
		for i: int in 3:
			s.rod(-26 + i * 34, -8, -22 + i * 34, -64 + i * 9, 24, 1.3, Color(0.72, 0.62, 0.44), Finish.CLOTH))
	p.somebody("kurt", -64, -74, 1.4, 0.5)
	p.somebody("kerstin", 56, -66, 1.5, -0.5)


static func _dough(p: ScenePainter) -> void:
	for i: int in 4:
		p.somebody(["kurt", "vroni", "praktikum", "hedwig"][i], -66 + i * 44, -58, 1.5, 0.2 - i * 0.12)
	p.stage("teigtisch", func(s: StageModel) -> void:
		s.slab(0, -32, 10, Vector3(88, 3, 18), WOOD, Finish.WOOD, 1.0)
		for x: float in [-78.0, 78.0]:
			s.box(x - 4, -30, 8, 30, 22, 8, WOOD.darkened(0.15), Finish.WOOD, 1.0)
		for i: int in 6:
			var x: float = -70.0 + i * 28
			s.ball(x, -42, 12, Vector3(12.4, 8.4, 9), Color(0.90, 0.80, 0.60).darkened(0.05 * (i % 3)), Finish.SKIN)
			for k: float in [-3.6, 3.6]:
				s.ball(x + k, -44, 20, Vector3(1.3, 1.6, 0.9), INK, Finish.GLASS)
			s.rod(x - 3, -39, x + 3, -39 + i % 2, 20.6, 0.8, Color(0.50, 0.30, 0.20), Finish.SKIN))
	for i: int in 3:
		var t: float = fmod(p.time * 0.3 + i * 0.33, 1.0)
		p.words("♪", -50 + i * 46 + 5 * p.sway(1.0, i), -60 - t * 40, 12, Color(0.95, 0.88, 0.62, 1.0 - t), 20)


## The ingredients are read out, with dates of birth.
static func _recipe(p: ScenePainter, many: bool) -> void:
	p.stage("teller", func(s: StageModel) -> void:
		s.slab(0, -26, 4, Vector3(90, 3, 24), WOOD, Finish.BOARDS, 1.0)
		s.ball(-34, -33, 14, Vector3(34, 4, 16), Color(0.90, 0.89, 0.84), Finish.SHELL)
		s.ball(-34, -37, 14, Vector3(25, 4.4, 11), Color(0.50, 0.22, 0.10), Finish.WET)
		for i: int in 5:
			s.slab(-48 + i * 7, -41, 14 + i % 2 * 5, Vector3(4, 3, 4), Color(0.46, 0.26, 0.16), Finish.SKIN, 1.6, Vector3(i, i * 2, 0))
		s.rod(12, -32, 36, -33, 24, 1.4, STEEL.lightened(0.2)))
	p.sheet(34, -108, 84, 104, 0.03)
	p.words(Language.t("Zutaten"), 34, -146, 12, INK, 76)
	var names: Array[String] = ["Krautter, Hans, 2077", Language.t("Paprika"), Language.t("Lorbeer")]
	if many:
		names = ["Pfleiderer, Karl, 2061", "Kolb, Erwin, 2079", "Schempp, Rosa, 2055", "Lauinger, Fritz, 2068", Language.t("Lorbeer")]
	for i: int in names.size():
		p.words(names[i], 34, -128 + i * 14, 8, INK, 78, false)
	if not many:
		p.piece("schuhe", func(s: StageModel) -> void:
			for x: float in [-10.0, 10.0]:
				s.ball(x, -5, 4, Vector3(7, 5.4, 13), Color(0.30, 0.19, 0.11), Finish.LEATHER)
				s.ball(x, -11, -3, Vector3(5.6, 7, 6), Color(0.30, 0.19, 0.11), Finish.LEATHER)
				s.ball(x, -17, -3, Vector3(4, 2, 4), INK, Finish.CLOTH), -34, 0, Vector3(22, 26, 8), 1.1)


static func _postman(p: ScenePainter, node: String) -> void:
	yard(p, -92, true)
	p.stage("beet_im_frost", func(s: StageModel) -> void:
		s.ball(0, -14, 0, Vector3(88, 26, 26), SOIL, Finish.ROCK)
		for i: int in 12:
			s.slab(-78 + i * 14, -20 - sin(i * 0.28) * 14, 18, Vector3(6, 3.4, 5), SOIL.lightened(0.10 * (i % 3)), Finish.ROCK, 1.2, Vector3(i, i * 0.7, 0))
			if i % 2 == 0:
				s.ball(-76 + i * 14, -28 - sin(i * 0.28) * 14, 14, Vector3(9, 2.4, 7), SNOW, Finish.PLASTER))
	p.bones("sit", POSTMAN, -14, -24, 2.7, 0.25, -0.12)
	p.stage("posttasche", func(s: StageModel) -> void:
		var hide: Color = Color(0.40, 0.24, 0.12)
		s.box(18, -56, 46, 34, 26, 12, hide, Finish.LEATHER, 3.0)
		s.slab(41, -46, 33, Vector3(24, 13, 1.4), hide.darkened(0.12), Finish.LEATHER, 1.6, Vector3(-0.1, 0, 0))
		s.box(38, -40, 7, 7, 36, 2, FigureModel.BRASS, Finish.METAL, 1.0)
		s.rod(22, -54, -14, -88, 24, 1.8, hide.darkened(0.2), Finish.LEATHER)
		for i: int in 4:
			s.slab(26 + i * 9, -62, 24 - i, Vector3(8, 6, 0.6), LINEN.darkened(0.06 * i), Finish.CLOTH, 0.3, Vector3(0, 0, 0.2 - i * 0.14))
		s.hoop(-34, -34, 30, 8, 2.0, FigureModel.BRASS) # The horn
		s.rod(-34, -26, -52, -22, 30, 1.8, FigureModel.BRASS, Finish.METAL, 6.0))
	if node == "zehn":
		p.sheet(44, -132, 80, 40, -0.04)
		p.words(Language.t("Zieh dich warm an."), 44, -136, 10, INK, 74)
		p.words(Language.t("Mama"), 60, -120, 8, INK, 40, false)
	p.snow(28)
