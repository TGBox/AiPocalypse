class_name MonsterScenes
extends RefCounted

## Pictures for the things around the creatures that SPATZ made by taking requests too literally.

const IDS: Array[String] = ["anlage", "wels_ufer", "regler", "puppe", "baustelle", "nachwuchs"]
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
	p.room(Color(0.40, 0.44, 0.42), -40, Color(0.30, 0.31, 0.30))
	p.tiles(-196, -42, Color(0.28, 0.31, 0.30, 0.5))
	var dead: bool = node in ["raus", "kaputt"]
	var shake: float = 0.0 if dead or node == "leer" else p.sway(19.0) * 0.7
	p.shadow(0, -8, 74, 9)
	for side: float in [-1.0, 1.0]:
		p.rect(72 * side - 14, -84, 28, 76, Color(0.72, 0.72, 0.68))
		p.oval(72 * side, -48, 9, 9, Color(0.18, 0.20, 0.22))
	p.rect(-54 + shake, -176, 108, 168, Color(0.78, 0.77, 0.71))
	p.rect(-54 + shake, -176, 108, 20, Color(0.30, 0.42, 0.44))
	p.words(Language.t("Haushaltsgröße: %s") % ("?" if dead else "1" if node in ["zurueck", "leer"] else "3"), shake, -162, 9, Color(0.55, 1.0, 0.75) if not dead else Color(1.0, 0.62, 0.45), 100)
	for i: int in 3:
		var x: float = -34.0 + i * 34.0 + shake
		p.rect(x - 13, -150, 26, 34, Color(0.52, 0.53, 0.50))
		p.rect(x - 10, -147, 20, 31, Color(0.10, 0.10, 0.11))
		p.words(["A", "B", "C"][i], x, -124, 10, Color(0.75, 0.70, 0.55), 20)
	p.oval(shake, -66, 40, 40, Color(0.50, 0.51, 0.49))
	p.oval(shake, -66, 34, 34, Color(0.09, 0.10, 0.12))
	var turn: float = 0.0 if dead or node == "leer" else p.time * (-3.0 if node == "zurueck" else 3.0)
	for i: int in 0 if node == "leer" else 5:
		var at: Vector2 = Vector2.from_angle(turn + i * TAU / 5.0) * 21.0
		var skin: Color = [Color(0.88, 0.70, 0.58), Color(0.62, 0.42, 0.32), Color(0.90, 0.80, 0.72)][i % 3]
		if i < 3: # Somebody is still looking out.
			p.oval(at.x + shake, at.y - 66, 7, 8, skin)
			p.oval(at.x - 2.4 + shake, at.y - 67, 1.3, 1.5, ScenePainter.INK)
			p.oval(at.x + 2.4 + shake, at.y - 67, 1.3, 1.5, ScenePainter.INK)
			p.oval(at.x + shake, at.y - 62.5, 1.8, 2.4, Color(0.30, 0.05, 0.05))
		else:
			p.path([at.x * 0.3, at.y * 0.3 - 66, at.x, at.y - 66], [Color(0.30, 0.42, 0.56), Color(0.62, 0.30, 0.26)][i - 3], 6.0)
			p.oval(at.x, at.y - 66, 4.4, 3.4, skin)
	p.oval(-12 + shake, -82, 9, 5, Color(1, 1, 1, 0.10))
	if dead:
		for i: int in 6:
			var spark: float = fmod(p.time * 1.6 + i * 0.37, 1.0)
			p.line(20 + i * 5, -30 - spark * 26, 22 + i * 6, -34 - spark * 30, Color(1.0, 0.85, 0.35, 1.0 - spark), 1.4)
		p.path([44, -40, 58, -22, 50, -12, 66, -6], ScenePainter.INK, 2.4)
	if node == "taube":
		p.somebody("taube", 58, -6, 2.0, -0.8)
	p.shape([-66, -8, -50, -12, -44, -8, -46, -4, -66, -4], Color(0.36, 0.22, 0.14))


static func _creature(p: ScenePainter, type: String, x: float, y: float, grow: float, yaw: float, pose: Dictionary, room: Vector2) -> void:
	var look: Dictionary = Content.unit(type)["look"]
	p.model("monster|%s|%s" % [type, pose], CreatureModel.build.bind(look, pose), x, y, grow, yaw, 0.0, room)


