class_name FindScenes
extends RefCounted

## Pictures for everything that ends up in the chronicle, named after its page in lore.json.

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
	p.room(Color(0.40, 0.42, 0.40), -72, Color(0.26, 0.26, 0.26))
	p.rect(-78, -180, 60, 44, RED)
	p.words(Language.t("EINSPRUCH"), -48, -160, 11, LINEN, 58)
	p.words(Language.t("lohnt sich"), -48, -147, 9, LINEN, 58)
	p.bones("lap", {"coat": "#6a7a5a", "shirt": "#d8d0bc", "glasses": true}, 0, -18, 2.8, 0.1)
	p.shape([-84, -62, 84, -62, 92, -40, -92, -40], ScenePainter.WOOD.lightened(0.12))
	p.rect(-92, -40, 184, 44, ScenePainter.WOOD.darkened(0.15))
	for pile: int in 3:
		for i: int in [17, 24, 13][pile]:
			p.rect([-80.0, 38.0, -42.0][pile] + 2.5 * sin(i * 2.3 + pile), -50 - i * 3.4, 36, 3, PAPERS[i % 3])
	for i: int in 2:
		p.place(Vector2(8 + i * 20, -48), 0.1 - i * 0.22)
		p.rect(-13, -7, 26, 16, LINEN)
		_lines(p, -10, -4, 18, 3, 3.0)
	p.place()
	p.words("400", 56, -138, 12, Color(1, 0.9, 0.6), 40)


static func _mailbox(p: ScenePainter) -> void:
	p.town(-56)
	var yellow: Color = Color(0.86, 0.66, 0.10)
	p.rect(-6, -70, 12, 66, ScenePainter.STEEL.darkened(0.4))
	p.shadow(0, -6, 44)
	p.shape([-44, -160, 38, -160, 38, -62, -44, -62], yellow)
	p.shape([38, -160, 50, -168, 50, -70, 38, -62], yellow.darkened(0.3))
	p.shape([-44, -160, 38, -160, 50, -168, -32, -168], yellow.lightened(0.2))
	p.rect(-36, -150, 66, 10, INK)
	for i: int in 5:
		p.place(Vector2(-26 + i * 12, -141), -0.3 + i * 0.15)
		p.rect(-6, -4, 13, 13 + (i * 3) % 7, PAPERS[i % 2])
	p.place()
	# The post horn.
	p.ring(-4, -90, 10, INK, 3.0)
	p.line(-4, -100, 14, -100, INK, 3.0)
	p.shape([-12, -84, -30, -92, -30, -74], INK)
	p.place(Vector2(46, -34), 0.12)
	p.rect(-32, -24, 62, 50, LINEN)
	p.words(Language.t("Soll ich aufhören?"), -1, -11, 7, INK, 60)
	for i: int in 2:
		p.frame(-22, -3 + i * 13, 9, 9, INK, 1.2)
		p.words([Language.t("Ja"), Language.t("Nein")][i], 6, 5 + i * 13, 9, INK, 30)
	p.path([-21, 1, -18, 5, -12, -5], RED, 2.0)
	p.place()
	for i: int in 6:
		p.place(Vector2(-76 + i * 16, -8 - i % 2 * 7), i * 1.1)
		p.rect(-10, -6, 20, 12, PAPERS[i % 3])
	p.place()


static func _plaque(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.42, 0.38, 0.31), Color(0.30, 0.27, 0.22))
	for y: int in 6:
		for x: int in 5:
			p.frame(-100 + x * 44 + (y % 2) * 22, -200 + y * 34, 44, 34, Color(0.24, 0.21, 0.17), 1.4)
	p.rect(-66, -168, 132, 118, Color(0.36, 0.28, 0.15))
	p.frame(-62, -164, 124, 110, GOLD.darkened(0.2), 2.0)
	p.words(Language.t("HÖCHSTER KIRCHTURM"), 0, -146, 11, GOLD, 122)
	p.words(Language.t("DER WELT"), 0, -133, 11, GOLD, 122)
	p.shape([-36, -62, -36, -90, -31, -98, -28, -126, -25, -98, -20, -90, -20, -62], GOLD)
	p.words("161,53", 22, -102, 18, GOLD, 80)
	p.words("1890 - 2025", 22, -86, 10, GOLD, 80)
	p.line(-54, -136, 54, -151, Color(0.80, 0.78, 0.70), 2.0)
	p.words(Language.t("wir reden nicht darüber"), 22, -68, 7, Color(0.92, 0.90, 0.84), 82, false)
	for i: int in 5:
		_grave_light(p, -58 + i * 29, -8 - i % 2 * 5)


