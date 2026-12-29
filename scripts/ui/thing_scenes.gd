class_name ThingScenes
extends RefCounted

## What somebody sees who bends over a bed, a lever or a cooling van: pictures for things with a dialog.
## "node" is the part of the conversation, because some things change on the way.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = Color(0.12, 0.10, 0.10)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const RED: Color = Color(0.70, 0.16, 0.12)
const ICE: Color = Color(0.72, 0.87, 0.95)
const TEAL: Color = Color(0.18, 0.66, 0.66)
const IDS: Array[String] = ["kuehlwagen", "kuehlkammer", "garys_platz", "hauptschalter", "kantine", "feuerleiter", "gastbett", "funk", "dackelwrack", "boot", "grenze", "bett_halm", "betten", "steckdose", "altar", "turm", "laub", "automat", "anzeige", "registratur", "stempel", "pult", "aufzug", "mast", "bank", "pumpe", "bett", "lager", "tor", "versand", "krypta"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"kuehlwagen": _van(p, node)
		"kuehlkammer": _cold_room(p, node)
		"garys_platz": _desk(p, node)
		"hauptschalter": _main_switch(p, node in ["gezogen", "aus"])
		"kantine": _canteen(p)
		"feuerleiter": _fire_escape(p)
		"gastbett": _guest_bed(p)
		"funk": _radio(p)
		"dackelwrack": _dachshund(p, node == "wach")
		"boot": _river(p, node)
		"grenze": _border(p, node == "offen")
		"bett_halm": _halm(p, node)
		"betten": _sleepers(p, node)
		"steckdose": _socket(p, node in ["gezogen", "aus"])
		"altar": _altar(p, node == "leer")
		"turm": _tower(p, node)
		"laub": _leaves(p, node == "kehren")
		"automat": _ticket_machine(p)
		"anzeige": _display(p, node)
		"registratur": _drawers(p)
		"stempel": _stamps(p)
		"pult": _console(p, node != "start")
		"aufzug": _lift(p, node)
		"mast": _flagpole(p, node in ["ab", "weg", "kanal"])
		"bank": _bench(p, node == "danach")
		"pumpe": _pump(p, node == "laeuft")
		"bett": _dent(p)
		"lager": _stores(p)
		"tor": _gate(p, node == "offen")
		"versand": _shipping(p, node)
		"krypta": _slab(p, node)


# --- Gary ---------------------------------------------------------------------

static func _van(p: ScenePainter, node: String) -> void:
	if node in ["fenster", "kaffee"]:
		_peephole(p, node == "kaffee")
		return
	var open: bool = node == "leer"
	p.town(-58)
	p.shadow(4, -6, 90, 9)
	var hum: float = 0.0 if open else p.sway(40.0) * 0.4
	p.place(Vector2(0, hum))
	if not open:
		# Somebody is in there, quite patient, behind the frost.
		p.rect(-40, -134, 46, 40, Color(0.30, 0.44, 0.52))
	p.stage("kuehlwagen|%s" % open, _van_body.bind(open))
	p.words("Data-AL", 48, -142, 17, TEAL.darkened(0.3), 74)
	if open:
		p.thing("crate", -17, -28, 1.7, -0.3, 0.0, Color(0.55, 0.36, 0.18))
		p.stage("abdruck", func(s: StageModel) -> void:
			s.ball(-17, -56, 6, Vector3(13, 2.4, 9), Color(0.85, 0.94, 1.0), Finish.GLASS)
			for i: int in 5:
				s.ball(-40 + i * 13, -16 + i % 2 * 3, 14, Vector3(12 - i % 3 * 3, 1.6, 7), Color(0.55, 0.70, 0.78), Finish.GLASS))
		for i: int in 4:
			var fall: float = fmod(p.time * 60.0 + i * 41.0, 124.0)
			p.oval(-42 + i * 17, -144 + fall, 1.2, 2.6, ICE)
	else:
		p.head(Content.unit("gary")["look"], -17, -106, 1.55, 0.1, 0.0, {"blink": true})
		p.rect(-37, -131, 40, 34, Color(0.70, 0.88, 0.97, 0.30))
		for i: int in 9:
			p.glow(-34 + (i * 19) % 36, -128 + (i * 29) % 30, 9 + i % 4 * 2, Color(0.92, 0.97, 1.0, 0.45))
		p.stage("fensterrahmen", func(s: StageModel) -> void:
			s.box(-41, -135, 48, 42, 8, 5, Color(0.38, 0.41, 0.43), Finish.LEATHER, 3.0)
			s.carve(0.5)
			s.box(-36.4, -130.4, 38.8, 32.8, 14, 20, Color(0.30, 0.32, 0.34), Finish.LEATHER, 3.0)
			s.fresh()
			for i: int in 7:
				s.ball(-35 + i * 6, -97.4 - i % 2, 8, Vector3(4.4, 2.6, 2), Color(0.94, 0.97, 1.0), Finish.CLOTH))
	p.words("-18 °C" if not open else "+18 °C", 53, -103, 13, ICE if not open else Color(1.0, 0.6, 0.3), 56)
	p.words(Language.t("Inhalt: 1 Gary") if not open else Language.t("Inhalt: 0 Gary"), 53, -91, 8, ICE if not open else Color(1.0, 0.6, 0.3), 56)
	p.place()
	if not open:
		p.mist(-8, Color(0.80, 0.92, 1.0, 0.10))
		p.snow(14)


## Through a hole scratched into the ice: a polite man on a crate of drinks.
static func _peephole(p: ScenePainter, coffee: bool) -> void:
	p.fade(-200, 0, Color(0.10, 0.18, 0.24), Color(0.20, 0.32, 0.40))
	p.stage("eiskammer", func(s: StageModel) -> void:
		for i: int in 6:
			s.box(-90 + i * 30, -204, 29, 176, -30, 6, Color(0.42, 0.58, 0.66), Finish.METAL, 2.0)
		s.slab(0, -12, -14, Vector3(92, 18, 2), Color(0.38, 0.52, 0.60), Finish.METAL, 0.4, Vector3(-0.35, 0, 0))
		for i: int in 3:
			s.box(-88, -170 + i * 44, 176, 4, -22, 12, STEEL, Finish.METAL, 1.4)
			for k: int in 4:
				var x: float = -78.0 + k * 44.0 + i % 2 * 8.0
				if k % 3 != 1 or i == 0:
					s.box(x, -186 + i * 44, 20, 16, -20, 10, [Color(0.62, 0.52, 0.40), Color(0.46, 0.58, 0.62), Color(0.60, 0.36, 0.34)][(i + k) % 3], Finish.CLOTH, 1.6)
					s.ball(x + 10, -186 + i * 44, -14, Vector3(11, 2.4, 6), Color(0.94, 0.98, 1.0), Finish.CLOTH)
		for i: int in 13:
			s.rod(-84 + i * 14, -203, -84 + i * 14, -190 + (i * 7) % 12, -18, 2.8, ICE, Finish.GLASS, 0.3))
	p.shadow(0, -4, 52, 8)
	p.thing("crate", 0, -4, 3.9, -0.2, 0.0, Color(0.42, 0.34, 0.26))
	var shiver: float = p.sway(34.0) * 0.4
	var frozen: Dictionary = (Content.unit("gary")["look"] as Dictionary).duplicate()
	frozen.merge({"skin": "#b8c4cc", "coat": "#6c8290", "hat": "#4a6078"}, true)
	var pose: Dictionary = {"sit": true}
	if coffee and fmod(p.time, 3.0) < 0.9:
		pose["mouth"] = 0.5
	if fmod(p.time, 7.0) > 0.2:
		pose["blink"] = true
	p.person(frozen, shiver, 4, 3.75, -0.25, 0.0, pose)
	# Snow lies wherever a patient man offers a place for it.
	p.piece("schnee", func(s: StageModel) -> void:
		s.ball(-2, -146, 6, Vector3(13, 3.6, 9), Color(0.95, 0.98, 1.0), Finish.CLOTH)
		for side: float in [-1.0, 1.0]:
			s.ball(-1 + 17 * side, -104, 4, Vector3(8, 3.2, 7), Color(0.93, 0.97, 1.0), Finish.CLOTH)
		for i: int in 5:
			s.rod(-7 + i * 2.6, -115, -7 + i * 2.6, -107 - (i * 7) % 5, 14, 1.0, ICE, Finish.GLASS, 0.2), shiver, 0, Vector3(30, 156, 0))
	var breath: float = fmod(p.time * 0.35, 1.0)
	p.glow(18 + breath * 26, -106 - breath * 12, 10 + breath * 22, Color(0.9, 0.97, 1.0, 0.5 * (1.0 - breath)))
	if coffee:
		p.piece("becher", _mug.bind(RED), 38, -62, Vector3(22, 32, 6))
		for i: int in 3:
			p.glow(33 + i * 5 + 3 * p.sway(2.0, i), -98 - i * 10, 10, Color(1, 1, 1, 0.35))
	# The frost around the hole.
	for ring: int in 3:
		var inner: PackedVector2Array = PackedVector2Array()
		var outer: PackedVector2Array = PackedVector2Array()
		for i: int in 37:
			var turn: float = TAU * i / 36.0
			var rough: float = Painter.noise(Vector2i(i % 36, ring + 11)) * 9.0
			inner.append(Vector2(0, -98) + Vector2.from_angle(turn) * Vector2(66 + ring * 6 + rough, 82 + ring * 7 + rough))
			outer.append(Vector2(0, -98) + Vector2.from_angle(turn) * 190.0)
		for i: int in 36:
			p.worn([inner[i].x, inner[i].y, inner[i + 1].x, inner[i + 1].y, outer[i + 1].x, outer[i + 1].y, outer[i].x, outer[i].y], Color(0.84, 0.94, 1.0, [0.45, 0.55, 0.8][ring]))
	for i: int in 24: # Flowers of ice around the edge.
		var way: Vector2 = Vector2.from_angle(TAU * i / 24.0)
		var root: Vector2 = Vector2(0, -98) + way * Vector2(86, 104)
		for k: int in 3:
			var tip: Vector2 = root - way.rotated((k - 1) * 0.5) * (12.0 + 8.0 * Painter.noise(Vector2i(i, k)))
			p.line(root.x, root.y, tip.x, tip.y, Color(1, 1, 1, 0.45), 0.9)
	p.snow(12)


static func _mug(s: StageModel, color: Color) -> void:
	s.drum(0, -24, 0, 10, 24, color, Finish.GLASS, 2.0)
	s.drum(0, -24.4, 0, 8.4, 1.6, Color(0.20, 0.11, 0.05), Finish.GLASS, 0.4)
	s.hoop(11, -12, 0, 6, 1.7, color, Finish.GLASS)


static func _cold_room(p: ScenePainter, node: String) -> void:
	var empty: bool = node == "leer"
	p.room(Color(0.56, 0.60, 0.61), -34, Color(0.34, 0.36, 0.38), Finish.TILES, Finish.TILES)
	if not empty:
		p.rect(-42, -166, 40, 40, Color(0.28, 0.44, 0.52))
	p.stage("kuehlkammer|%s" % empty, func(s: StageModel) -> void:
		var door: Color = Color(0.78, 0.82, 0.83)
		s.box(-64, -188, 108, 162, 0, 12, Color(0.40, 0.44, 0.46), Finish.METAL, 3.0)
		if empty:
			s.carve(0.6)
			s.box(-54, -178, 88, 150, 4, 24, Color(0.20, 0.30, 0.36), Finish.METAL, 1.0)
			s.fresh()
			s.box(-54, -178, 88, 150, -12, 3, Color(0.20, 0.32, 0.38), Finish.METAL, 1.0)
			for i: int in 3:
				s.box(-50, -146 + i * 38, 80, 3, -2, 10, STEEL, Finish.METAL, 1.0)
			s.slab(52, -102, 18, Vector3(20, 78, 4), door, Finish.SHELL, 3.0, Vector3(0, -0.5, 0))
		else:
			s.box(-56, -180, 92, 152, 8, 8, door, Finish.SHELL, 5.0)
			s.carve(0.5)
			s.box(-40, -164, 34, 34, 14, 30, Color(0.36, 0.46, 0.52), Finish.METAL, 4.0)
			s.fresh()
			s.box(18, -116, 9, 40, 14, 8, Color(0.30, 0.32, 0.34), Finish.METAL, 3.0)
			s.rod(22, -108, 6, -96, 16, 2.6, STEEL.lightened(0.1))
			for y: float in [-168.0, -52.0]:
				s.box(-66, y, 18, 9, 11, 6, STEEL, Finish.METAL, 2.0)
			for i: int in 4:
				s.ball(-50 + i % 2 * 80, -172 + i / 2 * 136, 8.6, Vector3(2, 2, 1.4), STEEL, Finish.METAL)
			s.hoop(62, -160, -8, 11, 2.0, FigureModel.BRASS)
			s.plate(62, -160, -9, 10, 1, LINEN, Finish.SHELL)
			for i: int in 7:
				var way: Vector2 = Vector2.from_angle(PI * 0.8 + i * PI * 0.233)
				s.rod(62 + way.x * 6.6, -160 + way.y * 6.6, 62 + way.x * 8.8, -160 + way.y * 8.8, -7.6, 0.4, INK)
			s.rod(62, -160, 57, -154, -7.4, 0.8, RED, Finish.SHELL, 0.4)
			s.rod(62, -148, 62, -20, -12, 2.4, FigureModel.BRASS.darkened(0.3))
		for i: int in 13:
			s.rod(-60 + i * 8, -186, -60 + i * 8, -176 + (i * 5) % 9, 5, 2.2, ICE, Finish.GLASS, 0.3))
	if empty:
		p.thing("crate", -8, -32, 1.6, -0.3, 0.0, Color(0.42, 0.34, 0.26))
	else:
		p.head(Content.unit("garys_frau")["look"], -23, -138, 1.35, 0.15, 0.0, {"blink": fmod(p.time, 5.0) < 4.2})
		p.rect(-39, -163, 32, 32, Color(0.72, 0.89, 0.98, 0.28))
		for i: int in 6:
			p.glow(-37 + (i * 17) % 28, -161 + (i * 11) % 28, 9, Color(0.95, 0.99, 1.0, 0.4))
		p.stage("sichtfenster", func(s: StageModel) -> void:
			s.box(-43, -167, 40, 40, 11, 5, Color(0.36, 0.40, 0.42), Finish.LEATHER, 3.0)
			s.carve(0.5)
			s.box(-38.6, -162.6, 31.2, 31.2, 16, 20, Color(0.3, 0.32, 0.34), Finish.LEATHER, 3.0))
		p.words("-18", 62, -140, 8, INK, 26)
	p.place(Vector2(70, 6) if empty else Vector2.ZERO)
	p.sheet(-16, -92, 52, 60, 0.0, Color(0.96, 0.95, 0.90))
	p.worn([-23, -126, -9, -125, -10, -118, -22, -119], Color(0.80, 0.74, 0.45, 0.8))
	p.words(Language.t("Bitte nicht"), -16, -110, 8, TEAL.darkened(0.45), 50, false)
	p.words(Language.t("öffnen."), -16, -100, 8, TEAL.darkened(0.45), 50, false)
	p.words("W.", 0, -90, 9, TEAL.darkened(0.3), 20, false)
	for i: int in 8 if empty else 7:
		var x: float = -36.0 + i * 5.0 + (4.0 if i > 4 else 0.0)
		if i == 4:
			p.line(-38, -70, -18, -80, INK, 1.4)
		else:
			p.line(x, -82, x, -68, INK if i < 7 else RED, 1.4)
	p.place()
	p.mist(-26, Color(0.85, 0.95, 1.0, 0.13))


static func _desk(p: ScenePainter, node: String) -> void:
	p.room(Color(0.44, 0.52, 0.52), -70, Color(0.30, 0.30, 0.30))
	p.fade(-178, -118, Color(0.40, 0.32, 0.26), Color(0.82, 0.60, 0.34))
	p.stage("garys_buero", func(s: StageModel) -> void:
		s.box(-92, -206, 184, 134, -10, 4, Color(0.44, 0.52, 0.52), Finish.PLASTER, 0.4)
		s.carve(0.4)
		s.box(-76, -176, 62, 56, 0, 20, Color(0.7, 0.7, 0.66), Finish.PLASTER, 0.4)
		s.fresh()
		for x: float in [-78.0, -47.0, -16.0]:
			s.box(x, -178, 4, 60, -7, 6, Color(0.82, 0.84, 0.82), Finish.SHELL, 1.2)
		s.box(-78, -178, 66, 4, -6, 6, Color(0.82, 0.84, 0.82), Finish.SHELL, 1.2)
		s.box(-82, -120, 74, 5, -2, 12, Color(0.78, 0.80, 0.78), Finish.SHELL, 1.4)
		s.box(-74, -170, 58, 3, -9, 3, Color(0.62, 0.64, 0.60), Finish.CLOTH, 1.0)
		s.box(-70, -132, 12, 12, -4, 7, Color(0.62, 0.30, 0.18), Finish.LEATHER, 2.0)
		for i: int in 5:
			s.rod(-64, -131, -72 + i * 4, -146 - i % 2 * 4, -7, 0.9, Color(0.40, 0.42, 0.22), Finish.GRASS, 0.3)
		s.box(8, -130, 66, 4, -4, 12, WOOD.lightened(0.1), Finish.WOOD, 1.0)
		for i: int in 8:
			s.box(12 + i * 6, -146 - i % 3 * 2, 5, 16 + i % 3 * 2, -2, 9, [RED, TEAL, Color(0.75, 0.62, 0.30), Color(0.30, 0.36, 0.50)][i % 4].darkened(0.15), Finish.CLOTH, 0.8)
		s.ball(66, -136, 0, Vector3(5, 5.6, 5), Color(0.92, 0.90, 0.84), Finish.GLASS))
	p.words("Data-AL", 36, -156, 17, TEAL.lightened(0.1), 80)
	var who: String = {"leer": "", "witwe": "garys_frau", "witwe_fix": "garys_frau"}.get(node, "gary")
	p.thing("chair", 0, -42, 2.6, 0.2, 0.0, Color(0.20, 0.24, 0.28))
	if who != "":
		p.somebody(who, -8, -28 if who == "gary" else -14, 2.7, 0.0, 0.0, {"mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
	p.stage("garys_tisch|%s" % (who == ""), func(s: StageModel) -> void:
		s.box(-94, -50, 188, 54, 8, 20, Color(0.50, 0.37, 0.24), Finish.WOOD, 1.0)
		s.slab(0, -56, 6, Vector3(94, 13, 2), Color(0.66, 0.50, 0.33), Finish.WOOD, 1.0, Vector3(-0.75, 0, 0))
		s.box(-94, -50, 188, 5, 18, 8, Color(0.62, 0.46, 0.30), Finish.WOOD, 1.6)
		s.box(-24, -42, 92, 28, 20, 4, STEEL, Finish.METAL, 2.0)
		s.box(-21, -39, 86, 22, 21, 4, Color(0.92, 0.94, 0.94), Finish.SHELL, 1.4)
		var case: Color = Color(0.24, 0.26, 0.29)
		if who != "":
			s.box(30, -92, 42, 33, 22, 2.6, case, Finish.METAL, 2.6, 0.03)
			s.hoop(51, -75.6, 22.8, 4.6, 0.9, TEAL, Finish.GLOW)
		else:
			s.box(26, -62, 42, 5, 24, 24, case, Finish.METAL, 2.0)
		s.box(26, -59, 48, 4, 28, 20, case.darkened(0.2), Finish.METAL, 1.4)
		s.drum(-26, -72, 14, 7, 16, Color(0.24, 0.42, 0.50), Finish.GLASS, 1.6) # His mug. Decaf, he does not know.
		s.hoop(-18, -64, 14, 4, 1.2, Color(0.24, 0.42, 0.50), Finish.GLASS)
		s.slab(4, -56, 16, Vector3(12, 1.0, 8), LINEN, Finish.CLOTH, 0.4, Vector3(0.6, 0.3, 0)))
	p.words("Gary", 22, -22, 17, INK, 86)
	p.shape([-20, -38, 2, -38, -8, -18, -20, -18], Color(1, 1, 1, 0.30))
	p.thing("cactus", -58, -52, 2.0, 0.2, 0.0, Color(0.30, 0.50, 0.26))
	if who != "":
		p.glow(20, -100, 40, Color(0.4, 0.9, 0.9, 0.18))


# --- Machines -----------------------------------------------------------------

static func _main_switch(p: ScenePainter, off: bool) -> void:
	p.room(Color(0.36, 0.37, 0.35), -24, Color(0.22, 0.21, 0.20), Finish.MASONRY)
	p.stage("schaltkasten", func(s: StageModel) -> void:
		for i: int in 4:
			s.rod(-80 + i * 11, -204, -80 + i * 11, -20, -8, 3.6, Color(0.30, 0.31, 0.32).lightened(0.05 * i), Finish.METAL)
		for y: float in [-160.0, -70.0]:
			s.box(-88, y, 46, 6, -3, 5, STEEL.darkened(0.3), Finish.METAL, 1.6)
		s.box(-34, -156, 68, 92, 0, 14, Color(0.32, 0.35, 0.36), Finish.METAL, 4.0)
		s.carve(0.5)
		s.box(-6, -146, 12, 72, 4, 12, INK, Finish.METAL, 4.0)
		s.fresh()
		s.box(-5, -145, 10, 70, -8, 3, Color(0.04, 0.04, 0.04), Finish.METAL, 1.0)
		for x: float in [-1.0, 1.0]:
			for y: float in [-150.0, -70.0]:
				s.ball(28 * x, y, 0.4, Vector3(2.2, 2.2, 1.4), STEEL, Finish.METAL)
			s.rod(24 * x, -138, 24 * x, -82, 1, 1.8, Color(0.70, 0.42, 0.22), Finish.METAL)
		s.rod(0, -156, 0, -186, -4, 5, INK, Finish.LEATHER)
		s.rod(0, -186, 60, -196, -4, 5, INK, Finish.LEATHER)
		s.box(26, -180, 56, 50, -4, 3, INK, Finish.METAL, 2.0)
		s.box(28, -178, 52, 46, -3, 3, Color(0.88, 0.70, 0.12), Finish.METAL, 2.0)
		s.box(-57, -148, 18, 18, -2, 8, STEEL.darkened(0.4), Finish.METAL, 3.0)
		s.ball(66, -12, 18, Vector3(19, 1.6, 9), ScenePainter.BLOOD.darkened(0.2), Finish.WET)
		s.ball(52, -8, 20, Vector3(8, 1.2, 5), ScenePainter.BLOOD.darkened(0.2), Finish.WET))
	p.shape([54, -174, 70, -140, 38, -140], INK)
	p.shape([55, -164, 50, -152, 56, -153, 52, -143, 61, -156, 55, -155, 59, -164], Color(0.95, 0.80, 0.20))
	var tilt: float = 34.0 if off else -30.0
	p.stage("hebel|%s" % off, func(s: StageModel) -> void:
		s.rod(0, -110, 0, -110 + tilt, 0, 4.2, STEEL, Finish.METAL, 3.4, 12)
		s.ball(0, -110, 0, Vector3(6, 6, 5), STEEL.darkened(0.2), Finish.METAL)
		s.rod(-17, -112 + tilt, 17, -112 + tilt, 14, 6.6, RED, Finish.SHELL)
		for x: float in [-1.0, 1.0]:
			s.rod(20 * x, -112 + tilt, 22 * x, -112 + tilt, 14, 7.2, STEEL, Finish.METAL))
	# The arm of the last person who wanted to be quite sure.
	p.thing("hand", 24, -100 + tilt, 2.4, PI - 0.3, 0.35 if not off else 0.1, Color(0.62, 0.68, 0.56))
	for i: int in 3:
		p.oval(66 + i * 2, -86 + tilt + i * 22 + fmod(p.time * 7.0, 12.0), 1.6, 3.4, ScenePainter.BLOOD)
	p.board(-52, -57, 104, 32, ScenePainter.PAPER, RED.darkened(0.3))
	p.words(Language.t("Nicht umlegen,"), 0, -43, 11, RED, 102)
	p.words(Language.t("wichtig"), 0, -31, 11, RED, 102)
	var light: Color = Color(0.25, 0.25, 0.22) if off else Color(0.3, 1.0, 0.4)
	p.piece("lampe|%s" % off, func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(5.6, 5.6, 4), light, Finish.GLASS if off else Finish.GLOW), -48, -139, Vector3(8, 8, 8))
	if not off:
		p.glow(-48, -139, 30, Color(light, 0.5))


static func _canteen(p: ScenePainter) -> void:
	p.room(Color(0.66, 0.66, 0.57), -52, Color(0.36, 0.34, 0.30), Finish.TILES)
	p.stage("kantine", func(s: StageModel) -> void:
		s.box(-70, -170, 140, 106, 0, 18, STEEL.darkened(0.15), Finish.METAL, 2.0)
		s.carve(0.5)
		s.box(-64, -164, 128, 100, 6, 40, Color(0.16, 0.14, 0.12), Finish.METAL, 1.0)
		s.fresh()
		s.box(-66, -166, 132, 100, -14, 3, Color(0.14, 0.12, 0.11), Finish.TILES, 0.6)
		for i: int in 5: # Ladles, sieves and something with teeth.
			s.rod(-56 + i * 7, -160, -56 + i * 7, -136 - i % 2 * 4, -8, 0.8, STEEL)
			s.ball(-56 + i * 7, -133 - i % 2 * 4, -8, Vector3(3.6, 3.6, 2.4), STEEL.lightened(0.1), Finish.METAL)
		for i: int in 3:
			s.drum(44 + i % 2 * 12, -104 + i * 14, -6, 7, 11, [Color(0.60, 0.34, 0.22), STEEL, Color(0.34, 0.42, 0.34)][i], Finish.METAL, 1.4)
		s.box(-72, -184, 144, 9, 10, 16, STEEL, Finish.METAL, 3.6)
		for i: int in 4:
			s.rod(-68, -173 + i * 4, 68, -173 + i * 4, 8, 2.2, STEEL.lightened(0.05), Finish.METAL))
	_cook(p)
	p.stage("theke", func(s: StageModel) -> void:
		s.box(-94, -68, 188, 72, 12, 20, Color(0.46, 0.48, 0.48), Finish.METAL, 1.6)
		s.box(-94, -78, 188, 10, 18, 34, STEEL.lightened(0.12), Finish.METAL, 3.6)
		for x: float in [-60.0, 60.0]:
			s.rod(x, -64, x, 0, 13, 1.4, STEEL.darkened(0.3))
		s.rod(-90, -58, 90, -58, 20, 2.2, STEEL.lightened(0.1))
		s.ball(-52, -78, 14, Vector3(21, 4.4, 11), Color(0.90, 0.90, 0.86), Finish.GLASS)
		s.ball(-52, -80.6, 14, Vector3(15, 3.0, 8), Color(0.40, 0.20, 0.09), Finish.WET)
		s.ball(-56, -83, 17, Vector3(3.6, 3.2, 3.2), Color(0.94, 0.92, 0.86), Finish.GLASS)
		s.stain()
		s.ball(-56, -83, 20.4, Vector3(1.6, 1.6, 1.4), Color(0.16, 0.30, 0.40), Finish.GLASS)
		s.fresh()
		s.rod(-46, -83, -30, -90, 16, 1.0, STEEL)
		for i: int in 3:
			s.ball(-60 + i * 7, -82 - i % 2, 20 - i * 3, Vector3(2.4, 1.6, 2), [Color(0.80, 0.46, 0.16), Color(0.86, 0.78, 0.62), Color(0.40, 0.46, 0.20)][i], Finish.WET))
	for i: int in 2:
		p.glow(-56 + i * 9 + 3 * p.sway(1.8, i), -98 - i * 8, 13, Color(1, 1, 1, 0.28))
	var push: float = 2.0 if fmod(p.time, 2.6) < 0.2 else 0.0
	p.thing("bell", 34, -74, 2.0, 0.0, 0.0, FigureModel.BRASS)
	p.thing("hand", 58, -88 + push, 1.9, PI - 0.4, -0.35, Color(0.60, 0.66, 0.54))
	if fmod(p.time, 2.6) < 0.7:
		p.words("DING!", 22, -108, 13, Color(1.0, 0.9, 0.5), 60)
	p.board(-40, -48, 80, 30, ScenePainter.PAPER)
	p.words(Language.t("Heute: Eintopf"), 0, -29, 11, INK, 78)


static func _cook(p: ScenePainter) -> void:
	p.stage("koch", func(s: StageModel) -> void:
		s.box(-33, -152, 66, 92, 4, 14, Color(0.56, 0.60, 0.60), Finish.METAL, 5.0)
		s.box(-27, -146, 54, 32, 6, 4, Color(0.30, 0.32, 0.32), Finish.METAL, 3.0)
		s.box(-24, -143, 48, 26, 7, 4, Color(0.04, 0.09, 0.06), Finish.GLASS, 2.0)
		s.ball(0, -158, -2, Vector3(18, 12, 9), Color(0.92, 0.91, 0.86), Finish.CLOTH)
		s.box(-15, -156, 30, 8, 5, 12, Color(0.92, 0.91, 0.86), Finish.CLOTH, 2.0)
		s.box(-8, -110, 16, 12, 10, 8, STEEL, Finish.METAL, 2.0)
		s.rod(0, -100, 0, -94, 6, 3.0, STEEL.darkened(0.2))
		for x: float in [-1.0, 1.0]:
			s.rod(33 * x, -106, 41 * x, -90, 2, 2.6, STEEL.darkened(0.1))
			s.ball(33 * x, -106, 2, Vector3(4, 4, 4), STEEL, Finish.METAL)
			s.ball(20 * x, -84, 4.6, Vector3(2, 2, 1.2), RED if x < 0.0 else Color(0.3, 0.7, 0.3), Finish.GLASS))
	for side: float in [-1.0, 1.0]:
		p.rect(12 * side - 4, -135, 8, 8 if fmod(p.time, 3.4) > 0.15 else 1.5, Color(1.0, 0.72, 0.25))
		p.glow(12 * side, -131, 12, Color(1.0, 0.72, 0.25, 0.35))
	p.rect(-10, -123, 20, 2 + (4.0 * absf(p.sway(9.0)) if p.talking else 0.0), Color(1.0, 0.72, 0.25))
	p.oval(0, -91 + fmod(p.time * 12.0, 14.0), 2.4, 4, Color(0.42, 0.22, 0.10))


static func _pump(p: ScenePainter, runs: bool) -> void:
	p.room(Color(0.36, 0.34, 0.30), -44, Color(0.24, 0.24, 0.24), Finish.MASONRY, Finish.MASONRY)
	p.stage("rohre", func(s: StageModel) -> void:
		s.rod(-92, -160, 92, -160, -6, 7, Color(0.46, 0.30, 0.20))
		for x: float in [-60.0, 0.0, 58.0]:
			s.drum(x, -170, -6, 1, 1, STEEL)
			s.box(x - 4, -170, 8, 20, 3, 18, Color(0.36, 0.24, 0.17), Finish.METAL, 2.0)
		s.rod(-16, -160, -16, -110, -8, 5, Color(0.24, 0.42, 0.38))
		s.rod(72, -160, 72, -40, -8, 5, Color(0.46, 0.30, 0.20))
		s.hoop(72, -104, 0, 11, 2.0, RED, Finish.SHELL)
		s.rod(62, -104, 82, -104, 0, 1.2, RED, Finish.SHELL)
		s.rod(72, -114, 72, -94, 0, 1.2, RED, Finish.SHELL)
		s.ball(54, -14, 14, Vector3(22, 1.4, 8), Color(0.20, 0.28, 0.30), Finish.WATER))
	var shake: float = p.sway(45.0) * (0.5 if runs else 1.1)
	p.shadow(0, -24, 70, 9)
	p.thing("pump", -8 + shake, -28, 2.9, -0.3, 0.0, Color(0.24, 0.42, 0.38))
	p.board(18, -70, 66, 33, FigureModel.BRASS, FigureModel.BRASS.darkened(0.5))
	p.words("LÄNGSDENKER AG", 51, -60, 8, INK, 64)
	p.words(Language.t("IM TODESFALL"), 51, -51, 8, INK, 64)
	p.words(Language.t("BITTE ZUDREHEN"), 51, -42, 8, INK, 64)
	if runs:
		for i: int in 14:
			var t: float = fmod(p.time * 0.9 + i / 14.0, 1.0)
			p.oval(-60 - 14 * t + i % 4 * 3, -110 + 104 * t * t, 2.4, 5.0, Color(0.55, 0.78, 0.92, 0.8))
		p.glow(-58, -8, 40, Color(0.45, 0.70, 0.82, 0.5))
	else:
		for i: int in 3:
			var t: float = fmod(p.time * 0.5 + i / 3.0, 1.0)
			p.glow(-20 + 10 * p.sway(1.0, i), -150 - 30 * t, 11 + 16 * t, Color(0.7, 0.7, 0.7, 0.45 * (1.0 - t)))


static func _socket(p: ScenePainter, pulled: bool) -> void:
	p.room(Color(0.25, 0.27, 0.32), -44, Color(0.25, 0.24, 0.26), Finish.PLASTER, Finish.TILES)
	p.shadow(4, -110, 78, 60)
	p.thing("socket", 0, -46, 3.3, 0.0, 0.0, Color(0.88, 0.86, 0.80))
	if pulled:
		p.stage("kabel_aus", func(s: StageModel) -> void:
			s.rod(-90, -20, -40, -11, 8, 8, Color(0.10, 0.10, 0.11), Finish.LEATHER)
			s.melt(3.0)
			s.rod(-40, -11, 10, -20, 8, 8, Color(0.10, 0.10, 0.11), Finish.LEATHER)
			s.rod(10, -20, 40, -14, 8, 8, Color(0.10, 0.10, 0.11), Finish.LEATHER))
	else:
		p.stage("kabel_an", func(s: StageModel) -> void:
			var rubber: Color = Color(0.12, 0.12, 0.14)
			var way: Array[Vector2] = [Vector2(0, -114), Vector2(2, -84), Vector2(-10, -56), Vector2(16, -28), Vector2(92, -30)]
			s.plate(0, -114, 14, 28, 9, rubber, Finish.LEATHER, 5.0)
			s.plate(0, -114, 22, 21, 6, rubber.lightened(0.1), Finish.LEATHER, 4.0)
			for i: int in 8:
				var out: Vector2 = Vector2.from_angle(i * TAU / 8.0) * 24.0
				s.rod(out.x, -114 + out.y, out.x * 0.8, -114 + out.y * 0.8, 24, 2.0, rubber.darkened(0.3), Finish.LEATHER)
			for i: int in 4:
				s.rod(way[i].x, way[i].y, way[i + 1].x, way[i + 1].y, 24, 8.5, rubber, Finish.LEATHER)
				s.melt(3.0)
			s.fresh()
			for i: int in 4:
				s.hoop(1, -96 + i * 5, 24, 8.8, 1.2, rubber.lightened(0.15), Finish.LEATHER))
		if fmod(p.time, 1.7) < 0.24:
			for i: int in 4:
				var a: Vector2 = Vector2(0, -114) + Vector2.from_angle(i * 1.7 + floorf(p.time)) * 26.0
				p.path([a.x, a.y, a.x * 1.5 + 6, a.y - 8, a.x * 1.7 - 4, a.y - 16, a.x * 2.2, a.y - 20], Color(0.6, 0.8, 1.0), 1.8)
			p.glow(0, -114, 90, Color(0.4, 0.6, 1.0, 0.5))
	var tint: Array = ["#b8a888", "#7a5230", "#d8c070", "#4a3826", "#a8402c"]
	for i: int in 5:
		p.shadow(-68.0 + i * 34.0, -2 - (i % 2) * 12, 20, 4)
		p.bones("lap", {"coat": ["#5a6a7a", "#7a5a4a", "#4a5a3a", "#6a4a5a", "#6a6a5a"][i], "trousers": "#33302f"}, -68.0 + i * 34.0, -4 - (i % 2) * 12, 1.45, 0.5 - i * 0.25, 0.1 * (i - 2))
		p.piece("haare|%d" % i, func(s: StageModel) -> void:
			for h: int in 13: # The current was still on when they came to pray.
				var a: float = -PI + (h + 0.5) * PI / 13.0
				var out: Vector2 = Vector2(cos(a) * (18 + h % 3 * 3), sin(a) * (20 + h % 2 * 5))
				s.rod(out.x * 0.28, out.y * 0.28, out.x * 0.7, out.y * 0.7 - 1, h % 3 * 2 - 2, 1.5, Color(str(tint[i])), Finish.HAIR, 0.9)
				s.rod(out.x * 0.7, out.y * 0.7 - 1, out.x, out.y, h % 3 * 2 - 2, 0.9, Color(str(tint[i])), Finish.HAIR, 0.25), -68.0 + i * 34.0 + 5.5 * (i - 2), -64 - (i % 2) * 12, Vector3(27, 30, 6))
	if pulled:
		p.thing("plug", -26, -24, 2.1, 0.5, 1.35, Color(0.17, 0.17, 0.20))


static func _ticket_machine(p: ScenePainter) -> void:
	p.room(Color(0.44, 0.40, 0.33), -34, Color(0.28, 0.25, 0.22), Finish.PLASTER, Finish.TILES)
	p.shadow(-4, -10, 56, 8)
	var red: Color = Color(0.68, 0.20, 0.14)
	p.stage("automat", func(s: StageModel) -> void:
		s.box(-48, -180, 92, 168, 8, 26, red, Finish.METAL, 5.0)
		s.box(-52, -14, 100, 8, 12, 32, red.darkened(0.5), Finish.METAL, 2.0)
		s.box(-52, -186, 100, 9, 12, 32, red.lightened(0.08), Finish.METAL, 3.0)
		s.box(-40, -168, 72, 42, 10, 4, INK, Finish.METAL, 3.0)
		s.box(-36, -164, 64, 34, 11, 4, Color(0.04, 0.10, 0.06), Finish.GLASS, 2.0)
		s.plate(-4, -112, 9, 13, 2, STEEL)
		s.ball(-4, -112, 11, Vector3(9.4, 9.4, 5), Color(0.95, 0.76, 0.20), Finish.GLASS)
		s.box(-36, -96, 64, 11, 10, 4, STEEL, Finish.METAL, 3.0)
		s.box(-32, -92.4, 56, 4, 11, 4, INK, Finish.METAL, 1.0)
		s.box(-34, -24, 60, 7, 14, 6, STEEL.darkened(0.2), Finish.METAL, 2.0)
		s.box(30, -124, 9, 26, 10, 3, STEEL, Finish.METAL, 1.4)
		s.box(33.4, -120, 2.2, 10, 10.6, 3, INK, Finish.METAL, 0.6)
		for x: float in [-42.0, 38.0]:
			for y: float in [-174.0, -20.0]:
				s.ball(x, y, 8.4, Vector3(2, 2, 1.4), STEEL, Finish.METAL)
		for i: int in 5: # Somebody has tried to complain.
			s.ball(18 + i * 4, -52 + i % 3 * 7, 8, Vector3(3.4 - i % 2, 2.6, 1.4), red.darkened(0.55), Finish.METAL))
	p.words(Language.t("BITTE ZIEHEN"), -4, -150, 9, UiKit.GREEN, 62)
	p.words("4.117.203", -4, -137, 11, UiKit.GREEN, 62)
	p.glow(-4, -146, 46, Color(0.3, 1.0, 0.4, 0.12))
	var feed: float = minf(1.0, fmod(p.time, 5.0)) * 62.0
	if feed > 4.0:
		p.sheet(-4, -88 + feed / 2.0, 44, feed, 0.0, ScenePainter.PAPER.lightened(0.15))
	if feed > 60.0:
		p.words(Language.t("IHR GRAB"), -4, -72, 9, INK, 44)
		p.words(Language.t("NUMMER"), -4, -61, 7, INK, 44)
		p.words("4.117.203", -4, -48, 9, RED, 44)
		p.words("✝", -4, -31, 12, INK, 44, false)
	for i: int in 11:
		p.sheet(-78 + (i * 47) % 156, -12 + i % 4 * 4, 15, 9, i * 0.9, ScenePainter.PAPER.darkened(0.06 * (i % 4)))


static func _display(p: ScenePainter, node: String) -> void:
	p.room(Color(0.42, 0.40, 0.36), -30, Color(0.26, 0.24, 0.22), Finish.PLASTER, Finish.TILES)
	p.stage("anzeige", func(s: StageModel) -> void:
		for x: float in [-60.0, 60.0]:
			s.rod(x, -206, x, -188, -2, 2.0, STEEL)
		s.box(-86, -194, 172, 60, 4, 14, STEEL.darkened(0.25), Finish.METAL, 4.0)
		s.box(-79, -187, 158, 46, 5.4, 4, Color(0.06, 0.06, 0.06), Finish.GLASS, 2.0)
		s.box(26, -126, 52, 70, -6, 8, STEEL.darkened(0.2), Finish.METAL, 3.0)
		s.carve(0.4)
		s.box(32, -120, 40, 58, 0, 9, INK, Finish.METAL, 2.0)
		s.fresh()
		s.slab(86, -92, 4, Vector3(14, 34, 1.4), STEEL.darkened(0.1), Finish.METAL, 1.0, Vector3(0, -1.0, 0))
		var tint: Array[Color] = [RED, Color(0.3, 0.5, 0.8), Color(0.8, 0.7, 0.2), Color(0.3, 0.6, 0.3), LINEN]
		for i: int in 5:
			var x: float = 38.0 + i * 7.0
			s.rod(x, -119, x - 3 + 5 * sin(i * 2.0), -98, -7, 1.3, tint[i], Finish.SHELL, 1.3, -2)
			s.melt(1.0)
			s.rod(x - 3 + 5 * sin(i * 2.0), -98, x + 2, -80, -2, 1.3, tint[i], Finish.SHELL)
			s.rod(x + 2, -80, x - 1, -63, -2, 1.3, tint[i], Finish.SHELL, 1.3, -7)
			s.fresh()
		for i: int in 3:
			s.box(38 + i * 11, -75, 8, 9, -8, 4, [Color(0.24, 0.34, 0.28), INK, Color(0.5, 0.5, 0.5)][i], Finish.SHELL, 1.0))
	var amber: Color = Color(1.0, 0.66, 0.16)
	p.words(Language.t("JETZT WIRD BEERDIGT"), 0, -172, 12, amber, 156)
	if node == "gehackt":
		p.words(Language.t("NIEMAND"), 0, -146, 21, UiKit.GREEN, 150)
		p.glow(0, -160, 90, Color(0.3, 1.0, 0.4, 0.14))
	elif fmod(p.time, 1.4) < 1.0:
		p.words("17", 0, -144, 25, amber, 150)
		p.glow(0, -160, 90, Color(1.0, 0.6, 0.2, 0.16))
	p.shadow(-20, -8, 34)
	p.bones("lean", {"coat": "#c06a1e", "trousers": "#4a4a50", "shoes": "#2a2018", "hat": "#d8a020", "hatkind": "helmet"}, -16, -8, 2.5, 0.35)
	# The scarf somebody put around him, for the draught. A titmouse has moved into his hand.
	p.stage("schal", func(s: StageModel) -> void:
		var wool: Color = Color(0.74, 0.22, 0.26)
		for i: int in 5:
			var a: float = PI * i / 5.0
			var b: float = PI * (i + 1) / 5.0
			s.rod(-13 - cos(a) * 17, -95 + sin(a) * 4, -13 - cos(b) * 17, -95 + sin(b) * 4, 8 + sin(a) * 8, 5.4, wool, Finish.CLOTH, 5.4, 8 + sin(b) * 8)
			s.melt(2.0)
		s.fresh()
		s.slab(-21, -72, 17, Vector3(6.4, 20, 1.6), wool, Finish.CLOTH, 1.4, Vector3(0, 0, -0.08))
		s.stain()
		for i: int in 5:
			s.box(-30, -88 + i * 8, 18, 2.6, 22, 8, LINEN, Finish.CLOTH, 0.0)
		s.fresh()
		for i: int in 5:
			s.rod(-26 + i * 2.6, -53, -26.4 + i * 2.6, -47, 17, 0.7, wool.darkened(0.2), Finish.CLOTH)
		s.ball(6, -76, 14, Vector3(9, 4.6, 7), Color(0.44, 0.32, 0.16), Finish.HAIR)
		for i: int in 7:
			s.rod(-3 + i * 2.6, -78 + i % 2 * 3, 1 + i * 2.2, -73 + i % 3, 20, 0.5, Color(0.62, 0.48, 0.26), Finish.WOOD))
	var peep: float = maxf(0.0, p.sway(3.0)) * 2.0
	p.piece("meise", _bird.bind(Color(0.34, 0.48, 0.60), Color(0.90, 0.80, 0.30), Color(0.24, 0.44, 0.66)), 6, -80 - peep, Vector3(12, 14, 6))


static func _console(p: ScenePainter, free: bool) -> void:
	p.fade(-200, 0, Color(0.09, 0.10, 0.11), Color(0.20, 0.20, 0.20))
	p.stage("pultwand", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -14, 4, Color(0.24, 0.26, 0.27), Finish.METAL, 0.4)
		s.box(-84, -190, 168, 118, -4, 10, STEEL.darkened(0.45), Finish.METAL, 4.0)
		s.box(-79, -185, 158, 108, -2.6, 4, Color(0.10, 0.11, 0.11), Finish.LEATHER, 1.0)
		for y: int in 7:
			for x: int in 14:
				s.ball(-71.5 + x * 11, -174.4 + y * 14.5, -2, Vector3(3.6, 3.6, 2.2), Color(0.20, 0.30, 0.20) if free else Color(0.34, 0.07, 0.06), Finish.GLASS))
	for y: int in 7:
		for x: int in 14:
			var i: int = y * 14 + x
			if Painter.noise(Vector2i(x + int(p.time * 2.0 + i * 0.37) % 9, y)) > 0.25:
				var light: Color = Color(0.3, 1.0, 0.45) if free else Color(1.0, 0.22, 0.14)
				p.glow(-71.5 + x * 11, -174.4 + y * 14.5, 8, light)
				p.oval(-72.2 + x * 11, -175.2 + y * 14.5, 1.3, 1.1, light.lightened(0.6))
	p.stage("pult", func(s: StageModel) -> void:
		s.slab(0, -34, 6, Vector3(92, 38, 4), Color(0.38, 0.40, 0.38), Finish.METAL, 2.0, Vector3(-0.5, 0, 0))
		s.box(-94, -74, 188, 7, -4, 8, STEEL, Finish.METAL, 2.6)
		for i: int in 8:
			s.box(-70 + i * 12, -57, 5, 36, 14, 4, INK, Finish.METAL, 1.0)
			s.box(-72.4 + i * 12, -50 + (i * 11) % 22, 10, 7.6, 20, 7, LINEN, Finish.SHELL, 2.2)
		for i: int in 6:
			s.ball(-68 + i * 15, -11, 27, Vector3(3, 3, 2), [RED, Color(0.8, 0.7, 0.2), Color(0.3, 0.6, 0.3)][i % 3], Finish.GLASS)
		s.drum(-60, -68, 8, 6, 3, INK)
		s.rod(-60, -66, -46, -104, 8, 1.4, STEEL)
		s.ball(-44, -108, 9, Vector3(6, 7.6, 6), INK.lightened(0.12), Finish.HAIR)
		s.hoop(-45.6, -102.6, 9, 4.6, 0.8, STEEL)
		# Headphones, warm, talking to nobody.
		for i: int in 7:
			var a: float = PI + i * PI / 7.0
			var b: float = PI + (i + 1) * PI / 7.0
			s.rod(46 + cos(a) * 22, -34 + sin(a) * 22, 46 + cos(b) * 22, -34 + sin(b) * 22, 24, 3.0, INK.lightened(0.08), Finish.LEATHER)
			s.melt(0.5)
		s.fresh()
		for side: float in [-1.0, 1.0]:
			s.ball(46 + 22 * side, -27, 26, Vector3(7, 11, 9), INK.lightened(0.10), Finish.LEATHER)
			s.ball(46 + 17 * side, -27, 27, Vector3(4, 9, 7), Color(0.48, 0.20, 0.16), Finish.LEATHER)
		s.rod(68, -17, 78, -6, 26, 1.2, INK, Finish.LEATHER)
		s.rod(78, -6, 92, -12, 26, 1.2, INK, Finish.LEATHER))
	for i: int in 3:
		var t: float = fmod(p.time * 0.7 + i / 3.0, 1.0)
		p.canvas.draw_arc(Vector2(46, -28), 6 + 14 * t, -0.9, 0.9, 10, Color(1.0, 0.9, 0.6, 0.7 * (1.0 - t)), 1.6)


static func _lift(p: ScenePainter, node: String) -> void:
	if node in ["klettern", "schacht", "seil", "riskant", "haelt", "reisst"]:
		_shaft(p)
		return
	var on: bool = node == "frei"
	p.room(Color(0.40, 0.38, 0.35), -26, Color(0.24, 0.23, 0.22), Finish.PLASTER, Finish.TILES)
	p.stage("aufzug", func(s: StageModel) -> void:
		s.box(-72, -182, 112, 160, 0, 8, Color(0.34, 0.35, 0.36), Finish.METAL, 3.0)
		s.carve(0.4)
		s.box(-60, -170, 88, 150, 4, 9, Color(0.2, 0.2, 0.2), Finish.METAL, 0.6)
		s.fresh()
		for i: int in 2:
			s.box(-60 + i * 44.4, -170, 43.6, 148, -3, 3, Color(0.66, 0.68, 0.68), Finish.METAL, 0.8)
			for k: int in 3:
				s.rod(-48 + i * 44.4 + k * 10, -164, -48 + i * 44.4 + k * 10, -28, -2.6, 0.7, Color(0.56, 0.58, 0.58))
		for i: int in 7: # From the inside.
			s.ball(6 + i % 3 * 6, -70 + i * 6, -2.4, Vector3(4.4 - i % 3, 3.4, 1.8), Color(0.52, 0.54, 0.54), Finish.METAL)
		s.box(-50, -198, 68, 18, 4, 10, INK, Finish.METAL, 3.0)
		s.box(42, -138, 40, 82, -8, 5, STEEL.darkened(0.12), Finish.METAL, 3.0)
		for i: int in 2:
			s.hoop(62, -118 + i * 32, -6, 9.4, 1.4, STEEL.lightened(0.15))
			s.plate(62, -118 + i * 32, -7, 8.4, 2, Color(1.0, 0.88, 0.52) if on else Color(0.34, 0.34, 0.31), Finish.GLOW if on else Finish.SHELL)
		s.box(-68, -24, 104, 4, 8, 10, STEEL, Finish.METAL, 1.0))
	p.words("- 9 -", -16, -184, 11, Color(1.0, 0.55, 0.15) if on else Color(0.35, 0.22, 0.12), 58)
	p.sheet(-17, -106, 70, 64, 0.02, Color(0.96, 0.94, 0.86))
	p.words(Language.t("Bitte erst stören,"), -17, -124, 8, INK, 68)
	p.words(Language.t("wenn jemand anruft."), -17, -114, 8, INK, 68)
	p.words("SPATZ", -17, -101, 9, INK, 68)
	p.stage("aufzugsiegel", func(s: StageModel) -> void:
		var gold: Color = Color(0.90, 0.70, 0.20)
		s.rod(-17, -79, -17, -90, 6, 1.5, gold)
		for i: int in 3:
			s.rod(-17, -86, -17 + (i - 1) * 7, -96, 6, 1.3, gold))
	if on:
		for i: int in 2:
			p.glow(62, -118 + i * 32, 26, Color(1.0, 0.8, 0.3, 0.5))
	p.words("E", 62, -114, 10, INK, 20)
	p.words(Language.t("Verantwortung"), 62, -68, 5, INK, 36)
	if on:
		for i: int in 3:
			var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
			p.words("♪", 44 + 20 * i + 4 * p.sway(3.0, i), -136 - 50 * t, 14, Color(1.0, 0.86, 0.45, 1.0 - t), 30, false)


static func _shaft(p: ScenePainter) -> void:
	p.stage("schacht", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -60, 4, Color(0.34, 0.33, 0.31), Finish.MASONRY, 0.4)
		for side: float in [-1.0, 1.0]:
			s.slab(80 * side, -100, -30, Vector3(3, 106, 34), Color(0.40, 0.38, 0.36), Finish.MASONRY, 0.4, Vector3(0, 0.5 * side, 0))
			s.rod(58 * side, -206, 58 * side, 4, -46, 2.6, STEEL)
			for i: int in 5:
				s.box(58 * side - 7, -190 + i * 44, 14, 7, -44, 5, STEEL.darkened(0.3), Finish.METAL, 1.0)
		for i: int in 5:
			s.box(-92, -178 + i * 44, 184, 6, -52, 8, Color(0.36, 0.30, 0.26), Finish.METAL, 1.0)
		for i: int in 9:
			s.rod(-40, -196 + i * 22, -26, -196 + i * 22, -50, 1.3, Color(0.52, 0.28, 0.14))
		for i: int in 2:
			s.rod(24 + i * 9, -206, 26 + i * 8, 4, -48, 1.6, INK, Finish.LEATHER))
	p.fade(-200, 0, Color(0, 0, 0, 0.0), Color(0.0, 0.0, 0.01, 0.9))
	p.place(Vector2(0, -200), 0.035 * p.sway(0.9))
	p.piece("seil", func(s: StageModel) -> void:
		s.rod(0, -4, 0, 206, 0, 1.9, Color(0.66, 0.55, 0.36), Finish.HAIR), 0, 0, Vector3(6, 6, 206))
	p.bones("hang", {"coat": "#4a5668", "shirt": "#d8d0bc", "trousers": "#2c3038", "shoes": "#1c1612", "glasses": true}, 0, 172, 2.45, 0.2)
	p.piece("schlips|rot", _tie.bind(RED), 0, 92, Vector3(8, 4, 42))
	p.place()
	p.fade(-26, 2, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.95))
	p.words("-40 m", 60, -10, 9, Color(0.5, 0.5, 0.45), 40)


