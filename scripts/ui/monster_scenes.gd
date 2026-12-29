class_name MonsterScenes
extends RefCounted

## Pictures for the things around the creatures that SPATZ made by taking requests too literally.

const IDS: Array[String] = ["anlage", "wels_ufer", "regler", "puppe", "baustelle", "nachwuchs"]
const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const RED: Color = Color(0.72, 0.18, 0.13)
const BONE: Color = Color(0.84, 0.79, 0.66)
const STONE: Color = Color(0.55, 0.52, 0.48)


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"anlage": _merger(p, node)
		"wels_ufer": _bank(p, node)
		"regler": _dial(p, node)
		"puppe": _dummy(p, node)
		"baustelle": _site(p, node)
		"nachwuchs": _index(p)


## A dryer for people. Three doors lead in, one leads out.
static func _merger(p: ScenePainter, node: String) -> void:
	p.room(Color(0.46, 0.51, 0.48), -40, Color(0.32, 0.33, 0.32), Finish.TILES, Finish.TILES)
	var dead: bool = node in ["raus", "kaputt"]
	var still: bool = dead or node == "leer"
	var shake: float = 0.0 if still else p.sway(19.0) * 0.7
	p.shadow(0, -8, 74, 9)
	p.stage("waschkeller", func(s: StageModel) -> void:
		for side: float in [-1.0, 1.0]:
			s.box(74 * side - 16, -86, 32, 78, -2, 26, Color(0.84, 0.84, 0.80), Finish.SHELL, 2.4)
			s.box(74 * side - 14, -84, 28, 11, -1, 3, Color(0.70, 0.71, 0.68), Finish.SHELL, 1.0)
			s.hoop(74 * side, -46, 0, 11, 2.0, STEEL)
			s.ball(74 * side, -46, -2, Vector3(9.6, 9.6, 3), Color(0.14, 0.18, 0.21), Finish.GLASS)
		s.rod(-94, -192, 94, -192, -12, 4, STEEL)
		s.rod(-30, -192, -30, -176, -12, 5, STEEL)
		s.rod(30, -192, 30, -176, -12, 5, STEEL)
		s.ball(-74, -92, -8, Vector3(15, 6, 8), Color(0.52, 0.56, 0.66), Finish.CLOTH)
		s.ball(-68, -98, -8, Vector3(9, 5, 7), Color(0.74, 0.46, 0.40), Finish.CLOTH))
	p.place(Vector2(shake, 0))
	p.stage("anlage|%s" % dead, func(s: StageModel) -> void:
		var paint: Color = Color(0.86, 0.85, 0.78)
		s.box(-54, -178, 108, 170, 10, 26, paint, Finish.METAL, 5.0)
		s.carve(0.6)
		s.ball(0, -66, 10, Vector3(35, 35, 24), INK, Finish.METAL)
		s.fresh()
		s.box(-54, -178, 108, 23, 12, 26, Color(0.34, 0.48, 0.50), Finish.METAL, 4.0)
		s.box(-48, -174, 96, 15, 13, 4, Color(0.05, 0.10, 0.09), Finish.GLASS, 1.6)
		for i: int in 3:
			s.box(-48 + i * 34, -152, 28, 37, 11.4, 4, STEEL.darkened(0.05), Finish.METAL, 2.0)
			s.box(-45 + i * 34, -149, 22, 31, 12, 4, Color(0.14, 0.14, 0.15), Finish.METAL, 1.4)
			s.rod(-27 + i * 34, -138, -27 + i * 34, -128, 14, 1.4, STEEL)
		s.hoop(0, -66, 11, 38, 4.4, STEEL.lightened(0.05))
		s.hoop(0, -66, 13, 34, 1.2, INK, Finish.LEATHER)
		s.box(37, -72, 9, 12, 15, 5, STEEL.darkened(0.2), Finish.METAL, 2.0)
		for side: float in [-1.0, 1.0]:
			s.ball(-46 * side, -104, 10.6, Vector3(2, 2, 1.4), STEEL, Finish.METAL)
			s.ball(-46 * side, -22, 10.6, Vector3(2, 2, 1.4), STEEL, Finish.METAL)
			s.box(44 * side - 7, -10, 14, 8, 9, 16, INK, Finish.LEATHER, 2.0)
		s.ball(-44, -28, 9.6, Vector3(5, 13, 1.2), Color(0.55, 0.32, 0.18), Finish.ROCK) # Rust, probably
		s.ball(-39, -20, 10, Vector3(4, 8, 1.2), ScenePainter.BLOOD.darkened(0.2), Finish.WET)
		if dead:
			for i: int in 3:
				s.rod(44 + i * 3, -44, 50 + i * 6, -30 + i * 4, 14, 1.4, [RED, Color(0.3, 0.5, 0.8), Color(0.85, 0.72, 0.2)][i], Finish.LEATHER)
				s.rod(50 + i * 6, -30 + i * 4, 46 + i * 9, -16 + i * 3, 14, 1.4, [RED, Color(0.3, 0.5, 0.8), Color(0.85, 0.72, 0.2)][i], Finish.LEATHER, 0.6))
	p.words(Language.t("Haushaltsgröße: %s") % ("?" if dead else "1" if node in ["zurueck", "leer"] else "3"), 0, -163, 9, Color(0.55, 1.0, 0.75) if not dead else Color(1.0, 0.62, 0.45), 92)
	for i: int in 3:
		p.words(["A", "B", "C"][i], -34.0 + i * 34.0, -128, 12, Color(0.86, 0.80, 0.62), 20)
	p.place()
	var turn: float = 0.0 if still else p.time * (-3.0 if node == "zurueck" else 3.0)
	for i: int in 0 if node == "leer" else 5:
		var at: Vector2 = Vector2.from_angle(turn + i * TAU / 5.0) * 19.0
		if i < 3: # Somebody is still looking out.
			var look: Dictionary = {"kind": "person", "coat": "#6a6a6a", "hat": "", "skin": ["#e0b394", "#9e6b52", "#e6ccb8"][i], "hair": ["#6a4a2a", "#241a16", "#b8b0a4"][i], "hairdo": ["", "bun", "bald"][i]}
			p.head(look, at.x + shake, at.y - 55, 1.8, 0.2 * (i - 1), 0.35 * sin(turn + i), {"mouth": 1.0})
		else:
			p.thing("hand", at.x + shake, at.y - 66, 1.2, 0.0, turn + i, [Color(0.88, 0.70, 0.58), Color(0.62, 0.42, 0.32)][i - 3])
	p.oval(shake, -66, 32, 32, Color(0.55, 0.75, 0.80, 0.10))
	p.shape([shake - 24, -78, shake - 12, -92, shake - 4, -94, shake - 20, -72], Color(1, 1, 1, 0.22))
	if dead:
		for i: int in 6:
			var spark: float = fmod(p.time * 1.6 + i * 0.37, 1.0)
			p.line(50 + i * 3, -30 - spark * 26, 52 + i * 4, -34 - spark * 30, Color(1.0, 0.85, 0.35, 1.0 - spark), 1.4)
		p.glow(54, -36, 24, Color(1.0, 0.8, 0.4, 0.3 * absf(p.sway(13.0))))
	if node == "taube":
		p.somebody("taube", 58, -6, 2.0, -0.8)
	p.stage("pantoffel", func(s: StageModel) -> void: # One slipper has not come along.
		var felt: Color = Color(0.46, 0.28, 0.18)
		s.ball(-56, -7, 24, Vector3(12, 2.4, 6), felt.darkened(0.4), Finish.LEATHER)
		s.ball(-50, -9, 24, Vector3(7, 4.4, 6), felt, Finish.CLOTH)
		s.ball(-50, -13, 25, Vector3(2.6, 2.6, 2.6), RED, Finish.HAIR))