## A hand waves. It is not attached to anybody.
static func _bank(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.20, 0.20, 0.22), Color(0.58, 0.46, 0.32), -118, Color(0.17, 0.25, 0.26))
	for i: int in 8:
		p.rect(-90 + i * 24, -132 - (i * 7) % 13, 20, 16 + (i * 7) % 13, Color(0.19, 0.16, 0.14))
	for i: int in 16:
		var y: float = -112.0 + i * 5.6
		var x: float = -80.0 + fmod(i * 47.0 + p.time * 4.0, 160.0)
		p.line(x, y, x + 12 + i, y, Color(0.55, 0.66, 0.66, 0.30), 1.0)
	if node in ["hubert", "wohnen", "raus", "frieden"]: # Straight into the mouth, with somebody at home.
		p.oval(0, -78, 78, 62, Color(0.27, 0.30, 0.25))
		p.oval(0, -72, 66, 48, Color(0.42, 0.10, 0.13))
		p.oval(0, -70, 52, 36, Color(0.24, 0.05, 0.08))
		for i: int in 13:
			var a: float = PI + i * PI / 12.0
			p.shape([cos(a - 0.09) * 64, -72 + sin(a - 0.09) * 46, cos(a + 0.09) * 64, -72 + sin(a + 0.09) * 46, cos(a) * 54, -72 + sin(a) * 34], BONE)
		p.glow(14, -66, 44, Color(1.0, 0.62, 0.25, 0.30 + 0.05 * p.sway(5.0)))
		for i: int in 4:
			p.rect(-34 + i * 15, -96 + (i % 2) * 4, 10, 7, [Color(0.45, 0.60, 0.72), Color(0.75, 0.62, 0.40), Color(0.50, 0.62, 0.42), Color(0.72, 0.45, 0.40)][i])
		p.rect(10, -58, 13, 16, Color(0.16, 0.15, 0.16))
		p.rect(12, -54, 9, 7, Color(1.0, 0.55, 0.18, 0.8 + 0.2 * p.sway(7.0)))
		p.line(16, -58, 16, -92, Color(0.16, 0.15, 0.16), 3.0)
		p.person({"kind": "person", "coat": "#5a6a4a", "skin": "#e0b090", "hair": "#8a8276", "hat": "", "beard": "full", "wear": "suspenders"}, -14, -42, 0.95, 0.4, 0.0, {"mouth": 0.5 + 0.5 * p.sway(6.0)} if node != "frieden" else {})
		return
	if node == "tot":
		p.oval(6, -58, 4 + fmod(p.time * 2.0, 5.0), 3 + fmod(p.time * 2.0, 5.0), Color(0.75, 0.85, 0.85, 0.4))
		p.oval(-32, -40, 13, 4, Color(0.42, 0.36, 0.22))
		p.oval(-32, -43, 7, 4, Color(0.42, 0.36, 0.22))
	elif node == "start":
		var wave: float = p.sway(4.0) * 7.0
		p.oval(8, -62, 16, 4, Color(0.70, 0.80, 0.80, 0.35))
		p.path([8, -62, 9, -84, 9 + wave * 0.4, -92], Color(0.80, 0.64, 0.54), 6.0)
		for i: int in 5:
			p.path([9 + wave * 0.4, -92, 9 + wave * 0.6 + (i - 2) * 3.6, -104 + absf(i - 2) * 2.4], Color(0.80, 0.64, 0.54), 2.6)
		for side: float in [-1.0, 1.0]: # Look closely.
			p.path([8 + 22 * side, -57, 8 + 30 * side, -66 + p.sway(1.4, side) * 2.0, 8 + 41 * side, -61], Color(0.24, 0.29, 0.25), 1.8)
			p.oval(8 + 17 * side, -58, 2.0, 1.4, Color(0.88, 0.80, 0.42, 0.75))
	else:
		_creature(p, "donauwels", 4, -34, 2.3 if node != "hinein" else 2.9, -0.45, {"hit": 1.0, "mouth": 1.0} if node in ["hinein", "sehen", "boeller"] else {}, Vector2(46, 48))
	if node == "boeller":
		p.words("Habe die Ehre", 0, -160, 13, Color(1.0, 0.80, 0.40), 150)
		p.glow(0, -56, 60, Color(1.0, 0.6, 0.2, 0.4 + 0.2 * p.sway(9.0)))
	p.shape([-90, -20, -30, -26, 40, -18, 90, -24, 90, 4, -90, 4], Color(0.29, 0.24, 0.17))
	p.line(-62, -10, -62, -64, ScenePainter.STEEL, 3.0)
	p.shape([-78, -62, -46, -62, -46, -78, -52, -72, -58, -80, -64, -73, -71, -79, -78, -74], Color(0.86, 0.82, 0.72))
	p.words(Language.t("verboten"), -62, -64, 7, Color(0.70, 0.15, 0.12), 34)