static func _tie(s: StageModel, color: Color) -> void:
	s.box(-3, 0, 6, 6, 3, 4, color.darkened(0.15), Finish.CLOTH, 1.6)
	s.slab(0, 17, 2, Vector3(3.6, 13, 1), color, Finish.CLOTH, 0.8)
	s.melt(1.0)
	s.slab(0, 30, 2, Vector3(3.7, 3.7, 1), color, Finish.CLOTH, 0.6, Vector3(0, 0, PI / 4.0))
	s.stain()
	for i: int in 4:
		s.slab(0, 9 + i * 7, 2, Vector3(9, 1.0, 5), color.lightened(0.25), Finish.CLOTH, 0.0, Vector3(0, 0, 0.6))


# --- Places -------------------------------------------------------------------

static func _fire_escape(p: ScenePainter) -> void:
	p.stage("feuerleiter", func(s: StageModel) -> void:
		var rust: Color = Color(0.56, 0.29, 0.14)
		s.box(-94, -206, 188, 212, -14, 6, Color(0.40, 0.29, 0.23), Finish.MASONRY, 0.4)
		s.carve(0.4)
		s.box(46, -160, 36, 52, -8, 9, INK, Finish.MASONRY, 0.4)
		s.fresh()
		s.box(46, -160, 36, 52, -17, 2, Color(0.12, 0.16, 0.18), Finish.GLASS, 0.4)
		for x: float in [44.0, 62.5, 80.0]:
			s.box(x, -162, 4, 56, -12, 5, Color(0.56, 0.50, 0.42), Finish.WOOD, 1.0)
		for y: float in [-162.0, -136.0]:
			s.box(44, y, 40, 4, -12, 5, Color(0.56, 0.50, 0.42), Finish.WOOD, 1.0)
		s.box(40, -108, 48, 6, -6, 14, Color(0.50, 0.46, 0.40), Finish.PLASTER, 1.2)
		s.drum(56, -120, -6, 5, 12, Color(0.58, 0.30, 0.18), Finish.LEATHER, 1.0)
		for i: int in 4:
			s.rod(56, -119, 48 + i * 5, -134 - i % 2 * 5, -6, 0.8, Color(0.36, 0.28, 0.16), Finish.WOOD, 0.3)
		s.rod(-74, -206, -74, 4, -8, 4.4, STEEL.darkened(0.35))
		for y: float in [-170.0, -92.0, -20.0]:
			s.box(-81, y, 14, 6, -4, 5, STEEL.darkened(0.2), Finish.METAL, 1.4)
		for x: float in [-34.0, 22.0]:
			s.rod(x, -206, x, 4, 0, 2.8, rust)
			for y: float in [-150.0, -56.0]:
				s.rod(x, y, x, y, 0, 2.6, rust, Finish.METAL, 2.6, -14)
				s.box(x - 5, y - 5, 10, 10, -12, 3, rust.darkened(0.2), Finish.METAL, 1.0)
		for i: int in 11:
			s.rod(-34, -192 + i * 18, 22, -192 + i * 18 + (5 if i == 7 else 0), 0, 1.9, rust.darkened(0.12)))
	p.fade(-60, 2, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.5))
	p.place(Vector2(-6, -174), 0.03 * p.sway(1.1))
	p.bones("hang", {"coat": "#5a5a62", "trousers": "#2c3038", "shoes": "#1c1612", "glasses": true, "hat": "#4a4a50", "hatkind": "brim"}, 0, 130, 2.4, -0.2)
	p.thing("clipboard", 26, 98, 1.6, -0.2, 0.25)
	p.piece("schlips|leiter", _tie.bind(Color(0.45, 0.12, 0.14)), 0, 52, Vector3(8, 4, 42))
	p.place()