static func _creature(p: ScenePainter, type: String, x: float, y: float, grow: float, yaw: float, pose: Dictionary, room: Vector2) -> void:
	var look: Dictionary = Content.unit(type)["look"]
	p.model("monster|%s|%s" % [type, pose], CreatureModel.build.bind(look, pose), x, y, grow, yaw, 0.0, room)


## A hand waves. It is not attached to anybody.
static func _bank(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.20, 0.20, 0.22), Color(0.58, 0.46, 0.32), -118, Color(0.17, 0.25, 0.26))
	var inside: bool = node in ["hubert", "wohnen", "raus", "frieden"]
	p.stage("fischerviertel|%s" % inside, func(s: StageModel) -> void:
		for i: int in 8:
			var high: float = 16.0 + (i * 7) % 13
			s.box(-92 + i * 24, -116 - high, 20, high + 4, -44, 8, Color(0.36, 0.30, 0.25).lightened(0.05 * (i % 3)), Finish.PLASTER, 0.4)
			for side: float in [-1.0, 1.0]:
				s.slab(-82 + i * 24 + 5.4 * side, -121 - high, -46, Vector3(8, 1, 6), Color(0.38, 0.19, 0.13), Finish.TILES, 0.3, Vector3(0, 0, -0.75 * side))
			s.box(-86 + i * 24, -112 - high, 4, 5, -39, 2, INK if i % 3 != 1 else Color(0.90, 0.60, 0.24), Finish.GLASS, 0.3)
		s.slab(0, -62, -20, Vector3(96, 62, 2), Color(0.20, 0.31, 0.33), Finish.WATER, 0.4, Vector3(-0.35, 0, 0))
		if inside: # Straight into the mouth, with somebody at home.
			var skin: Color = Color(0.36, 0.41, 0.33)
			s.ball(0, -76, 0, Vector3(82, 66, 26), skin, Finish.WET)
			s.carve(3.0)
			s.ball(0, -72, 24, Vector3(64, 46, 40), Color(0.66, 0.20, 0.23), Finish.WET)
			s.fresh()
			s.ball(0, -72, -20, Vector3(60, 42, 4), Color(0.36, 0.08, 0.11), Finish.WET)
			for i: int in 5:
				var a: float = PI + 0.5 + i * (PI - 1.0) / 4.0
				s.rod(0, -72, cos(a) * 58, -72 + sin(a) * 40, -14, 2.0, Color(0.56, 0.16, 0.19), Finish.WET)
			for i: int in 24:
				var a: float = i * TAU / 24.0
				s.rod(cos(a) * 63, -72 + sin(a) * 46, cos(a) * 53, -72 + sin(a) * 36, 17, 2.4, BONE, Finish.SHELL, 0.4)
			for side: float in [-1.0, 1.0]:
				s.ball(48 * side, -128, 8, Vector3(8, 7, 6), Color(0.92, 0.80, 0.40), Finish.GLASS)
				s.ball(48 * side, -128, 13, Vector3(3, 4, 2), INK, Finish.GLASS)
				s.rod(66 * side, -92, 90 * side, -118, 10, 2.6, skin.darkened(0.1), Finish.WET, 0.7)
				s.rod(60 * side, -40, 88 * side, -28, 10, 2.2, skin.darkened(0.1), Finish.WET, 0.7)
			s.ball(-2, -38, 4, Vector3(44, 7, 16), Color(0.78, 0.32, 0.36), Finish.WET)
			s.rod(-40, -100, 28, -99, -8, 0.5, ScenePainter.PAPER, Finish.CLOTH) # Washing day
			for i: int in 4:
				s.box(-36 + i * 16, -99, 11, 12 - i % 2 * 3, -7, 1.4, [Color(0.45, 0.60, 0.72), Color(0.75, 0.62, 0.40), Color(0.50, 0.62, 0.42), Color(0.72, 0.45, 0.40)][i], Finish.CLOTH, 0.6)
			s.box(12, -62, 16, 20, 4, 12, Color(0.22, 0.21, 0.22), Finish.METAL, 2.0)
			s.box(14.4, -58, 11, 9, 4.8, 3, Color(1.0, 0.55, 0.18), Finish.GLOW, 1.0)
			s.rod(20, -62, 20, -104, -2, 2.4, Color(0.22, 0.21, 0.22)))
	for i: int in 0 if inside else 16:
		var y: float = -112.0 + i * 5.6
		var x: float = -80.0 + fmod(i * 47.0 + p.time * 4.0, 160.0)
		p.line(x, y, x + 12 + i, y, Color(0.65, 0.74, 0.70, 0.28), 1.0)
	if inside:
		p.glow(18, -60, 50, Color(1.0, 0.62, 0.25, 0.42 + 0.08 * p.sway(5.0)))
		p.person({"kind": "person", "coat": "#5a6a4a", "skin": "#e0b090", "hair": "#8a8276", "hat": "", "beard": "full", "wear": "suspenders"}, -14, -40, 0.95, 0.4, 0.0, {"mouth": 0.5 + 0.5 * p.sway(6.0)} if node != "frieden" else {})
		return
	if node == "tot":
		p.oval(6, -58, 4 + fmod(p.time * 2.0, 5.0), 3 + fmod(p.time * 2.0, 5.0), Color(0.75, 0.85, 0.85, 0.4))
		p.stage("hubertshut", func(s: StageModel) -> void:
			s.ball(-32, -41, 6, Vector3(15, 2.4, 8), Color(0.48, 0.41, 0.25), Finish.CLOTH)
			s.ball(-32, -45, 6, Vector3(8, 6, 6), Color(0.48, 0.41, 0.25), Finish.CLOTH)
			s.rod(-39, -42, -25, -42, 11, 1.3, RED, Finish.CLOTH)
			s.rod(-27, -45, -20, -54, 9, 0.8, ScenePainter.PAPER, Finish.HAIR, 1.4))
	elif node == "start":
		var wave: float = p.sway(4.0)
		p.oval(8, -60, 18, 4, Color(0.75, 0.85, 0.85, 0.35))
		p.cut = -58.0
		p.thing("hand", 8, -87, 1.7, 0.0, -PI / 2.0 + wave * 0.16, Color(0.80, 0.64, 0.54))
		p.cut = -14.0
		p.piece("welskopf", func(s: StageModel) -> void: # Look closely.
			var skin: Color = Color(0.30, 0.36, 0.30)
			s.ball(0, 6, 0, Vector3(30, 8, 12), skin, Finish.WET)
			for side: float in [-1.0, 1.0]:
				s.ball(17 * side, -0.6, 5, Vector3(3.4, 2.6, 2.4), Color(0.90, 0.80, 0.40), Finish.GLASS)
				s.ball(17 * side, -0.6, 7, Vector3(1.0, 1.6, 0.9), INK, Finish.GLASS)
				s.rod(24 * side, 1, 33 * side, -9, 4, 1.4, skin, Finish.WET, 0.9)
				s.rod(33 * side, -9, 44 * side, -3, 4, 0.9, skin, Finish.WET, 0.4), 8, -57 + p.sway(1.4), Vector3(48, 14, 6))
	else:
		_creature(p, "donauwels", 4, -34, 2.3 if node != "hinein" else 2.9, -0.45, {"hit": 1.0, "mouth": 1.0} if node in ["hinein", "sehen", "boeller"] else {}, Vector2(46, 48))
	if node == "boeller":
		p.words("Habe die Ehre", 0, -160, 13, Color(1.0, 0.80, 0.40), 150)
		p.glow(0, -56, 60, Color(1.0, 0.6, 0.2, 0.4 + 0.2 * p.sway(9.0)))
	p.stage("ufer", func(s: StageModel) -> void:
		s.ball(-60, 4, 14, Vector3(60, 27, 14), Color(0.38, 0.31, 0.22), Finish.ROCK)
		s.ball(50, 6, 12, Vector3(70, 26, 14), Color(0.36, 0.30, 0.21), Finish.ROCK)
		for i: int in 16:
			s.rod(-86 + i * 11.5, -10 - i % 3 * 4, -88 + i * 11.5 + sin(i * 1.9) * 5, -26 - i % 4 * 5, 22, 1.1, Color(0.42, 0.44, 0.22).lightened(0.06 * (i % 3)), Finish.GRASS, 0.3)
		s.rod(-62, -4, -62, -84, 18, 2.2, STEEL)
		s.plate(-62, -72, 21, 18, 1.4, ScenePainter.PAPER, Finish.METAL)
		s.hoop(-62, -72, 22.6, 16.4, 1.8, RED, Finish.SHELL)
		s.carve(0.4)
		s.ball(-50, -88, 22, Vector3(9, 8, 9), RED, Finish.METAL)) # Something has taken a bite.
	p.words(Language.t("verboten"), -63, -68, 7, Color(0.70, 0.15, 0.12), 30)