static func _grave_light(p: ScenePainter, x: float, y: float) -> void:
	p.glow(x, y - 12, 16, Color(1.0, 0.35, 0.15, 0.25))
	p.rect(x - 6, y - 18, 12, 18, Color(0.72, 0.12, 0.10))
	p.oval(x, y - 9, 3, 5 + p.sway(9.0, x), Color(1.0, 0.72, 0.30))
	p.rect(x - 7, y - 21, 14, 4, GOLD.darkened(0.2))


static func _chalk(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.30, 0.28, 0.27), Color(0.22, 0.21, 0.21))
	for i: int in 46:
		var x: float = -92.0 + (i * 28) % 196
		var y: float = -200.0 + (i / 7) * 32.0 + (i % 2) * 8.0
		p.frame(x, y, 26, 15, Color(0.17, 0.16, 0.16), 1.0)
	var white: Color = Color(0.94, 0.93, 0.88)
	p.place(Vector2(8, -116), 0.25)
	p.ring(0, -52, 12, white, 2.6)
	p.path([-5, -41, -10, -36, -34, -46, -40, -38, -14, -22, -12, 4, -26, 42, -18, 48, 0, 14, 16, 46, 26, 42, 12, 4, 12, -22, 34, -58, 28, -64, 8, -38, 5, -41], white, 2.6)
	# He had been sweeping.
	p.line(36, -74, 48, 40, ScenePainter.WOOD.lightened(0.15), 4.0)
	p.shape([42, 38, 55, 37, 62, 62, 40, 64], Color(0.74, 0.58, 0.24))
	for i: int in 6:
		p.line(45 + i * 2, 40, 42 + i * 4, 62, Color(0.50, 0.36, 0.14), 1.2)
	p.place()
	p.shape([-84, -40, -60, -46, -58, -28, -82, -22], BLUE)
	p.line(-60, -38, -42, -52, BLUE.darkened(0.3), 4.0)
	for i: int in 9:
		p.oval(-76 + (i * 5) % 16, -36 + (i * 7) % 9, 2, 1.4, ScenePainter.LEAF)
	for i: int in 2:
		p.place(Vector2(46 + i * 24, -22 - i * 12), 0.2 - i * 0.3)
		p.shape([-9, 6, 0, -14, 9, 6], GOLD)
		p.words(str(i + 1), 0, 4, 11, INK, 18)
	p.place()


static func _reader(p: ScenePainter) -> void:
	p.town(-74)
	p.shadow(0, -8, 74, 8)
	for i: int in 3:
		p.rect(-72, -98 + i * 11, 144, 7, ScenePainter.WOOD.lightened(0.04 * i))
	p.bones("lap", {"coat": "#6a5a44", "trousers": "#3c3a3e", "shoes": "#2a1c12", "hat": "#4a3a28", "hatkind": "cap", "glasses": true}, 0, -8, 2.9, 0.0)
	p.rect(-72, -46, 144, 8, ScenePainter.WOOD.lightened(0.15))
	for x: float in [-62.0, 58.0]:
		p.rect(x, -96, 5, 90, INK)
	var rustle: float = p.sway(1.6) * 1.2
	p.shape([-52, -88 + rustle, 0, -82, 0, -20, -50, -26 + rustle], LINEN.darkened(0.04))
	p.shape([52, -88 - rustle, 0, -82, 0, -20, 50, -26 - rustle], LINEN.darkened(0.12))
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
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			p.line(51 * side, -54 + i * 4, 41 * side, -53 + i * 4, ScenePainter.BONE, 2.8)


static func _plinth(p: ScenePainter) -> void:
	p.town(-60)
	p.shadow(0, -6, 58, 8)
	p.shape([-48, -22, 48, -22, 54, -4, -54, -4], Color(0.56, 0.53, 0.47))
	p.shape([-34, -108, 34, -108, 38, -22, -38, -22], Color(0.62, 0.58, 0.51))
	p.shape([-44, -120, 44, -120, 38, -108, -38, -108], Color(0.68, 0.64, 0.57))
	p.rect(-28, -92, 56, 34, GOLD.darkened(0.35))
	p.words(Language.t("DER ULMER SPATZ"), 0, -78, 8, INK, 54)
	p.words(Language.t("bitte nicht füttern"), 0, -67, 6, INK, 54)
	# Where he used to be, there is only his outline and two feet.
	p.thing("sparrow", 0, -120, 2.4, -0.7, 0.0, Color(0.95, 0.90, 0.75))
	p.rect(-60, -200, 120, 80, Color(0.34, 0.27, 0.21, 0.86))
	for side: float in [-1.0, 1.0]:
		for i: int in 3:
			p.line(9 * side, -122, 9 * side + (i - 1) * 5, -117, GOLD, 2.4)
		p.line(9 * side, -122, 9 * side + 1, -130, GOLD, 3.0)
	p.words("?", 0, -146, 26, Color(1.0, 0.9, 0.6, 0.5 + 0.2 * p.sway(1.5)), 50)
	for i: int in 3:
		p.place(Vector2(-62 + i * 14, -14 + i % 2 * 6), i * 0.8)
		p.shape([-6, 0, 0, -1.8, 6, 0, 0, 1.6], GOLD)
	p.place()