# --- Beds ---------------------------------------------------------------------


static func _bed(p: ScenePainter, x: float, y: float, s: float, blanket: Color, frame: Color = Color(0.62, 0.64, 0.64)) -> void:
	# From the side, the pillow is on the left.
	p.shadow(x, y, 74 * s, 6 * s)
	var kind: FigureModel.Finish = Finish.WOOD if frame.r > frame.b * 1.5 else Finish.METAL
	p.piece("bettgestell|%s" % frame.to_html(), StageProps.bed.bind(frame, LINEN.darkened(0.08), kind), x, y, Vector3(82, 72, 6), s)
	if blanket.a > 0.0:
		_cover(p, x, y, s, blanket, false)


static func _cover(p: ScenePainter, x: float, y: float, s: float, color: Color, full: bool) -> void:
	p.piece("decke|%s|%s" % [color.to_html(), full], func(m: StageModel) -> void:
		m.box(-30, -45, 102, 24, 21, 40, color, Finish.CLOTH, 5.0)
		if full:
			m.melt(6.0)
			m.ball(-8, -47, 2, Vector3(24, 14, 15), color, Finish.CLOTH)
			m.ball(22, -45, 2, Vector3(22, 9, 14), color, Finish.CLOTH)
			m.ball(61, -47, 0, Vector3(8, 11, 12), color, Finish.CLOTH)
			m.rod(-14, -56, 4, -44, 16, 5, color, Finish.CLOTH, 4)
		m.melt(3.0)
		for i: int in 6: # Folds that hang down over the edge.
			m.rod(-20 + i * 16, -40, -23 + i * 17, -23, 21, 1.5, color, Finish.CLOTH, 2.2)
		m.fresh()
		m.box(-34, -46.5 if not full else -49.0, 12, 26 if not full else 28.5, 22, 42, LINEN, Finish.CLOTH, 4.0)
		m.stain()
		for i: int in 2:
			m.box(-8 + i * 60, -70, 3, 60, 40, 80, color.lightened(0.16), Finish.CLOTH, 0.0), x, y, Vector3(80, 72, 0), s)


static func _lying(p: ScenePainter, x: float, y: float, s: float, look: Dictionary, blanket: Color, pose: Dictionary) -> void:
	p.head(look, x - 34 * s, y - 50 * s, 1.75 * s, 0.7, -1.25, pose)
	_cover(p, x, y - 0.5 - 0.5 * p.sway(1.3, x), s, blanket, true)


static func _guest_bed(p: ScenePainter) -> void:
	p.room(Color(0.48, 0.34, 0.26), -44, Color(0.36, 0.23, 0.15), Finish.PLASTER, Finish.WOOD)
	p.stage("gastzimmer", func(s: StageModel) -> void:
		for i: int in 8: # Striped wallpaper that lets go in one place.
			s.box(-88 + i * 24, -206, 7, 158, -16.6, 3, Color(0.56, 0.41, 0.31), Finish.CLOTH, 0.3)
		s.slab(-60, -150, -13, Vector3(9, 18, 0.8), Color(0.60, 0.46, 0.36), Finish.CLOTH, 0.6, Vector3(0.3, 0, 0.5))
		s.box(20, -176, 44, 54, -9, 5, Color(0.74, 0.57, 0.24), Finish.METAL, 2.4)
		s.carve(0.6)
		s.box(27, -169, 30, 40, -6, 6, INK, Finish.METAL, 1.0)
		s.fresh()
		s.box(26, -170, 32, 42, -13, 2, Color(0.20, 0.28, 0.25), Finish.CLOTH, 0.4)
		for i: int in 4:
			s.ball(20 + i % 2 * 44, -176 + i / 2 * 54, -8, Vector3(4.4, 4.4, 3), Color(0.80, 0.62, 0.26), Finish.METAL)
		s.rod(42, -176, 36, -190, -14, 0.5, INK)
		s.rod(42, -176, 48, -190, -14, 0.5, INK)
		s.rod(-30, -150, -30, -136, -10, 1.4, FigureModel.BRASS)
		s.m.skirt(Vector3(-30, 134, -8), 11, 6, 6, 1.0, Color(0.80, 0.66, 0.42), Finish.CLOTH))
	p.glow(-30, -138, 46, Color(1.0, 0.75, 0.4, 0.3))
	p.skull({}, 42, -134, 1.3, 0.2)
	_bed(p, 0, -28, 1.08, Color(0.55, 0.22, 0.22), Color(0.52, 0.34, 0.19))
	p.stage("handtuecher", func(s: StageModel) -> void:
		for i: int in 3: # Black suits, folded, one in every size.
			s.box(-90 + i, -30 + i * 9.4, 40 - i * 2, 8.6, 24, 26, [Color(0.19, 0.17, 0.17), Color(0.42, 0.14, 0.13), Color(0.17, 0.24, 0.36)][i], Finish.LEATHER, 1.4)
			s.box(-88 + i, -28.4 + i * 9.4, 37 - i * 2, 5.4, 25, 26, LINEN.darkened(0.06), Finish.CLOTH, 0.6)
			s.box(-90 + i, -30 + i * 9.4, 6, 8.6, 25.4, 26, [Color(0.19, 0.17, 0.17), Color(0.42, 0.14, 0.13), Color(0.17, 0.24, 0.36)][i], Finish.LEATHER, 1.4)
		s.ball(71, 1, 14, Vector3(22, 3, 9), Color(0.44, 0.18, 0.16), Finish.CLOTH))
	for i: int in 3:
		p.words("†", -68, -22 + i * 9.4, 7, Color(0.55, 0.40, 0.12), 20, false)
	p.skull({}, 71, -4, 1.9, -0.2)


