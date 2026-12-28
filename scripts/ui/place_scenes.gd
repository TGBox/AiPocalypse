class_name PlaceScenes
extends RefCounted

## Pictures for things in the places around the city, from Altheim to the university.

const RED: Color = Color(0.70, 0.18, 0.13)
const IVORY: Color = Color(0.89, 0.82, 0.66)
const PLASTER: Color = Color(0.78, 0.74, 0.64)

const IDS: Array[String] = ["zapfsaeule", "altheim", "reh", "loewenmensch", "hoehlenbild", "baerengrube", "brot", "vitrine", "theater", "auffuehrung", "linienrichter", "hausmeister", "festung", "zisterne"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"zapfsaeule": _pump(p, node)
		"altheim": _candidate(p)
		"reh": _deer(p, node)
		"loewenmensch": _lion_man(p)
		"hoehlenbild": _cave_painting(p, node == "malen")
		"baerengrube": _bear_pit(p, node)
		"brot": _display_case(p, true, false)
		"vitrine": _display_case(p, node in ["start", "unten"], node == "unten")
		"theater": _stage(p, "", true)
		"auffuehrung": _stage(p, node, node in ["leer"])
		"linienrichter": _linesman(p, node)
		"hausmeister": _caretaker(p, node)
		"festung": _field_post(p)
		"zisterne": _cistern(p, node)


## The only pump that still runs. It does not run on petrol.
static func _pump(p: ScenePainter, node: String) -> void:
	p.country(-46, Color(0.24, 0.23, 0.22))
	p.rect(-86, -192, 172, 12, Color(0.72, 0.70, 0.64))
	p.rect(-86, -182, 172, 4, RED)
	p.shadow(-14, -10, 42, 7)
	p.rect(-46, -150, 62, 140, Color(0.74, 0.72, 0.66))
	p.rect(-46, -150, 62, 16, RED)
	p.words("4", -15, -138, 14, ScenePainter.PAPER, 40)
	p.rect(-40, -128, 50, 34, Color(0.05, 0.08, 0.07))
	var amount: String = {"gut": "3,9", "spende": "5,9", "leer": "0,0"}.get(node, "5,4")
	p.words(amount + " l", -15, -114, 13, Color(1.0, 0.45, 0.35), 48)
	p.words(Language.t("Typ: gemischt"), -15, -101, 7, Color(1.0, 0.45, 0.35, 0.8), 48)
	# A small window, so that the customer can see what he gets.
	p.rect(-34, -84, 38, 44, Color(0.16, 0.15, 0.15))
	var level: float = 4.0 if node == "leer" else 30.0 + p.sway(1.4) * 1.5
	p.rect(-31, -42 - level, 32, level, ScenePainter.BLOOD.lightened(0.12))
	for i: int in 0 if node == "leer" else 3:
		var rise: float = fmod(p.time * 9.0 + i * 11.0, 26.0)
		p.oval(-24 + i * 9, -44 - rise, 1.6, 1.6, Color(0.85, 0.35, 0.30, 0.8))
	p.path([16, -84, 34, -60, 40, -26, 52, -20, 60, -46, 56, -92], ScenePainter.INK, 4.6)
	p.path([16, -84, 34, -60, 40, -26, 52, -20, 60, -46, 56, -92], ScenePainter.BLOOD, 2.0)
	p.shape([48, -96, 66, -92, 66, -80, 58, -80, 56, -68, 48, -70], RED)
	p.line(50, -96, 38, -110, ScenePainter.STEEL, 1.6)
	var drop: float = fmod(p.time * 0.8, 1.0)
	if node != "leer":
		p.oval(38, -109 + drop * 92, 1.6, 2.4, Color(ScenePainter.BLOOD, 1.0 - drop * 0.4))
	p.oval(38, -14, 9, 2.6, ScenePainter.BLOOD)
	if node == "spende":
		p.glow(0, -100, 90, Color(0.9, 0.5, 0.9, 0.10 + 0.05 * p.sway(3.0)))


## He ran for mayor. The draught still runs through him.
static func _candidate(p: ScenePainter) -> void:
	p.room(PLASTER.darkened(0.35), -40, Color(0.28, 0.20, 0.13))
	for x: float in [-70.0, 66.0]:
		p.rect(x - 5, -200, 10, 160, ScenePainter.WOOD.darkened(0.35))
	p.place(Vector2(-22, -120), -0.05)
	p.rect(-34, -56, 68, 84, ScenePainter.PAPER)
	p.head({"skin": "#d8a982", "hair": "#4a3826", "coat": "#33506a", "beard": "moustache", "smile": true}, 0, -30, 1.6)
	p.words(Language.t("Ein frischer Wind"), 0, 8, 8, RED, 62)
	p.words(Language.t("Wählt mich"), 0, 19, 7, ScenePainter.INK, 62, false)
	p.place()
	p.bones("sit", {"coat": "#33506a", "trousers": "#2c3038", "shoes": "#2a1c12"}, 26, -14, 2.4, -0.4)
	for i: int in 4:
		var x: float = fmod(p.time * 40.0 + i * 47.0, 190.0) - 95.0
		p.path([x - 18, -70 - i * 9, x, -73 - i * 9 + 2 * p.sway(3.0, i), x + 16, -70 - i * 9], Color(1, 1, 1, 0.22), 1.4)
	p.oval(-52, -20, 7, 3, ScenePainter.LEAF)


## The pick-up service has found somebody with the right number.
static func _deer(p: ScenePainter, node: String) -> void:
	p.country(-54)
	p.shape([-86, -26, 86, -34, 86, 4, -86, 4], ScenePainter.ASPHALT)
	if node == "geh":
		p.thing("coffin", 4, -14, 2.3, 0.5, 0.0, ScenePainter.WOOD)
		p.somebody("aussendienst", -54, -12, 1.9, 0.4)
		p.line(30, -62, 40, -78 + p.sway(9.0) * 2.0, Color(0.45, 0.30, 0.18), 3.0)
		return
	var hop: float = absf(p.sway(5.0)) * 16.0 if node == "klatsch" else 0.0
	p.shadow(18, -10, 32)
	p.thing("deer", 18 + hop, -10 - hop, 2.5, -0.5, 0.0, Color(0.55, 0.36, 0.20))
	p.somebody("aussendienst", -58, -10, 1.9, 0.6)
	p.somebody("aussendienst", -30, -22, 1.7, 0.4)
	p.words(Language.t("Verstorben"), 18, -122 - hop, 9, RED, 80)


## Thirty-one centimetres of patience.
static func _lion_man(p: ScenePainter) -> void:
	p.fade(-200, 4, Color(0.10, 0.08, 0.07), Color(0.24, 0.18, 0.13))
	p.glow(0, -96, 96, Color(1.0, 0.75, 0.4, 0.10 + 0.03 * p.sway(5.0)))
	p.shape([-52, 4, -44, -30, 40, -34, 54, 4], Color(0.34, 0.30, 0.26))
	var look: Dictionary = {"skin": "#e3d1a8", "hair": "#e3d1a8", "coat": "#e3d1a8", "trousers": "#d8c69c", "shoes": "#d0bd92", "hat": "#e3d1a8", "hatkind": "lion", "hairdo": "bald"}
	p.person(look, 0, -32, 2.5, -0.25)
	for i: int in 7:
		p.line(20, -92 + i * 4, 27, -93 + i * 4, IVORY.darkened(0.45), 1.0)
	for i: int in 6:
		p.oval(-40 + i * 15, -24 + i % 2 * 5, 3 + i % 3, 2, IVORY.darkened(0.15))


static func _cave_painting(p: ScenePainter, added: bool) -> void:
	p.fade(-200, 4, Color(0.36, 0.28, 0.20), Color(0.52, 0.40, 0.28))
	for i: int in 9:
		p.oval(-80 + i * 21, -170 + (i * 67) % 160, 26, 14, Color(0.30, 0.22, 0.15, 0.25))
	var soot: Color = Color(0.13, 0.09, 0.07)
	var ochre: Color = Color(0.58, 0.22, 0.10)
	for i: int in 2:
		var x: float = -52.0 + i * 12.0
		var y: float = -140.0 + i * 52.0
		p.oval(x, y, 22, 14, ochre)
		p.oval(x - 18, y - 7, 10, 10, ochre)
		p.path([x - 26, y - 4, x - 32, y + 8, x - 26, y + 14], ochre, 3.0)
		p.path([x - 24, y + 2, x - 36, y + 4, x - 40, y - 5], IVORY, 1.8)
		for leg: int in 4:
			p.rect(x - 15 + leg * 9, y + 8, 4, 14, ochre)
	for i: int in 4:
		var x: float = 2.0 + i * 11.0
		var y: float = -108.0 + i % 2 * 15.0
		p.oval(x, y - 15, 3, 3.4, soot)
		p.path([x, y - 12, x - 2, y], soot, 2.0)
		p.path([x - 8, y + 9, x - 2, y, x + 5, y + 8], soot, 1.8)
		p.path([x - 7, y - 11, x, y - 8, x + 6, y - 14], soot, 1.6)
	# The thing they are running from.
	p.rect(52, -132, 26, 18, soot)
	for i: int in 3:
		p.oval(58 + i * 7, -122, 2, 2, ochre.lightened(0.25) if fmod(p.time * 2.0 + i, 3.0) < 1.5 else ochre)
	p.path([57, -132, 53, -148], soot, 1.8)
	p.path([73, -132, 78, -148], soot, 1.8)
	for i: int in 7:
		p.line(-66 + i * 7, -44, -67 + i * 7, -26, soot, 2.0)
	p.oval(36, -36, 11, 12, ochre)
	for i: int in 3:
		p.line(30 + i * 5, -44, 27 + i * 6, -62, ochre, 4.4)
	if added:
		p.oval(4, -48, 10, 13, soot)
		p.oval(0, -51, 1.6, 1.6, IVORY)
		p.oval(8, -51, 1.6, 1.6, IVORY)
		p.path([0, -42, 4, -45, 8, -42], IVORY, 1.2)


static func _bear_pit(p: ScenePainter, node: String) -> void:
	p.fade(-200, 4, Color(0.30, 0.24, 0.18), Color(0.20, 0.15, 0.11))
	p.oval(0, -92, 78, 74, Color(0.42, 0.33, 0.24))
	p.oval(0, -88, 68, 64, Color(0.12, 0.09, 0.07))
	p.oval(0, -76, 54, 46, Color(0.05, 0.04, 0.04))
	# Down there is a lot of fur, and it breathes. Or something in it does.
	var breath: float = p.sway(1.1) * 2.0
	p.oval(-6, -70, 36, 20 + breath, Color(0.22, 0.14, 0.09))
	p.oval(22, -78, 14, 12 + breath * 0.5, Color(0.25, 0.16, 0.10))
	p.oval(14, -89, 4, 4, Color(0.25, 0.16, 0.10))
	p.oval(29, -90, 4, 4, Color(0.25, 0.16, 0.10))
	p.oval(28, -74, 4, 3, Color(0.03, 0.02, 0.02))
	if node == "ruf":
		p.glow(-22, -88, 26, Color(0.4, 1.0, 0.5, 0.30))
		p.rect(-28, -96, 11, 16, Color(0.35, 0.90, 0.45))
		p.path([-26, -92, -20, -92, -20, -87, -25, -87, -25, -83], Color(0.05, 0.20, 0.08), 1.4)
	elif node == "blume":
		var fly: float = fmod(p.time * 0.7, 1.0)
		p.place(Vector2(10 + 24 * fly, -80 - 90 * fly + 60 * fly * fly), fly * 6.0)
		p.shape([-9, -3, 2, -5, 3, 0, 10, 2, 10, 5, -9, 5], Color(0.38, 0.22, 0.12))
		p.place()
	for i: int in 5:
		p.oval(-70 + i * 34, -24 + i % 2 * 9, 5, 4, Color(0.50, 0.10, 0.16))


## The last bread in the world. From below one can see the seam.
static func _display_case(p: ScenePainter, bread: bool, below: bool) -> void:
	p.room(Color(0.42, 0.36, 0.30), -40, Color(0.26, 0.19, 0.13))
	p.glow(0, -110, 80, Color(1.0, 0.85, 0.55, 0.16))
	p.shape([-46, -14, -46, -64, 46, -64, 46, -14], ScenePainter.WOOD.darkened(0.25))
	p.shape([-52, -64, 52, -64, 48, -74, -48, -74], ScenePainter.WOOD)
	p.oval(0, -76, 38, 8, RED.darkened(0.2))
	if bread:
		p.oval(0, -92, 34, 19, Color(0.55, 0.32, 0.13))
		p.oval(-2, -95, 30, 15, Color(0.72, 0.46, 0.20))
		for i: int in 3:
			p.path([-20 + i * 15, -104, -13 + i * 15, -92], Color(0.92, 0.80, 0.58), 3.0)
		if below:
			p.path([-32, -86, 0, -78, 32, -86], Color(0.93, 0.92, 0.88), 2.4)
			p.words(Language.t("Gips"), 0, -79, 8, ScenePainter.INK, 50, false)
	else:
		p.thing("hand", 0, -78, 1.5, 0.2, 0.0, Color(0.35, 0.24, 0.16))
	p.rect(-48, -136, 96, 70, Color(0.75, 0.90, 0.95, 0.10))
	p.frame(-48, -136, 96, 70, Color(0.80, 0.84, 0.84, 0.8), 2.0)
	p.line(-38, -130, -20, -100, Color(1, 1, 1, 0.25), 3.0)
	# Dull spots at the height of a mouth.
	for x: float in [-24.0, 12.0, 32.0]:
		p.oval(x, -112, 5, 4, Color(0.9, 0.95, 0.95, 0.30))
	p.rect(-22, -48, 44, 14, ScenePainter.PAPER)
	p.words(Language.t("Bitte nicht lecken"), 0, -38, 5, ScenePainter.INK, 42, false)


## Curtain up. Death stands on the cross, or slips on it.
static func _stage(p: ScenePainter, node: String, manfred: bool) -> void:
	p.fade(-200, -40, Color(0.08, 0.05, 0.07), Color(0.22, 0.12, 0.12))
	p.fade(-40, 4, Color(0.42, 0.28, 0.16), Color(0.24, 0.15, 0.09))
	if not manfred:
		p.shape([-10, -200, 14, -200, 58, -20, -54, -20], Color(1.0, 0.92, 0.70, 0.13))
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			var x: float = side * (86.0 - i * 10.0)
			p.shape([x, -200, x - side * 12, -200, x - side * (6 + p.sway(0.8, i)), -34, x, -34], RED.darkened(0.15 + 0.12 * (i % 2)))
	p.rect(-86, -200, 172, 20, RED.darkened(0.3))
	for i: int in 9:
		p.oval(-80 + i * 20, -180, 11, 8, RED.darkened(0.2))
	p.line(-12, -24, 12, -16, ScenePainter.PAPER, 2.4)
	p.line(-12, -16, 12, -24, ScenePainter.PAPER, 2.4)
	var death: Dictionary = {"coat": "#141216", "trousers": "#141216", "shoes": "#141216", "hat": "#141216", "hatkind": "kerchief", "skin": "#d8d4c8", "hair": "#141216", "robe": true}
	if manfred:
		p.person(death, -34, -20, 1.9, 0.0, PI / 2.0)
	elif node == "komoedie":
		p.person(death, -36, -34, 1.9, 0.2, 1.2 + 0.1 * p.sway(9.0))
		p.path([30, -24, 38, -30, 46, -24], Color(0.90, 0.78, 0.25), 3.0)
	else:
		var struck: bool = node == "monster"
		p.person({"coat": "#7a5a3a", "trousers": "#33302f", "shoes": "#2a1c12", "skin": "#d8a982", "hair": "#4a3826", "nose": "broad"}, 40, -18, 1.7, 0.5, 0.0 if not struck else 0.5)
		p.person(death, -20, -18, 2.3, -0.2)
		p.line(-44, -16, -38, -140, ScenePainter.WOOD, 3.2)
		p.shape([-40, -140, 6, -150, 24, -132, 2, -141, -38, -132], ScenePainter.STEEL)
		if struck:
			p.oval(44, -14, 16, 4, ScenePainter.BLOOD)
	if node in ["held", "komoedie", "monster", "vorbei"]:
		for i: int in 8:
			var t: float = fmod(p.time * 0.4 + i * 0.13, 1.0)
			p.oval(-76 + i * 21, -170 + t * 150, 3, 3, RED.lightened(0.15))
	for i: int in 5:
		p.skull({}, -70 + i * 35, 8, 1.35, PI)


## He swallowed the whistle in the ninetieth minute.
static func _linesman(p: ScenePainter, node: String) -> void:
	p.sky(Color(0.27, 0.25, 0.24), Color(0.66, 0.50, 0.29), -62, Color(0.24, 0.30, 0.15))
	for row: int in 3:
		p.rect(-86, -96 + row * 11, 172, 8, Color(0.30, 0.28, 0.27).darkened(row * 0.1))
		for i: int in 11:
			p.oval(-80 + i * 16 + row * 5, -98 + row * 11, 2.6, 3.2, ScenePainter.BONE.darkened(0.25))
	p.path([-86, -22, -10, -14, 86, -30], ScenePainter.PAPER, 2.0)
	p.line(20, -8, 20, -170, ScenePainter.WOOD.lightened(0.2), 3.0)
	var cloth: Color = Color(0.92, 0.72, 0.12)
	if node != "klopf":
		p.shape([20, -170, 62 + 3 * p.sway(3.0), -160, 58 + 3 * p.sway(3.0, 1.0), -140, 20, -142], cloth)
	if node == "klopf":
		p.bones("stand", {"coat": "#1c1b20", "trousers": "#1c1b20", "shoes": "#141216"}, 0, -10, 2.3, -0.2, 0.18)
		# The flag has come down and hides what is no longer there.
		p.shape([2, -126, 20, -134, 36, -124, 40, -92, 30, -96, 20, -88, 8, -94, -2, -90], cloth)
		p.path([12, -124, 10, -98], cloth.darkened(0.25), 1.6)
		p.path([26, -126, 29, -100], cloth.darkened(0.25), 1.6)
		p.skull({}, -58, -10, 2.0, 0.4, 0.8 + p.time * 0.6)
	else:
		p.bones("lean", {"coat": "#1c1b20", "trousers": "#1c1b20", "shoes": "#141216"}, -2, -10, 2.3, -0.3)
	if node == "start":
		for i: int in 3:
			var t: float = fmod(p.time * 0.6 + i / 3.0, 1.0)
			p.words("~", -26 - t * 40, -112 - i * 6 - t * 10, 12, Color(1, 1, 1, 0.7 * (1.0 - t)), 20)


## The rest of the head in the pickle jar.
static func _caretaker(p: ScenePainter, node: String) -> void:
	var wall: Color = Color(0.40, 0.44, 0.41)
	p.rect(-ScenePainter.HALF, -200, ScenePainter.HALF * 2.0, 156, wall)
	p.fade(-44, 4, Color(0.36, 0.38, 0.36), Color(0.20, 0.22, 0.21))
	p.tiles(-86, -44, wall.darkened(0.2))
	p.line(-ScenePainter.HALF, -44, ScenePainter.HALF, -44, wall.darkened(0.5), 2.0)
	p.oval(-40, -10, 34, 7, Color(0.65, 0.80, 0.86, 0.6))
	p.rect(48, -40, 24, 28, Color(0.80, 0.62, 0.16))
	p.oval(60, -40, 12, 3, Color(0.30, 0.42, 0.44))
	var reach: float = p.sway(1.6) * 5.0 if node == "start" else 0.0
	p.shadow(4, -12, 30)
	p.person({"coat": "#5a6a7a", "trousers": "#33302f", "shoes": "#2a1c12", "skin": "#d9bfa0", "hair": "#6b3f24", "hairdo": "bald"}, 4 + reach, -12, 2.5, -0.2)
	# No head: the wall covers what the model still has.
	p.rect(-20 + reach, -170, 46, 63, wall)
	p.oval(3 + reach, -106, 9, 3.4, Color(0.70, 0.52, 0.42))
	p.oval(3 + reach, -106, 4, 1.6, ScenePainter.BLOOD)
	p.line(-44 + reach * 2.0, -14, -8 + reach, -96, ScenePainter.WOOD.lightened(0.15), 3.0)
	for i: int in 6:
		p.line(-44 + reach * 2.0, -18, -56 + i * 5 + reach * 2.0, -6, ScenePainter.PAPER, 2.6)


## Three hundred years of letters, all with the same question.
static func _field_post(p: ScenePainter) -> void:
	p.fade(-200, 4, Color(0.14, 0.14, 0.13), Color(0.26, 0.25, 0.22))
	for row: int in 8:
		for i: int in 7:
			p.frame(-92 + i * 28 + row % 2 * 14, -200 + row * 22, 28, 22, Color(0.10, 0.10, 0.09), 1.0)
	p.glow(-50, -140, 50, Color(1.0, 0.7, 0.3, 0.16 + 0.04 * p.sway(7.0)))
	p.thing("lantern", -52, -112, 1.6, 0.0, 0.0, Color(0.55, 0.45, 0.25))
	p.rect(-20, -140, 62, 74, Color(0.20, 0.28, 0.42))
	p.shape([-24, -140, 46, -140, 38, -154, -16, -154], Color(0.27, 0.36, 0.52))
	p.rect(-10, -126, 42, 5, ScenePainter.INK)
	p.words(Language.t("Feldpost"), 11, -100, 10, ScenePainter.PAPER, 58)
	for i: int in 16:
		p.place(Vector2(-62 + (i * 37) % 128, -12 - (i * 13) % 46), sin(i * 2.3) * 0.6)
		p.rect(-15, -9, 30, 18, ScenePainter.PAPER.darkened((i % 4) * 0.08))
		p.path([-15, -9, 0, 2, 15, -9], Color(0.45, 0.38, 0.28), 1.0)
	p.place(Vector2(12, -30), -0.08)
	p.rect(-40, -16, 80, 30, ScenePainter.PAPER.lightened(0.05))
	p.words(Language.t("Und, war schon was?"), 0, 2, 8, ScenePainter.INK, 76, false)
	p.place()


## Something pale rises from the cistern where a small pet was once put.
static func _cistern(p: ScenePainter, node: String) -> void:
	p.fade(-200, -70, Color(0.05, 0.06, 0.07), Color(0.14, 0.16, 0.17))
	p.fade(-70, 4, Color(0.05, 0.10, 0.12), Color(0.02, 0.04, 0.05))
	for i: int in 5:
		var x: float = -80.0 + i * 40.0
		p.path([x - 20, -70, x - 20, -130, x, -160, x + 20, -130, x + 20, -70], Color(0.20, 0.22, 0.22), 4.0)
	var up: float = {"futter": 1.0, "ruhig": 0.75, "leer": 0.0}.get(node, 0.18)
	if up > 0.0:
		var y: float = -62.0 + p.sway(0.9) * 2.0
		var pale: Color = Color(0.86, 0.68, 0.64)
		p.oval(6, y - 24 * up, 46, 34 * up, pale.darkened(0.12))
		p.oval(6, y - 30 * up, 40, 26 * up, pale)
		p.path([-24, y - 20 * up, 6, y - 12 * up, 36, y - 20 * up], pale.darkened(0.5), 2.0)
		for side: float in [-1.0, 1.0]:
			for i: int in 3:
				p.path([6 + side * 40, y - 26 * up, 6 + side * (58 + i * 4), y - (18 + i * 16) * up + p.sway(2.0, i) * 2.0], Color(0.75, 0.25, 0.25), 3.0)
			p.oval(6 + side * 8, y - 40 * up, 1.6, 1.2, pale.darkened(0.5))
	p.oval(6, -58, 66, 9, Color(0.06, 0.12, 0.14, 0.92))
	for i: int in 3:
		var wide: float = fmod(p.time * 12.0 + i * 24.0, 72.0)
		p.oval(6, -58, wide, wide * 0.14, Color(0.4, 0.6, 0.65, 0.08))
	for i: int in 8:
		p.rect(-84 + i * 23, -44, 3, 46, Color(0.32, 0.20, 0.13))
	p.rect(-86, -46, 172, 5, Color(0.40, 0.25, 0.15))
	p.place(Vector2(-54, -26), 0.06)
	p.rect(-24, -18, 48, 40, ScenePainter.PAPER)
	p.words("Olmi, 6 cm", 0, -7, 8, ScenePainter.INK, 46, false)
	for i: int in 9:
		p.line(-18 + i * 4.2, 1, -18.5 + i * 4.2, 9, ScenePainter.INK, 1.0)
	if node in ["futter", "ruhig"]:
		p.line(-18, 12, -18.5, 20, RED, 1.6)
	p.place()