static func _poster(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.34, 0.27, 0.22), Color(0.22, 0.18, 0.15))
	p.rect(-76, -190, 152, 160, Color(0.42, 0.38, 0.32))
	p.rect(-66, -182, 132, 144, LINEN)
	p.rect(-66, -182, 132, 34, INK)
	p.words("HILLER & SÖHNE", 0, -160, 16, GOLD, 128)
	p.thing("coffin", 14, -72, 2.2, -0.75, 0.0, ScenePainter.WOOD)
	p.person({"kind": "person", "coat": "#1c1b20", "hat": "#141318", "hatkind": "top", "skin": "#dcc0a4", "hair": "#2a2420", "beard": "moustache", "wear": "tie", "scarf": "#6a1c1c"}, -44, -62, 1.55, 0.3)
	p.words(Language.t("Sie liegen uns am Herzen."), 0, -50, 9, INK, 128)
	p.place(Vector2(40, -134), 0.2)
	p.oval(0, 0, 21, 15, RED)
	p.words(Language.t("NUR NOCH"), 0, -2, 7, LINEN, 40)
	p.words("3", 0, 10, 13, LINEN, 40)
	p.place()
	p.shape([66, -38, 48, -38, 60, -48, 66, -62], Color(0.72, 0.68, 0.58))
	for i: int in 4:
		p.oval(-60 + i * 8, -20 + i % 2 * 5, 5, 3.4, [RED, GOLD, LINEN, Color(0.5, 0.3, 0.6)][i])
		p.line(-60 + i * 8, -18, -54 + i * 6, -4, Color(0.22, 0.34, 0.16), 1.6)


static func _predecessor(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.05, 0.05, 0.05), Color(0.20, 0.17, 0.14))
	p.oval(0, -104, 76, 92, Color(0.15, 0.13, 0.11))
	for x: float in [-72.0, 66.0]:
		p.rect(x, -170, 8, 172, ScenePainter.WOOD.darkened(0.35))
	p.rect(-80, -176, 162, 10, ScenePainter.WOOD.darkened(0.3))
	p.glow(-40, -40, 66, Color(1.0, 0.7, 0.3, 0.16 + 0.03 * p.sway(8.0)))
	p.shadow(10, -10, 50, 8)
	p.bones("lap", {"coat": "#5a6a4a", "trousers": "#4a4438", "shoes": "#7a4a22", "hat": "#d8a020", "hatkind": "helmet"}, 12, -10, 2.7, -0.35)
	p.thing("lantern", -46, -8, 2.0, 0.3, 0.0, Color(0.36, 0.32, 0.26))
	p.place(Vector2(-2, -62), -0.16)
	p.rect(-15, -10, 30, 22, LINEN)
	_lines(p, -11, -5, 21, 4, 4.0)
	p.place()
	if fmod(p.time, 6.0) < 5.0:
		p.glow(50, -146, 9, Color(1.0, 0.95, 0.7, 0.4))
		p.oval(50, -146, 1.6, 1.6, Color(1.0, 0.96, 0.8))


static func _sheet_on_wall(p: ScenePainter) -> void:
	p.room(Color(0.50, 0.58, 0.57), -36, Color(0.32, 0.33, 0.33))
	p.words("Data-AL", 34, -176, 16, Color(0.18, 0.62, 0.62), 90)
	p.place(Vector2(-14, -108), -0.04)
	p.rect(-49, -57, 98, 112, Color(0, 0, 0, 0.2))
	p.rect(-51, -60, 98, 112, Color(0.96, 0.95, 0.88))
	p.words(Language.t("Tag neun."), -2, -42, 13, BLUE, 92, false)
	p.words(Language.t("2300 Praxen erreicht."), -2, -28, 8, BLUE, 92, false)
	p.words(Language.t("Verratet dem Spatz nicht,"), -2, -14, 8, RED, 94, false)
	p.words(Language.t("wo es wehtut."), -2, -4, 8, RED, 94, false)
	_lines(p, -42, 10, 78, 5, 8.0, BLUE)
	for x: float in [-44.0, 40.0]:
		p.oval(x, -54, 3.4, 3.4, RED)
	p.place()
	p.rect(44, -132, 34, 50, Color(0.90, 0.90, 0.86))
	for i: int in 9:
		p.rect(48 + (i % 3) * 9, -112 + (i / 3) * 9, 7, 6, INK)
	p.path([48, -126, 54, -132, 68, -132, 74, -126], INK, 6.0)
	p.path([76, -92, 82, -70, 70, -56, 80, -40], INK, 1.6)
	p.rect(-86, -40, 172, 9, Color(0.66, 0.52, 0.36))
	for i: int in 6:
		p.oval(-68 + i * 20, -42, 8, 2.6, Color(0.30, 0.20, 0.12))
		p.rect(-76 + i * 20, -58, 16, 16, [LINEN, Color(0.18, 0.62, 0.62), RED][i % 3])