static func _radio(p: ScenePainter) -> void:
	p.room(Color(0.34, 0.31, 0.26), -60, Color(0.20, 0.18, 0.16), Finish.MASONRY)
	p.stage("funkgeraet", func(s: StageModel) -> void:
		var case: Color = Color(0.36, 0.40, 0.33)
		s.box(-86, -184, 108, 118, 0, 22, case, Finish.METAL, 4.0)
		s.box(-79, -177, 94, 28, 2, 5, INK, Finish.SHELL, 2.4)
		s.box(-76, -174, 88, 22, 3, 5, Color(0.95, 0.80, 0.44), Finish.GLASS, 1.6)
		for i: int in 3:
			s.drum(-64 + i * 26, -118, 4, 1, 1, INK)
			s.plate(-64 + i * 26, -128, 2, 10.6, 2, case.darkened(0.35), Finish.METAL, 1.0)
			s.plate(-64 + i * 26, -128, 5, 8.0, 4, INK.lightened(0.05), Finish.SHELL, 1.8)
			s.rod(-64 + i * 26, -128, -64 + i * 26 + 5, -133 + i * 3.4, 9, 0.9, LINEN, Finish.SHELL)
			for k: int in 5:
				var way: Vector2 = Vector2.from_angle(PI + k * PI / 4.0) * 13.0
				s.ball(-64 + i * 26 + way.x, -128 + way.y, 0.6, Vector3(0.9, 0.9, 0.9), LINEN, Finish.SHELL)
		s.box(-79, -112, 54, 38, 1, 4, case.darkened(0.55), Finish.CLOTH, 2.0)
		for i: int in 6:
			s.rod(-76, -108 + i * 6, -28, -108 + i * 6, 2, 1.4, case.lightened(0.1))
		for i: int in 4:
			s.rod(-14 + i * 8, -96, -14 + i * 8, -88 - i % 2 * 12, 3, 1.3, STEEL.lightened(0.2), Finish.METAL, 1.3, 7)
			s.plate(-14 + i * 8, -94, 1.4, 2.6, 1, STEEL)
		s.box(-16, -84, 32, 10, 1.4, 3, FigureModel.BRASS, Finish.METAL, 1.0)
		for i: int in 4:
			s.ball(-82 + i % 2 * 100, -180 + i / 2 * 110, 0.6, Vector3(1.8, 1.8, 1.4), STEEL, Finish.METAL)
		s.rod(-60, -184, -70, -206, -8, 1.2, STEEL))
	for i: int in 3:
		p.words(["Wien", "Budapest", "Barcelona"][i], -61 + i * 29, -160, 6, INK, 30)
		p.line(-61 + i * 29, -157, -61 + i * 29, -153, INK, 1.0)
	p.line(-32 + 28 * p.sway(0.5), -173, -32 + 28 * p.sway(0.5), -153, RED, 1.6)
	p.glow(-32, -163, 50, Color(1.0, 0.8, 0.4, 0.2))
	var red_on: bool = fmod(p.time, 1.0) < 0.5
	p.piece("sendet|%s" % red_on, func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(3.6, 3.6, 3), Color(1.0, 0.35, 0.2) if red_on else Color(0.34, 0.08, 0.06), Finish.GLOW if red_on else Finish.GLASS), 10, -128, Vector3(5, 5, 5))
	if red_on:
		p.glow(10, -128, 15, Color(1.0, 0.3, 0.2, 0.5))
	p.bones("lap", {"coat": "#4a5a4a"}, 34, 14, 3.1, -0.5)
	# Headphones, and the tenant in his ear.
	p.stage("kopfhoerer", func(s: StageModel) -> void:
		for i: int in 7:
			var a: float = PI + 0.3 + i * (PI - 0.3) / 7.0
			var b: float = PI + 0.3 + (i + 1) * (PI - 0.3) / 7.0
			s.rod(36 + cos(a) * 20, -92 + sin(a) * 20, 36 + cos(b) * 20, -92 + sin(b) * 20, 14, 2.8, INK.lightened(0.05), Finish.LEATHER)
			s.melt(0.5)
		s.fresh()
		s.ball(54, -86, 16, Vector3(7, 11, 8), INK.lightened(0.06), Finish.LEATHER)
		s.ball(50, -86, 18, Vector3(4, 9, 7), Color(0.50, 0.22, 0.17), Finish.LEATHER)
		s.rod(56, -76, 66, -44, 14, 1.0, INK, Finish.LEATHER))
	var crawl: float = p.sway(0.8) * 6.0
	p.line(60, -200, 60 + crawl * 0.3, -110 + crawl, Color(0.8, 0.8, 0.8, 0.4), 0.8)
	p.piece("spinne", _spider, 60, -106 + crawl, Vector3(16, 14, 16))
	p.stage("funktisch", func(s: StageModel) -> void:
		s.slab(0, -33, 14, Vector3(94, 9, 2), WOOD.lightened(0.16), Finish.WOOD, 1.0, Vector3(-0.7, 0, 0))
		s.box(-94, -27, 188, 32, 22, 6, WOOD.lightened(0.04), Finish.WOOD, 1.4)
		s.box(34, -20, 46, 18, 23.4, 4, WOOD.lightened(0.1), Finish.WOOD, 1.4)
		s.ball(57, -11, 25, Vector3(4, 2, 2), FigureModel.BRASS, Finish.METAL)
		s.drum(-30, -40, 20, 13, 4, INK.lightened(0.06), Finish.METAL, 1.6)
		s.rod(-30, -39, -22, -72, 20, 1.4, STEEL)
		s.ball(-20, -80, 21, Vector3(7.4, 10, 7), Color(0.46, 0.48, 0.48), Finish.METAL)
		s.hoop(-20.6, -76, 21, 7.4, 1.0, STEEL.darkened(0.3))
		s.slab(8, -36, 22, Vector3(17, 1, 9), LINEN, Finish.CLOTH, 0.4, Vector3(0.6, 0.2, 0))
		s.rod(-2, -40, 14, -36, 30, 1.0, Color(0.75, 0.55, 0.16), Finish.SHELL, 0.4))


static func _spider(s: StageModel) -> void:
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			var root: Vector2 = Vector2(1.5 * side, -1.5 + i * 0.9)
			var knee: Vector2 = Vector2((7 + i % 3) * side, -8.0 + i * 4.0)
			s.rod(root.x, root.y, knee.x, knee.y, 1, 0.8, INK.lightened(0.08), Finish.HAIR, 0.7, 4)
			s.rod(knee.x, knee.y, (11.0 + i % 2 * 2) * side, -5.0 + i * 5.4, 4, 0.7, INK, Finish.HAIR, 0.3, 0)
	s.ball(0, 5, 1, Vector3(5.0, 6.2, 5), Color(0.18, 0.14, 0.13), Finish.HAIR)
	s.stain()
	for i: int in 3:
		s.ball(0, 2.0 + i * 3.2, 6, Vector3(2.6 - i * 0.6, 0.9, 3), Color(0.72, 0.56, 0.34), Finish.HAIR)
	s.fresh()
	s.ball(0, -2, 1, Vector3(3.6, 3.4, 3.4), Color(0.20, 0.16, 0.14), Finish.HAIR)
	for i: int in 4:
		s.ball(-1.8 + i * 1.2, -3.0 - absf(1.5 - i) * 0.5, 4.0, Vector3(0.6, 0.6, 0.5), Color(0.8, 0.2, 0.1), Finish.GLASS)


static func _dachshund(p: ScenePainter, awake: bool) -> void:
	p.room(Color(0.42, 0.34, 0.27), -70, Color(0.34, 0.27, 0.22), Finish.PLASTER, Finish.WOOD)
	p.stage("stube", func(s: StageModel) -> void:
		s.box(-88, -186, 42, 76, -8, 10, Color(0.32, 0.20, 0.12), Finish.WOOD, 2.0)
		s.slab(-67, -190, -11, Vector3(24, 3, 8), Color(0.38, 0.24, 0.14), Finish.WOOD, 1.0)
		s.plate(-67, -160, -7, 14, 1.4, FigureModel.BRASS)
		s.plate(-67, -160, -6, 12, 1.4, LINEN, Finish.SHELL)
		for i: int in 12:
			var way: Vector2 = Vector2.from_angle(i * TAU / 12.0)
			s.rod(-67 + way.x * 9, -160 + way.y * 9, -67 + way.x * 10.6, -160 + way.y * 10.6, -4.6, 0.5, INK)
		s.rod(-67, -160, -67, -168, -4, 0.8, INK, Finish.METAL, 0.4)
		s.rod(-67, -160, -61, -157, -4, 0.9, INK, Finish.METAL, 0.4)
		s.box(-82, -142, 30, 28, -7, 3, INK, Finish.GLASS, 1.0)
		s.rod(-67, -142, -62, -124, -5, 0.7, FigureModel.BRASS)
		s.ball(-62, -122, -5, Vector3(4, 4, 1.4), FigureModel.BRASS, Finish.METAL)
		s.box(-20, -178, 92, 64, -14, 3, Color(0.46, 0.28, 0.16), Finish.WOOD, 1.4)
		for i: int in 3: # Dogs who were here before.
			s.box(-14 + i * 28, -170, 24, 32, -11, 3, Color(0.68, 0.54, 0.28), Finish.METAL, 1.4)
			s.box(-11 + i * 28, -167, 18, 26, -10, 3, Color(0.40, 0.46, 0.42), Finish.CLOTH, 0.4)
			s.ball(-2 + i * 28, -150, -7, Vector3(5, 5.6, 2), [Color(0.44, 0.26, 0.14), Color(0.20, 0.15, 0.12), Color(0.62, 0.42, 0.24)][i], Finish.HAIR)
			for x: float in [-1.0, 1.0]:
				s.ball(-2 + i * 28 + 5 * x, -150, -6.4, Vector3(2, 4.4, 1.4), [Color(0.36, 0.20, 0.10), Color(0.14, 0.10, 0.08), Color(0.52, 0.34, 0.18)][i], Finish.HAIR)
				s.ball(-2 + i * 28 + 2 * x, -152, -4.8, Vector3(0.7, 0.7, 0.5), INK, Finish.GLASS)
			s.ball(-2 + i * 28, -147, -4.6, Vector3(1.4, 1.0, 0.8), INK, Finish.GLASS)
		s.slab(0, -16, 0, Vector3(80, 18, 1.4), Color(0.46, 0.18, 0.16), Finish.CLOTH, 1.0, Vector3(-0.5, 0, 0))
		s.stain()
		for y: float in [-28.0, -6.0]:
			s.box(-90, y, 180, 3, 60, 120, Color(0.80, 0.66, 0.40), Finish.CLOTH, 0.0))
	p.shadow(0, -14, 80, 10)
	p.bones("flat", {"coat": "#8a6a5a", "trousers": "#4a4a50", "shoes": "#a8402c"}, 4, -24, 2.6, -0.15)
	var nod: float = 0.10 * p.sway(5.0) if awake else 0.0
	p.thing("dachshund", 4, -44 if not awake else -30, 2.5, -1.05, nod + (0.0 if awake else 0.06), Color(0.50, 0.28, 0.13))
	if awake:
		p.piece("knochen", func(s: StageModel) -> void:
			s.rod(-14, 0, 14, 0, 0, 2.8, ScenePainter.BONE, Finish.SHELL)
			s.melt(2.0)
			for x: float in [-15.0, 15.0]:
				s.ball(x, -3, 0, Vector3(4.6, 3.8, 4), ScenePainter.BONE, Finish.SHELL)
				s.ball(x, 3, 0, Vector3(4.6, 3.8, 4), ScenePainter.BONE, Finish.SHELL), -62, -18, Vector3(22, 10, 10), 1.0, 0.3)


static func _water(p: ScenePainter, top: float, color: Color) -> void:
	p.stage("wasser|%.0f|%s" % [top, color.to_html()], func(s: StageModel) -> void:
		s.slab(0, top / 2.0 + 2.0, -20, Vector3(94, -top / 2.0 + 6.0, 2), color, Finish.WATER, 0.4, Vector3(-0.45, 0, 0)))


static func _boat(p: ScenePainter, taken: bool) -> void:
	p.sky(Color(0.18, 0.20, 0.24), Color(0.55, 0.42, 0.30), -112, Color(0.20, 0.27, 0.27))
	p.stage("donauufer", func(s: StageModel) -> void:
		for i: int in 7:
			s.ball(-90 + i * 30, -110, -40, Vector3(22, 8 + i % 3 * 5, 10), Color(0.24, 0.22, 0.14).lightened(0.03 * (i % 3)), Finish.GRASS)
		for i: int in 5:
			var x: float = -78.0 + i * 37.0
			s.rod(x, -112, x + 2, -136 - i % 2 * 8, -38, 1.4, Color(0.18, 0.13, 0.10), Finish.WOOD, 0.4)
			s.rod(x + 1, -122, x + 9, -134, -38, 0.8, Color(0.18, 0.13, 0.10), Finish.WOOD, 0.3))
	_water(p, -110, Color(0.24, 0.33, 0.33))
	for i: int in 9:
		var y: float = -106.0 + i * 12.0
		var x: float = 8.0 * p.sway(0.7, i)
		p.line(-70 + (i * 37) % 90 + x, y, -40 + (i * 37) % 90 + x, y, Color(0.70, 0.62, 0.45, 0.35), 1.2)
	p.place(Vector2(0, 2.0 * p.sway(0.9)), 0.02 * p.sway(0.7))
	p.shadow(0, -8, 84, 8)
	p.stage("kahn", func(s: StageModel) -> void:
		var dark: Color = WOOD.darkened(0.18)
		for i: int in 5:
			s.box(-72 + i * 4, -78 + i * 12, 144 - i * 8, 13, -6 + i, 4, WOOD.lightened(0.04 + 0.03 * (i % 2)), Finish.WOOD, 0.8)
		for side: float in [-1.0, 1.0]:
			s.rod(80 * side, -90, 58 * side, -14, 4, 5.0, dark, Finish.WOOD, 5.0)
			s.rod(73 * side, -84, 53 * side, -20, 8, 2.0, WOOD.lightened(0.1), Finish.WOOD)
			s.hoop(82 * side, -58, 8, 5, 1.2, STEEL)
		s.rod(-58, -14, 58, -14, 6, 5.4, dark, Finish.WOOD)
		s.box(-78, -96, 156, 20, 9, 7, WOOD.lightened(0.20), Finish.WOOD, 1.6)
		for i: int in 4:
			s.ball(-74 + i % 2 * 148, -92 + i / 2 * 12, 9.6, Vector3(1.4, 1.4, 1), STEEL, Finish.METAL)
		s.box(-66, -56, 132, 5, 5, 12, WOOD.lightened(0.12), Finish.WOOD, 1.2)
		s.box(-60, -26, 120, 5, 8, 14, WOOD.lightened(0.02), Finish.WOOD, 1.2)
		s.rod(62, -96, 34, -22, 14, 2.0, WOOD.lightened(0.28), Finish.WOOD) # An oar, one is enough for going round in circles.
		s.slab(30, -13, 15, Vector3(6, 12, 1.2), Color(0.74, 0.28, 0.18), Finish.WOOD, 1.0, Vector3(0, 0, -0.36)))
	p.words(Language.t("Bis Wien, einfache Fahrt"), 0, -82, 9, INK, 140)
	p.glow(-36, -46, 40, Color(1.0, 0.72, 0.3, 0.20 + 0.04 * p.sway(7.0)))
	p.thing("lantern", -38, -28, 1.9, 0.4, 0.0, Color(0.34, 0.30, 0.24))
	if not taken:
		p.stage("proviant", func(s: StageModel) -> void:
			var wool: Color = Color(0.40, 0.44, 0.29)
			s.rod(-10, -40, 17, -44, 18, 10, wool, Finish.CLOTH)
			s.plate(17, -44, 18, 1, 1, wool)
			for x: float in [-6.0, 11.0]:
				s.rod(x, -51 - x * 0.14, x + 2, -32 - x * 0.14, 27, 1.5, Color(0.62, 0.48, 0.28), Finish.LEATHER)
				s.box(x - 1, -45, 5, 5, 30, 2, FigureModel.BRASS, Finish.METAL, 0.8)
			for x: float in [38.0, 53.0]: # His boots.
				var hide: Color = Color(0.32, 0.20, 0.12)
				s.rod(x, -57, x, -39, 16, 5.0, hide, Finish.LEATHER, 5.4)
				s.melt(2.0)
				s.ball(x + 4, -36, 18, Vector3(9, 4.6, 5.4), hide, Finish.LEATHER)
				s.fresh()
				s.box(x - 5, -34, 18, 3, 24, 12, INK, Finish.LEATHER, 1.0)
				s.drum(x, -62, 16, 4.0, 1.4, INK, Finish.LEATHER)
				for i: int in 3:
					s.rod(x - 2.6, -52 + i * 5, x + 2.6, -50 + i * 5, 21, 0.6, LINEN, Finish.CLOTH))
	p.place()


static func _border(p: ScenePainter, open: bool) -> void:
	p.town(-80)
	for i: int in 3:
		p.shadow(14, -50 + i * 20, 46, 5)
		p.bones("flat", {"coat": ["#6a5a4a", "#7a3a3a", "#4a5a6a"][i], "trousers": "#38343a", "shoes": "#2a2018"}, 14, -52 + i * 20, 1.7, 0.1)
	p.thing("bowl", -2, -40, 1.5, 0.0, 0.0, Color(0.80, 0.80, 0.76))
	var blue: Color = Color(0.20, 0.44, 0.76)
	p.stage("grenzpfosten", func(s: StageModel) -> void:
		s.box(-63, -166, 8, 160, 0, 8, LINEN, Finish.WOOD, 1.0)
		s.stain()
		for i: int in 5:
			s.slab(-59, -146 + i * 30, 0, Vector3(9, 6, 9), blue, Finish.WOOD, 0.0, Vector3(0, 0, 0.6))
		s.fresh()
		s.ball(-59, -4, 0, Vector3(16, 5, 9), Color(0.34, 0.31, 0.27), Finish.ROCK)
		s.rod(48, -150, 48, -6, 0, 2.4, STEEL.darkened(0.2))
		s.ball(48, -5, 0, Vector3(9, 3, 6), Color(0.34, 0.31, 0.27), Finish.ROCK)
		s.rod(42, -144, 50, -144, 3, 6, STEEL.darkened(0.1))
		s.rod(50, -144, 66, -144, 3, 5, STEEL, Finish.METAL, 18, 8)
		s.carve(0.6)
		s.rod(56, -144, 74, -144, 6, 4, INK, Finish.METAL, 19, 13)
		s.fresh()
		s.ball(60, -144, 9, Vector3(5, 5, 5), INK, Finish.METAL)
		s.rod(48, -140, 52, -100, 2, 0.8, INK, Finish.LEATHER)
		s.box(43, -92, 12, 16, 4, 6, Color(0.40, 0.44, 0.36), Finish.METAL, 1.4))
	p.board(-82, -190, 118, 40, LINEN, blue)
	p.words(Language.t("GRENZE"), -23, -172, 15, INK, 114)
	p.words("Freistaat Bayern", -23, -158, 9, INK, 114)
	for i: int in 9:
		var x: float = 36.0 + i * 6.0
		p.piece("perle|%d" % (i % 2), func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(4, 4, 4), blue.lightened(0.1) if i % 2 == 0 else Color(0.95, 0.95, 0.93), Finish.GLASS), x, -122 + 9.0 * sin(i * PI / 8.0) + p.sway(2.0, i) * 0.6, Vector3(5, 5, 5))
	if p.talking or fmod(p.time, 2.0) < 1.0:
		for i: int in 3:
			p.canvas.draw_arc(Vector2(66, -143), 8.0 + i * 5.0, -2.4, 2.4, 14, Color(1, 0.9, 0.6, 0.7 - i * 0.2), 1.6)
	p.piece("schranke", func(s: StageModel) -> void:
		s.rod(-14, 0, 150, 0, 0, 4.2, LINEN, Finish.SHELL, 3.4)
		s.stain()
		for i: int in 6:
			s.box(-2 + i * 28.0, -8, 14, 16, 10, 20, RED, Finish.SHELL, 0.0)
		s.fresh()
		s.box(-26, -9, 16, 18, 6, 12, STEEL.darkened(0.3), Finish.METAL, 2.0)
		s.plate(0, 0, 6, 7, 2, INK), -60, -60, Vector3(156, 14, 14), 1.0, -0.5 if open else 0.0)


