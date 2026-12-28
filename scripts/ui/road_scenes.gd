class_name RoadScenes
extends RefCounted

## What stands beside the road when somebody stops: one picture for every encounter.

const RED: Color = Color(0.62, 0.17, 0.12)
const BLUE: Color = Color(0.25, 0.38, 0.52)
const INK_SOFT: Color = Color(0.13, 0.11, 0.10)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const MOURNER: Dictionary = {"kind": "person", "coat": "#1c1b20", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "wear": "scarf", "scarf": "#38343c"}
const IDS: Array[String] = ["grenzstreit", "streikposten", "bestattung", "stau", "hochsitz", "radler", "krankentransport", "telefon", "nabada", "bahn", "leichenschmaus", "probeliegen", "barcelona"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"grenzstreit": _border_dispute(p, node == "auf")
		"streikposten": _picket(p)
		"bestattung": _breakdown(p)
		"stau": _traffic_jam(p)
		"hochsitz": _raised_hide(p)
		"radler": _cyclists(p)
		"krankentransport": _stretcher(p)
		"telefon": _phone_box(p)
		"nabada": _boat_parade(p)
		"bahn": _tram(p, node == "innen")
		"leichenschmaus": _funeral_meal(p, node == "lebt")
		"probeliegen": _undertaker(p)
		"barcelona": _wanderer(p)


static func _border_dispute(p: ScenePainter, open: bool) -> void:
	p.town(-78)
	p.line(-86, -30, 86, -52, Color(0.85, 0.80, 0.62, 0.5), 3.0)
	var pull: float = p.sway(2.2) * (0.6 if open else 3.0)
	var guard: Dictionary = {"kind": "person", "coat": "#4c5f49", "hat": "#3a4a38", "hatkind": "cap", "skin": "#dcae8a", "hair": "#3a2a20"}
	var farmer: Dictionary = {"kind": "person", "coat": "#8a6a3a", "hat": "#6a5030", "hatkind": "brim", "skin": "#d09a78", "hair": "#8a8478", "beard": "full", "wear": "vest"}
	p.person(guard, -58 + pull, -50, 1.75, 0.9, -0.08, {"ready": true})
	p.person(farmer, 60 + pull, -50, 1.75, -0.9, 0.08, {"ready": true})
	p.shadow(pull, -26, 52)
	p.thing("coffin_open" if open else "coffin", pull, -52, 2.2, PI / 2.0 - 0.15, p.sway(2.2) * 0.03)
	if open:
		p.head({"kind": "person", "skin": "#e0b89a", "hair": "#d8d4c8", "beard": "full"}, -28 + pull, -66, 1.7, 0.0, -1.35, {"blink": true})
		p.words("Zzz", -14 + p.sway(1.0) * 2.0, -104, 13, Color.WHITE, 60)
	var second: Dictionary = guard.duplicate()
	second["hair"] = "#a8742e"
	second["beard"] = "moustache"
	var cousin: Dictionary = farmer.duplicate()
	cousin["hat"] = ""
	cousin["coat"] = "#5a6a7a"
	p.person(second, -66 + pull, -6, 2.1, 0.9, -0.12, {"ready": true})
	p.person(cousin, 68 + pull, -6, 2.1, -0.9, 0.12, {"ready": true})


static func _picket(p: ScenePainter) -> void:
	p.town(-70)
	p.shadow(8, -28, 90, 8)
	var y: float = -150.0 + p.sway(1.4) * 1.0
	p.rect(-62, y, 160, 116, Color(0.72, 0.52, 0.16))
	p.rect(-62, y, 160, 8, Color(0.55, 0.38, 0.12))
	p.rect(-62, y + 78, 160, 5, INK_SOFT)
	p.rect(0, y - 16, 78, 18, INK_SOFT)
	p.words(Language.t("FRÜHSCHICHT"), 39, y - 3, 11, Color(1.0, 0.72, 0.2), 76)
	for i: int in 4:
		var x: float = -54.0 + i * 36.0
		p.rect(x, y + 18, 31, 44, Color(0.10, 0.13, 0.14))
		p.bones("sit", {"coat": "#c06a1e", "hat": "#d8a020", "hatkind": "helmet"}, x + 15, y + 98 + 1.2 * p.sway(1.4, i), 1.4, -0.4)
		p.rect(x - 2, y + 62, 38, 54, Color(0.72, 0.52, 0.16))
		p.rect(x - 2, y + 78, 38, 5, INK_SOFT)
		p.line(x + 6, y + 40, x + 26, y + 62, Color(0.08, 0.08, 0.08), 3.0)
		p.frame(x, y + 18, 31, 44, INK_SOFT, 2.0)
	for x: float in [-30.0, 62.0]:
		p.oval(x, -34, 15, 15, Color(0.07, 0.07, 0.07))
		p.oval(x, -34, 6, 6, Color(0.42, 0.40, 0.36))
	var monk: Dictionary = {"kind": "person", "coat": "#5a4028", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "robe": true, "hairdo": "bald"}
	for i: int in 3:
		var one: Dictionary = monk.duplicate()
		one["skin"] = ["#d8a982", "#e2b594", "#b07a58"][i]
		one["beard"] = ["full", "", "goatee"][i]
		p.person(one, -56.0 + i * 50.0, -2 + 2.0 * p.sway(3.0, i * 2.0), 1.75, [0.5, -0.1, -0.6][i])
	p.rect(-34, -122, 2.5, 74, ScenePainter.WOOD)
	p.rect(-62, -142, 58, 24, ScenePainter.PAPER)
	p.words(Language.t("STECKER"), -33, -132, 10, RED, 56)
	p.words(Language.t("RAUS"), -33, -121, 10, RED, 56)


static func _breakdown(p: ScenePainter) -> void:
	p.country(-74)
	p.shape([-86, -4, -86, -52, 86, -74, 86, -44], ScenePainter.ASPHALT)
	p.rect(42, -98, 46, 22, RED.darkened(0.2))
	p.rect(56, -112, 32, 16, RED.darkened(0.35))
	p.oval(54, -76, 8, 8, INK_SOFT)
	for i: int in 3:
		p.oval(48 + i * 4, -120 - i * 10 + 2 * p.sway(1.2, i), 6 + i * 3, 5 + i * 2, Color(0.5, 0.5, 0.5, 0.18))
	p.deck_chair(-18, -14, 2.3, BLUE)
	p.bones("deck", {"coat": "#6a5a44", "trousers": "#3f4348"}, -18, -14, 2.3, 1.15)
	p.rect(-4, -58, 9, 15, INK_SOFT)
	p.rect(-3, -56, 7, 11, Color(0.45, 0.85, 0.75) if fmod(p.time, 2.0) < 1.6 else Color(0.2, 0.4, 0.36))
	p.words("14 %", 0.5, -49, 4, INK_SOFT, 12)
	p.glow(0, -50, 16, Color(0.4, 0.9, 0.8, 0.12))
	p.rect(-66, -92, 3, 88, ScenePainter.WOOD)
	p.rect(-84, -118, 58, 30, ScenePainter.PAPER)
	p.frame(-84, -118, 58, 30, ScenePainter.WOOD)
	p.words(Language.t("Bin gleich|Schild"), -55, -105, 10, INK_SOFT, 56)
	p.words(Language.t("dran."), -55, -93, 10, INK_SOFT, 56)
	p.shape([52, -4, 66, -34, 80, -4], RED)
	p.shape([59, -8, 66, -24, 73, -8], LINEN)


static func _car(p: ScenePainter, x: float, y: float, s: float, color: Color, look: Dictionary) -> void:
	p.shadow(x, y, 36 * s, 5 * s)
	p.shape([x - 24 * s, y - 32 * s, x - 18 * s, y - 56 * s, x + 18 * s, y - 56 * s, x + 24 * s, y - 32 * s], color.darkened(0.25))
	p.shape([x - 20 * s, y - 33 * s, x - 15 * s, y - 52 * s, x + 15 * s, y - 52 * s, x + 20 * s, y - 33 * s], Color(0.10, 0.12, 0.13))
	p.bones("wheel", look, x + 4 * s, y - 7 * s, 1.12 * s, 0.0)
	p.canvas.draw_arc(Vector2(x + 4 * s, y - 26 * s), 8 * s, PI, TAU, 14, INK_SOFT, 2.0 * s)
	p.shape([x - 32 * s, y - 6 * s, x - 31 * s, y - 28 * s, x - 23 * s, y - 34 * s, x + 23 * s, y - 34 * s, x + 31 * s, y - 28 * s, x + 32 * s, y - 6 * s], color)
	p.shape([x - 27 * s, y - 29 * s, x - 20 * s, y - 33 * s, x + 20 * s, y - 33 * s, x + 27 * s, y - 29 * s], color.lightened(0.12))
	p.rect(x - 13 * s, y - 23 * s, 26 * s, 8 * s, INK_SOFT)
	p.rect(x - 8 * s, y - 12 * s, 16 * s, 5 * s, LINEN)
	p.words("UL", x, y - 8 * s, int(4 * s), INK_SOFT, 20)
	for side: float in [-1.0, 1.0]:
		p.oval(x + 23 * s * side, y - 21 * s, 5 * s, 4 * s, Color(0.80, 0.76, 0.58))
		p.rect(x + (24 if side > 0 else -30) * s, y - 7 * s, 6 * s, 7 * s, Color(0.05, 0.05, 0.05))
		p.oval(x + 14 * s * side, y - 9 * s, 4 * s, 2.4 * s, Color(0.42, 0.22, 0.10, 0.8))


static func _traffic_jam(p: ScenePainter) -> void:
	p.country(-112)
	p.shape([-86, 0, -26, -112, 34, -112, 86, 0], ScenePainter.ASPHALT)
	for i: int in 7:
		p.rect(-20.0 + i * 8.0, -119.0 - (i % 2) * 2.0, 6, 5, [RED, BLUE, LINEN, Color(0.5, 0.5, 0.3)][i % 4].darkened(0.3))
	p.rect(-84, -178, 60, 34, Color(0.12, 0.26, 0.48))
	p.frame(-82, -176, 56, 30, LINEN)
	p.words("A 8", -54, -160, 13, LINEN, 56)
	p.words(Language.t("leider"), -54, -149, 8, LINEN, 56)
	p.rect(-56, -144, 3, 40, ScenePainter.STEEL.darkened(0.4))
	_car(p, 26, -84, 0.72, Color(0.34, 0.42, 0.34), {"coat": "#5a4a3a"})
	_car(p, -32, -70, 0.86, RED.darkened(0.1), {"coat": "#8a7a5a", "hair": "#b8a888", "hairdo": "bun"})
	_car(p, 18, -4, 1.7, Color(0.30, 0.42, 0.52), {"coat": "#4a4a52", "shirt": "#d8d0bc", "hat": "#6a5a3a", "hatkind": "cap"})
	for i: int in 3:
		var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
		p.words("♪", 46 + 18 * t + 4 * p.sway(3.0, i), -96 - 60 * t, 14, Color(1.0, 0.85, 0.5, 1.0 - t), 30, false)


static func _raised_hide(p: ScenePainter) -> void:
	p.country(-58)
	for i: int in 6:
		var x: float = -84.0 + i * 33.0
		p.shape([x - 15, -56, x, -150 - (i * 17) % 30, x + 15, -56], Color(0.17, 0.19, 0.12))
	for x: float in [-70.0, -14.0]:
		p.line(x, 0, x + (8.0 if x < -40 else -8.0), -104, ScenePainter.WOOD.darkened(0.2), 5.0)
	for i: int in 7:
		p.line(-66 + i, -12 - i * 13, -20 - i, -12 - i * 13, ScenePainter.WOOD.darkened(0.1), 3.0)
	p.bones("aim", {"coat": "#4a5a38", "trousers": "#4a4030", "hat": "#3c4a2c", "hatkind": "brim"}, -44, -92, 1.75, 0.95)
	# The gun lies along the line between the two of them.
	p.line(-38, -138, 18, -116, INK_SOFT, 3.0)
	p.line(-42, -138, -26, -131, ScenePainter.WOOD, 5.0)
	p.rect(-78, -106, 72, 22, ScenePainter.WOOD)
	for i: int in 5:
		p.line(-64 + i * 14, -106, -64 + i * 14, -84, ScenePainter.WOOD.darkened(0.4), 1.2)
	p.shape([-84, -168, -42, -186, 0, -168, 0, -162, -84, -162], ScenePainter.WOOD.darkened(0.3))
	p.line(-76, -164, -76, -104, ScenePainter.WOOD.darkened(0.3), 3.0)
	p.shadow(44, -8, 34)
	p.thing("deer", 46, -8, 1.8, -0.95)
	p.line(-12, -74, 30, -48, INK_SOFT, 3.0)
	p.line(24, -52, 42, -40, ScenePainter.WOOD, 5.0)
	p.oval(48, -4, 44, 6, Color(0.24, 0.26, 0.12))


static func _bike(p: ScenePainter, x: float, y: float, s: float, color: Color, look: Dictionary, salt: float) -> void:
	y += p.sway(9.0, salt) * 0.8
	for wheel: float in [-17.0, 17.0]:
		var at: Vector2 = Vector2(x + wheel * s, y - 11 * s)
		p.ring(at.x, at.y, 10.5 * s, INK_SOFT, 2.2 * s)
		for i: int in 4:
			var way: Vector2 = Vector2.from_angle(p.time * 5.0 + i * PI / 4.0) * 10.0 * s
			p.line(at.x - way.x, at.y - way.y, at.x + way.x, at.y + way.y, Color(0.6, 0.6, 0.6, 0.5), 0.6)
	p.path([x - 17 * s, y - 11 * s, x - 7 * s, y - 25 * s, x + 11 * s, y - 27 * s, x + 1 * s, y - 10 * s, x - 7 * s, y - 25 * s], color, 2.6 * s)
	p.path([x + 1 * s, y - 10 * s, x - 17 * s, y - 11 * s], color, 2.2 * s)
	p.path([x + 17 * s, y - 11 * s, x + 11 * s, y - 34 * s, x + 16 * s, y - 36 * s], color, 2.4 * s)
	p.line(x - 5 * s, y - 14 * s, x - 1 * s, y - 24 * s, INK_SOFT, 5.0 * s)
	p.bones("ride", look, x - 4 * s, y - 6 * s, 1.15 * s, 1.35)
	p.line(x - 12 * s, y - 32 * s, x - 2 * s, y - 48 * s, INK_SOFT, 1.8 * s)
	p.line(x - 12 * s, y - 43 * s, x + 2 * s, y - 40 * s, INK_SOFT, 1.8 * s)


static func _cyclists(p: ScenePainter) -> void:
	p.country(-92)
	p.rect(-86, -72, 172, 74, Color(0.38, 0.34, 0.26))
	for i: int in 5:
		p.rect(86.0 - fmod(p.time * 70.0 + i * 44.0, 220.0), -8, 26, 3, Color(0.62, 0.56, 0.42))
	_bike(p, 30, -58, 1.25, Color(0.30, 0.55, 0.50), {"coat": "#c23a6a", "trousers": "#22242a", "hat": "#e0dcd0", "hatkind": "helmet", "hair": "#a8742e"}, 0.0)
	p.shadow(-14, -12, 60)
	_bike(p, -16, -14, 1.9, Color(0.72, 0.60, 0.16), {"coat": "#2f8a9a", "trousers": "#22242a", "hat": "#c8d038", "hatkind": "helmet", "glasses": true}, 1.6)
	if fmod(p.time, 2.4) < 0.7:
		p.words(Language.t("KLING!"), 52, -118 - 6 * fmod(p.time, 2.4), 13, Color(1, 0.9, 0.5), 70)


static func _stretcher(p: ScenePainter) -> void:
	p.town(-72)
	p.somebody("aussendienst", -46, -40, 2.0, 0.35, 0.0, {"breath": p.sway(1.5) * 0.0})
	p.somebody("aussendienst", 48, -40, 2.0, -0.35)
	p.shadow(0, -10, 78, 7)
	p.rect(-76, -48, 152, 5, ScenePainter.STEEL)
	p.shape([-66, -50, 66, -50, 60, -60, -60, -60], LINEN)
	p.oval(-52, -62, 12, 6, Color(0.95, 0.93, 0.88))
	p.oval(20, -55, 14, 4, Color(0.42, 0.10, 0.08, 0.7))
	p.oval(34, -53, 6, 3, Color(0.42, 0.10, 0.08, 0.6))
	for x: float in [-30.0, 26.0]:
		p.rect(x, -61, 7, 15, INK_SOFT)
	for side: float in [-1.0, 1.0]:
		p.line(56 * side, -44, 40 * side, -14, ScenePainter.STEEL.darkened(0.2), 3.0)
		p.oval(40 * side, -11, 6, 6, INK_SOFT)
	p.rect(-46, -40, 92, 22, ScenePainter.PAPER)
	p.frame(-46, -40, 92, 22, RED)
	p.words(Language.t("Krankentransport"), 0, -25, 11, RED, 90)


static func _phone_box(p: ScenePainter) -> void:
	p.town(-64)
	var ring: bool = fmod(p.time, 3.0) < 1.6
	var x: float = p.sway(60.0) * 0.8 if ring else 0.0
	p.shadow(0, -8, 52, 8)
	var yellow: Color = Color(0.80, 0.62, 0.10)
	p.rect(-42 + x, -180, 84, 172, yellow.darkened(0.55))
	p.rect(-34 + x, -156, 68, 142, Color(0.13, 0.16, 0.16))
	p.glow(0, -150, 34, Color(1.0, 0.9, 0.6, 0.20))
	p.rect(10 + x, -112, 24, 40, Color(0.32, 0.34, 0.35))
	p.oval(22 + x, -88, 7, 7, Color(0.55, 0.56, 0.54))
	p.bones("phone", {"coat": "#5a4a5a", "trousers": "#38343a", "shoes": "#2a2018", "hat": "#4a3a2a", "hatkind": "brim"}, -8 + x, -16, 2.45, 0.15)
	p.thing("receiver", 12 + x, -106, 1.25, 0.5, 0.15, Color(0.12, 0.12, 0.13))
	p.path([14 + x, -106, 20 + x, -78, 28 + x, -84, 30 + x, -96], INK_SOFT, 1.6)
	p.shape([-34 + x, -156, -14 + x, -156, -34 + x, -100], Color(1, 1, 1, 0.07))
	p.shape([4 + x, -14, 34 + x, -60, 34 + x, -30, 22 + x, -14], Color(1, 1, 1, 0.05))
	for i: int in 3:
		p.line(-34 + x, -118 + i * 36, 34 + x, -118 + i * 36, Color(yellow.darkened(0.3), 0.35), 1.2)
	p.rect(-42 + x, -186, 84, 28, yellow)
	p.words(Language.t("TELEFON"), x, -167, 14, INK_SOFT, 80)
	p.rect(-42 + x, -158, 8, 150, yellow)
	p.rect(34 + x, -158, 8, 150, yellow)
	p.rect(-42 + x, -14, 84, 8, yellow.darkened(0.2))
	if ring:
		for side: float in [-1.0, 1.0]:
			for i: int in 3:
				p.line((50 + i * 4) * side, -150 + i * 16, (62 + i * 6) * side, -156 + i * 18, Color(1.0, 0.88, 0.5), 2.4)


static func _boat(p: ScenePainter, x: float, y: float, s: float, color: Color) -> void:
	p.oval(x, y - 9 * s, 38 * s, 11 * s, color)
	p.oval(x, y - 12 * s, 38 * s, 9 * s, color.lightened(0.15))
	p.path([x - 36 * s, y - 9 * s, x, y - 2 * s, x + 36 * s, y - 9 * s], LINEN, 1.4 * s)


static func _boat_parade(p: ScenePainter) -> void:
	p.town(-104)
	for i: int in 6:
		p.line(-84, -88 + i * 17, 84, -88 + i * 17, Color(0, 0, 0, 0.12), 1.0)
	var row: float = p.sway(3.0)
	_boat(p, 48, -84, 0.72, Color(0.75, 0.58, 0.14))
	p.cut = 10.0
	p.bones("sit", {"coat": "#7a6a4a", "hat": "#d8d0bc", "hatkind": "cone"}, 40, -78, 0.95, -0.5, 0.18)
	p.bones("sit", {"coat": "#4a5a6a"}, 60, -78, 0.95, -0.5, -0.12)
	_boat(p, 48, -80, 0.6, Color(0.75, 0.58, 0.14))
	p.line(30, -100, 70, -92, INK_SOFT, 2.0)
	p.cut = 22.0
	p.oval(-42, -70, 30, 8, Color(0.25, 0.42, 0.34))
	p.person({"kind": "person", "coat": "#c8c0a8", "hat": "#d8a020", "hatkind": "helmet", "skin": "#c88a6a", "beard": "full", "hair": "#8a5a2a"}, -52, -44, 1.15, -0.4, row * 0.05, {"ready": true})
	p.person({"kind": "person", "coat": "#6a4a7a", "hat": "", "skin": "#e2b594", "hair": "#b88a3a", "hairdo": "long"}, -30, -44, 1.15, -0.4, row * 0.05, {"ready": true})
	_boat(p, -42, -62, 0.95, Color(0.25, 0.42, 0.34))
	p.person({"kind": "person", "coat": "#2f7a8a", "hat": "#e8e4d8", "hatkind": "cone", "skin": "#d8a982", "hair": "#4a3826", "beard": "moustache", "wear": "vest"}, 0, 26, 2.1, -0.2, row * 0.07, {"ready": true, "mouth": 0.9})
	p.person({"kind": "person", "coat": "#a8402c", "hat": "#d8c070", "hatkind": "brim", "skin": "#e2b594", "hair": "#7a5230"}, 40, 28, 2.0, -0.3, row * 0.07, {"ready": true})
	p.cut = -14.0
	_boat(p, 16, -6, 1.7, RED.lightened(0.05))
	p.place(Vector2(-22, -50), 0.5 + row * 0.35)
	p.rect(-1.6, -36, 3.2, 78, ScenePainter.WOOD.lightened(0.15))
	p.oval(0, 46, 6, 12, Color(0.80, 0.62, 0.20))
	p.place()
	if fmod(p.time, 3.0) < 1.6:
		p.words("NABADA!", -14, -128, 18, Color(1, 0.9, 0.55), 130)


static func _tram(p: ScenePainter, inside: bool) -> void:
	if inside:
		p.room(Color(0.46, 0.44, 0.36), -40, Color(0.24, 0.22, 0.20))
		for i: int in 3:
			p.rect(-80 + i * 56, -160, 48, 66, Color(0.62, 0.46, 0.28))
			p.frame(-80 + i * 56, -160, 48, 66, INK_SOFT, 3.0)
		p.rect(-86, -172, 172, 4, ScenePainter.STEEL)
		for i: int in 6:
			var look: Dictionary = {"coat": ["#5a4a3a", "#3a4a5a", "#6a3a3a", "#4a5a3a", "#7a6a4a", "#443a50"][i], "trousers": "#2f2d30"}
			if i % 2 == 0:
				look["hat"] = "#4a3a2a"
				look["hatkind"] = ["cap", "beanie", "brim"][i / 2]
			p.bones("stand" if i % 3 != 1 else "lean", look, -70.0 + i * 28.0, -30 + (i % 2) * 14, 2.3 + (i % 2) * 0.25, 0.7 - i * 0.28, 0.06 * p.sway(1.1, i))
		p.shape([-34, 2, -30, -26, 26, -26, 30, 2], Color(0.34, 0.20, 0.11))
		p.path([-10, -26, -8, -36, 8, -36, 10, -26], Color(0.20, 0.12, 0.06), 3.0)
		p.thing("hand", 2, -29, 1.1, 0.2, 0.05, ScenePainter.BONE)
		return
	p.town(-60)
	p.line(-86, -176, 86, -186, INK_SOFT, 1.2)
	p.line(-86, -12, 86, -12, ScenePainter.STEEL, 2.0)
	p.path([8, -168, 26, -176, 8, -183], INK_SOFT, 2.0)
	p.shape([-70, -20, -72, -120, -62, -166, 90, -166, 90, -20], Color(0.78, 0.74, 0.64))
	p.rect(-72, -74, 162, 20, RED)
	p.rect(-60, -164, 60, 15, INK_SOFT)
	p.words(Language.t("1 Friedhof"), -30, -153, 10, Color(1.0, 0.72, 0.20), 58)
	p.rect(-64, -144, 62, 66, Color(0.10, 0.12, 0.13))
	p.bones("wheel", {"coat": "#2f4660", "hat": "#22344a", "hatkind": "cap"}, -34, -48, 2.35, -0.25)
	p.shape([-72, -78, 0, -78, 0, -54, -72, -54], RED)
	p.shape([-70, -54, 0, -54, 0, -20, -70, -20], Color(0.78, 0.74, 0.64))
	p.rect(8, -146, 58, 128, Color(0.12, 0.11, 0.10))
	for i: int in 5:
		p.bones("stand" if i % 2 == 0 else "lean", {"coat": ["#5a4a3a", "#3a4a5a", "#7a3a3a", "#5a6a3a", "#6a5a7a"][i], "hat": "#4a3a2a" if i == 2 else "", "hatkind": "cap"}, 18.0 + (i % 3) * 17.0, -22 - (i / 3) * 14, 1.8, 0.4 - (i % 3) * 0.4, 0.03 * p.sway(1.0, i))
	p.rect(66, -146, 5, 128, Color(0.55, 0.52, 0.45))
	p.rect(4, -146, 5, 128, Color(0.55, 0.52, 0.45))
	p.glow(-58, -36, 12, Color(1.0, 0.9, 0.6, 0.5))
	p.oval(-58, -36, 5, 5, LINEN)
	p.oval(-18, -36, 5, 5, LINEN)


static func _funeral_meal(p: ScenePainter, alive: bool) -> void:
	p.town(-96)
	# The long table runs away from the viewer, the guest of honour sits at its far end.
	var napkin_look: Dictionary = {"kind": "person", "coat": "#2b2c34", "hat": "", "skin": "#c8c2a4", "hair": "#c8c4b8", "hairdo": "bald", "wear": "tie", "scarf": "#e8e4d8"}
	p.rect(-17, -152, 34, 60, ScenePainter.WOOD.darkened(0.3))
	p.person(napkin_look, 0, -68, 1.55, 0.0, 0.05, {} if alive and fmod(p.time, 4.0) < 2.6 else {"blink": true})
	p.shape([-9, -121, 9, -121, 5, -100, -5, -100], Color(0.95, 0.93, 0.88))
	p.cut = 18.0
	for i: int in 3:
		var y: float = -58.0 + i * 24.0
		var s: float = 1.15 + i * 0.28
		var x: float = 40.0 + i * 13.0
		for side: float in [-1.0, 1.0]:
			var look: Dictionary = MOURNER.duplicate()
			look["skin"] = ["#d8a982", "#e2b594", "#b07a58"][(i + int(side > 0)) % 3]
			look["hair"] = ["#8a8478", "#4a3826", "#b88a3a"][(i * 2 + int(side > 0)) % 3]
			look["hairdo"] = ["bun", "", "bald", "long", "", "bob"][i * 2 + int(side > 0)]
			if side < 0.0 and i == 1:
				look["hat"] = "#141318"
				look["hatkind"] = "top"
			p.person(look, x * side, y + 26 + p.sway(3.4, i * 2.0 + side) * 1.0, s, -0.75 * side, 0.0, {"mouth": maxf(0.0, p.sway(5.0, i + side)) * 0.8})
	p.cut = -14.0
	p.shape([-26, -92, 26, -92, 54, 2, -54, 2], LINEN)
	p.shape([-26, -92, 26, -92, 27, -88, -27, -88], Color(1, 1, 1))
	for i: int in 6:
		var y: float = -78.0 + i * 13.0
		var s: float = 0.7 + i * 0.13
		for side: float in [-1.0, 1.0]:
			var x: float = (15.0 + i * 4.3) * side
			p.oval(x, y, 8 * s, 3.4 * s, Color(0.70, 0.72, 0.72))
			p.shape([x - 5 * s, y - 1, x + 5 * s, y - 1, x + 4 * s, y - 5 * s, x - 4 * s, y - 5 * s], Color(0.74, 0.54, 0.26))
	p.shape([-13, -26, 13, -26, 11, -36, -11, -36], Color(0.78, 0.58, 0.28))
	p.rect(-1.5, -70, 3, 20, Color(0.92, 0.90, 0.82))
	p.glow(0, -74, 9, Color(1.0, 0.75, 0.3, 0.5))


static func _undertaker(p: ScenePainter) -> void:
	p.town(-78)
	for i: int in 3:
		var x: float = 14.0 + i * 24.0
		p.thing(["coffin", "coffin_open", "coffin"][i], x, -46 + i * 17, 1.95, -0.6, 0.0, [ScenePainter.WOOD, Color(0.30, 0.18, 0.12), Color(0.62, 0.58, 0.50)][i])
	p.rect(8, -128, 70, 32, ScenePainter.PAPER)
	p.frame(8, -128, 70, 32, INK_SOFT)
	p.words(Language.t("PROBELIEGEN"), 43, -114, 10, INK_SOFT, 68)
	p.words(Language.t("kostenlos"), 43, -102, 9, RED, 68)
	p.line(43, -96, 43, -58, ScenePainter.WOOD, 3.0)
	p.shadow(-40, -6, 28)
	p.person({"kind": "person", "coat": "#1c1b20", "hat": "#141318", "hatkind": "top", "skin": "#dcc0a4", "hair": "#2a2420", "beard": "moustache", "wear": "tie", "scarf": "#6a1c1c"}, -42, -6, 2.7, 0.35, 0.04 * p.sway(1.2), {"mouth": maxf(0.0, p.sway(7.0)) if p.talking else 0.0, "ready": true})


static func _wanderer(p: ScenePainter) -> void:
	p.town(-62)
	p.person({"kind": "person", "coat": "#c8a050", "hat": "#d8c070", "hatkind": "brim", "skin": "#d0583c", "hair": "#2a1c14", "beard": "full", "wear": "rags", "trousers": "#7a6a4a"}, -14, 26, 3.4, -0.25, 0.02 * p.sway(1.3), {"ready": true, "mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
	var points: Array = []
	for i: int in 9:
		points.append_array([14.0 + i * 8.0, -58.0 - i * 9.0 + (7.0 if i % 2 == 0 else -7.0)])
	p.path(points, Color(0.86, 0.72, 0.22), 5.0)
	for i: int in 9:
		p.oval(points[i * 2], points[i * 2 + 1], 2.4, 2.4, ScenePainter.STEEL)