static func _doorman(p: ScenePainter) -> void:
	p.room(Color(0.46, 0.50, 0.50), -30, Color(0.30, 0.31, 0.31))
	p.rect(-70, -186, 58, 158, Color(0.07, 0.08, 0.09))
	p.shape([-70, -186, -46, -178, -46, -14, -70, -28], Color(0.66, 0.52, 0.36))
	p.frame(-70, -186, 58, 158, LINEN, 3.0)
	p.shadow(16, -12, 32)
	p.thing("robot", 18, -12, 3.3, -0.15, 0.0, Color(0.86, 0.87, 0.86))
	for i: int in 4:
		p.path([12 + i * 5, -166 + i * 4, 28 + i * 6, -152 + i * 2, 44 + i * 3, -164], Color(0.85, 0.85, 0.85, 0.35), 0.8)
	p.place(Vector2(56, -92), 0.18)
	p.shape([-26, -15, 26, -15, 26, 15, -26, 15, -34, 0], Color(0.95, 0.80, 0.16))
	p.words("19,90", 0, 3, 14, RED, 50)
	p.words(Language.t("mit Akkuschrauber"), 0, 11, 5, INK, 50)
	p.place()
	if fmod(p.time, 4.0) < 0.12:
		p.oval(20, -146, 3, 3, Color(0.4, 0.9, 1.0))


static func _time_clock(p: ScenePainter) -> void:
	p.room(Color(0.42, 0.44, 0.40), -20, Color(0.26, 0.26, 0.25))
	p.rect(-44, -184, 76, 116, Color(0.32, 0.36, 0.36))
	p.frame(-44, -184, 76, 116, Color(0.18, 0.20, 0.20), 3.0)
	p.oval(-6, -152, 25, 25, LINEN)
	for i: int in 12:
		var way: Vector2 = Vector2.from_angle(i * TAU / 12.0)
		p.line(-6 + way.x * 20, -152 + way.y * 20, -6 + way.x * 23, -152 + way.y * 23, INK, 1.4)
	p.line(-6, -152, -18, -160, INK, 2.6)
	p.line(-6, -152, -6 + 2 * p.sway(3.0), -170, INK, 1.8)
	p.rect(-34, -118, 26, 18, Color(0.24, 0.52, 0.28))
	p.words(Language.t("KOMMEN"), -21, -107, 6, LINEN, 26)
	p.rect(-4, -118, 26, 18, RED)
	p.words(Language.t("GEHEN"), 9, -107, 6, LINEN, 26)
	p.rect(-7, -121, 32, 24, Color(0.85, 0.95, 1.0, 0.3))
	p.path([-4, -118, 6, -112, 1, -100], Color(1, 1, 1, 0.8), 1.4)
	p.rect(-32, -90, 52, 7, INK)
	p.rect(-20, -88, 28, 24, Color(0.92, 0.84, 0.62))
	p.words(Language.t("KOMMEN"), -6, -70, 6, BLUE, 28)
	for y: int in 3:
		for x: int in 9:
			p.rect(-82 + x * 19, -58 + y * 18, 15, 14, [Color(0.92, 0.84, 0.62), Color(0.84, 0.74, 0.52)][(x + y) % 2])
			p.line(-80 + x * 19, -52 + y * 18, -70 + x * 19, -52 + y * 18, BLUE, 1.2)
		p.rect(-84, -48 + y * 18, 170, 6, ScenePainter.STEEL.darkened(0.3))
	p.bones("stand", {"coat": "#4a6078"}, 66, -18, 2.4, -0.7)