static func _ward(p: ScenePainter) -> void:
	p.room(Color(0.54, 0.61, 0.57), -48, Color(0.38, 0.40, 0.39), Finish.PLASTER, Finish.TILES)
	p.stage("station", func(s: StageModel) -> void:
		s.box(-94, -100, 188, 5, -13, 5, Color(0.40, 0.52, 0.47), Finish.WOOD, 2.0)
		s.box(-94, -94, 188, 44, -16.4, 3, Color(0.46, 0.55, 0.51), Finish.TILES, 0.3)
		s.rod(-82, -168, -82, -40, -9, 1.2, STEEL)
		s.rod(-90, -166, -74, -166, -9, 0.9, STEEL)
		s.box(-91, -162, 13, 20, -6, 4, Color(0.80, 0.88, 0.84), Finish.GLASS, 3.0)
		s.rod(-84, -142, -80, -90, -7, 0.6, Color(0.80, 0.88, 0.84), Finish.GLASS))


static func _halm(p: ScenePainter, node: String) -> void:
	_ward(p)
	# A picture of what used to be out there.
	p.stage("aussicht", func(s: StageModel) -> void:
		s.box(-24, -188, 92, 74, -11, 4, LINEN.darkened(0.05), Finish.WOOD, 2.0)
		s.carve(0.5)
		s.box(-18, -182, 80, 62, -8, 5, INK, Finish.WOOD, 0.5)
		s.fresh()
		s.box(-18, -182, 80, 62, -14, 1.4, Color(0.78, 0.56, 0.32), Finish.CLOTH, 0.3)
		s.plate(44, -160, -13, 7, 0.6, Color(1.0, 0.82, 0.46), Finish.GLOW)
		s.box(-18, -130, 80, 12, -12, 1.6, Color(0.30, 0.22, 0.17), Finish.PLASTER, 0.4)
		for i: int in 8:
			var high: float = 8.0 + Painter.noise(Vector2i(i, 4)) * 12.0
			s.box(-17 + i * 10, -130 - high, 9, high + 6, -11.6 - i % 2, 2, Color(0.36, 0.25, 0.19).lightened(0.04 * (i % 3)), Finish.PLASTER, 0.3)
		s.box(8, -166, 9, 44, -11, 2, Color(0.30, 0.22, 0.18), Finish.MASONRY, 0.3)
		s.rod(12.5, -166, 12.5, -178, -12, 3.0, Color(0.30, 0.22, 0.18), Finish.PLASTER, 0.4)
		s.box(20.5, -182, 3, 62, -10, 3, LINEN.darkened(0.08), Finish.WOOD, 0.8)
		s.box(-18, -152, 80, 3, -10, 3, LINEN.darkened(0.08), Finish.WOOD, 0.8))
	var look: Dictionary = Content.unit("halm")["look"]
	var suit: Color = PersonModel.color_of(look, "coat", "#3a4250")
	if node == "leer":
		_bed(p, 0, -20, 1.15, Color(0.50, 0.62, 0.66))
		var peep: float = maxf(0.0, p.sway(2.0)) * 3.0
		p.piece("spatz", _bird.bind(Color(0.46, 0.32, 0.20), Color(0.70, 0.62, 0.50), Color(0.32, 0.20, 0.13)), -53, -84 - peep, Vector3(14, 14, 8), 1.2)
		p.stage("nest", func(s: StageModel) -> void:
			s.ball(-53, -76, 16, Vector3(17, 7, 9), Color(0.48, 0.42, 0.30), Finish.HAIR)
			for i: int in 22:
				var t: float = Painter.noise(Vector2i(i, 1))
				s.rod(-69 + i * 1.4, -74 - t * 6, -62 + i * 1.3, -80 + t * 8, 20 + t * 5, 0.6, Color(0.76, 0.68, 0.48).darkened(0.3 * t), Finish.WOOD, 0.3))
		return
	if node in ["start", "ruetteln", "spritze"]:
		_bed(p, 0, -20, 1.15, Color(0, 0, 0, 0))
		var mumble: float = maxf(0.0, p.sway(6.0)) * 0.7 if fmod(p.time, 4.0) < 1.6 else 0.0
		p.head(look, -39, -78, 2.0, 0.7, -1.25, {"mouth": mumble} if mumble > 0.0 and fmod(p.time, 0.4) < 0.2 else {"blink": true})
		p.stage("schlafwandler", func(s: StageModel) -> void:
			s.ball(-4, -78, 14, Vector3(31, 12, 12), suit, Finish.CLOTH)
			s.melt(4.0)
			s.ball(20, -74, 14, Vector3(16, 9, 11), suit.darkened(0.1), Finish.CLOTH)
			s.fresh()
			for z: float in [8.0, 18.0]:
				s.rod(20, -75, 62, -74 - (18 - z) * 0.4, z, 7.4, suit.darkened(0.25), Finish.CLOTH, 5.4)
			s.rod(-20, -84, 0, -74, 25, 5.4, suit.lightened(0.04), Finish.CLOTH, 4.6)
			s.melt(1.5)
			s.rod(0, -74, 14, -82, 25, 4.6, suit.lightened(0.04), Finish.CLOTH, 4.0)
			s.fresh()
			s.ball(17, -84, 25, Vector3(5, 3.6, 3.4), Color(0.80, 0.60, 0.46), Finish.SKIN)
			s.box(-31, -90, 7, 14, 24, 14, LINEN, Finish.CLOTH, 2.0)
			s.slab(-18, -87, 24, Vector3(10, 2.6, 1.2), RED.darkened(0.15), Finish.CLOTH, 0.8, Vector3(0, 0, -0.25))
			for i: int in 3:
				s.ball(-12 + i * 9, -89 + absf(i - 1.0), 21, Vector3(1.2, 1.2, 1.0), INK, Finish.SHELL))
		# The soles of somebody who has walked a great deal in his sleep.
		for i: int in 2:
			p.piece("sohle", _sole, 66.0 + i * 9.0, -79 - i * 4, Vector3(9, 19, 17))
		if fmod(p.time, 4.0) < 1.6:
			p.words("Moment mal …", -36, -112, 11, INK, 90)
	else:
		_bed(p, 0, -20, 1.15, Color(0.50, 0.62, 0.66))
		p.person(look, 4 + p.sway(18.0) * 0.5, -10, 2.5, -0.15, 0.0, {"ready": true, "mouth": 0.4 + 0.6 * absf(p.sway(8.0)) if p.talking or node == "wach" else 0.0})
	p.sheet(53, -40, 50, 24, 0.0, ScenePainter.PAPER.lightened(0.15))
	p.words("Halm, F.", 53, -42, 8, INK, 48)
	p.words(Language.t("nicht freiwillig"), 53, -33, 6, RED, 48)


static func _sole(s: StageModel) -> void:
	var skin: Color = Color(0.82, 0.60, 0.46)
	s.ball(0, 7, 0, Vector3(5.4, 6.4, 5), skin, Finish.SKIN)
	s.melt(4.0)
	s.ball(-0.6, -5, 0, Vector3(7, 7.4, 4.6), skin, Finish.SKIN)
	s.fresh()
	for t: int in 5:
		s.ball(-5.4 + t * 2.7, -13.4 + absf(t - 1.0) * 1.1, 1.4, Vector3(2.2 - t * 0.2, 2.7 - t * 0.2, 2.4), skin, Finish.SKIN)
	for i: int in 4: # Blisters, dirt and a thumbtack.
		s.ball(-3.4 + i % 2 * 5, -7 + i * 5, 4.4, Vector3(1.8, 1.5, 0.9), Color(0.72, 0.34, 0.28), Finish.WET)
	s.ball(3, -3, 5, Vector3(1.4, 1.4, 0.7), STEEL.lightened(0.2), Finish.METAL)


static func _bird(s: StageModel, back: Color, belly: Color, cap: Color) -> void:
	s.ball(0, 0, 0, Vector3(5.4, 5.0, 5), belly, Finish.HAIR)
	s.ball(-2, -1, -1, Vector3(5, 4.4, 5), back, Finish.HAIR)
	s.ball(1, -6.4, 1, Vector3(4.2, 3.8, 4), belly.lightened(0.3), Finish.HAIR)
	s.stain()
	s.ball(1, -9.4, 1, Vector3(5, 2.2, 5), cap, Finish.HAIR)
	s.box(-6, -7.2, 16, 1.4, 8, 14, INK, Finish.HAIR, 0.0)
	s.fresh()
	s.rod(4.8, -6, 7.6, -5.4, 2, 0.9, INK, Finish.SHELL, 0.2)
	s.ball(3.4, -6.8, 3.9, Vector3(0.7, 0.7, 0.6), Color(0.02, 0.02, 0.02), Finish.GLASS)
	s.rod(-5, -1, -10, 1, -1, 1.5, back.darkened(0.1), Finish.HAIR, 0.7)


static func _suitcase(s: StageModel) -> void:
	var hide: Color = Color(0.44, 0.25, 0.14)
	s.box(-22, -29, 44, 29, 8, 16, hide, Finish.LEATHER, 3.0)
	for x: float in [-1.0, 1.0]:
		s.box(13 * x - 2, -30, 4, 31, 9, 18, hide.darkened(0.35), Finish.LEATHER, 0.8)
		s.box(13 * x - 2.6, -20, 5.2, 5, 10.4, 3, FigureModel.BRASS, Finish.METAL, 1.0)
		for y: float in [-26.0, -3.0]:
			s.slab(20 * x, y, 6, Vector3(3.4, 3.6, 3.6), hide.darkened(0.45), Finish.LEATHER, 1.4)
	s.rod(-8, -29, -6, -35, 0, 1.4, hide.darkened(0.45), Finish.LEATHER)
	s.rod(-6, -35, 6, -35, 0, 1.6, hide.darkened(0.45), Finish.LEATHER)
	s.rod(6, -35, 8, -29, 0, 1.4, hide.darkened(0.45), Finish.LEATHER)


static func _sleepers(p: ScenePainter, node: String) -> void:
	_ward(p)
	var up: bool = node in ["wach", "emma"]
	var gone: bool = node == "leer"
	var skins: Array = ["#e2b594", "#b07a58", "#d8a982", "#e6bfa0"]
	var hairs: Array = ["#8a8478", "#2a1c14", "#b88a3a", "#6a4a2a"]
	var blue: Color = Color(0.50, 0.62, 0.66)
	for row: int in 2:
		for i: int in 2 + row % 2:
			var x: float = -52.0 + i * 74.0 + row * 24.0
			var y: float = -96.0 + row * 26.0
			_bed(p, x, y, 0.5, blue if gone else Color(0, 0, 0, 0))
			var look: Dictionary = {"kind": "person", "coat": "#8a9a94", "hat": "", "skin": skins[(i + row) % 4], "hair": hairs[(i * 2 + row) % 4]}
			if up:
				p.cut = 24.0
				p.person(look, x - 10, y + 6, 0.95, 0.3)
				p.cut = -14.0
				_cover(p, x, y, 0.5, blue, false)
			elif not gone:
				_lying(p, x, y, 0.5, look, blue, {"blink": true})
	var emma: Dictionary = Content.unit("emma")["look"]
	var woman: Dictionary = {"kind": "person", "coat": "#4a5a7a", "hat": "", "skin": "#d8a982", "hair": "#5a3a24", "hairdo": "bun", "wear": "scarf"}
	var rose: Color = Color(0.62, 0.42, 0.46)
	if up:
		p.person(emma, -30, -2, 2.4, 0.2, 0.0, {"mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
		if node == "emma":
			p.person(woman, 18, -2, 2.3, -0.2)
			p.piece("koffer", _suitcase, 58, -4, Vector3(28, 40, 6), 0.9)
		else:
			_bed(p, 46, -4, 0.75, rose)
		return
	_bed(p, 0, -6, 1.1, rose if gone else Color(0, 0, 0, 0))
	if gone:
		p.piece("koffer", _suitcase, 18, -53, Vector3(28, 40, 6), 1.15)
		p.sheet(18, -69, 32, 16, 0.03, ScenePainter.PAPER.lightened(0.15))
		p.words(Language.t("Bitte Bonbon"), 18, -68, 6, INK, 32)
		p.stage("bonbons", func(s: StageModel) -> void:
			for i: int in 4:
				var color: Color = [RED, Color(0.85, 0.72, 0.2), TEAL, LINEN][i]
				var y: float = -57.0 - i % 2 * 3
				s.ball(-32 + i * 8, y, 20, Vector3(3.2, 2.6, 2.6), color, Finish.GLASS)
				for side: float in [-1.0, 1.0]:
					s.rod(-32 + i * 8 + 3 * side, y, -32 + i * 8 + 5 * side, y - 0.6, 20, 0.6, color, Finish.CLOTH, 1.8))
		return
	# Two in one picture: the hand between the beds is the point.
	_lying(p, 0, -6, 1.1, emma, rose, {"blink": true})
	var sleeve: Color = PersonModel.color_of(emma, "coat", "#c25a4a")
	var small: Color = PersonModel.color_of(emma, "skin", "#e6bfa0")
	p.stage("haende", func(s: StageModel) -> void:
		s.rod(-14, -60, -8, -50, 30, 5.0, sleeve, Finish.CLOTH, 5.4)
		s.rod(-8, -50, 9, -29, 30, 3.4, small, Finish.SKIN, 2.4)
		s.ball(11, -27, 31, Vector3(5, 4.4, 4), small, Finish.SKIN)
		s.rod(70, 2, 28, -20, 31, 8, Color(0.29, 0.35, 0.50), Finish.CLOTH, 6)
		s.rod(27, -21, 21, -23, 32, 4.0, Color(0.80, 0.60, 0.46), Finish.SKIN)
		s.ball(17, -24, 33, Vector3(6, 5.4, 4.4), Color(0.80, 0.60, 0.46), Finish.SKIN)
		for i: int in 4:
			s.rod(15 + i * 1.4, -27 + i * 2.2, 7 + i * 1.2, -28.4 + i * 2.6, 36, 1.5, Color(0.82, 0.62, 0.48), Finish.SKIN, 1.2))


# --- Faith and height ---------------------------------------------------------


static func _altar(p: ScenePainter, taken: bool) -> void:
	p.fade(-200, 2, Color(0.10, 0.09, 0.12), Color(0.24, 0.20, 0.20))
	p.stage("chor", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 150, -14, 6, Color(0.40, 0.36, 0.34), Finish.MASONRY, 0.4)
		s.carve(0.5)
		for i: int in 3:
			s.box(-66 + i * 50, -170, 32, 76, -8, 9, INK, Finish.MASONRY, 0.4)
			s.slab(-50 + i * 50, -170, -13, Vector3(11.4, 11.4, 5), INK, Finish.MASONRY, 0.4, Vector3(0, 0, PI / 4.0))
		s.fresh()
		for i: int in 3:
			var x: float = -50.0 + i * 50.0
			var glass: Color = [Color(0.22, 0.38, 0.72), Color(0.76, 0.26, 0.18), Color(0.24, 0.56, 0.36)][i]
			s.box(x - 16, -188, 32, 96, -19, 1.4, glass.darkened(0.2), Finish.GLASS, 0.2)
			s.stain()
			for k: int in 5:
				s.slab(x - 8 + k % 2 * 16, -176 + k * 19, -18, Vector3(8, 9, 4), glass.lerp([Color(0.9, 0.75, 0.3), Color(0.5, 0.2, 0.5), Color(0.9, 0.9, 0.8)][(k + i) % 3], 0.45), Finish.GLASS, 0.0)
			s.fresh()
			s.plate(x, -160, -17, 9, 0.8, Color(0.94, 0.76, 0.32), Finish.GLASS)
			s.hoop(x, -160, -16, 9, 1.0, INK)
			s.rod(x, -190, x, -92, -16, 1.1, INK)
			for k: int in 4:
				s.rod(x - 16, -172 + k * 20, x + 16, -172 + k * 20, -16, 0.9, INK)
		for x: float in [-25.0, 25.0]:
			s.rod(x, -206, x, -60, -8, 4.4, Color(0.46, 0.42, 0.38), Finish.PLASTER)
			s.box(x - 7, -84, 14, 28, -5, 9, Color(0.46, 0.42, 0.38), Finish.PLASTER, 1.4))
	for i: int in 3:
		p.glow(-50 + i * 50, -140, 40, [Color(0.3, 0.5, 1.0, 0.18), Color(1.0, 0.4, 0.2, 0.18), Color(0.3, 1.0, 0.5, 0.14)][i])
	p.stage("altar", func(s: StageModel) -> void:
		var stone: Color = Color(0.74, 0.70, 0.62)
		var lace: Color = Color(0.93, 0.91, 0.85)
		s.box(-92, -62, 184, 68, 6, 16, stone, Finish.PLASTER, 1.6)
		s.slab(0, -66, 6, Vector3(88, 12, 2.6), lace, Finish.CLOTH, 1.0, Vector3(-0.75, 0, 0))
		s.box(-88, -58, 176, 11, 17, 4, lace, Finish.CLOTH, 1.6)
		for i: int in 10:
			s.ball(-80 + i * 17.8, -47, 15.6, Vector3(9.2, 7, 1.6), lace, Finish.CLOTH)
			s.stain()
			s.ball(-80 + i * 17.8, -45, 18, Vector3(2.4, 2.4, 3), stone.darkened(0.5), Finish.CLOTH)
			s.fresh()
		s.box(-3, -36, 6, 34, 9, 4, Color(0.62, 0.46, 0.20), Finish.METAL, 1.4)
		s.box(-11, -28, 22, 6, 9, 4, Color(0.62, 0.46, 0.20), Finish.METAL, 1.4)
		s.ball(56, -64, 16, Vector3(28, 6, 10), Color(0.52, 0.12, 0.17), Finish.CLOTH) # Relics from the snack bar.
		for x: float in [30.0, 82.0]:
			s.ball(x, -62, 18, Vector3(2.4, 2.4, 2.4), Color(0.86, 0.68, 0.26), Finish.HAIR)
		for i: int in 9:
			var at: Vector2 = Vector2(37 + (i % 5) * 9 + (i / 5) * 4, -69 + (i / 5) * 5)
			var way: Vector2 = Vector2(0, -5).rotated(0.7 * sin(i * 3.0))
			s.rod(at.x - way.x, at.y - way.y, at.x + way.x, at.y + way.y, 22 + i / 5 * 4, 1.1, ScenePainter.BONE, Finish.SHELL)
			s.ball(at.x + way.x, at.y + way.y, 22 + i / 5 * 4, Vector3(2.0, 1.7, 1.7), ScenePainter.BONE, Finish.SHELL)
			s.ball(at.x - way.x, at.y - way.y, 22 + i / 5 * 4, Vector3(1.8, 1.5, 1.6), ScenePainter.BONE, Finish.SHELL)
		if taken:
			s.ball(-14, -62, 17, Vector3(27, 3.4, 9), Color(0.72, 0.69, 0.62), Finish.CLOTH)
			s.ball(-14, -63.4, 18, Vector3(14, 3, 6), lace.lightened(0.2), Finish.CLOTH)
		s.box(-93, -70, 1, 1, 0, 1, stone, Finish.PLASTER, 0.2))
	if taken:
		_candle(p, -14, -64)
	else:
		p.glow(-14, -86, 44, Color(1.0, 0.75, 0.3, 0.20 + 0.04 * p.sway(1.4)))
		p.thing("plug", -30, -68, 1.9, 0.5, 1.1, Color(0.17, 0.17, 0.19))
	_candle(p, -70, -62)
	p.canvas.draw_arc(Vector2(56, -68), 29, PI, TAU, 24, Color(0.85, 0.95, 1.0, 0.75), 1.6)
	p.oval(56, -70, 28, 26, Color(0.85, 0.95, 1.0, 0.08))
	p.path([40, -84, 46, -90, 52, -93], Color(1, 1, 1, 0.8), 2.4)


static func _candle(p: ScenePainter, x: float, y: float) -> void:
	p.piece("kerze", func(s: StageModel) -> void:
		var wax: Color = Color(0.95, 0.91, 0.79)
		s.drum(0, -3, 0, 7, 3, FigureModel.BRASS, Finish.METAL, 1.0)
		s.rod(0, -32, 0, -2, 0, 3.6, wax, Finish.SHELL, 4.0)
		s.melt(1.0)
		for i: int in 4:
			s.rod(-3 + i * 2, -32, -3.2 + i * 2.1, -24 + (i * 7) % 11, 2.6, 0.9, wax, Finish.SHELL, 1.4)
		s.fresh()
		s.rod(0, -34, 0.4, -37, 0, 0.5, INK, Finish.CLOTH), x, y, Vector3(9, 40, 4))
	p.glow(x, y - 42, 22, Color(1.0, 0.7, 0.25, 0.4))
	p.oval(x + 0.6 * p.sway(8.0), y - 41, 2.6, 6 + p.sway(11.0), Color(1.0, 0.72, 0.26))
	p.oval(x + 0.4 * p.sway(8.0), y - 39.6, 1.5, 3.6, Color(1.0, 0.95, 0.72))


static func _tower(p: ScenePainter, node: String) -> void:
	if node in ["aussicht", "geschafft", "oben"]:
		p.fade(-200, -116, Color(0.24, 0.22, 0.24), Color(0.76, 0.55, 0.32))
		p.glow(-40, -124, 60, Color(1.0, 0.75, 0.4, 0.4))
		p.stage("ulm_von_oben", func(s: StageModel) -> void:
			s.slab(0, -50, -40, Vector3(96, 68, 2), Color(0.42, 0.36, 0.25), Finish.ROCK, 0.4, Vector3(-0.35, 0, 0))
			s.rod(-94, -96, -30, -102, -30, 5, Color(0.42, 0.58, 0.60), Finish.WATER, 4)
			s.melt(2.0)
			s.rod(-30, -102, 20, -92, -30, 4, Color(0.42, 0.58, 0.60), Finish.WATER, 4)
			s.rod(20, -92, 94, -106, -30, 4, Color(0.42, 0.58, 0.60), Finish.WATER, 3)
			s.fresh()
			s.box(44, -130, 34, 12, -36, 8, Color(0.34, 0.27, 0.21), Finish.PLASTER, 0.5)
			for i: int in 3:
				s.drum(50 + i * 11, -142 + i * 3, -38, 3, 14, Color(0.40, 0.32, 0.25), Finish.PLASTER, 0.4)
			for i: int in 46:
				var x: float = -84.0 + (i * 47) % 172
				var y: float = -84.0 + (i * 29) % 67
				if Vector2((x - 2) / 38.0, (y + 48) / 23.0).length() < 1.1:
					continue
				var red: Color = Color(0.52, 0.25, 0.16).darkened(0.12 * (i % 4))
				s.box(x - 5, y - 2, 10, 9, -16 + y * 0.2, 8, Color(0.66, 0.58, 0.46).darkened(0.1 * (i % 3)), Finish.PLASTER, 0.3)
				s.slab(x, y - 2.4, -20 + y * 0.2, Vector3(4.4, 4.4, 5.6), red, Finish.TILES, 0.3, Vector3(0.3, 0, PI / 4.0)))
		# From up here the chalk outlines make a face.
		p.oval(2, -48, 34, 20, Color(0.50, 0.46, 0.39))
		var chalk: Color = Color(0.96, 0.95, 0.90)
		for side: float in [-1.0, 1.0]:
			p.ring(2 + 11 * side, -55, 3, chalk, 1.6)
			p.line(2 + 11 * side - 4, -49, 2 + 11 * side + 4, -49, chalk, 1.6)
		p.canvas.draw_arc(Vector2(2, -48), 13, 0.35, PI - 0.35, 14, chalk, 2.0)
		p.stage("bruestung", func(s: StageModel) -> void:
			var stone: Color = Color(0.62, 0.56, 0.47)
			s.box(-94, -9, 188, 14, 10, 14, stone, Finish.MASONRY, 1.0)
			for i: int in 4:
				s.box(-73 + i * 42, -18, 20, 14, 12, 14, stone, Finish.PLASTER, 1.0)
				s.rod(-63 + i * 42, -17, -63 + i * 42, -36, 6, 7, stone.lightened(0.05), Finish.PLASTER, 1.2)
				s.ball(-63 + i * 42, -38, 6, Vector3(3.4, 2.6, 3.4), stone, Finish.PLASTER))
		return
	p.fade(-200, 2, Color(0.03, 0.03, 0.04), Color(0.26, 0.23, 0.20))
	p.stage("wendeltreppe", func(s: StageModel) -> void:
		var stone: Color = Color(0.56, 0.51, 0.44)
		for i: int in 7: # The round wall behind it.
			var a: float = -1.35 + i * 0.45
			s.slab(sin(a) * 92, -100, -cos(a) * 92 + 10, Vector3(22, 108, 2), stone.darkened(0.35), Finish.MASONRY, 0.4, Vector3(0, -a, 0))
		s.slab(-46, -128, -66, Vector3(4, 16, 4), Color(0.95, 0.70, 0.40), Finish.GLOW, 0.4, Vector3(0, 0.5, 0))
		for i: int in 16:
			var turn: float = i * 0.52 + 0.4
			var wide: float = 40.0
			s.slab(cos(turn) * wide, 4 - i * 14.0, sin(turn) * wide, Vector3(wide, 5.0, 12), stone.darkened(0.02 * i), Finish.PLASTER, 1.4, Vector3(0, -turn, 0))
			s.slab(cos(turn) * wide, -2 - i * 14.0, sin(turn) * wide, Vector3(wide + 1, 1.2, 13), stone.lightened(0.10), Finish.PLASTER, 0.8, Vector3(0, -turn, 0))
		s.rod(0, -212, 0, 10, 0, 8, stone.lightened(0.05), Finish.PLASTER))
	p.fade(-200, -90, Color(0, 0, 0, 0.75), Color(0, 0, 0, 0.0))
	p.glow(-34, -124, 46, Color(1.0, 0.75, 0.4, 0.18))
	# The other way down.
	var fall: float = fmod(p.time, 7.0)
	if fall < 0.9:
		p.person({"kind": "person", "coat": "#5a4028", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "robe": true, "hairdo": "bald"}, 54, -190 + fall * 330.0, 1.2, 0.2, 2.8 + fall, {"mouth": 1.0})
	for i: int in 3:
		var t: float = fmod(p.time * 0.13 + i * 0.33, 1.0)
		p.piece("feder", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(7, 2.4, 0.8), Color(0.78, 0.78, 0.82), Finish.HAIR)
			s.rod(-9, 0.6, 6, 0, 0.8, 0.4, LINEN, Finish.SHELL, 0.2), -60 + 20 * p.sway(1.2, i), -200 + 200 * t, Vector3(10, 4, 4), 1.0, p.sway(1.4, i))