## Suffering, buildings one to four. Somebody has turned it off and nobody has asked what for.
static func _dial(p: ScenePainter, node: String) -> void:
	p.room(Color(0.58, 0.65, 0.61), -30, Color(0.36, 0.39, 0.37), Finish.PLASTER, Finish.TILES)
	var calm: bool = node in ["sanft", "hart", "an"]
	p.stage("sichtscheibe", func(s: StageModel) -> void:
		s.box(20, -182, 68, 120, -8, 8, Color(0.36, 0.42, 0.40), Finish.METAL, 3.0)
		s.box(27, -175, 54, 106, -7, 6, Color(0.76, 0.86, 0.82), Finish.TILES, 1.0)
		for i: int in 4:
			s.ball(24 + i % 2 * 60, -178 + i / 2 * 112, -7, Vector3(2, 2, 1.4), STEEL, Finish.METAL))
	var types: Array[String] = ["gutgelaunt", "gutgelaunte"]
	for i: int in 2:
		var jump: float = 0.0 if calm else absf(p.sway(3.0 + i, i)) * 5.0
		var look: Dictionary = (Content.unit(types[i])["look"] as Dictionary).duplicate()
		if calm:
			look["mouth"] = "grim"
		p.person(look, 42 + i * 24, -74 - jump, 1.35, -0.3 + i * 0.3)
	p.shape([28, -174, 48, -174, 32, -110, 28, -110], Color(1, 1, 1, 0.13))
	if node == "hart":
		for i: int in 6:
			p.line(52, -128, 52 + cos(i * 1.1) * 30, -128 + sin(i * 1.1) * 46, Color(0.95, 1.0, 1.0, 0.8), 1.0)
	p.stage("regler", func(s: StageModel) -> void:
		s.box(-86, -174, 100, 134, 4, 14, Color(0.70, 0.68, 0.57), Finish.METAL, 4.0)
		s.box(-79, -167, 86, 22, 5, 4, Color(0.80, 0.78, 0.66), Finish.METAL, 2.0)
		for i: int in 4:
			s.ball(-80 + i % 2 * 88, -168 + i / 2 * 122, 4.8, Vector3(2.4, 2.4, 1.6), STEEL, Finish.METAL)
		s.plate(-36, -100, 5, 45, 1.6, Color(0.60, 0.58, 0.48), Finish.METAL)
		for i: int in 11:
			var a: float = PI * 0.8 + i * PI * 1.4 / 10.0
			s.rod(-36 + cos(a) * 36, -100 + sin(a) * 36, -36 + cos(a) * 42, -100 + sin(a) * 42, 7, 1.5, Color(0.2, 0.2, 0.18).lerp(Color(0.86, 0.10, 0.08), i / 10.0), Finish.SHELL)
		s.rod(-60, -42, -60, -18, 0, 2.6, INK, Finish.LEATHER)
		s.rod(-60, -18, -30, -18, 0, 2.6, INK, Finish.LEATHER)
		s.rod(-30, -18, -30, 4, 0, 2.6, INK, Finish.LEATHER))
	p.words(Language.t("LEIDEN"), -36, -151, 15, Color(0.55, 0.12, 0.10), 82)
	var value: float = {"sanft": 0.32, "an": 0.32, "hart": 1.0}.get(node, 0.0)
	p.piece("drehknopf", func(s: StageModel) -> void:
		s.plate(0, 0, 6, 30, 4, INK.lightened(0.06), Finish.SHELL, 2.4)
		for i: int in 16:
			var way: Vector2 = Vector2.from_angle(i * TAU / 16.0) * 29.0
			s.rod(way.x, way.y, way.x, way.y, 4, 2.6, INK.lightened(0.02), Finish.SHELL, 2.6, 12)
		s.plate(0, 0, 11, 23, 4, Color(0.34, 0.34, 0.36), Finish.SHELL, 2.4)
		s.rod(4, 0, 26, 0, 16, 2.4, Color(0.95, 0.90, 0.75), Finish.SHELL, 1.4)
		s.ball(0, 0, 15, Vector3(7, 7, 3), FigureModel.BRASS, Finish.METAL), -36, -100, Vector3(36, 36, 36), 1.0, PI * 0.8 + value * PI * 1.4)
	p.sheet(-47, -57, 54, 21, -0.02, Color(0.95, 0.92, 0.80))
	p.words(Language.t("Aua. Aber danke.") if node == "an" else Language.t("Danke SPATZ!"), -47, -54, 8, Color(0.25, 0.35, 0.65), 52)