static func _finished_goods(p: ScenePainter) -> void:
	p.room(Color(0.32, 0.32, 0.30), -70, Color(0.22, 0.21, 0.20))
	p.shape([-86, -132, 10, -112, 10, -98, -86, -114], INK)
	for i: int in 6:
		p.oval(-80 + i * 17, -108 + i * 2.4, 5, 5, ScenePainter.STEEL)
	var slide: float = fmod(p.time * 10.0, 60.0)
	_small_belt(p, -74 + slide, -130 + slide * 0.21, 0.8)
	p.shadow(8, -6, 76, 8)
	var board: Color = Color(0.66, 0.50, 0.30)
	p.shape([-56, -82, 66, -82, 74, -100, -48, -100], board.darkened(0.55))
	for i: int in 7:
		p.place(Vector2(-40 + i * 16, -90 - (i * 5) % 9), -0.5 + i * 0.17)
		_small_belt_here(p, 1.0)
	p.place()
	p.rect(-58, -84, 126, 78, board)
	p.shape([68, -84, 78, -100, 78, -18, 68, -6], board.darkened(0.3))
	p.shape([-58, -84, -80, -74, -76, -62, -58, -70], board.lightened(0.12))
	p.rect(-4, -84, 18, 78, Color(0.78, 0.64, 0.42, 0.7))
	p.words(Language.t("FERTIGWARE"), 5, -46, 18, INK, 120)
	p.words("⬆ ⬆", 46, -18, 13, INK, 40, false)


static func _small_belt(p: ScenePainter, x: float, y: float, s: float) -> void:
	p.place(Vector2(x, y), 0.2)
	_small_belt_here(p, s)
	p.place()


static func _small_belt_here(p: ScenePainter, s: float) -> void:
	p.rect(-13 * s, -5 * s, 26 * s, 8 * s, INK)
	p.oval(-13 * s, -1 * s, 4 * s, 4 * s, INK)
	p.oval(13 * s, -1 * s, 4 * s, 4 * s, INK)
	for i: int in 3:
		p.oval((-9 + i * 9) * s, -1 * s, 2.2 * s, 2.2 * s, ScenePainter.STEEL)
	p.rect(-11 * s, 3 * s, 2 * s, 7 * s, ScenePainter.STEEL)
	p.rect(9 * s, 3 * s, 2 * s, 7 * s, ScenePainter.STEEL)


static func _notice(p: ScenePainter) -> void:
	p.room(Color(0.46, 0.42, 0.34), -30, Color(0.28, 0.25, 0.21))
	p.rect(-78, -186, 92, 134, ScenePainter.WOOD.darkened(0.2))
	p.rect(-70, -178, 76, 118, LINEN)
	p.shape([-32, -172, -44, -166, -42, -154, -32, -148, -22, -154, -20, -166], Color(0.20, 0.42, 0.72))
	p.shape([-32, -172, -38, -164, -32, -156, -26, -164], Color.WHITE)
	p.words(Language.t("Der Staat besteht"), -32, -136, 8, INK, 74)
	p.words(Language.t("weiter."), -32, -126, 8, INK, 74)
	_lines(p, -62, -114, 60, 5, 6.0)
	p.words(Language.t("Mütze: heute Huber"), -32, -72, 8, BLUE, 74, false)
	p.rect(20, -58, 62, 60, ScenePainter.WOOD)
	p.rect(16, -64, 70, 8, ScenePainter.WOOD.lightened(0.15))
	p.skull({"hat": "#2f4a3a", "hatkind": "cap"}, 50, -64, 3.6, -0.3)
	p.words("Meier", 50, -38, 11, GOLD, 60)