static func _leaves(p: ScenePainter, swept: bool) -> void:
	p.town(-84)
	var soil: Array[Color] = [ScenePainter.LEAF, Color(0.66, 0.43, 0.13), Color(0.46, 0.22, 0.11), Color(0.40, 0.33, 0.16)]
	p.shadow(0, -8, 86, 10)
	var leaf: Vector3 = Vector3(6.0, 3.4, 0.7)
	if swept:
		p.bones("lap", {"coat": "#5a4a3a", "trousers": "#38343a", "hat": "#6a4a28", "hatkind": "brim"}, 0, -10, 2.5, 0.15)
		p.stage("laub_rest", func(s: StageModel) -> void:
			for i: int in 70:
				var t: float = Painter.noise(Vector2i(i, 1))
				var u: float = Painter.noise(Vector2i(i, 2))
				s.slab((t * 2.0 - 1.0) * 84, -3 - u * 14, 24 - u * 16, leaf * (0.7 + 0.4 * u), soil[i % 4].lightened(0.1 * u), Finish.LEATHER, 0.5, Vector3(-1.0 + sin(i), i * 0.7, i * 1.3))
			s.rod(66, -6, 52, -110, 10, 1.8, WOOD.lightened(0.2), Finish.WOOD) # The broom that brought it to light.
			for i: int in 9:
				s.rod(66 + (i - 4) * 0.8, -18, 67 + (i - 4) * 3.2, 2, 11 + i % 2, 1.2, Color(0.70, 0.55, 0.25), Finish.HAIR, 0.8))
	else:
		p.stage("laub_hinten", func(s: StageModel) -> void:
			StageProps.heap(s, 74, 60, soil, Finish.LEATHER, 120, leaf * 1.15))
		p.skull({"hat": "#6a4a28", "hatkind": "brim"}, 0, -40, 3.6, 0.15)
		p.thing("hand", 52, -28, 1.7, 0.3, 0.2, ScenePainter.BONE)
		p.stage("laub_vorn", func(s: StageModel) -> void:
			StageProps.heap(s, 62, 40, soil, Finish.LEATHER, 130, leaf * 1.1))
	for i: int in 5:
		var t: float = fmod(p.time * 0.2 + i * 0.2, 1.0)
		p.piece("blatt|%d" % (i % 4), func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(6.4, 3.2, 0.8), soil[i % 4], Finish.LEATHER)
			s.rod(-9, 0, 4, 0, 0.8, 0.5, soil[i % 4].darkened(0.4), Finish.WOOD, 0.2), -90 + 190 * t, -150 + i * 16 + 60 * t + 8 * p.sway(2.0, i), Vector3(10, 4, 4), 1.0, p.time * 2.0 + i)


static func _drawers(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.16, 0.13, 0.10), Color(0.24, 0.18, 0.13))
	p.stage("registratur", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -4, 6, WOOD.darkened(0.45), Finish.WOOD, 1.0)
		for y: int in 5:
			for x: int in 3:
				var open: bool = y * 3 + x == 7
				var at: Vector2 = Vector2(-82 + x * 55, -192 + y * 38)
				var z: float = 0.0
				if open:
					s.box(at.x, at.y, 53, 36, -3, 3, INK, Finish.WOOD, 0.4)
					at += Vector2(-4, 9)
					z = 16.0
					s.box(at.x + 4, at.y - 6, 53, 8, 4, 10, Color(0.24, 0.15, 0.09), Finish.WOOD, 0.4)
					# The only one that has something in it: a bottle and a pink slip.
					s.rod(at.x + 16, at.y - 8, at.x + 16, at.y + 4, 8, 4.0, Color(0.86, 0.93, 0.94), Finish.GLASS)
					s.ball(at.x + 16, at.y - 13, 8, Vector3(4.4, 3.4, 4.4), Color(0.90, 0.66, 0.32), Finish.SHELL)
					s.rod(at.x + 16, at.y - 16, at.x + 16, at.y - 19, 8, 1.6, Color(0.90, 0.66, 0.32), Finish.SHELL, 1.2)
					s.slab(at.x + 42, at.y - 3, 8, Vector3(6.6, 11, 1), Color(0.94, 0.78, 0.80), Finish.CLOTH, 0.6, Vector3(0, 0, -0.15))
				var wide: float = 61.0 if open else 53.0
				s.box(at.x, at.y, wide, 36, z + 2, 6, WOOD.lightened(0.10 if (x + y) % 2 == 0 else 0.03), Finish.WOOD, 2.0)
				s.box(at.x + wide / 2.0 - 22.5, at.y + 3.6, 45, 20, z + 3, 3, FigureModel.BRASS.darkened(0.25), Finish.METAL, 1.0)
				s.box(at.x + wide / 2.0 - 21, at.y + 5, 42, 17, z + 3.8, 3, ScenePainter.PAPER, Finish.CLOTH, 0.4)
				s.rod(at.x + wide / 2.0 - 6, at.y + 29, at.x + wide / 2.0 + 6, at.y + 29, z + 5, 1.8, FigureModel.BRASS))
	var names: Array = ["Aab", "Abt", "Baur", "Beck", "Cano", "Dorn", "Ebner", "Fink", "Gaus", "Hahn", "Ilg", "Junk", "Kolb", "Lutz", "Zyx"]
	for i: int in 15:
		var shift: Vector2 = Vector2(0, 9) if i == 7 else Vector2.ZERO
		var mid: Vector2 = Vector2(-55.5 + i % 3 * 55, -192 + i / 3 * 38) + shift
		p.words(names[i], mid.x, mid.y + 12, 7, INK, 40)
		p.words(Language.t("Nie geboren"), mid.x, mid.y + 19, 6, RED, 40)


static func _stamps(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.24, 0.20, 0.15), Color(0.36, 0.28, 0.20))
	p.stage("stempelregal", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 160, -16, 4, Color(0.44, 0.31, 0.20), Finish.BOARDS, 0.4)
		for y: int in 3:
			s.box(-86, -149 + y * 46, 172, 6, 6, 20, WOOD.darkened(0.12), Finish.WOOD, 1.2)
			for x: float in [-70.0, 66.0]:
				s.slab(x + 2, -138 + y * 46, 0, Vector3(1.6, 7, 6), STEEL.darkened(0.3), Finish.METAL, 0.8)
		for x: float in [-92.0, 86.0]:
			s.box(x, -206, 7, 162, 7, 22, WOOD.darkened(0.05), Finish.WOOD, 1.2)
		s.slab(0, -20, 6, Vector3(94, 30, 2), WOOD.lightened(0.12), Finish.WOOD, 1.0, Vector3(-0.5, 0, 0))
		s.box(62, -24, 28, 20, 26, 8, INK.lightened(0.05), Finish.METAL, 2.0)
		s.box(65, -21, 22, 13, 27, 8, Color(0.52, 0.08, 0.08), Finish.CLOTH, 1.0))
	for y: int in 3:
		for x: int in 7:
			p.thing("stamp", -72 + x * 24, -150 + y * 46, 2.0, 0.2, 0.0, [WOOD, Color(0.32, 0.18, 0.11), Color(0.58, 0.40, 0.22)][(x + y) % 3])
	var causes: Array = [Language.t("Hunger"), Language.t("Kälte"), Language.t("Neugier"), Language.t("Schwager")]
	for i: int in 4:
		var turn: float = [-0.16, 0.1, -0.08, 0.2][i]
		var at: Vector2 = Vector2(-62 + i * 34, -30 + 13 * (i % 2))
		p.place()
		p.sheet(at.x, at.y, 40, 17, turn, Color(0.93, 0.90, 0.80))
		p.place(at, turn)
		p.frame(-17, -5.5, 34, 11, RED, 1.2)
		p.words(causes[i], 0, 3.0, 8, RED, 34)
	p.place()
	# Still in its wrapping.
	p.rect(35, -94, 26, 35, Color(0.85, 0.95, 1.0, 0.22))
	p.frame(35, -94, 26, 35, Color(0.92, 0.98, 1.0, 0.7), 1.2)
	p.path([39, -90, 45, -84, 41, -75], Color(1, 1, 1, 0.75), 1.6)
	p.words(Language.t("Lebt noch"), 48, -96, 6, Color(0.6, 1.0, 0.6), 34)


static func _flagpole(p: ScenePainter, gone: bool) -> void:
	p.sky(Color(0.22, 0.28, 0.36), Color(0.76, 0.58, 0.34), -62, Color(0.36, 0.34, 0.32))
	p.glow(-52, -160, 46, Color(1.0, 0.80, 0.40, 0.5))
	p.oval(-52, -160, 15, 15, Color(1.0, 0.90, 0.62))
	p.stage("dach|%s" % gone, func(s: StageModel) -> void:
		for i: int in 7:
			var high: float = (i * 13) % 14
			s.box(-90 + i * 28, -72 - high, 25, 40, -34, 8, Color(0.44, 0.31, 0.23), Finish.PLASTER, 0.4)
			s.slab(-77.5 + i * 28, -72 - high, -36, Vector3(8.8, 8.8, 5), Color(0.44, 0.20, 0.13), Finish.TILES, 0.4, Vector3(0, 0, PI / 4.0))
			s.box(-81 + i * 28, -70 - high + 4, 6, 6, -29, 2, Color(0.10, 0.07, 0.06), Finish.GLASS, 0.3)
		s.slab(0, -26, -8, Vector3(94, 34, 2), Color(0.42, 0.40, 0.38), Finish.TILES, 0.4, Vector3(-0.35, 0, 0))
		s.box(-94, -68, 188, 18, -14, 9, Color(0.50, 0.46, 0.41), Finish.MASONRY, 1.0)
		s.box(-94, -72, 188, 6, -11, 13, Color(0.62, 0.58, 0.51), Finish.PLASTER, 1.4)
		if gone:
			s.drum(52, -32, 6, 17, 3, Color(0.30, 0.28, 0.27), Finish.METAL, 1.0)
			s.drum(52, -33, 6, 7, 2, INK, Finish.METAL, 0.6)
			for i: int in 4:
				s.ball(41 + (i % 2) * 22, -33 + (i / 2) * 2, 2 + (i / 2) * 9, Vector3(2, 1.6, 2), STEEL, Finish.METAL)
			s.rod(66, -28, 84, -20, 16, 1.4, LINEN, Finish.CLOTH)
		else:
			s.rod(52.5, -206, 52.5, -32, 6, 2.8, STEEL.lightened(0.1))
			s.drum(52, -36, 6, 15, 5, STEEL.darkened(0.3), Finish.METAL, 1.4)
			s.drum(52, -44, 6, 7, 9, STEEL.darkened(0.15), Finish.METAL, 1.4)
			for i: int in 4:
				s.ball(42 + (i % 2) * 21, -37 + (i / 2) * 2, 2 + (i / 2) * 9, Vector3(2, 1.6, 2), STEEL, Finish.METAL)
			s.box(54, -74, 5, 9, 9, 3, STEEL, Finish.METAL, 1.2)
			s.rod(56.4, -200, 57, -72, 10, 0.6, LINEN, Finish.CLOTH))
	if not gone:
		p.piece("fahne", func(s: StageModel) -> void:
			for i: int in 5: # Black over white, the colours of Ulm. The white was whiter once.
				s.slab(-4 - i * 7.4, 14 + i * 0.8, 0, Vector3(5.4, 15 - i % 2, 1.0), LINEN.darkened(0.06 * (i % 2)), Finish.CLOTH, 0.8, Vector3(0, 0.7 if i % 2 == 0 else -0.7, 0.05 * i))
				s.melt(2.0)
			s.stain()
			s.slab(-20, 8, 0, Vector3(30, 8.4, 20), INK, Finish.CLOTH, 0.0, Vector3(0, 0, -0.04))
			s.carve(0.3)
			for i: int in 3:
				s.ball(-43, 4 + i * 11, 0, Vector3(7, 3.4, 9), LINEN, Finish.CLOTH), 48, -194, Vector3(50, 6, 40), 1.0, 0.06 * p.sway(3.0))
	p.deck_chair(-28, -12, 2.2, Color(0.76, 0.50, 0.16))
	p.bones("deck", {"glasses": true, "hat": "#d8c070", "hatkind": "brim", "trousers": "#2f7a8a"}, -28, -12, 2.2, 1.1)
	p.stage("sonnenmilch", func(s: StageModel) -> void:
		s.box(27, -28, 12, 21, 28, 7, Color(0.96, 0.62, 0.14), Finish.SHELL, 3.0)
		s.drum(33, -34, 24.6, 3, 6, LINEN, Finish.SHELL, 1.0)
		s.stain()
		s.box(26, -21, 14, 9, 40, 30, LINEN, Finish.SHELL, 0.0))
	p.words("50", 33, -11, 8, INK, 12)