## Size 50, hollow, and in the end somebody after all.
static func _dummy(p: ScenePainter, node: String) -> void:
	p.room(Color(0.52, 0.59, 0.53), -34, Color(0.32, 0.36, 0.33), Finish.TILES, Finish.TILES)
	p.stage("lagertuer", func(s: StageModel) -> void:
		s.box(33, -156, 54, 124, -9, 5, STEEL.darkened(0.25), Finish.METAL, 2.0)
		s.box(38, -150, 44, 112, -6, 5, Color(0.66, 0.69, 0.66), Finish.METAL, 1.6)
		s.box(42, -144, 36, 44, -5, 3, Color(0.60, 0.63, 0.60), Finish.METAL, 2.0)
		s.box(42, -94, 36, 48, -5, 3, Color(0.60, 0.63, 0.60), Finish.METAL, 2.0)
		s.ball(44, -96, -2, Vector3(3, 3, 3), FigureModel.BRASS, Finish.METAL)
		s.box(37, -39, 46, 6, -5, 3, Color(0.03, 0.03, 0.04), Finish.CLOTH, 0.4)
		s.rod(-90, -160, 20, -160, -10, 1.8, STEEL) # Coats of those who have been fitted
		for i: int in 4:
			var x: float = -80.0 + i * 24.0
			if i == 2:
				continue
			s.hoop(x, -156, -9, 3, 0.7, STEEL)
			s.ball(x, -146, -10, Vector3(10, 5, 4), ScenePainter.PAPER.darkened(0.08), Finish.CLOTH)
			s.melt(3.0)
			s.rod(x, -144, x, -96, -10, 8, ScenePainter.PAPER.darkened(0.08), Finish.CLOTH, 10)
			s.fresh())
	if node == "frei":
		p.shadow(-14, -12, 30, 6)
		p.somebody("herr_puppe", -14, -14, 2.7, 0.0, 0.0, {"mouth": 0.5 + 0.5 * p.sway(5.0)})
		_creature(p, "organ_lunge", 50, -12, 1.7, -0.9, {}, Vector2(20, 26))
		return
	for i: int in 4: # They are waiting right behind the door.
		p.oval(45 + i * 10, -36, 2.2, 1.4 + absf(p.sway(2.0, i)), Color(0.95, 0.90, 0.76))
		p.oval(45 + i * 10 + p.sway(0.9), -36, 0.9, 1.0, INK)
	p.stage("puppenfuss", func(s: StageModel) -> void:
		s.drum(-14, -14, 4, 25, 5, STEEL.darkened(0.2), Finish.METAL, 1.6)
		s.rod(-14, -14, -14, -40, -8, 1.8, STEEL))
	p.person({"kind": "person", "coat": "#8a4a4a", "skin": "#efe6da", "hair": "#efe6da", "hairdo": "bald", "hat": "", "wear": "tie", "build": 0.9}, -14, -14, 2.7, 0.0)
	p.piece("brusttuer", func(s: StageModel) -> void:
		s.box(-10, -14, 20, 28, 2, 4, Color(0.80, 0.64, 0.42), Finish.WOOD, 1.4)
		s.carve(0.4)
		s.box(-7.6, -11.6, 15.2, 23.2, 6, 7, INK, Finish.WOOD, 0.4)
		s.fresh()
		s.box(-8, -12, 16, 24, -1.6, 1, Color(0.10, 0.07, 0.06), Finish.WOOD, 0.3)
		s.slab(15, 0, 6, Vector3(7, 13, 1.2), Color(0.66, 0.32, 0.32), Finish.CLOTH, 0.8, Vector3(0, -0.9, 0))
		s.ball(19, 0, 12, Vector3(1.4, 1.4, 1.4), FigureModel.BRASS, Finish.METAL)
		for y: float in [-8.0, 8.0]:
			s.rod(10, y - 2, 10, y + 2, 3, 1.0, FigureModel.BRASS)
		for i: int in 3: # Wires where the rest should be
			s.rod(-6 + i * 5, -12, -4 + i * 4, -7 + i % 2 * 3, 1, 0.5, [RED, Color(0.3, 0.5, 0.8), Color(0.85, 0.72, 0.2)][i], Finish.LEATHER), -14, -85, Vector3(24, 18, 18))
	if node == "hallo":
		p.words(Language.t("„Hallo“"), -14, -83, 8, Color(0.95, 0.88, 0.70), 40)