static func _columns(p: ScenePainter) -> void:
	p.fade(-200, -44, Color(0.70, 0.60, 0.44), Color(0.80, 0.74, 0.62))
	p.fade(-44, 4, Color(0.54, 0.42, 0.30), Color(0.32, 0.24, 0.17))
	for i: int in 4:
		p.line(-86 + i * 50, 4, -30 + i * 20, -44, Color(0.30, 0.22, 0.15), 1.2)
	for i: int in 3:
		var x: float = [-66.0, 62.0, -4.0][i]
		var s: float = [0.72, 0.72, 1.25][i]
		var foot: float = [-34.0, -34.0, -4.0][i]
		p.rect(x - 20 * s, foot - 150 * s, 40 * s, 146 * s, Color(0.74, 0.46, 0.38))
		p.rect(x - 20 * s, foot - 150 * s, 9 * s, 146 * s, Color(0.60, 0.34, 0.28))
		p.rect(x + 8 * s, foot - 150 * s, 5 * s, 146 * s, Color(0.86, 0.62, 0.54))
		for v: int in 9:
			var y: float = foot - 145.0 * s + v * 16.0 * s
			p.path([x - 18 * s, y, x - 6 * s, y + 7 * s, x + 3 * s, y + 3 * s, x + 18 * s, y + 13 * s], Color(0.94, 0.84, 0.78, 0.7), 1.5 * s)
		p.rect(x - 26 * s, foot - 8 * s, 52 * s, 8 * s, GOLD)
		p.rect(x - 25 * s, foot - 160 * s, 50 * s, 12 * s, GOLD)
		p.oval(x - 23 * s, foot - 153 * s, 7 * s, 7 * s, GOLD.lightened(0.15))
		p.oval(x + 23 * s, foot - 153 * s, 7 * s, 7 * s, GOLD.lightened(0.15))
	# Somebody knocked. It is wood.
	p.shape([-18, -104, -4, -112, 8, -98, 12, -78, -2, -66, -16, -76], ScenePainter.WOOD.lightened(0.1))
	for i: int in 5:
		p.path([-14, -96 + i * 6, -3, -100 + i * 6, 8, -94 + i * 5], ScenePainter.WOOD.darkened(0.3), 1.2)
	p.oval(-4, -86, 3.4, 5, ScenePainter.WOOD.darkened(0.4))
	p.path([12, -98, 18, -92, 14, -84], Color(0.74, 0.46, 0.38), 4.0)
	p.rect(30, -24, 20, 18, ScenePainter.STEEL)
	p.oval(40, -24, 10, 3, Color(0.74, 0.46, 0.38))
	p.line(42, -26, 54, -50, ScenePainter.WOOD, 2.6)


static func _bindings(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.24, 0.17, 0.12), Color(0.32, 0.23, 0.16))
	var covers: Array = [Color(0.46, 0.16, 0.13), Color(0.18, 0.30, 0.24), Color(0.20, 0.24, 0.40), Color(0.52, 0.36, 0.16), Color(0.34, 0.20, 0.30)]
	for y: int in 3:
		var x: float = -82.0
		for i: int in 12:
			var wide: float = 10.0 + Painter.noise(Vector2i(i, y)) * 6.0
			var high: float = 36.0 + Painter.noise(Vector2i(i, y + 5)) * 13.0
			if x + wide > 84.0:
				break
			var cover: Color = covers[(i * 3 + y) % 5]
			p.rect(x, -150 + y * 60 - high, wide, high, cover)
			# Hollow: only two covers and a spine, with the dark between them.
			p.rect(x + 2, -150 + y * 60 - high, wide - 4, 5, Color(0.04, 0.03, 0.03))
			p.rect(x + 2, -140 + y * 60 - high, wide - 4, 3, GOLD)
			p.rect(x + 2, -160 + y * 60, wide - 4, 2, GOLD)
			x += wide + 1.0
		p.rect(-88, -150 + y * 60, 176, 7, ScenePainter.WOOD.lightened(0.05))
	p.place(Vector2(26, -58), 0.05)
	p.rect(-42, -42, 82, 88, LINEN)
	p.words(Language.t("LESELISTE"), -1, -28, 12, INK, 80)
	var people: Array = [Language.t("Faust: Bruder Jörg"), Language.t("Atlas: Schwester Rut"), Language.t("Kochbuch: Emil"), Language.t("Krimi: verstorben")]
	for i: int in 4:
		p.words(people[i], -1, -12 + i * 14, 8, INK if i < 3 else RED, 80, false)
	p.line(-34, 27, 32, 27, RED, 1.2)
	p.place()