static func _bench(p: ScenePainter, after: bool) -> void:
	p.country(-92, Color(0.26, 0.27, 0.18))
	p.stage("weiher", func(s: StageModel) -> void:
		s.slab(0, -77, -14, Vector3(92, 16, 1.6), Color(0.28, 0.48, 0.56), Finish.WATER, 0.4, Vector3(-0.3, 0, 0))
		for i: int in 12: # Reeds
			var x: float = -86.0 + i * 5.0 + (92.0 if i > 5 else 0.0)
			s.rod(x, -66, x + 2 * sin(i * 2.0), -92 - i % 4 * 5, -8, 0.8, Color(0.42, 0.44, 0.22), Finish.GRASS, 0.4)
			if i % 3 == 0:
				s.rod(x + 2 * sin(i * 2.0), -92 - i % 4 * 5, x + 2 * sin(i * 2.0), -100 - i % 4 * 5, -8, 1.7, Color(0.34, 0.20, 0.11), Finish.HAIR))
	p.shadow(0, -10, 80, 8)
	p.piece("parkbank", StageProps.bench.bind(WOOD.lightened(0.14)), 0, -8, Vector3(82, 84, 8))
	p.bones("lap", {"coat": "#5a6a3a", "trousers": "#6a5a40", "shoes": "#3a2818", "hat": "#5a4a28", "hatkind": "brim"}, -34, -12, 2.45, 0.35)
	p.piece("foto", func(s: StageModel) -> void:
		s.box(-9, -12, 18, 22, 2, 2, Color(0.70, 0.55, 0.28), Finish.METAL, 1.0)
		s.box(-7, -10, 14, 18, 2.8, 2, Color(0.44, 0.56, 0.52), Finish.CLOTH, 0.4)
		s.ball(0, -2, 3.4, Vector3(4.4, 4.6, 1.4), Color(0.62, 0.60, 0.56), Finish.HAIR)
		s.ball(0, -1.4, 4.4, Vector3(2.9, 3.4, 1.4), ScenePainter.SKIN, Finish.SKIN)
		s.ball(0, 7, 3.2, Vector3(5.4, 4.4, 1.6), RED, Finish.CLOTH)
		for x: float in [-1.1, 1.1]:
			s.ball(x, -2, 5.8, Vector3(0.45, 0.45, 0.4), INK, Finish.GLASS)
		s.slab(5.4, -8, 4, Vector3(5, 1.0, 0.6), INK, Finish.CLOTH, 0.4, Vector3(0, 0, -PI / 4.0)), -22, -66, Vector3(13, 15, 13), 1.0, 0.12)
	if after:
		p.piece("becher|weiss", _mug.bind(LINEN), 34, -45, Vector3(22, 32, 6), 0.8)
		p.stage("herzchen", func(s: StageModel) -> void:
			s.ball(52, -47, 18, Vector3(7, 2, 4), Color(0.86, 0.72, 0.46), Finish.SKIN)
			for i: int in 3:
				s.ball(49 + i * 3, -49, 19, Vector3(1.0, 0.8, 0.8), Color(0.40, 0.22, 0.10), Finish.GLASS))
		for i: int in 2:
			p.glow(33 + i * 4 + 3 * p.sway(1.8, i), -74 - i * 9, 9, Color(1, 1, 1, 0.3))
	else:
		# Wiped clean, every day, by somebody.
		p.stage("sauber", func(s: StageModel) -> void:
			for i: int in 3:
				s.box(14, -48.2, 46, 4, 23.4 - i * 9, 7.8, WOOD.lightened(0.48), Finish.SHELL, 1.0)
			s.slab(66, -49, 16, Vector3(8, 1.6, 6), Color(0.80, 0.66, 0.30), Finish.CLOTH, 1.0, Vector3(0, 0.4, 0.05)))
		var t: float = fmod(p.time, 3.0)
		if t < 0.6:
			p.line(46 - 5, -44, 46 + 5, -44, Color(1, 1, 0.9, 1.0 - t), 1.4)
			p.line(46, -49, 46, -39, Color(1, 1, 0.9, 1.0 - t), 1.4)


static func _dent(p: ScenePainter) -> void:
	p.room(Color(0.38, 0.35, 0.31), -84, Color(0.26, 0.22, 0.19), Finish.PLASTER, Finish.WOOD)
	p.stage("delle", func(s: StageModel) -> void:
		var frame: Color = Color(0.46, 0.48, 0.48)
		s.rod(-64, -182, 64, -182, -8, 3, frame)
		s.rod(-60, -122, 60, -122, -8, 2, frame)
		for i: int in 9:
			s.rod(-56 + i * 14, -181, -56 + i * 14, -122, -8, 1.5, frame.darkened(0.1))
		for x: float in [-66.0, 66.0]:
			s.rod(x, -186, x, -90, -7, 3, frame)
			s.ball(x, -189, -7, Vector3(4.6, 4.6, 4.6), FigureModel.BRASS, Finish.METAL)
		var sheet: Color = LINEN.darkened(0.06)
		s.box(-72, -130, 144, 138, 4, 16, sheet, Finish.CLOTH, 6.0)
		s.carve(3.0)
		# The older dent has one arm more than usual.
		s.ball(28, -80, 6, Vector3(16, 21, 6), sheet, Finish.CLOTH)
		s.rod(24, -66, 26, -6, 7, 9, sheet, Finish.CLOTH, 7)
		s.rod(38, -66, 44, -8, 7, 9, sheet, Finish.CLOTH, 7)
		for y: float in [-90.0, -76.0, -62.0]:
			s.rod(38, y, 56, y + 14, 5, 5, sheet, Finish.CLOTH, 4)
		# And yours, still fresh.
		s.ball(-24, -78, 7, Vector3(16, 24, 8), sheet, Finish.CLOTH)
		for side: float in [-1.0, 1.0]:
			s.rod(-24 + 13 * side, -92, -24 + 23 * side, -60, 6, 5.4, sheet, Finish.CLOTH, 4.4)
			s.rod(-24 + 7 * side, -60, -24 + 10 * side, -8, 8, 9.4, sheet, Finish.CLOTH, 7)
		s.stain()
		s.ball(-24, -78, 0, Vector3(13, 20, 6), LINEN.darkened(0.42), Finish.CLOTH)
		s.ball(28, -80, 0, Vector3(13, 17, 5), Color(0.56, 0.47, 0.30), Finish.CLOTH)
		s.rod(26, -60, 28, -10, 0, 7, Color(0.62, 0.53, 0.36), Finish.CLOTH, 5)
		s.fresh()
		s.box(-50, -138, 100, 32, 14, 15, LINEN.lightened(0.15), Finish.CLOTH, 7.0)
		s.carve(4.0)
		s.ball(-22, -121, 16, Vector3(14, 10, 6), LINEN, Finish.CLOTH)
		s.ball(26, -121, 15, Vector3(12, 8, 4), LINEN, Finish.CLOTH)
		s.fresh()
		for i: int in 4:
			s.rod(-30 + i * 2.4, -124 + i * 3, -25 + i * 2.8, -118 + i, 10.6, 0.35, Color(0.22, 0.14, 0.08), Finish.HAIR)
		s.slab(8, 0, 12, Vector3(80, 9, 5), Color(0.40, 0.44, 0.50), Finish.CLOTH, 4.0, Vector3(0, 0, 0.05)))


static func _stores(p: ScenePainter) -> void:
	p.room(Color(0.46, 0.46, 0.41), -40, Color(0.28, 0.27, 0.25), Finish.PLASTER, Finish.TILES)
	p.stage("lager", func(s: StageModel) -> void:
		s.box(-80, -178, 100, 104, -6, 12, Color(0.36, 0.38, 0.37), Finish.METAL, 2.0)
		s.carve(0.4)
		s.box(-71, -169, 82, 90, 0, 22, INK, Finish.METAL, 0.6)
		s.fresh()
		s.box(-72, -170, 84, 92, -17, 1.4, Color(0.10, 0.10, 0.10), Finish.METAL, 0.4)
		for i: int in 3:
			s.box(-71, -142 + i * 22, 82, 3, -9, 8, Color(0.38, 0.35, 0.30), Finish.METAL, 0.6)
			for j: int in 4:
				var color: Color = [Color(0.52, 0.36, 0.22), Color(0.28, 0.40, 0.44), Color(0.44, 0.46, 0.28)][(i + j) % 3]
				if (i * 4 + j) % 5 == 1:
					s.drum(-60 + j * 19, -155 + i * 22, -11, 5, 13, color, Finish.METAL, 1.4)
				else:
					s.box(-68 + j * 19, -155 + i * 22 + j % 2 * 3, 14, 13 - j % 2 * 3, -8, 7, color, Finish.CLOTH, 1.0)
					s.box(-63 + j * 19, -155 + i * 22 + j % 2 * 3, 4, 13 - j % 2 * 3, -7.6, 2, color.lightened(0.3), Finish.CLOTH, 0.3)
		for i: int in 4: # The shutter is half way up.
			s.rod(-71, -168 + i * 4, 11, -168 + i * 4, -6, 2.2, STEEL.lightened(0.05))
		s.box(-86, -84, 112, 7, 8, 18, STEEL.lightened(0.05), Finish.METAL, 2.0)
		s.box(-82, -77, 104, 38, -4, 8, Color(0.40, 0.42, 0.40), Finish.METAL, 1.4)
		for x: float in [-76.0, 16.0]:
			for y: float in [-72.0, -44.0]:
				s.ball(x, y, -3.6, Vector3(1.6, 1.6, 1.2), STEEL, Finish.METAL)
		s.ball(44, -36, 14, Vector3(16, 9, 8), Color(0.46, 0.38, 0.26), Finish.CLOTH)
		s.ball(66, -34, 12, Vector3(14, 11, 8), Color(0.40, 0.33, 0.23), Finish.CLOTH)
		s.rod(40, -44, 47, -48, 16, 1.6, Color(0.60, 0.50, 0.34), Finish.HAIR))
	p.thing("hand", -10, -84 + 0.6 * p.sway(1.2), 2.7, 0.15, -0.12, Color(0.62, 0.68, 0.56))
	p.board(30, -170, 54, 104, ScenePainter.PAPER, WOOD)
	p.words(Language.t("PREISE"), 57, -155, 11, RED, 48)
	for i: int in 6:
		p.line(38, -143 + i * 12, 58 + (i * 5) % 8, -143 + i * 12, INK, 1.6)
		p.words(str([3, 12, 40, 8, 99, 1][i]), 74, -140 + i * 12, 8, INK, 16)
	p.words(Language.t("AUSGABE"), -30, -53, 15, Color(0.92, 0.78, 0.28), 100)


static func _gate(p: ScenePainter, open: bool) -> void:
	p.fade(-200, 2, Color(0.28, 0.25, 0.22), Color(0.20, 0.18, 0.16))
	var iron: Color = Color(0.30, 0.30, 0.32)
	if open:
		p.town(-60)
		for i: int in 5:
			p.shadow(-36 + (i * 41) % 76, -52 + i * 9, 22 + i * 3, 3)
			p.bones("flat", {"coat": ["#5a4a3a", "#3a4a5a", "#6a3a3a", "#4a5a3a", "#5a5a5a"][i]}, -36 + (i * 41) % 76, -54 + i * 9, 0.7 + i * 0.12, 0.2, 0.0, i % 2 == 0)
		p.stage("tor_offen", func(s: StageModel) -> void:
			var stone: Color = Color(0.48, 0.43, 0.37)
			s.box(-94, -206, 188, 40, 8, 18, stone, Finish.MASONRY, 1.0)
			for side: float in [-1.0, 1.0]:
				s.box(76 * side - 20, -206, 40, 212, 8, 18, stone, Finish.MASONRY, 1.0)
				s.slab(47 * side, -80, 14, Vector3(12, 88, 2.4), WOOD.lightened(0.02), Finish.BOARDS, 0.8, Vector3(0, 1.0 * side, 0))
				for y: float in [-146.0, -84.0, -24.0]:
					s.slab(47 * side, y, 14, Vector3(12.6, 4, 3.4), iron, Finish.METAL, 0.8, Vector3(0, 1.0 * side, 0))
			for i: int in 7:
				s.slab(-48 + i * 16, -168 - 6 * sin(PI * i / 6.0), 9, Vector3(7, 9, 4), stone.lightened(0.08), Finish.PLASTER, 1.0, Vector3(0, 0, 0.3 - i * 0.1)))
		return
	var push: float = 1.6 * maxf(0.0, p.sway(2.2))
	p.stage("tor_kranz", func(s: StageModel) -> void:
		s.box(-12, -200, 28, 206, -10, 6, Color(0.60, 0.45, 0.28), Finish.WOOD, 0.6)
		# Fir green, a ribbon and an elbow.
		for i: int in 26:
			var y: float = -4.0 - i * 7.2
			s.rod(2, y, -10 + (i * 7) % 5, y - 9, -4, 1.3, Color(0.17, 0.38, 0.20).lightened(0.08 * (i % 3)), Finish.GRASS, 0.7, 2)
			s.rod(2, y, 15 - (i * 5) % 5, y - 8, -4, 1.3, Color(0.20, 0.44, 0.23).lightened(0.06 * (i % 3)), Finish.GRASS, 0.7, 2)
			if i % 4 == 0:
				s.ball(-4 + (i * 5) % 12, y - 3, 1, Vector3(2.2, 2.2, 2.2), Color(0.86, 0.84, 0.90) if i % 8 == 0 else RED, Finish.CLOTH)
		s.slab(2, -118, 3, Vector3(13, 9, 1.2), Color(0.74, 0.64, 0.88), Finish.CLOTH, 1.0, Vector3(0, 0, 0.32)))
	p.words("RUHE", 2, -115, 7, INK, 24)
	for side: float in [-1.0, 1.0]:
		p.piece("torfluegel|%d" % int(side), func(s: StageModel) -> void:
			s.box(-90 if side < 0 else 14, -198, 80, 204, 8, 12, WOOD.lightened(0.02), Finish.BOARDS, 1.0)
			for y: float in [-172.0, -92.0, -28.0]:
				s.box(-90 if side < 0 else 14, y, 80, 12, 10, 4, iron, Finish.METAL, 1.4)
				for i: int in 5:
					s.ball((-82 if side < 0 else 22) + i * 16, y + 6, 10.6, Vector3(2.8, 2.8, 1.8), STEEL, Finish.METAL)
			s.hoop(-22 if side < 0 else 26, -112, 11, 7, 1.5, iron.lightened(0.1))
			s.ball(-22 if side < 0 else 26, -119, 10, Vector3(4, 4, 3), iron, Finish.METAL)
			for i: int in 3: # Somebody has knocked for a long time.
				s.rod((-70 if side < 0 else 40) + i * 5, -70, (-72 if side < 0 else 42) + i * 5, -50, 8.6, 0.6, WOOD.lightened(0.35), Finish.WOOD, 0.3), push if side > 0 else -push, 0, Vector3(94, 202, 4))
	# The elbow has made it through.
	p.piece("ellbogen", func(s: StageModel) -> void:
		var sleeve: Color = Color(0.26, 0.27, 0.34)
		s.rod(-26, -14, 0, 0, 12, 7.4, sleeve, Finish.CLOTH, 6.6, 18)
		s.melt(2.0)
		s.rod(0, 0, -24, 14, 18, 6.6, sleeve, Finish.CLOTH, 5.6, 12)
		s.fresh()
		s.ball(1, -0.4, 22, Vector3(5, 5, 3.4), Color(0.44, 0.30, 0.18), Finish.LEATHER)
		for i: int in 4:
			s.rod(-14 + i * 3, -11 + i * 2, -11 + i * 3, -4 + i, 23, 0.7, sleeve.darkened(0.3), Finish.CLOTH), 29 + push, -65, Vector3(32, 26, 26))


# --- Ways down ----------------------------------------------------------------


# --- Ways down ----------------------------------------------------------------

static func _shipping(p: ScenePainter, node: String) -> void:
	if node in ["fahrt", "vertreter", "puls", "ankunft"]:
		_inside_coffin(p, node)
		return
	p.room(Color(0.38, 0.39, 0.38), -70, Color(0.22, 0.22, 0.22), Finish.MASONRY, Finish.TILES)
	p.stage("versandhalle", func(s: StageModel) -> void:
		for i: int in 4:
			s.box(-84 + i * 46, -198, 32, 8, 0, 12, STEEL.darkened(0.2), Finish.METAL, 2.0)
			s.box(-81 + i * 46, -191, 26, 3, -1, 8, Color(1.0, 0.92, 0.70) if i != 2 else Color(0.3, 0.3, 0.28), Finish.GLOW if i != 2 else Finish.SHELL, 1.0)
		s.rod(-94, -178, 94, -178, -12, 4, STEEL.darkened(0.3))
		s.box(-94, -86, 188, 6, -2, 14, STEEL.darkened(0.1), Finish.METAL, 1.4)
		for x: float in [-88.0, -2.0, 84.0]:
			s.rod(x, -82, x, -44, -4, 2, STEEL.darkened(0.2)))
	for i: int in 3:
		p.thing("coffin", -62 + i * 60, -84, 1.5, 0.5, 0.0, WOOD.darkened(0.35 - i * 0.08))
	p.stage("foerderband", func(s: StageModel) -> void:
		s.slab(0, -34, 6, Vector3(98, 13, 3), Color(0.19, 0.19, 0.20), Finish.LEATHER, 1.0, Vector3(-0.6, 0, 0.087))
		s.slab(0, -15, 18, Vector3(98, 5, 3), STEEL.darkened(0.1), Finish.METAL, 1.2, Vector3(0, 0, 0.1))
		for i: int in 8:
			var x: float = -84.0 + i * 24.0
			s.plate(x, -15 - x * 0.1, 22, 4.4, 1.4, STEEL.lightened(0.1))
			s.ball(x, -15 - x * 0.1, 23, Vector3(1.4, 1.4, 1.4), INK, Finish.METAL)
		for x: float in [-60.0, 60.0]:
			s.box(x - 4, -12, 8, 18, 14, 8, STEEL.darkened(0.3), Finish.METAL, 1.0))
	for i: int in 9:
		var x: float = -90.0 + fmod(i * 22.0 + p.time * 6.0, 184.0)
		p.piece("bandrippe", func(s: StageModel) -> void:
			s.rod(1, -9, -1, 9, 0, 1.4, Color(0.34, 0.35, 0.36), Finish.LEATHER), x, -33 - x * 0.09, Vector3(4, 12, 12))
	if node != "leer":
		p.thing("coffin_open", 0, -28, 3.0, 0.75, 0.0, WOOD)
		p.sheet(0, -23, 52, 22, -0.03, ScenePainter.PAPER)
		p.words(Language.t("An: SPATZ"), 0, -23, 9, RED, 50)
		p.words(Language.t("Knoten 12"), 0, -14, 8, INK, 50)
	else:
		p.stage("kissen", func(s: StageModel) -> void:
			s.ball(0, -44, 16, Vector3(28, 8, 12), LINEN, Finish.CLOTH)
			for x: float in [-1.0, 1.0]:
				s.ball(26 * x, -42, 18, Vector3(2.6, 2.6, 2.6), Color(0.80, 0.62, 0.26), Finish.HAIR))
		p.piece("katze", StageProps.cat.bind(Color(0.15, 0.14, 0.14)), 0, -46, Vector3(36, 30, 10))
		p.piece("schwanz", func(s: StageModel) -> void:
			s.rod(0, 0, 10, 1, 0, 3.0, Color(0.13, 0.12, 0.12), Finish.HAIR)
			s.melt(1.0)
			s.rod(10, 1, 14, -7, 0, 3.0, Color(0.13, 0.12, 0.12), Finish.HAIR, 1.8), 13, -50, Vector3(20, 14, 8), 1.0, 0.2 * p.sway(1.5))


## Not much to see from in there, but a lot to hear.
static func _inside_coffin(p: ScenePainter, node: String) -> void:
	p.fade(-200, 2, Color(0.06, 0.04, 0.03), Color(0.12, 0.08, 0.05))
	var jolt: float = 1.2 * p.sway(11.0)
	p.place(Vector2(0, jolt))
	p.stage("sargdeckel", func(s: StageModel) -> void:
		var wood: Color = Color(0.34, 0.22, 0.13)
		s.box(-96, -208, 192, 220, -10, 6, wood, Finish.BOARDS, 0.4)
		for y: float in [-186.0, -58.0]:
			s.box(-96, y, 192, 14, -5, 6, wood.lightened(0.08), Finish.WOOD, 1.6)
			for x: float in [-60.0, 0.0, 60.0]:
				s.ball(x, y + 7, -4.6, Vector3(1.8, 1.8, 1.2), STEEL, Finish.METAL)
		for i: int in 5: # Whoever rode in it before has kept count, or tried to leave.
			s.rod(24 + i * 7, -150, 20 + i * 7, -118, -9.4, 0.9, wood.lightened(0.5), Finish.WOOD, 0.5)
		s.rod(18, -128, 62, -140, -9, 0.9, wood.lightened(0.5), Finish.WOOD, 0.5)
		for i: int in 3:
			s.rod(-40 + i * 6, -110, -46 + i * 6, -78, -9.4, 0.8, wood.lightened(0.4), Finish.WOOD, 0.3)
		for side: float in [-1.0, 1.0]:
			s.slab(86 * side, -90, 10, Vector3(3, 120, 22), Color(0.66, 0.58, 0.48), Finish.CLOTH, 2.0, Vector3(0, 0.6 * side, 0)), Color(0.72, 0.66, 0.62))
	p.place()
	p.fade(-200, -90, Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.0))
	if node == "ankunft":
		p.shape([-92, -200, 92, -200, 92, -150, -92, -120], Color(0.75, 0.88, 0.95))
		p.piece("deckelkante", func(s: StageModel) -> void:
			s.rod(-96, 15, 96, -15, 0, 5, Color(0.42, 0.28, 0.16), Finish.WOOD), 0, -134, Vector3(92, 24, 24))
		p.glow(0, -170, 120, Color(0.7, 0.9, 1.0, 0.35))
	var beat: float = maxf(0.0, p.sway(6.0 if node == "puls" else 3.0))
	if node in ["fahrt", "vertreter"]:
		for i: int in 3:
			p.ring(-66, -90, 8.0 + i * 9.0 + 5.0 * beat, Color(0.95, 0.85, 0.55, 0.5 * beat), 2.0)
	if node == "vertreter":
		p.rect(-92, -96, 26, 7, Color(0.02, 0.02, 0.02))
		p.thing("hand", -52, -76, 2.2, 0.2, 0.2, Color(0.80, 0.64, 0.50))
	if node == "puls":
		p.path([-86, -90, -40, -90, -30, -90 - 34 * beat, -20, -66, -10, -96, 0, -90, 86, -90], Color(0.95, 0.25, 0.2, 0.5 + 0.5 * beat), 2.6)
	# Two hands that try to lie as if nobody were using them.
	p.stage("gefaltet", func(s: StageModel) -> void:
		var skin: Color = Color(0.85, 0.66, 0.52)
		s.ball(0, 6, 4, Vector3(66, 30, 14), Color(0.62, 0.36, 0.13), Finish.CLOTH)
		for side: float in [-1.0, 1.0]:
			s.rod(66 * side, 4, 19 * side, -31, 20, 12, Color(0.72, 0.42, 0.15), Finish.CLOTH, 8.6, 26)
			s.hoop(18 * side, -32, 26, 1, 1, LINEN)
			s.ball(9 * side, -36, 28, Vector3(9, 6.4, 5), skin, Finish.SKIN)
			for i: int in 4:
				s.rod(5 * side, -40 + i * 2.8, -7 * side, -41.4 + i * 3 + 1.2 * side, 32, 1.7, skin.lightened(0.03 * i), Finish.SKIN, 1.4)
		for i: int in 3:
			var top: Vector2 = Vector2(-9 + i * 9, -62 - i % 2 * 7)
			s.rod(0, -36, top.x, top.y, 26, 0.9, Color(0.24, 0.40, 0.18), Finish.GRASS)
			for k: int in 6:
				var way: Vector2 = Vector2.from_angle(k * TAU / 6.0) * 4.0
				s.ball(top.x + way.x, top.y + way.y, 28, Vector3(2.9, 2.9, 1.6), [Color(0.90, 0.32, 0.36), Color(0.96, 0.92, 0.70), Color(0.80, 0.50, 0.80)][i], Finish.CLOTH)
			s.ball(top.x, top.y, 29.4, Vector3(2.2, 2.2, 1.6), Color(0.92, 0.72, 0.20), Finish.HAIR))