## Suffering, buildings one to four. Somebody has turned it off and nobody has asked what for.
static func _dial(p: ScenePainter, node: String) -> void:
	p.room(Color(0.52, 0.58, 0.54), -30, Color(0.34, 0.37, 0.35))
	p.rect(24, -178, 60, 112, Color(0.30, 0.34, 0.33))
	p.rect(28, -174, 52, 104, Color(0.70, 0.80, 0.76))
	var calm: bool = node in ["sanft", "hart", "an"]
	var types: Array[String] = ["gutgelaunt", "gutgelaunte"]
	for i: int in 2:
		var jump: float = 0.0 if calm else absf(p.sway(3.0 + i, i)) * 5.0
		var look: Dictionary = (Content.unit(types[i])["look"] as Dictionary).duplicate()
		if calm:
			look["mouth"] = "grim"
		p.person(look, 42 + i * 24, -70 - jump, 1.35, -0.3 + i * 0.3)
	p.rect(24, -70, 60, 4, Color(0.25, 0.28, 0.27))
	if node == "hart":
		for i: int in 6:
			p.line(52, -128, 52 + cos(i * 1.1) * 30, -128 + sin(i * 1.1) * 46, Color(0.95, 1.0, 1.0, 0.8), 1.0)
	p.rect(-84, -170, 96, 128, Color(0.62, 0.60, 0.50))
	p.frame(-84, -170, 96, 128, Color(0.32, 0.31, 0.26), 3.0)
	p.words(Language.t("LEIDEN"), -36, -152, 15, Color(0.55, 0.12, 0.10), 90)
	for i: int in 11:
		var a: float = PI * 0.8 + i * PI * 1.4 / 10.0
		p.line(-36 + cos(a) * 36, -100 + sin(a) * 36, -36 + cos(a) * 42, -100 + sin(a) * 42, Color(0.2, 0.2, 0.18).lerp(Color(0.8, 0.1, 0.08), i / 10.0), 2.4)
	var value: float = {"sanft": 0.32, "an": 0.32, "hart": 1.0}.get(node, 0.0)
	var angle: float = PI * 0.8 + value * PI * 1.4
	p.oval(-36, -100, 30, 30, Color(0.16, 0.16, 0.17))
	p.oval(-37, -102, 25, 25, Color(0.30, 0.30, 0.31))
	p.line(-36, -100, -36 + cos(angle) * 26, -100 + sin(angle) * 26, Color(0.95, 0.90, 0.75), 4.0)
	p.oval(-36, -100, 6, 6, Color(0.70, 0.56, 0.28))
	p.shape([-74, -66, -20, -68, -19, -48, -73, -46], Color(0.93, 0.90, 0.78))
	p.words(Language.t("Aua. Aber danke.") if node == "an" else Language.t("Danke SPATZ!"), -47, -54, 8, Color(0.25, 0.35, 0.65), 54)
	p.path([-60, -42, -60, -20, -30, -20, -30, 0], ScenePainter.INK, 3.0)


## Size 50, hollow, and in the end somebody after all.
static func _dummy(p: ScenePainter, node: String) -> void:
	p.room(Color(0.46, 0.52, 0.47), -34, Color(0.30, 0.33, 0.31))
	p.tiles(-200, -36, Color(0.32, 0.37, 0.34, 0.5), 18.0)
	p.rect(38, -150, 44, 116, Color(0.56, 0.58, 0.56))
	p.rect(38, -38, 44, 4, Color(0.04, 0.04, 0.05))
	if node == "frei":
		p.somebody("herr_puppe", -14, -14, 2.7, 0.0, 0.0, {"mouth": 0.5 + 0.5 * p.sway(5.0)})
		_creature(p, "organ_lunge", 50, -12, 1.7, -0.9, {}, Vector2(20, 26))
		return
	for i: int in 4: # They are waiting right behind the door.
		p.oval(45 + i * 10, -35, 2.0, 1.4 + absf(p.sway(2.0, i)), Color(0.90, 0.85, 0.72))
		p.oval(45 + i * 10 + p.sway(0.9), -35, 0.8, 0.9, ScenePainter.INK)
	p.shadow(-14, -10, 30, 6)
	p.oval(-14, -12, 22, 5, Color(0.30, 0.30, 0.31))
	p.person({"kind": "person", "coat": "#8a4a4a", "skin": "#efe6da", "hair": "#efe6da", "hairdo": "bald", "hat": "", "wear": "tie", "build": 0.9}, -14, -14, 2.7, 0.0)
	p.rect(-23, -98, 18, 26, Color(0.10, 0.07, 0.06))
	p.frame(-23, -98, 18, 26, Color(0.75, 0.62, 0.42), 1.4)
	p.shape([-5, -98, 7, -94, 7, -70, -5, -72], Color(0.52, 0.27, 0.27))
	if node == "hallo":
		p.words(Language.t("„Hallo“"), -14, -83, 8, Color(0.95, 0.88, 0.70), 40)