## By day it is only a heap. The heap has plans for tonight.
static func _site(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.22, 0.19, 0.19), Color(0.62, 0.45, 0.28), -52, Color(0.34, 0.31, 0.27))
	p.stage("muensterportal", func(s: StageModel) -> void:
		var wall: Color = Color(0.50, 0.44, 0.38)
		s.box(-94, -206, 72, 160, -10, 16, wall, Finish.MASONRY, 0.6)
		s.carve(0.6)
		s.box(-70, -120, 26, 76, -4, 20, INK, Finish.MASONRY, 0.4)
		s.slab(-57, -120, -8, Vector3(12, 12, 12), INK, Finish.MASONRY, 0.4, Vector3(0, 0, PI / 4.0))
		s.fresh()
		s.box(-72, -140, 30, 96, -23, 2, Color(0.20, 0.13, 0.09), Finish.BOARDS, 0.4)
		for i: int in 3: # Arches, one inside the other
			for side: float in [-1.0, 1.0]:
				s.rod(-57 + (15 + i * 4) * side, -46, -57 + (15 + i * 4) * side, -120, -8 + i * 2, 1.8, wall.lightened(0.08), Finish.PLASTER)
				s.rod(-57 + (15 + i * 4) * side, -120, -57, -140 - i * 5, -8 + i * 2, 1.8, wall.lightened(0.08), Finish.PLASTER)
		for i: int in 3:
			s.box(-92 + i * 32, -204, 7, 158, -4, 8, wall.lightened(0.05), Finish.PLASTER, 1.0)
			s.rod(-88.5 + i * 32, -196, -88.5 + i * 32, -212, -6, 4, wall.lightened(0.05), Finish.PLASTER, 0.6)
		for i: int in 5:
			s.box(20 + i * 15, -76 - (i * 11) % 17, 13, 40, -34, 6, Color(0.40, 0.30, 0.23), Finish.PLASTER, 0.4)
		s.slab(0, -22, -4, Vector3(96, 34, 2), Color(0.42, 0.38, 0.33), Finish.TILES, 0.4, Vector3(-0.6, 0, 0)))
	if node == "ruht":
		_creature(p, "muensterbauer", 14, -14, 1.7, 0.6, {}, Vector2(40, 100))
	else:
		p.shadow(20, -10, 62, 9)
		for layer: int in 2:
			p.piece("haufen|%d|%s" % [layer, node == "locker"], func(s: StageModel) -> void:
				if layer == 0:
					for i: int in 3:
						s.rod(-30 + i * 34, -8, -4 + i * 26, -92 + i * 9, -10, 1.8, STEEL if node != "locker" else Color(0.78, 0.46, 0.25))
					s.rod(-24, -60, 62, -52, -8, 1.4, STEEL.darkened(0.1))
				for i: int in 17:
					var row: int = 0 if i < 6 else 1 if i < 11 else 2 if i < 15 else 3
					if (row > 1) != (layer == 1):
						continue
					var start: int = [0, 6, 11, 15][row]
					var x: float = -26.0 + (i - start) * 19.0 + row * 9.0
					var tone: float = Painter.noise(Vector2i(i, 7))
					s.slab(x, -20.0 - row * 14.0, 4 - row * 3 + tone * 5, Vector3(9.6, 7.4, 9), STONE.lightened(tone * 0.16), Finish.ROCK, 2.4, Vector3(0.1 * sin(i), 0.4 * sin(i * 2.0), 0.12 * sin(i * 3.0)))
				if layer == 1: # The glove is still warm.
					var hide: Color = Color(0.60, 0.38, 0.21)
					s.ball(30, -54, 10, Vector3(7.4, 7, 4), hide, Finish.LEATHER)
					for i: int in 4:
						s.rod(24.6 + i * 3.4, -57, 23.4 + i * 4, -67 + absf(i - 1.4) * 2, 11, 2.0, hide, Finish.LEATHER, 1.7)
					s.rod(36, -53, 42, -59, 11, 2.0, hide, Finish.LEATHER, 1.7)
				else:
					for i: int in 7:
						s.ball(-30 + i * 17, -9 + i % 2 * 3, 18, Vector3(4, 2.8, 3) * (0.7 + 0.2 * (i % 3)), STONE, Finish.ROCK)
					s.rod(62, -16, 80, -34, 12, 2.6, BONE, Finish.SHELL)
					for at: Vector2 in [Vector2(82, -38), Vector2(84, -33), Vector2(60, -12), Vector2(58, -17)]:
						s.ball(at.x, at.y, 12, Vector3(3.6, 3.4, 3.4), BONE, Finish.SHELL), 0, p.sway(0.8) * 0.7 if layer == 1 and node != "tot" else 0.0, Vector3(92, 110, 4))
		if node != "tot":
			for side: float in [-1.0, 1.0]:
				p.glow(14 + 5 * side, -41, 6, Color(1.0, 0.45, 0.10, 0.7))
				p.oval(14 + 5 * side, -41, 1.8, 1.1 + 0.8 * maxf(0.0, p.sway(0.7)), Color(1.0, 0.75, 0.35))
	p.stage("bautafel", func(s: StageModel) -> void:
		s.rod(-62, -4, -57, -52, 16, 2.4, WOOD, Finish.WOOD)
		s.rod(-42, -4, -46, -52, 16, 2.4, WOOD, Finish.WOOD)
		s.box(-88, -90, 68, 42, 20, 4, WOOD.lightened(0.08), Finish.WOOD, 1.6, -0.03)
		s.box(-84, -86, 60, 34, 21, 4, Color(0.20, 0.25, 0.22), Finish.PLASTER, 0.6, -0.03))
	var chalk: Color = Color(0.92, 0.92, 0.86)
	match node:
		"schild":
			p.words(Language.t("FERTIG"), -54, -71, 11, chalk, 56)
			p.words(Language.t("NEIN"), -54, -58, 11, Color(1.0, 0.75, 0.60), 56)
		"fertig", "ruht":
			p.words(Language.t("FERTIG"), -54, -65, 13, chalk, 56)
			p.line(-76, -60, -32, -62, chalk, 1.2)
		_:
			p.words(Language.t("Heute: Nase"), -54, -73, 8, chalk, 56)
			p.words(Language.t("Morgen: du"), -54, -59, 8, chalk, 56)