static func _lid(s: StageModel) -> void:
	var brass: Color = FigureModel.BRASS
	var lie: Basis = Basis(Vector3.RIGHT, 0.32)
	s.m.disc(Vector3(0, 0, 0), 58, 3.4, 1.4, brass.darkened(0.15), Finish.METAL, Join.NEW, lie)
	s.m.disc(Vector3(0, 1.2, 0), 49, 3.4, 1.0, brass.darkened(0.35), Finish.METAL, Join.NEW, lie)
	for i: int in 12:
		var way: Vector3 = lie * Vector3(cos(i * TAU / 12.0) * 53.5, 3.6, sin(i * TAU / 12.0) * 53.5)
		s.ball(way.x, -way.y, way.z, Vector3(2.2, 1.4, 2.2), brass.lightened(0.1), Finish.METAL)
	s.ball(0, -5, 0, Vector3(21, 10, 9), brass.lightened(0.10), Finish.METAL)
	s.melt(2.0)
	s.box(-11, -1, 22, 11, 19, 20, brass.lightened(0.10), Finish.METAL, 2.0)
	s.carve(0.6)
	for side: float in [-1.0, 1.0]:
		s.ball(8 * side, -5, 8, Vector3(5, 3.8, 6), INK, Finish.METAL)
	s.ball(0, 0, 9, Vector3(1.6, 2.2, 4), INK, Finish.METAL)
	for i: int in 4:
		s.box(-7.4 + i * 4.4, 3.0, 1.2, 8, 24, 9, INK, Finish.METAL, 0.2)


static func _slab(p: ScenePainter, node: String) -> void:
	if node in ["gang", "brief", "unten"]:
		_passage(p, node)
		return
	p.fade(-200, 4, Color(0.13, 0.11, 0.15), Color(0.24, 0.21, 0.24))
	p.stage("krypta", func(s: StageModel) -> void:
		var stone: Color = Color(0.42, 0.38, 0.40)
		s.box(-94, -206, 188, 114, -20, 6, stone, Finish.MASONRY, 0.4)
		s.carve(0.6)
		for i: int in 3:
			s.box(-78 + i * 60, -184, 36, 90, -14, 12, INK, Finish.MASONRY, 0.4)
			s.ball(-60 + i * 60, -184, -20, Vector3(18, 18, 7), INK, Finish.MASONRY)
		s.fresh()
		s.box(-94, -206, 188, 112, -27, 1, Color(0.12, 0.11, 0.15), Finish.MASONRY, 0.2)
		for i: int in 3:
			s.ball(-60 + i * 60, -124, -22, Vector3(9, 9, 4), Color(0.52, 0.49, 0.48), Finish.PLASTER) # Donors in stone.
			s.box(-72 + i * 60, -116, 24, 22, -20, 6, Color(0.46, 0.43, 0.43), Finish.PLASTER, 5.0)
			for x: float in [-3.0, 3.0]:
				s.ball(-60 + i * 60 + x, -125, -18.4, Vector3(1.6, 1.0, 0.8), INK, Finish.PLASTER)
		for x: float in [-90.0, -30.0, 30.0, 90.0]:
			s.rod(x, -206, x, -96, -12, 5, stone.lightened(0.1), Finish.PLASTER)
			s.box(x - 8, -106, 16, 14, -6, 14, stone.lightened(0.06), Finish.PLASTER, 2.0)
			s.box(x - 7, -184, 14, 8, -7, 12, stone.lightened(0.06), Finish.PLASTER, 2.0)
		s.slab(0, -46, -6, Vector3(96, 58, 2), Color(0.42, 0.39, 0.37), Finish.TILES, 0.4, Vector3(-0.4, 0, 0)))
	var open: bool = node in ["heben", "spalier", "offen"]
	if open:
		p.oval(0, -38, 58, 26, Color(0.02, 0.02, 0.03))
		p.stage("abstieg", func(s: StageModel) -> void:
			for i: int in 4:
				s.slab(0, -50 + i * 8.6, 10 + i * 2, Vector3(46 - i * 6, 4.4, 5), Color(0.48, 0.43, 0.38).darkened(i * 0.16), Finish.PLASTER, 1.0, Vector3(0.3, 0, 0)))
		for i: int in 4:
			p.place(Vector2(-36 + i * 9, -46 + i * 8), 0.0, Vector2.ONE * (1.0 - i * 0.12))
			_candle(p, 0, 0)
		p.place()
	var at: Vector2 = Vector2(42, -4) if open else Vector2(0, -38)
	p.shadow(at.x, at.y + 6, 62, 27)
	p.piece("deckel", _lid, at.x, at.y, Vector3(62, 34, 34))
	if node in ["besetzt", "spalier"]:
		for i: int in 5:
			var side: float = -70.0 + i * 35.0
			if node == "spalier" and i == 2:
				continue
			p.somebody("steckerwache" if i % 2 == 0 else "watt", side, -14 - (i % 2) * 22, 2.0, -0.1 * (i - 2), 0.0, {"mouth": maxf(0.0, p.sway(5.0, i * 0.6))})
	elif not open:
		var breath: float = 0.5 + 0.5 * p.sway(0.9)
		p.glow(-40, -62 - breath * 18, 14 + breath * 14, Color(0.9, 0.9, 0.95, 0.4 * (1.0 - breath)))


static func _passage(p: ScenePainter, node: String) -> void:
	p.fade(-200, 2, Color(0.12, 0.10, 0.09), Color(0.20, 0.17, 0.14))
	var down: bool = node == "unten"
	p.stage("gang|%s" % down, func(s: StageModel) -> void:
		var stone: Color = Color(0.46, 0.40, 0.34)
		s.slab(0, -26, 0, Vector3(96, 32, 2), stone.darkened(0.15), Finish.TILES, 0.4, Vector3(-0.8, 0, 0))
		for side: float in [-1.0, 1.0]:
			s.slab(66 * side, -100, 0, Vector3(3, 116, 44), stone, Finish.MASONRY, 0.4, Vector3(0, 0.72 * side, 0))
		s.box(-40, -206, 80, 60, -28, 8, stone.darkened(0.1), Finish.MASONRY, 0.6)
		for i: int in 5:
			s.slab(-32 + i * 16, -146 - 5 * sin(PI * i / 4.0), -26, Vector3(7, 7, 4), stone.lightened(0.05), Finish.PLASTER, 1.0, Vector3(0, 0, 0.3 - i * 0.15))
		if down:
			s.box(-28, -142, 56, 92, -29, 4, STEEL.darkened(0.15), Finish.METAL, 3.0)
			s.box(-22, -136, 44, 80, -27, 4, STEEL, Finish.METAL, 3.0)
			s.hoop(0, -98, -24, 10, 1.8, STEEL.lightened(0.15))
			for i: int in 3:
				var way: Vector2 = Vector2.from_angle(i * PI / 3.0) * 10.0
				s.rod(-way.x, -98 - way.y, way.x, -98 + way.y, -24, 1.0, STEEL.lightened(0.15))
			for i: int in 8:
				s.ball(-24 + i % 2 * 48, -132 + i / 2 * 24, -26, Vector3(2, 2, 1.4), STEEL, Finish.METAL)
			for i: int in 12: # Everybody takes their shoes off before they go in.
				var x: float = -72.0 + i / 2 * 27.0 + i % 2 * 11.0
				var hide: Color = [Color(0.40, 0.24, 0.13), Color(0.18, 0.16, 0.16), Color(0.52, 0.18, 0.14)][i / 2 % 3]
				s.ball(x, -9, 28, Vector3(4.6, 4.4, 9), hide, Finish.LEATHER)
				s.ball(x, -14, 22, Vector3(3.4, 2.4, 3.4), INK, Finish.LEATHER))
	if not down:
		p.fade(-150, -52, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0))
		p.rect(-30, -140, 60, 88, Color(0.03, 0.03, 0.04))
	for i: int in 6:
		p.place(Vector2(-86 + (i % 2) * 6, -160 + i * 19), 0.12 - i * 0.03)
		p.words(["VOLTA", "FARAD", "KEVIN", "HENRY", "WEBER", "JOULE"][i], 24.6, 0.8, 9, Color(0.10, 0.08, 0.07, 0.8), 50)
		p.words(["VOLTA", "FARAD", "KEVIN", "HENRY", "WEBER", "JOULE"][i], 24, 0, 9, Color(0.80, 0.73, 0.62), 50)
	p.place()
	if down:
		p.frame(-28, -142, 56, 92, Color(0.5, 0.75, 1.0, 0.5 + 0.2 * p.sway(20.0)), 2.6)
		p.glow(0, -94, 90, Color(0.4, 0.65, 1.0, 0.24 + 0.06 * p.sway(20.0)))
		return
	p.shadow(48, -6, 34, 5)
	p.bones("lap", {"coat": "#4a4163", "trousers": "#33302f"}, 48, -6, 1.9, -0.6, 0.0)
	_candle(p, -52, -14)
	p.glow(-52, -30, 70, Color(1.0, 0.7, 0.3, 0.2 + 0.04 * p.sway(7.0)))
	if node == "brief":
		p.sheet(-4, -50, 78, 86, -0.08, ScenePainter.PAPER)
		p.place(Vector2(-4, -8), -0.08)
		for i: int in 6:
			p.line(-30, -72 + i * 10, 30 - (i * 11) % 22, -72 + i * 10, Color(0.25, 0.22, 0.35), 1.2)
		p.words(Language.t("aus Holz"), 0, -7, 11, RED, 70)
		p.place()
	else:
		p.sheet(10, -15, 30, 14, -0.15, ScenePainter.PAPER)


## From the landing stage to the largest cellar of Ulm.
static func _river(p: ScenePainter, node: String) -> void:
	match node:
		"kammer": _bottles(p)
		"tauchen", "fahrt": _pipe(p, node == "fahrt")
		_: _boat(p, node == "leer")


static func _pipe(p: ScenePainter, by_boat: bool) -> void:
	p.fade(-200, 2, Color(0.03, 0.05, 0.06), Color(0.05, 0.09, 0.10))
	p.stage("wasserrohr", func(s: StageModel) -> void:
		for i: int in 6:
			s.hoop(0, -92, 24 - i * 24, 112 - i * 14, 12, Color(0.40, 0.45, 0.44).darkened(0.13 * i), Finish.MASONRY if i % 2 == 0 else Finish.METAL)
		for i: int in 10:
			var way: Vector2 = Vector2.from_angle(PI + 0.2 + i * 0.3) * 92.0
			s.rod(way.x, -92 + way.y, way.x * 0.98, -88 + way.y + (i * 7) % 12, 20, 1.6, Color(0.24, 0.42, 0.28), Finish.GRASS, 0.5))
	for i: int in 3:
		var side: float = [-64.0, 62.0, 30.0][i]
		p.bones("sit", {"coat": ["#5a6a7a", "#7a5a4a", "#4a5a3a"][i], "trousers": "#33302f"}, side, -40 + 2.0 * p.sway(1.0, i), 1.6 - i * 0.25, -0.5 if side > 0 else 0.5)
	_water(p, -36, Color(0.14, 0.27, 0.29))
	for i: int in 6:
		p.line(-80 + (i * 31) % 120 + 6 * p.sway(0.8, i), -28 + i * 5, -50 + (i * 31) % 120 + 6 * p.sway(0.8, i), -28 + i * 5, Color(0.5, 0.62, 0.6, 0.4), 1.2)
	if by_boat:
		var rock: float = 1.6 * p.sway(1.1)
		p.piece("nachen_hinten", StageProps.boat.bind(WOOD.lightened(0.05), true), 0, -4 + rock, Vector3(44, 26, 6), 1.7)
		p.somebody("egon", -20, -26 + rock, 2.0, 0.4, 0.0, {"sit": true})
		p.somebody("schorsch", 24, -26 + rock, 2.0, -0.4, 0.0, {"sit": true})
		p.piece("nachen", StageProps.boat.bind(WOOD.lightened(0.05), false), 0, -4 + rock, Vector3(44, 26, 6), 1.7)
		p.thing("lantern", 0, -30 + rock, 1.5, 0.3, 0.0, Color(0.34, 0.30, 0.24))
		p.glow(0, -58, 70, Color(1.0, 0.75, 0.35, 0.24 + 0.04 * p.sway(7.0)))
	else:
		p.thing("hand", -10, -46 + 3.0 * p.sway(1.2), 2.6, 0.4, 0.5, Color(0.55, 0.64, 0.60))
		for i: int in 6:
			var rise: float = fmod(p.time * 24.0 + i * 23.0, 110.0)
			p.piece("blase", func(s: StageModel) -> void:
				s.ball(0, 0, 0, Vector3(3, 3, 3), Color(0.55, 0.75, 0.80), Finish.GLASS), -30 + i * 13 + 4 * p.sway(2.0, i), -30 - rise, Vector3(4, 4, 4), 0.7 + 0.35 * (i % 3), 0.0, 0.0, false, Color(1, 1, 1, 0.7))


static func _bottles(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.07, 0.10, 0.12), Color(0.14, 0.20, 0.22))
	p.stage("flaschenkeller", func(s: StageModel) -> void:
		s.box(-94, -206, 188, 212, -26, 4, Color(0.24, 0.30, 0.32), Finish.MASONRY, 0.4)
		for row: int in 5:
			var y: float = -152.0 + row * 25.0
			var wide: float = [8.0, 10.0, 12.0, 14.5, 17.0][row]
			s.box(-94, y, 188, 4, -4 + row * 3, 12, Color(0.36, 0.28, 0.20), Finish.WOOD, 0.8)
			for i: int in floori(186.0 / wide):
				var x: float = -92.0 + (i + 0.5) * wide
				var glass: Color = Color(0.40, 0.66, 0.74).lerp(Color(0.34, 0.54, 0.40), Painter.noise(Vector2i(i, row)) * 0.7)
				var tall: float = minf(wide * 1.1, 14.0)
				s.rod(x, y - tall, x, y - wide * 0.38, -10 + row * 3, wide * 0.38, glass, Finish.GLASS)
				s.rod(x, y - tall - wide * 0.25, x, y - tall - wide * 0.6, -10 + row * 3, wide * 0.14, glass.darkened(0.1), Finish.GLASS))
	for i: int in 7:
		p.glow(-80 + (i * 53) % 160, -170 + (i * 37) % 110, 12, Color(0.6, 0.95, 1.0, 0.25 * maxf(0.0, p.sway(1.4, i * 0.7))))
	p.stage("drei_flaschen", func(s: StageModel) -> void:
		for i: int in 3:
			var x: float = -56.0 + i * 56.0
			var glass: Color = Color(0.46, 0.72, 0.80)
			s.drum(x, -56, 10, 18, 58, glass, Finish.GLASS, 5.0)
			s.melt(5.0)
			s.rod(x, -62, x, -84, 10, 9, glass, Finish.GLASS, 5.4)
			s.fresh()
			s.hoop(x, -86, 10, 1, 1, glass)
			s.drum(x, -97, 10, 7.4, 10, FigureModel.BRASS, Finish.METAL, 1.6)
			s.rod(x - 7, -92, x - 8, -84, 13, 0.7, STEEL)
			s.rod(x + 7, -92, x + 8, -84, 13, 0.7, STEEL)
			s.slab(x, -33, 26, Vector3(16, 11.6, 3), ScenePainter.PAPER, Finish.CLOTH, 1.0)
			for k: int in 3:
				s.ball(x - 10 + k * 8, -52 - k % 2 * 4, 26.4 - absf(k - 1.0) * 3, Vector3(1.6, 1.6, 1.0), Color(0.85, 0.96, 1.0), Finish.GLASS))
	var names: Array[String] = ["Hedwig", "Maier", "?"]
	for i: int in 3:
		p.words(names[i] if names[i] != "?" else Language.t("Du"), -56.0 + i * 56.0, -29, 10, INK if i < 2 else RED, 32)


static func _van_body(s: StageModel, open: bool) -> void:
	var white: Color = Color(0.86, 0.88, 0.88)
	s.box(-72, -170, 176, 146, 0, 40, white, Finish.SHELL, 5.0)
	if open:
		s.carve(0.6)
		s.box(-48, -146, 62, 122, 4, 30, Color(0.24, 0.32, 0.36), Finish.METAL, 1.0)
	s.fresh()
	s.box(-74, -34, 178, 12, 2, 40, Color(0.40, 0.42, 0.44), Finish.METAL, 2.0)
	s.box(-74, -174, 178, 6, 2, 40, white.darkened(0.2), Finish.SHELL, 2.0)
	for i: int in 3: # Solar panels, the reason why he is still fresh.
		s.slab(-28 + i * 42, -180, -10, Vector3(19, 1.4, 14), Color(0.10, 0.16, 0.34), Finish.GLASS, 0.6, Vector3(0.45, 0, 0))
		for k: int in 2:
			s.rod(-34 + i * 42 + k * 13, -186, -34 + i * 42 + k * 13, -175, -3, 0.5, STEEL, Finish.METAL)
	if open:
		for i: int in 3:
			s.box(-46, -128 + i * 34, 58, 3, -12, 14, STEEL, Finish.METAL, 1.0)
		s.slab(24, -84, 12, Vector3(12, 61, 2), white.darkened(0.08), Finish.SHELL, 1.4, Vector3(0, -0.9, 0))
		s.slab(24, -84, 14.5, Vector3(9, 54, 1.4), white.darkened(0.25), Finish.METAL, 1.0, Vector3(0, -0.9, 0))
	else:
		s.box(-50, -148, 66, 126, 1.6, 4, white.darkened(0.12), Finish.SHELL, 3.0)
		s.box(-46, -144, 58, 118, 3.0, 4, white, Finish.SHELL, 3.0)
		s.carve(0.5)
		s.box(-38, -132, 42, 36, 8, 22, Color(0.34, 0.48, 0.56), Finish.METAL, 4.0)
		s.fresh()
		s.box(4, -90, 6, 22, 6.4, 4, Color(0.30, 0.32, 0.33), Finish.METAL, 2.0)
		for y: float in [-130.0, -44.0]:
			s.box(-54, y, 10, 5, 5, 4, STEEL, Finish.METAL, 1.4)
	s.box(23, -120, 60, 36, 2.6, 4, Color(0.05, 0.09, 0.11), Finish.GLASS, 2.0)
	for i: int in 5:
		s.box(30 + i * 10, -76, 6, 26, 1.4, 2, Color(0.60, 0.64, 0.66), Finish.METAL, 1.0)
	for x: float in [-44.0, 60.0]:
		s.plate(x, -22, 1, 19, 2, Color(0.20, 0.21, 0.22), Finish.LEATHER)
		s.wheel(x, -18, 3, 15, 4)
	for i: int in 18:
		var long: float = 5.0 + Painter.noise(Vector2i(i, 3)) * (5.0 if open else 19.0)
		s.rod(-70 + i * 9.4, -169, -69.4 + i * 9.4, -169 + long, 3, 2.3, ICE, Finish.GLASS, 0.3)