## By day it is only a heap. The heap has plans for tonight.
static func _site(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.22, 0.19, 0.19), Color(0.62, 0.45, 0.28), -52, Color(0.34, 0.31, 0.27))
	p.rect(-90, -200, 66, 148, Color(0.29, 0.25, 0.22))
	p.shape([-70, -52, -70, -120, -57, -146, -44, -120, -44, -52], Color(0.12, 0.10, 0.10))
	for i: int in 4:
		p.rect(-90 + i * 18, -188 + i % 2 * 8, 5, 136, Color(0.37, 0.32, 0.28))
	if node == "ruht":
		_creature(p, "muensterbauer", 14, -14, 1.7, 0.6, {}, Vector2(40, 100))
	else:
		p.shadow(20, -10, 62, 9)
		for i: int in 17:
			var row: int = 0 if i < 6 else 1 if i < 11 else 2 if i < 15 else 3
			var start: int = [0, 6, 11, 15][row]
			var x: float = -34.0 + (i - start) * 19.0 + row * 9.0
			var y: float = -14.0 - row * 15.0 + (p.sway(0.8) * 0.7 if row > 1 and node != "tot" else 0.0)
			var tone: float = Painter.noise(Vector2i(i, 7)) * 0.16
			p.shape([x, y, x + 1, y - 13, x + 17, y - 14, x + 18, y], STONE.lightened(tone))
			p.line(x, y, x + 18, y, STONE.darkened(0.5), 1.2)
		for i: int in 3:
			p.line(-30 + i * 34, -8, -4 + i * 26, -92 + i * 9, ScenePainter.STEEL if node != "locker" else Color(0.75, 0.45, 0.25), 2.6)
		p.path([62, -16, 80, -34], BONE, 5.0)
		p.oval(82, -36, 5, 4, BONE)
		p.oval(60, -14, 4, 4, BONE)
		p.shape([22, -52, 25, -66, 28, -66, 29, -56, 31, -67, 34, -66, 34, -56, 38, -62, 40, -60, 36, -48, 24, -47], Color(0.52, 0.32, 0.18)) # The glove is still warm.
		if node != "tot":
			for side: float in [-1.0, 1.0]:
				p.oval(14 + 5 * side, -38, 1.8, 1.1 + 0.8 * maxf(0.0, p.sway(0.7)), Color(1.0, 0.55, 0.20, 0.8))
	p.line(-60, -8, -56, -56, ScenePainter.WOOD, 3.0)
	p.shape([-86, -84, -24, -88, -22, -52, -84, -48], Color(0.17, 0.20, 0.18))
	var chalk: Color = Color(0.92, 0.92, 0.86)
	match node:
		"schild":
			p.words(Language.t("FERTIG"), -54, -71, 11, chalk, 60)
			p.words(Language.t("NEIN"), -54, -57, 11, Color(1.0, 0.75, 0.60), 60)
		"fertig", "ruht":
			p.words(Language.t("FERTIG"), -54, -65, 13, chalk, 60)
			p.line(-76, -60, -32, -62, chalk, 1.2)
		_:
			p.words(Language.t("Heute: Nase"), -54, -73, 8, chalk, 60)
			p.words(Language.t("Morgen: du"), -54, -58, 8, chalk, 60)


## A hundred thousand cards. One of the parts has come to look itself up.
static func _index(p: ScenePainter) -> void:
	p.room(Color(0.36, 0.40, 0.38), -30, Color(0.26, 0.28, 0.27))
	for y: int in 4:
		for x: int in 5:
			p.rect(-86 + x * 35, -196 + y * 28, 32, 25, Color(0.46, 0.38, 0.26).darkened(Painter.noise(Vector2i(x, y)) * 0.25))
			p.rect(-76 + x * 35, -188 + y * 28, 12, 6, Color(0.88, 0.84, 0.70))
			p.oval(-70 + x * 35, -176 + y * 28, 2.2, 1.6, Color(0.70, 0.56, 0.28))
	p.rect(-80, -44, 160, 40, Color(0.34, 0.24, 0.15))
	p.rect(-86, -52, 172, 10, Color(0.46, 0.33, 0.20))
	for i: int in 12:
		p.shape([-70 + i * 7, -52, -68 + i * 7, -76 - i % 3 * 3, -42 + i * 7, -74 - i % 3 * 3, -44 + i * 7, -52], Color(0.90, 0.86, 0.72).darkened(i % 4 * 0.06))
	_creature(p, "organ_herz", 54, -50, 2.6, -0.7, {}, Vector2(20, 26))
	p.shape([-34, -30, 26, -34, 28, -6, -32, -2], Color(0.93, 0.90, 0.78))
	p.words(Language.t("Teile bereit"), -3, -14, 10, Color(0.60, 0.14, 0.12), 60)