## A hundred thousand cards. One of the parts has come to look itself up.
static func _index(p: ScenePainter) -> void:
	p.room(Color(0.40, 0.45, 0.42), -30, Color(0.28, 0.30, 0.29), Finish.PLASTER, Finish.TILES)
	p.stage("kartei", func(s: StageModel) -> void:
		s.box(-90, -200, 180, 122, -8, 6, WOOD.darkened(0.3), Finish.WOOD, 1.4)
		for y: int in 4:
			for x: int in 5:
				var tone: float = Painter.noise(Vector2i(x, y))
				var out: float = 5.0 if (x + y * 5) % 7 == 3 else 0.0
				s.box(-87 + x * 35, -197 + y * 29, 33, 27, -5 + out, 6 + out, Color(0.60, 0.45, 0.28).darkened(tone * 0.25), Finish.WOOD, 1.6)
				s.box(-79 + x * 35, -191 + y * 29, 17, 8, -4 + out, 2, Color(0.92, 0.88, 0.74), Finish.CLOTH, 0.4)
				s.ball(-70.5 + x * 35, -178 + y * 29, -3.4 + out, Vector3(2.8, 2.2, 2), FigureModel.BRASS, Finish.METAL)
		for i: int in 14:
			s.slab(-62 + i * 7, -64 - i % 3 * 2, 6 - i % 2, Vector3(13, 13, 0.7), Color(0.93, 0.89, 0.76).darkened(i % 4 * 0.06), Finish.CLOTH, 0.4, Vector3(-0.2, 0.9, 0.05 * sin(i * 2.0)))
			if i % 4 == 0:
				s.slab(-60 + i * 7, -80, 7, Vector3(3.4, 3, 0.8), RED if i % 8 == 0 else Color(0.3, 0.5, 0.7), Finish.CLOTH, 0.4, Vector3(-0.2, 0.9, 0)))
	_creature(p, "organ_herz", 54, -50, 2.6, -0.7, {}, Vector2(20, 26))
	p.stage("karteitisch", func(s: StageModel) -> void:
		s.box(-88, -54, 176, 9, 24, 40, WOOD.lightened(0.16), Finish.WOOD, 2.0)
		s.box(-82, -45, 164, 46, 18, 30, WOOD.lightened(0.02), Finish.WOOD, 1.4)
		for i: int in 3:
			s.box(-78 + i * 53, -40, 50, 36, 19.4, 3, WOOD.lightened(0.09), Finish.WOOD, 1.6))
	p.sheet(-3, -19, 60, 30, -0.04, Color(0.95, 0.92, 0.80))
	p.words(Language.t("Teile bereit"), -3, -14, 10, Color(0.60, 0.14, 0.12), 56)