static func _mermaid(p: ScenePainter) -> void:
	p.country(-80, Color(0.22, 0.28, 0.18))
	p.oval(0, -44, 84, 30, Color(0.07, 0.30, 0.46))
	p.oval(0, -42, 62, 20, Color(0.09, 0.44, 0.62))
	p.oval(0, -40, 34, 10, Color(0.14, 0.58, 0.76))
	for x: float in [-52.0, 44.0]:
		p.rect(x, -160, 7, 140, ScenePainter.WOOD.darkened(0.2))
	p.shape([-76, -178, 0, -196, 76, -178, 70, -172, -70, -172], ScenePainter.WOOD.darkened(0.1))
	p.rect(-66, -174, 132, 94, ScenePainter.WOOD.lightened(0.12))
	p.rect(-60, -168, 120, 82, Color(0.80, 0.84, 0.76))
	p.rect(-60, -112, 120, 26, Color(0.24, 0.54, 0.66))
	# The lady of the spring, who does not think any of it is funny.
	p.path([-34, -104, -20, -96, -6, -102, 6, -94, 14, -100], Color(0.22, 0.52, 0.40), 7.0)
	p.shape([14, -100, 26, -112, 23, -100, 28, -90], Color(0.22, 0.52, 0.40))
	p.shape([-42, -122, -26, -122, -24, -100, -40, -100], Color(0.30, 0.58, 0.50))
	p.shape([-46, -146, -34, -154, -22, -146, -18, -110, -26, -112, -28, -134, -40, -134, -42, -112, -50, -110], Color(0.16, 0.34, 0.26))
	p.oval(-34, -136, 7.5, 9.5, Color(0.80, 0.84, 0.72))
	for side: float in [-1.0, 1.0]:
		p.line(-34 + 3.4 * side - 1.6, -138, -34 + 3.4 * side + 1.6, -138, INK, 1.3)
	p.canvas.draw_arc(Vector2(-34, -128), 3, PI + 0.3, TAU - 0.3, 8, INK, 1.3)
	p.words(Language.t("DIE SCHÖNE LAU"), 18, -152, 10, INK, 72)
	p.words(Language.t("Bisher gelacht:"), 18, -138, 7, INK, 72)
	p.words("|| / 5", 18, -124, 11, RED, 72)
	for i: int in 3:
		var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
		p.ring(-12 + i * 14, -40 - 5 * t, 2 + 3 * t, Color(0.8, 0.95, 1.0, 0.7 * (1.0 - t)), 1.0)


static func _fallen_chair(p: ScenePainter) -> void:
	p.room(Color(0.28, 0.24, 0.24), -92, Color(0.30, 0.16, 0.15))
	p.rect(-86, -186, 172, 62, Color(0.60, 0.44, 0.28))
	for i: int in 4:
		p.rect(-88 + i * 56, -186, 5, 62, INK)
	p.shape([-60, -124, -60, -146, -40, -150, -20, -138, 10, -152, 40, -140, 60, -146, 60, -124], Color(0.24, 0.17, 0.13))
	for i: int in 3:
		p.thing("chair", -58 + i * 34, -84, 1.35, 0.1, 0.0, Color(0.20, 0.14, 0.12))
		p.bones("lap", {"coat": ["#2c3038", "#3a3430", "#30363a"][i], "shirt": "#d8d0bc"}, -58 + i * 34, -72, 1.35, 0.1)
	p.shape([-90, -98, 44, -98, 62, -74, -90, -74], Color(0.36, 0.20, 0.12))
	p.rect(-90, -74, 152, 8, Color(0.24, 0.13, 0.08))
	p.shadow(24, -12, 60, 9)
	p.thing("chair", 62, -26, 2.5, 0.5, -1.45, Color(0.24, 0.15, 0.12))
	var suit: Color = Color(0.23, 0.26, 0.31)
	p.shape([-40, -52, -10, -62, 6, -34, 0, -8, -44, -8, -54, -28], suit)
	p.shape([-40, -52, -54, -28, -62, -10, -50, -8, -40, -30], suit.lightened(0.08))
	p.shape([-26, -57, -16, -60, -16, -30], LINEN)
	p.place(Vector2(-18, -28), 0.2)
	p.rect(-17, -11, 36, 24, Color(0.96, 0.93, 0.80))
	p.words(Language.t("Bin gleich"), 1, -1, 7, BLUE, 36, false)
	p.words(Language.t("zurück."), 1, 8, 7, BLUE, 36, false)
	p.place()


static func _agenda(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.28, 0.16, 0.10), Color(0.40, 0.24, 0.14))
	for i: int in 8:
		p.line(-86, -190 + i * 26, 86, -194 + i * 27, Color(0.22, 0.12, 0.08, 0.6), 1.6)
	p.place(Vector2(-4, -104), -0.06)
	p.rect(-52, -78, 108, 150, Color(0, 0, 0, 0.3))
	p.rect(-56, -82, 108, 150, LINEN)
	p.words(Language.t("TAGESORDNUNG"), -2, -64, 12, INK, 104)
	p.words("2. 2. 2071", -2, -53, 8, INK, 104)
	var points: Array = [Language.t("1. Begrüßung"), Language.t("2. Mittagessen"), Language.t("3. Untergrenze für das Leid"), Language.t("4. Parkplätze")]
	for i: int in 4:
		p.words(points[i], -2, -34 + i * 15, 8, INK if i != 2 else RED, 106, false)
	p.ring(30, 34, 13, Color(0.42, 0.24, 0.10, 0.35), 3.0)
	p.place()
	# A lower jaw makes a good paperweight.
	p.path([-36, -58, -34, -38, -18, -26, 6, -24, 24, -34, 28, -56], ScenePainter.BONE.darkened(0.3), 13.0)
	p.path([-36, -60, -34, -41, -18, -29, 6, -27, 24, -37, 28, -58], ScenePainter.BONE, 10.0)
	for i: int in 9:
		var t: float = i / 8.0
		var at: Vector2 = Vector2(-33 + 58 * t, -52 + 20.0 * sin(t * PI))
		p.rect(at.x - 2.6, at.y - 7, 5.2, 8, Color(0.94, 0.91, 0.80) if i != 5 else GOLD)
	p.oval(62, -160, 19, 19, Color(0.90, 0.90, 0.86))
	p.oval(62, -160, 15, 15, Color(0.24, 0.13, 0.07))


static func _clock(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.56, 0.34, 0.24), Color(0.40, 0.26, 0.20))
	for i: int in 5:
		p.shape([-86 + i * 40, 2, -78 + i * 40, -30, -62 + i * 40, -30, -54 + i * 40, 2], Color(0.66, 0.50, 0.28))
	p.oval(0, -106, 78, 78, Color(0.16, 0.20, 0.34))
	p.ring(0, -106, 77, GOLD, 4.0)
	p.ring(0, -106, 60, GOLD, 1.6)
	for i: int in 12:
		var way: Vector2 = Vector2.from_angle(i * TAU / 12.0 - PI / 2.0)
		p.words(["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"][i], way.x * 68, -102 + way.y * 68, 9, GOLD, 24)
	for i: int in 14:
		p.oval(-44 + (i * 31) % 88, -146 + (i * 23) % 80, 1.2, 1.2, LINEN)
	p.ring(8, -98, 34, Color(0.80, 0.70, 0.40, 0.7), 1.4)
	p.place(Vector2(0, -106), p.time * 0.05)
	p.line(0, 14, 0, -56, GOLD, 3.0)
	p.oval(0, -46, 11, 11, Color(1.0, 0.80, 0.28))
	p.place(Vector2(0, -106), 2.2 + p.time * 0.02)
	p.line(0, 10, 0, -50, Color(0.80, 0.82, 0.86), 2.4)
	p.oval(0, -40, 8, 8, Color(0.86, 0.88, 0.90))
	p.oval(4, -41, 6.6, 7, Color(0.16, 0.20, 0.34))
	# The third hand shows how long you have got.
	p.place(Vector2(0, -106), -0.75 + 0.03 * p.sway(6.0))
	p.line(0, 18, 0, -52, RED, 3.4)
	p.shape([-6, -48, 0, -60, 6, -48], RED)
	p.place()
	p.skull({}, 0, -92, 2.0, 0.0)
	p.rect(-52, -26, 104, 21, INK)
	p.words(Language.t("Noch: kommt drauf an"), 0, -12, 9, GOLD, 102)


static func _brochures(p: ScenePainter) -> void:
	p.room(Color(0.56, 0.57, 0.54), -26, Color(0.34, 0.33, 0.32))
	p.shadow(0, -10, 58, 7)
	p.rect(-50, -188, 4, 178, ScenePainter.STEEL)
	p.rect(46, -188, 4, 178, ScenePainter.STEEL)
	for y: int in 3:
		for x: int in 2:
			if x == 1 and y == 2:
				continue
			var at: Vector2 = Vector2(-42 + x * 44, -186 + y * 56)
			p.rect(at.x, at.y, 38, 46, Color(0.93, 0.80, 0.36))
			p.words("SPATZ", at.x + 19, at.y + 12, 9, INK, 36)
			p.words(Language.t("und Sie"), at.x + 19, at.y + 20, 7, INK, 36)
			p.oval(at.x + 17, at.y + 33, 8, 7, Color(0.52, 0.34, 0.18))
			p.oval(at.x + 24, at.y + 27, 5, 5, Color(0.52, 0.34, 0.18))
			p.oval(at.x + 26, at.y + 26, 1, 1, INK)
			p.shape([at.x + 28, at.y + 26, at.x + 33, at.y + 28, at.x + 28, at.y + 30], GOLD.darkened(0.3))
		p.rect(-50, -150 + y * 56, 100, 14, Color(0.72, 0.78, 0.80, 0.75))
	p.place(Vector2(34, -42), 0.24)
	p.rect(-30, -34, 66, 70, LINEN)
	p.words(Language.t("Ihre Anregung:"), 3, -20, 8, INK, 62)
	p.frame(-24, -14, 54, 42, INK, 1.2)
	p.words(Language.t("Bitte einen"), 3, 0, 9, BLUE, 52, false)
	p.words(Language.t("Ausschalter."), 3, 12, 9, BLUE, 52, false)
	p.place()
