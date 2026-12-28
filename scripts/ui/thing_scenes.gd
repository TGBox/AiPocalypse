class_name ThingScenes
extends RefCounted

## What somebody sees who bends over a bed, a lever or a cooling van: pictures for things with a dialog.
## "node" is the part of the conversation, because some things change on the way.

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
	p.shadow(4, -8, 86, 9)
	var hum: float = 0.0 if open else p.sway(40.0) * 0.4
	p.place(Vector2(0, hum))
	p.shape([-70, -168, 92, -168, 92, -20, -74, -20], Color(0.86, 0.88, 0.88))
	p.shape([-74, -20, -70, -168, -64, -168, -66, -20], Color(0.66, 0.70, 0.72))
	p.rect(-72, -30, 164, 10, Color(0.42, 0.44, 0.45))
	p.shape([-52, -176, 70, -176, 78, -168, -58, -168], Color(0.12, 0.17, 0.30))
	for i: int in 6:
		p.line(-44 + i * 20, -176, -46 + i * 21, -168, Color(0.45, 0.55, 0.75), 1.0)
	p.words("Data-AL", 48, -142, 17, TEAL.darkened(0.3), 74)
	if open:
		p.rect(-48, -146, 62, 122, Color(0.16, 0.22, 0.26))
		p.thing("crate", -17, -28, 1.7, -0.3, 0.0, Color(0.55, 0.36, 0.18))
		p.oval(-17, -56, 13, 4, Color(0.75, 0.88, 0.95, 0.6))
		p.shape([14, -146, 25, -154, 25, -14, 14, -24], Color(0.74, 0.77, 0.78))
		p.oval(-14, -16, 34, 6, Color(0.45, 0.60, 0.68, 0.7))
		for i: int in 4:
			var fall: float = fmod(p.time * 60.0 + i * 41.0, 124.0)
			p.oval(-42 + i * 17, -144 + fall, 1.2, 2.6, ICE)
	else:
		p.rect(-48, -146, 62, 122, Color(0.80, 0.83, 0.84))
		p.frame(-48, -146, 62, 122, Color(0.45, 0.48, 0.50), 2.0)
		p.rect(-38, -132, 42, 36, Color(0.30, 0.44, 0.52))
		# Somebody is in there, quite patient, behind the frost.
		p.head(Content.unit("gary")["look"], -17, -106, 1.75, 0.1, 0.0, {"blink": true})
		p.rect(-40, -96, 46, 20, Color(0.80, 0.83, 0.84))
		p.rect(-38, -132, 42, 36, Color(0.70, 0.88, 0.97, 0.38))
		for i: int in 9:
			p.oval(-38 + (i * 19) % 42, -132 + (i * 29) % 36, 5 + i % 4, 3 + i % 3, Color(0.92, 0.97, 1.0, 0.24))
		p.rect(5, -88, 5, 18, Color(0.35, 0.37, 0.38))
	p.rect(24, -118, 58, 32, Color(0.05, 0.09, 0.11))
	p.words("-18 °C" if not open else "+18 °C", 53, -103, 13, ICE if not open else Color(1.0, 0.6, 0.3), 56)
	p.words(Language.t("Inhalt: 1 Gary") if not open else Language.t("Inhalt: 0 Gary"), 53, -91, 8, ICE if not open else Color(1.0, 0.6, 0.3), 56)
	for i: int in 22:
		var x: float = -70.0 + i * 7.6
		var long: float = 5.0 + Painter.noise(Vector2i(i, 3)) * (5.0 if open else 17.0)
		p.shape([x, -168, x + 5.5, -168, x + 2.7, -168 + long], ICE)
	p.place()
	for x: float in [-44.0, 58.0]:
		p.oval(x, -19, 15, 15, Color(0.06, 0.06, 0.07))
		p.oval(x, -19, 7, 7, Color(0.55, 0.57, 0.58))
	if not open:
		p.mist(-8, Color(0.80, 0.92, 1.0, 0.10))
		p.snow(14)


## Through a hole scratched into the ice: a polite man on a crate of drinks.
static func _peephole(p: ScenePainter, coffee: bool) -> void:
	p.fade(-200, 0, Color(0.10, 0.18, 0.24), Color(0.20, 0.32, 0.40))
	for i: int in 5:
		p.line(-86, -170 + i * 26, 86, -170 + i * 26, Color(0.32, 0.46, 0.54), 1.4)
	for x: float in [-60.0, 58.0]:
		p.line(x, -200, x, 0, Color(0.30, 0.43, 0.50), 1.4)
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
	p.oval(-2 + shiver, -146, 12, 3.2, Color(0.95, 0.98, 1.0))
	for side: float in [-1.0, 1.0]:
		p.oval(-1 + 17 * side + shiver, -104, 7, 2.8, Color(0.93, 0.97, 1.0))
	for i: int in 5:
		p.shape([-8 + i * 2.6 + shiver, -114, -6 + i * 2.6 + shiver, -114, -7 + i * 2.6 + shiver, -106 - (i * 7) % 5], ICE)
	var breath: float = fmod(p.time * 0.35, 1.0)
	p.oval(18 + breath * 26, -106 - breath * 12, 5 + breath * 13, 3 + breath * 8, Color(0.9, 0.97, 1.0, 0.35 * (1.0 - breath)))
	if coffee:
		p.shape([28, -86, 48, -86, 46, -62, 30, -62], RED)
		p.ring(50, -75, 5, RED, 2.6)
		p.oval(38, -86, 10, 3, Color(0.22, 0.12, 0.06))
		for i: int in 3:
			p.path([32 + i * 6, -90, 35 + i * 6 + 3 * p.sway(2.0, i), -100, 31 + i * 6, -110, 35 + i * 6 + 3 * p.sway(2.0, i), -120], Color(1, 1, 1, 0.45), 2.4)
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
			p.canvas.draw_colored_polygon(PackedVector2Array([inner[i], inner[i + 1], outer[i + 1], outer[i]]), Color(0.80, 0.91, 0.97, [0.45, 0.55, 0.8][ring]))
	p.snow(12)


static func _cold_room(p: ScenePainter, node: String) -> void:
	p.room(Color(0.56, 0.60, 0.61), -34, Color(0.34, 0.36, 0.38))
	var empty: bool = node == "leer"
	p.rect(-60, -184, 100, 156, Color(0.36, 0.40, 0.42))
	if empty:
		p.rect(-54, -178, 88, 150, Color(0.14, 0.24, 0.30))
		for i: int in 3:
			p.rect(-50, -146 + i * 38, 80, 3, ScenePainter.STEEL)
		p.thing("crate", -8, -32, 1.6, -0.3, 0.0, Color(0.42, 0.34, 0.26))
		p.shape([34, -178, 72, -186, 72, -16, 34, -28], Color(0.72, 0.76, 0.77))
	else:
		p.rect(-54, -178, 88, 150, Color(0.76, 0.80, 0.81))
		p.frame(-48, -172, 76, 138, Color(0.60, 0.64, 0.66), 1.6)
		p.rect(-40, -164, 34, 34, Color(0.28, 0.44, 0.52))
		p.head(Content.unit("garys_frau")["look"], -23, -138, 1.6, 0.15, 0.0, {"blink": fmod(p.time, 5.0) < 4.2})
		p.rect(-42, -130, 40, 14, Color(0.76, 0.80, 0.81))
		p.rect(-40, -164, 34, 34, Color(0.72, 0.89, 0.98, 0.34))
		p.frame(-40, -164, 34, 34, Color(0.40, 0.44, 0.46), 2.4)
		p.rect(20, -112, 7, 30, Color(0.32, 0.34, 0.36))
	p.place(Vector2(70, 6) if empty else Vector2.ZERO)
	p.rect(-42, -122, 52, 60, Color(0.96, 0.95, 0.90))
	p.frame(-42, -122, 52, 60, Color(0.7, 0.7, 0.65), 0.8)
	p.rect(-22, -125, 12, 5, Color(0.80, 0.74, 0.45, 0.8))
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
	for i: int in 12:
		p.shape([-58 + i * 8, -184, -52 + i * 8, -184, -55 + i * 8, -174 + (i * 5) % 8], ICE)
	if not empty:
		p.oval(62, -160, 10, 10, LINEN)
		p.line(62, -160, 57, -154, RED, 1.6)
		p.words("-18", 62, -142, 8, INK, 26)
	p.mist(-26, Color(0.85, 0.95, 1.0, 0.13))


static func _desk(p: ScenePainter, node: String) -> void:
	p.room(Color(0.44, 0.52, 0.52), -70, Color(0.30, 0.30, 0.30))
	p.rect(-76, -176, 62, 56, Color(0.66, 0.52, 0.34))
	p.frame(-76, -176, 62, 56, Color(0.80, 0.82, 0.80), 3.0)
	p.line(-45, -176, -45, -120, Color(0.80, 0.82, 0.80), 2.0)
	p.words("Data-AL", 36, -156, 17, TEAL.lightened(0.1), 80)
	var who: String = {"leer": "", "witwe": "garys_frau", "witwe_fix": "garys_frau"}.get(node, "gary")
	p.thing("chair", 0, -42, 2.6, 0.2, 0.0, Color(0.20, 0.24, 0.28))
	if who != "":
		p.somebody(who, -8, -28 if who == "gary" else -14, 2.7, 0.0, 0.0, {"mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
	p.shape([-84, -66, 84, -66, 92, -46, -92, -46], Color(0.66, 0.52, 0.36))
	p.rect(-92, -46, 184, 46, Color(0.48, 0.36, 0.24))
	p.rect(-22, -40, 88, 24, Color(0.90, 0.92, 0.92))
	p.words("Gary", 22, -22, 17, INK, 86)
	p.shape([-22, -40, 6, -40, -6, -16, -22, -16], Color(1, 1, 1, 0.45))
	p.shape([60, -40, 66, -40, 74, -48, 68, -46], Color(0.85, 0.95, 1.0, 0.8))
	p.thing("cactus", -58, -52, 2.0, 0.2, 0.0, Color(0.30, 0.50, 0.26))
	if who != "":
		p.shape([28, -90, 70, -90, 74, -58, 32, -58], Color(0.22, 0.24, 0.26))
		p.oval(51, -74, 5, 5, TEAL)
		p.glow(20, -100, 26, Color(0.4, 0.9, 0.9, 0.10))
	else:
		p.shape([24, -62, 64, -62, 68, -54, 20, -54], Color(0.22, 0.24, 0.26))


# --- Machines -----------------------------------------------------------------

static func _main_switch(p: ScenePainter, off: bool) -> void:
	p.room(Color(0.36, 0.37, 0.35), -24, Color(0.22, 0.21, 0.20))
	for i: int in 4:
		p.rect(-80 + i * 12, -200, 6, 176, Color(0.26, 0.27, 0.27).lightened(0.05 * i))
	p.rect(28, -178, 52, 46, Color(0.80, 0.66, 0.14))
	p.shape([54, -174, 70, -140, 38, -140], INK)
	p.shape([55, -164, 50, -152, 56, -153, 52, -143, 61, -156, 55, -155, 59, -164], Color(0.95, 0.80, 0.20))
	p.rect(-30, -152, 60, 84, Color(0.27, 0.29, 0.30))
	p.frame(-30, -152, 60, 84, Color(0.14, 0.15, 0.15), 3.0)
	p.rect(-5, -146, 10, 72, Color(0.06, 0.06, 0.06))
	var tilt: float = 34.0 if off else -30.0
	p.line(0, -110, 0, -110 + tilt, ScenePainter.STEEL, 8.0)
	p.rect(-20, -118 + tilt, 40, 13, RED)
	p.rect(-20, -118 + tilt, 40, 4, RED.lightened(0.25))
	# The arm of the last person who wanted to be quite sure.
	p.thing("hand", 24, -100 + tilt, 2.4, PI - 0.3, 0.35 if not off else 0.1, Color(0.62, 0.68, 0.56))
	for i: int in 3:
		p.oval(66 + i * 2, -86 + tilt + i * 22 + fmod(p.time * 7.0, 12.0), 1.6, 3.4, ScenePainter.BLOOD)
	p.oval(66, -12, 18, 5, ScenePainter.BLOOD.darkened(0.3))
	p.rect(-52, -56, 104, 30, ScenePainter.PAPER)
	p.words(Language.t("Nicht umlegen,"), 0, -43, 11, RED, 102)
	p.words(Language.t("wichtig"), 0, -31, 11, RED, 102)
	var light: Color = Color(0.25, 0.25, 0.22) if off else Color(0.3, 1.0, 0.4)
	p.oval(-48, -140, 5, 5, light)
	if not off:
		p.glow(-48, -140, 15, Color(light, 0.3))


static func _canteen(p: ScenePainter) -> void:
	p.room(Color(0.62, 0.62, 0.54), -52, Color(0.36, 0.34, 0.30))
	p.tiles(-200, -52, Color(0.48, 0.48, 0.42))
	p.rect(-66, -166, 132, 96, Color(0.10, 0.09, 0.08))
	_cook(p)
	p.rect(-66, -178, 132, 20, ScenePainter.STEEL)
	for i: int in 4:
		p.line(-66, -175 + i * 5, 66, -175 + i * 5, Color(0.40, 0.42, 0.43), 1.0)
	p.rect(-84, -76, 168, 12, ScenePainter.STEEL.lightened(0.15))
	p.rect(-84, -64, 168, 64, Color(0.42, 0.44, 0.44))
	p.oval(-52, -76, 20, 6, Color(0.88, 0.88, 0.84))
	p.oval(-52, -77, 14, 4, Color(0.42, 0.22, 0.10))
	p.oval(-55, -79, 3, 2.4, LINEN)
	p.oval(-55, -79, 1.2, 1.2, INK)
	for i: int in 2:
		p.path([-58 + i * 9, -84, -54 + i * 9 + 3 * p.sway(1.8, i), -96, -58 + i * 9, -108], Color(1, 1, 1, 0.3), 2.0)
	var push: float = 2.0 if fmod(p.time, 2.6) < 0.2 else 0.0
	p.thing("bell", 34, -74, 2.0, 0.0, 0.0, FigureModel.BRASS)
	p.thing("hand", 58, -88 + push, 1.9, PI - 0.4, -0.35, Color(0.60, 0.66, 0.54))
	if fmod(p.time, 2.6) < 0.7:
		p.words("DING!", 22, -108, 13, Color(1.0, 0.9, 0.5), 60)
	p.rect(-40, -48, 80, 30, ScenePainter.PAPER)
	p.words(Language.t("Heute: Eintopf"), 0, -29, 11, INK, 78)


static func _cook(p: ScenePainter) -> void:
	# A dispenser with eyes that has seen the ingredients.
	p.rect(-32, -150, 64, 84, Color(0.50, 0.54, 0.54))
	p.rect(-24, -142, 48, 26, Color(0.04, 0.08, 0.06))
	for side: float in [-1.0, 1.0]:
		p.rect(12 * side - 4, -134, 8, 8 if fmod(p.time, 3.4) > 0.15 else 1.5, Color(1.0, 0.72, 0.25))
	p.rect(-10, -122, 20, 2 + (4.0 * absf(p.sway(9.0)) if p.talking else 0.0), Color(1.0, 0.72, 0.25))
	p.rect(-7, -108, 14, 16, Color(0.30, 0.32, 0.32))
	p.oval(0, -89 + fmod(p.time * 12.0, 14.0), 2.4, 4, Color(0.42, 0.22, 0.10))


static func _pump(p: ScenePainter, runs: bool) -> void:
	p.room(Color(0.32, 0.30, 0.27), -44, Color(0.20, 0.20, 0.20))
	for i: int in 5:
		for j: int in 5:
			p.frame(-90 + i * 38 + (j % 2) * 19, -200 + j * 32, 38, 32, Color(0.24, 0.22, 0.20), 1.0)
	p.rect(-86, -164, 172, 12, Color(0.36, 0.26, 0.18))
	p.rect(-86, -164, 172, 3, Color(0.50, 0.38, 0.28))
	var shake: float = p.sway(45.0) * (0.5 if runs else 1.1)
	p.shadow(0, -24, 66, 8)
	p.thing("pump", -8 + shake, -28, 2.9, -0.3, 0.0, Color(0.24, 0.42, 0.38))
	p.rect(18, -70, 66, 33, FigureModel.BRASS.darkened(0.15))
	p.frame(18, -70, 66, 33, FigureModel.BRASS.darkened(0.5), 1.4)
	p.words("LÄNGSDENKER AG", 51, -60, 8, INK, 64)
	p.words(Language.t("IM TODESFALL"), 51, -51, 8, INK, 64)
	p.words(Language.t("BITTE ZUDREHEN"), 51, -42, 8, INK, 64)
	if runs:
		for i: int in 14:
			var t: float = fmod(p.time * 0.9 + i / 14.0, 1.0)
			p.oval(-60 - 14 * t + i % 4 * 3, -110 + 104 * t * t, 2.4, 5.0, Color(0.55, 0.78, 0.92, 0.8))
		p.oval(-58, -8, 40, 7, Color(0.35, 0.55, 0.66, 0.8))
	else:
		for i: int in 3:
			var t: float = fmod(p.time * 0.5 + i / 3.0, 1.0)
			p.oval(-20 + 10 * p.sway(1.0, i), -150 - 30 * t, 5 + 9 * t, 4 + 6 * t, Color(0.6, 0.6, 0.6, 0.3 * (1.0 - t)))


static func _socket(p: ScenePainter, pulled: bool) -> void:
	p.fade(-200, -44, Color(0.10, 0.11, 0.14), Color(0.24, 0.26, 0.30))
	p.fade(-44, 4, Color(0.24, 0.23, 0.24), Color(0.10, 0.10, 0.11))
	p.thing("socket", 0, -46, 3.3, 0.0, 0.0, Color(0.88, 0.86, 0.80))
	if pulled:
		p.path([-86, -20, -40, -10, 10, -22, 40, -14], INK, 15.0)
	else:
		p.path([-10, -112, 4, -78, -14, -46, 24, -24, 86, -30], Color(0.05, 0.05, 0.06), 17.0)
		p.path([-12, -114, 1, -80, -17, -48], Color(0.28, 0.28, 0.32), 3.0)
		p.oval(0, -114, 28, 28, Color(0.10, 0.10, 0.12))
		p.oval(-3, -118, 22, 21, Color(0.20, 0.20, 0.23))
		if fmod(p.time, 1.7) < 0.24:
			for i: int in 4:
				var a: Vector2 = Vector2(0, -114) + Vector2.from_angle(i * 1.7 + floorf(p.time)) * 26.0
				p.path([a.x, a.y, a.x * 1.5 + 6, a.y - 8, a.x * 1.7 - 4, a.y - 16, a.x * 2.2, a.y - 20], Color(0.6, 0.8, 1.0), 1.8)
			p.glow(0, -114, 60, Color(0.4, 0.6, 1.0, 0.2))
	var tint: Array = ["#b8a888", "#7a5230", "#d8c070", "#4a3826", "#a8402c"]
	for i: int in 5:
		p.bones("lap", {"coat": ["#5a6a7a", "#7a5a4a", "#4a5a3a", "#6a4a5a", "#6a6a5a"][i], "trousers": "#33302f"}, -68.0 + i * 34.0, -4 - (i % 2) * 12, 1.45, 0.5 - i * 0.25, 0.1 * (i - 2))
		var top: Vector2 = Vector2(-68.0 + i * 34.0 + 5.5 * (i - 2), -64 - (i % 2) * 12)
		for h: int in 9:
			var way: Vector2 = Vector2.from_angle(-PI + (h + 0.5) * PI / 9.0)
			p.line(top.x + way.x * 5, top.y + way.y * 5, top.x + way.x * (17 + h % 3 * 3), top.y + way.y * (19 + h % 2 * 4), Color(str(tint[i])), 1.6)
	if pulled:
		p.thing("plug", -26, -24, 2.1, 0.5, 1.35, Color(0.17, 0.17, 0.20))


static func _ticket_machine(p: ScenePainter) -> void:
	p.room(Color(0.44, 0.40, 0.33), -34, Color(0.28, 0.25, 0.22))
	p.shadow(-4, -14, 50, 7)
	p.shape([-46, -176, 38, -176, 38, -14, -46, -14], Color(0.62, 0.20, 0.14))
	p.shape([38, -176, 50, -182, 50, -20, 38, -14], Color(0.40, 0.12, 0.09))
	p.shape([-46, -176, 38, -176, 50, -182, -34, -182], Color(0.72, 0.30, 0.22))
	p.rect(-36, -164, 64, 34, Color(0.04, 0.08, 0.05))
	p.words(Language.t("BITTE ZIEHEN"), -4, -150, 9, UiKit.GREEN, 62)
	p.words("4.117.203", -4, -137, 11, UiKit.GREEN, 62)
	p.oval(-4, -112, 11, 11, Color(0.85, 0.66, 0.16))
	p.oval(-4, -113, 8, 8, Color(0.95, 0.80, 0.30))
	p.rect(-32, -92, 56, 6, INK)
	var feed: float = minf(1.0, fmod(p.time, 5.0)) * 62.0
	p.rect(-26, -88, 44, feed, ScenePainter.PAPER.lightened(0.15))
	if feed > 60.0:
		p.words(Language.t("IHR GRAB"), -4, -72, 9, INK, 44)
		p.words(Language.t("NUMMER"), -4, -61, 7, INK, 44)
		p.words("4.117.203", -4, -48, 9, RED, 44)
		p.words("✝", -4, -31, 12, INK, 44, false)
	for i: int in 9:
		p.place(Vector2(-74 + (i * 47) % 150, -10 + i % 3 * 4), i * 0.9)
		p.rect(-7, -4, 14, 8, ScenePainter.PAPER.darkened(0.06 * (i % 4)))
	p.place()


static func _display(p: ScenePainter, node: String) -> void:
	p.room(Color(0.42, 0.40, 0.36), -30, Color(0.26, 0.24, 0.22))
	p.rect(-80, -190, 160, 52, Color(0.06, 0.06, 0.06))
	p.frame(-80, -190, 160, 52, ScenePainter.STEEL.darkened(0.3), 3.0)
	var amber: Color = Color(1.0, 0.66, 0.16)
	p.words(Language.t("JETZT WIRD BEERDIGT"), 0, -173, 12, amber, 156)
	if node == "gehackt":
		p.words(Language.t("NIEMAND"), 0, -147, 21, UiKit.GREEN, 150)
	elif fmod(p.time, 1.4) < 1.0:
		p.words("17", 0, -145, 25, amber, 150)
	p.rect(28, -122, 46, 62, Color(0.40, 0.42, 0.42))
	p.rect(33, -117, 36, 52, Color(0.10, 0.10, 0.10))
	for i: int in 5:
		p.path([37 + i * 7, -117, 34 + i * 7 + 5 * sin(i * 2.0), -96, 39 + i * 6, -80, 36 + i * 7, -65], [RED, Color(0.3, 0.5, 0.8), Color(0.8, 0.7, 0.2), Color(0.3, 0.6, 0.3), LINEN][i], 1.8)
	p.shadow(-20, -10, 30)
	p.bones("lean", {"coat": "#c06a1e", "trousers": "#4a4a50", "shoes": "#2a2018", "hat": "#d8a020", "hatkind": "helmet"}, -16, -8, 2.5, 0.35)
	# The scarf somebody put around him, for the draught.
	p.shape([-31, -101, 5, -101, 8, -90, -34, -90], Color(0.72, 0.22, 0.26))
	p.shape([-26, -92, -14, -92, -16, -52, -29, -54], Color(0.80, 0.30, 0.32))
	for i: int in 4:
		p.line(-28, -84 + i * 9, -15, -83 + i * 9, LINEN, 2.0)
	p.oval(6, -76, 8, 5, Color(0.42, 0.30, 0.16))
	var peep: float = maxf(0.0, p.sway(3.0)) * 2.0
	p.oval(6, -83 - peep, 5, 5, Color(0.40, 0.58, 0.72))
	p.oval(6, -80 - peep, 3.6, 2.6, Color(0.92, 0.84, 0.36))
	p.oval(8, -84 - peep, 1, 1, INK)
	p.shape([10, -84 - peep, 15, -82 - peep, 10, -81 - peep], INK)


static func _console(p: ScenePainter, free: bool) -> void:
	p.fade(-200, 0, Color(0.09, 0.10, 0.11), Color(0.20, 0.20, 0.20))
	p.rect(-80, -186, 160, 110, Color(0.20, 0.22, 0.22))
	p.frame(-80, -186, 160, 110, ScenePainter.STEEL.darkened(0.4), 2.0)
	for y: int in 7:
		for x: int in 14:
			var i: int = y * 14 + x
			var on: bool = Painter.noise(Vector2i(x + int(p.time * 2.0 + i * 0.37) % 9, y)) > 0.25
			var light: Color = Color(0.3, 1.0, 0.45) if free else Color(1.0, 0.18, 0.12)
			p.oval(-71.5 + x * 11, -175 + y * 14.5, 3.4, 3.4, light if on else light.darkened(0.55))
	p.glow(0, -130, 95, Color(0.2, 0.9, 0.4, 0.05) if free else Color(1.0, 0.15, 0.1, 0.06))
	p.shape([-82, -72, 82, -72, 92, 0, -92, 0], Color(0.33, 0.34, 0.33))
	p.shape([-82, -72, 82, -72, 83, -66, -83, -66], Color(0.50, 0.52, 0.50))
	for i: int in 8:
		p.rect(-70 + i * 12, -56, 5, 34, INK)
		p.rect(-72 + i * 12, -50 + (i * 11) % 22, 9, 7, LINEN)
	p.line(-60, -66, -46, -104, ScenePainter.STEEL, 2.4)
	p.oval(-44, -108, 6, 8, INK)
	# Headphones, warm, talking to nobody.
	p.canvas.draw_arc(Vector2(46, -34), 22, PI, TAU, 24, INK, 6.0)
	p.oval(24, -28, 8, 12, Color(0.18, 0.18, 0.19))
	p.oval(68, -28, 8, 12, Color(0.18, 0.18, 0.19))
	p.oval(25, -28, 4, 8, Color(0.45, 0.20, 0.16))
	p.oval(67, -28, 4, 8, Color(0.45, 0.20, 0.16))
	for i: int in 3:
		var t: float = fmod(p.time * 0.7 + i / 3.0, 1.0)
		p.canvas.draw_arc(Vector2(46, -28), 6 + 14 * t, -0.9, 0.9, 10, Color(1.0, 0.9, 0.6, 0.7 * (1.0 - t)), 1.6)


static func _lift(p: ScenePainter, node: String) -> void:
	if node in ["klettern", "schacht", "seil", "riskant", "haelt", "reisst"]:
		_shaft(p)
		return
	var on: bool = node == "frei"
	p.room(Color(0.40, 0.38, 0.35), -26, Color(0.24, 0.23, 0.22))
	p.rect(-66, -176, 100, 152, Color(0.30, 0.31, 0.32))
	p.rect(-60, -170, 43, 146, Color(0.60, 0.62, 0.62))
	p.rect(-15, -170, 43, 146, Color(0.57, 0.59, 0.59))
	p.line(-16, -170, -16, -24, INK, 2.0)
	p.rect(-46, -194, 60, 14, INK)
	p.words("- 9 -", -16, -183, 11, Color(1.0, 0.55, 0.15) if on else Color(0.35, 0.22, 0.12), 58)
	p.rect(-52, -138, 70, 64, Color(0.96, 0.94, 0.86))
	p.words(Language.t("Bitte erst stören,"), -17, -124, 8, INK, 68)
	p.words(Language.t("wenn jemand anruft."), -17, -114, 8, INK, 68)
	p.words("SPATZ", -17, -101, 9, INK, 68)
	var gold: Color = Color(0.88, 0.68, 0.18)
	p.line(-17, -79, -17, -90, gold, 2.6)
	for i: int in 3:
		p.line(-17, -86, -17 + (i - 1) * 7, -96, gold, 2.4)
	p.rect(44, -134, 36, 74, ScenePainter.STEEL.darkened(0.2))
	for i: int in 2:
		var glow: Color = Color(1.0, 0.86, 0.45) if on else Color(0.30, 0.30, 0.28)
		if on:
			p.glow(62, -118 + i * 32, 16, Color(1.0, 0.8, 0.3, 0.4))
		p.oval(62, -118 + i * 32, 8, 8, glow)
	p.words("E", 62, -114, 10, INK, 20)
	p.words(Language.t("Verantwortung"), 62, -70, 5, INK, 36)
	if on:
		for i: int in 3:
			var t: float = fmod(p.time * 0.4 + i / 3.0, 1.0)
			p.words("♪", 44 + 20 * i + 4 * p.sway(3.0, i), -136 - 50 * t, 14, Color(1.0, 0.86, 0.45, 1.0 - t), 30, false)


static func _shaft(p: ScenePainter) -> void:
	p.fade(-200, 0, Color(0.34, 0.33, 0.32), Color(0.02, 0.02, 0.03))
	for i: int in 9:
		var wide: float = 84.0 - i * 6.0
		var y: float = -196.0 + i * 22.0
		p.line(-wide, y, wide, y, Color(0.42, 0.41, 0.39, 0.5 - i * 0.05), 2.0)
	for side: float in [-1.0, 1.0]:
		p.line(80 * side, -200, 34 * side, 0, Color(0.5, 0.5, 0.48, 0.5), 3.0)
	p.place(Vector2(0, -200), 0.035 * p.sway(0.9))
	p.line(0, 0, 0, 210, Color(0.62, 0.52, 0.34), 3.4)
	p.bones("hang", {"coat": "#4a5668", "shirt": "#d8d0bc", "trousers": "#2c3038", "shoes": "#1c1612", "glasses": true}, 0, 172, 2.45, 0.2)
	p.shape([-3, 92, 3, 92, 5, 122, 0, 129, -5, 122], RED)
	p.place()
	p.fade(-26, 2, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.95))
	p.words("-40 m", 60, -10, 9, Color(0.5, 0.5, 0.45), 40)


# --- Places -------------------------------------------------------------------

static func _fire_escape(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.34, 0.26, 0.20), Color(0.24, 0.19, 0.16))
	for y: int in 13:
		for x: int in 7:
			p.frame(-92 + x * 28 + (y % 2) * 14, -200 + y * 16, 28, 16, Color(0.20, 0.15, 0.12), 1.0)
	p.rect(44, -160, 38, 52, Color(0.10, 0.11, 0.12))
	p.frame(44, -160, 38, 52, Color(0.50, 0.46, 0.40), 3.0)
	var rust: Color = Color(0.52, 0.26, 0.12)
	for x: float in [-34.0, 22.0]:
		p.line(x, -200, x, 0, rust, 5.0)
	for i: int in 11:
		p.line(-34, -192 + i * 18, 22, -192 + i * 18 + (5 if i == 7 else 0), rust.darkened(0.2), 3.6)
	p.place(Vector2(-6, -174), 0.03 * p.sway(1.1))
	p.bones("hang", {"coat": "#5a5a62", "trousers": "#2c3038", "shoes": "#1c1612", "glasses": true, "hat": "#4a4a50", "hatkind": "brim"}, 0, 130, 2.4, -0.2)
	p.thing("clipboard", 26, 98, 1.6, -0.2, 0.25)
	p.shape([-2, 52, 3, 52, 5, 82, 0, 90, -5, 82], Color(0.45, 0.12, 0.14))
	p.place()


static func _bed(p: ScenePainter, x: float, y: float, s: float, blanket: Color, frame: Color = Color(0.62, 0.64, 0.64)) -> void:
	# From the side, the pillow is on the left.
	p.shadow(x, y, 74 * s, 6 * s)
	for foot: float in [-66.0, 66.0]:
		p.rect(x + foot * s - 2 * s, y - 34 * s, 4 * s, 34 * s, frame.darkened(0.3))
	p.rect(x - 70 * s, y - 74 * s, 5 * s, 58 * s, frame)
	p.rect(x + 65 * s, y - 58 * s, 5 * s, 42 * s, frame)
	p.rect(x - 68 * s, y - 26 * s, 136 * s, 7 * s, frame.darkened(0.15))
	p.rect(x - 65 * s, y - 40 * s, 130 * s, 15 * s, LINEN.darkened(0.12))
	p.oval(x - 46 * s, y - 43 * s, 19 * s, 8 * s, LINEN.lightened(0.3))
	if blanket.a > 0.0:
		p.shape([x - 28 * s, y - 42 * s, x + 65 * s, y - 42 * s, x + 66 * s, y - 22 * s, x - 26 * s, y - 20 * s], blanket)


static func _lying(p: ScenePainter, x: float, y: float, s: float, look: Dictionary, blanket: Color, pose: Dictionary) -> void:
	var breath: float = p.sway(1.3, x) * 1.2
	p.head(look, x - 34 * s, y - 50 * s, 1.75 * s, 0.7, -1.25, pose)
	p.shape([x - 30 * s, y - 40 * s, x - 22 * s, y - (60 * s + breath), x + 8 * s, y - (61 * s + breath), x + 34 * s, y - 52 * s, x + 56 * s, y - 54 * s, x + 65 * s, y - 40 * s, x + 66 * s, y - 21 * s, x - 27 * s, y - 20 * s], blanket)
	p.path([x - 22 * s, y - (58 * s + breath), x - 26 * s, y - 40 * s, x - 24 * s, y - 24 * s], LINEN, 5.0 * s)


static func _guest_bed(p: ScenePainter) -> void:
	p.room(Color(0.46, 0.33, 0.24), -44, Color(0.34, 0.22, 0.14))
	for i: int in 8:
		p.rect(-88 + i * 24, -200, 6, 156, Color(0.52, 0.38, 0.28))
	p.rect(24, -170, 36, 44, Color(0.70, 0.56, 0.26))
	p.rect(28, -166, 28, 36, Color(0.20, 0.26, 0.24))
	p.skull({}, 42, -134, 1.3, 0.2)
	_bed(p, 0, -28, 1.08, Color(0.55, 0.22, 0.22), Color(0.48, 0.32, 0.18))
	for i: int in 4:
		p.rect(-24 + i * 23, -73, 11, 24, Color(0.70, 0.62, 0.42))
	for i: int in 3:
		p.rect(-90 + i, -28 + i * 8 - 1, 38 - i * 2, 8, [Color(0.16, 0.14, 0.14), Color(0.36, 0.12, 0.12), Color(0.14, 0.20, 0.30)][i])
		p.rect(-90 + i, -26 + i * 8, 38 - i * 2, 4, LINEN.darkened(0.1))
		p.words("†", -71, -21 + i * 8, 7, Color(0.85, 0.70, 0.30), 20, false)
	p.skull({}, 71, -4, 1.9, -0.2)


static func _radio(p: ScenePainter) -> void:
	p.room(Color(0.30, 0.28, 0.24), -60, Color(0.20, 0.18, 0.16))
	p.rect(-84, -182, 104, 112, Color(0.30, 0.33, 0.28))
	p.frame(-84, -182, 104, 112, Color(0.16, 0.18, 0.15), 2.4)
	p.rect(-76, -174, 88, 24, Color(0.92, 0.78, 0.42))
	for i: int in 3:
		p.words(["Wien", "Budapest", "Barcelona"][i], -61 + i * 29, -160, 6, INK, 30)
		p.line(-61 + i * 29, -157, -61 + i * 29, -151, INK, 1.0)
	p.line(-32 + 28 * p.sway(0.5), -174, -32 + 28 * p.sway(0.5), -150, RED, 1.6)
	for i: int in 3:
		p.oval(-64 + i * 26, -128, 9, 9, INK)
		p.line(-64 + i * 26, -128, -64 + i * 26 + 6, -134 + i * 4, LINEN, 1.6)
	if fmod(p.time, 1.0) < 0.5:
		p.oval(4, -143, 3.4, 3.4, Color(1.0, 0.35, 0.2))
		p.glow(4, -143, 13, Color(1.0, 0.3, 0.2, 0.4))
	for i: int in 5:
		p.line(-74, -108 + i * 6, -30, -108 + i * 6, INK, 2.4)
	p.bones("lap", {"coat": "#4a5a4a"}, 34, 14, 3.1, -0.5)
	# Headphones, and the tenant in his ear.
	p.canvas.draw_arc(Vector2(36, -92), 20, PI + 0.5, TAU, 22, INK, 6.0)
	p.oval(54, -86, 7, 12, INK)
	p.oval(52, -86, 3.5, 8, Color(0.45, 0.20, 0.16))
	var crawl: float = p.sway(0.8) * 6.0
	p.line(60, -200, 60 + crawl * 0.3, -110 + crawl, Color(0.8, 0.8, 0.8, 0.4), 0.8)
	for side: float in [-1.0, 1.0]:
		for i: int in 4:
			p.path([60, -106 + crawl, 60 + (6 + i) * side, -113 + crawl + i * 3, 60 + (9 + i) * side, -106 + crawl + i * 4], INK, 1.3)
	p.oval(60, -106 + crawl, 4, 5, Color(0.10, 0.08, 0.08))
	p.shape([-86, -40, 86, -40, 92, -26, -92, -26], ScenePainter.WOOD.lightened(0.1))
	p.rect(-92, -26, 184, 28, ScenePainter.WOOD.darkened(0.15))
	p.oval(-30, -38, 12, 3, INK)
	p.line(-30, -38, -22, -74, ScenePainter.STEEL, 2.6)
	p.oval(-20, -80, 7, 10, Color(0.40, 0.42, 0.42))


static func _dachshund(p: ScenePainter, awake: bool) -> void:
	p.room(Color(0.40, 0.32, 0.25), -70, Color(0.32, 0.26, 0.22))
	p.rect(-84, -178, 34, 60, Color(0.24, 0.16, 0.10))
	p.oval(-67, -156, 11, 11, LINEN)
	p.line(-67, -156, -67, -163, INK, 1.4)
	p.shadow(0, -14, 80, 10)
	p.bones("flat", {"coat": "#8a6a5a", "trousers": "#4a4a50", "shoes": "#a8402c"}, 4, -24, 2.6, -0.15)
	var nod: float = 0.10 * p.sway(5.0) if awake else 0.0
	p.thing("dachshund", 4, -44 if not awake else -30, 2.5, -1.05, nod + (0.0 if awake else 0.06), Color(0.50, 0.28, 0.13))
	if awake:
		p.place(Vector2(-62, -18), 0.3)
		p.rect(-15, -2.5, 30, 5, ScenePainter.BONE)
		for x: float in [-15.0, 15.0]:
			p.oval(x, -3, 4.6, 3.8, ScenePainter.BONE)
			p.oval(x, 3, 4.6, 3.8, ScenePainter.BONE)
		p.place()


static func _boat(p: ScenePainter, taken: bool) -> void:
	p.sky(Color(0.18, 0.20, 0.24), Color(0.55, 0.42, 0.30), -112, Color(0.20, 0.27, 0.27))
	for i: int in 9:
		var y: float = -106.0 + i * 12.0
		var x: float = 8.0 * p.sway(0.7, i)
		p.line(-70 + (i * 37) % 90 + x, y, -40 + (i * 37) % 90 + x, y, Color(0.60, 0.56, 0.45, 0.4), 1.4)
	p.place(Vector2(0, 2.0 * p.sway(0.9)), 0.02 * p.sway(0.7))
	p.shape([-84, -92, 84, -92, 62, -10, -62, -10], ScenePainter.WOOD.darkened(0.25))
	p.shape([-74, -88, 74, -88, 54, -22, -54, -22], ScenePainter.WOOD.lightened(0.05))
	for i: int in 5:
		p.line(-70 + i * 4, -78 + i * 13, 70 - i * 4, -78 + i * 13, ScenePainter.WOOD.darkened(0.3), 1.2)
	p.rect(-73, -92, 146, 15, ScenePainter.WOOD.lightened(0.18))
	p.words(Language.t("Bis Wien, einfache Fahrt"), 0, -81, 9, INK, 140)
	p.glow(-36, -46, 40, Color(1.0, 0.72, 0.3, 0.14 + 0.03 * p.sway(7.0)))
	p.thing("lantern", -38, -28, 1.9, 0.4, 0.0, Color(0.34, 0.30, 0.24))
	if not taken:
		p.shape([-10, -54, 20, -58, 25, -38, -5, -33], Color(0.36, 0.40, 0.26))
		p.path([4, -57, 9, -35], Color(0.65, 0.55, 0.35), 2.0)
		p.path([-8, -44, 23, -48], Color(0.65, 0.55, 0.35), 2.0)
		for x: float in [36.0, 50.0]:
			p.shape([x - 4, -58, x + 5, -58, x + 6, -44, x + 13, -40, x + 13, -34, x - 5, -34], Color(0.22, 0.14, 0.09))
			p.oval(x + 0.5, -58, 4.5, 1.8, Color(0.05, 0.04, 0.03))
	p.place()


static func _border(p: ScenePainter, open: bool) -> void:
	p.town(-80)
	for i: int in 3:
		p.bones("flat", {"coat": ["#6a5a4a", "#7a3a3a", "#4a5a6a"][i], "trousers": "#38343a", "shoes": "#2a2018"}, 14, -52 + i * 20, 1.7, 0.1)
	p.thing("bowl", -2, -40, 1.5, 0.0, 0.0, Color(0.80, 0.80, 0.76))
	p.rect(-62, -160, 6, 150, LINEN)
	for i: int in 5:
		p.shape([-62, -150 + i * 30, -56, -156 + i * 30, -56, -142 + i * 30, -62, -136 + i * 30], Color(0.20, 0.42, 0.72))
	p.rect(-82, -190, 118, 40, LINEN)
	p.frame(-82, -190, 118, 40, Color(0.20, 0.42, 0.72), 3.0)
	p.words(Language.t("GRENZE"), -23, -172, 15, INK, 114)
	p.words("Freistaat Bayern", -23, -158, 9, INK, 114)
	p.rect(46, -142, 4, 134, ScenePainter.STEEL.darkened(0.3))
	p.shape([38, -150, 50, -150, 64, -164, 64, -122, 50, -138, 38, -138], ScenePainter.STEEL)
	for i: int in 9:
		var x: float = 36.0 + i * 6.0
		p.oval(x, -126 + 9.0 * sin(i * PI / 8.0) + p.sway(2.0, i) * 0.6, 4, 4, Color(0.25, 0.50, 0.82) if i % 2 == 0 else Color.WHITE)
	if p.talking or fmod(p.time, 2.0) < 1.0:
		for i: int in 3:
			p.canvas.draw_arc(Vector2(64, -143), 6.0 + i * 5.0, -2.4, 2.4, 14, Color(1, 0.9, 0.6, 0.7 - i * 0.2), 1.6)
	p.place(Vector2(-60, -60), -0.5 if open else 0.0)
	for i: int in 10:
		p.rect(i * 14.0, -4, 14, 8, RED if i % 2 == 0 else LINEN)
	p.place()
	p.oval(-60, -60, 7, 7, INK)


static func _ward(p: ScenePainter) -> void:
	p.room(Color(0.52, 0.58, 0.54), -48, Color(0.36, 0.38, 0.37))
	p.rect(-86, -96, 172, 4, Color(0.36, 0.46, 0.42))


static func _halm(p: ScenePainter, node: String) -> void:
	_ward(p)
	p.rect(-20, -184, 84, 66, Color(0.62, 0.46, 0.28))
	p.shape([-20, -118, -20, -134, -4, -142, 6, -130, 22, -150, 30, -128, 48, -138, 64, -128, 64, -118], Color(0.24, 0.17, 0.13))
	p.frame(-20, -184, 84, 66, LINEN, 3.0)
	var look: Dictionary = Content.unit("halm")["look"]
	var suit: Color = PersonModel.color_of(look, "coat", "#3a4250")
	if node == "leer":
		_bed(p, 0, -20, 1.15, Color(0.50, 0.62, 0.66))
		p.oval(-53, -78, 17, 7, Color(0.54, 0.52, 0.46))
		p.oval(-53, -80, 12, 4, Color(0.26, 0.24, 0.20))
		for i: int in 14:
			p.line(-68 + i * 2.3, -76 + i % 3 * 2, -64 + i * 2.3, -82 + i % 4, Color(0.70, 0.67, 0.60), 0.9)
		var peep: float = maxf(0.0, p.sway(2.0)) * 3.0
		p.oval(-53, -85 - peep, 6, 5.4, Color(0.48, 0.34, 0.22))
		p.oval(-50.5, -87 - peep, 1.1, 1.1, INK)
		p.shape([-48, -87 - peep, -43, -85 - peep, -48, -84 - peep], Color(0.85, 0.66, 0.2))
		p.oval(-53, -76, 15, 4, Color(0.60, 0.57, 0.50))
		return
	if node in ["start", "ruetteln", "spritze"]:
		_bed(p, 0, -20, 1.15, Color(0, 0, 0, 0))
		var mumble: float = maxf(0.0, p.sway(6.0)) * 0.7 if fmod(p.time, 4.0) < 1.6 else 0.0
		p.head(look, -39, -78, 2.0, 0.7, -1.25, {"mouth": mumble} if mumble > 0.0 and fmod(p.time, 0.4) < 0.2 else {"blink": true})
		p.shape([-34, -66, -26, -88, 4, -90, 26, -82, 26, -66], suit)
		p.shape([-30, -78, -16, -79, -6, -76, -16, -73], RED.darkened(0.2))
		p.shape([18, -82, 62, -78, 64, -66, 18, -66], suit.darkened(0.25))
		# The soles of somebody who has walked a great deal in his sleep.
		for i: int in 2:
			var x: float = 66.0 + i * 9.0
			p.oval(x, -79 - i * 4, 7, 14, Color(0.80, 0.58, 0.44))
			for t: int in 5:
				p.oval(x - 5 + t * 2.6, -93 - i * 4 + absf(t - 1.0), 1.7, 2.4, Color(0.80, 0.58, 0.44))
			p.path([x - 3, -88 - i * 4, x + 2, -80 - i * 4, x - 3, -74 - i * 4, x + 2, -69 - i * 4], Color(0.44, 0.26, 0.18), 1.0)
		if fmod(p.time, 4.0) < 1.6:
			p.words("Moment mal …", -36, -112, 11, INK, 90)
	else:
		_bed(p, 0, -20, 1.15, Color(0.50, 0.62, 0.66))
		p.person(look, 4 + p.sway(18.0) * 0.5, -48, 2.35, -0.15, 0.0, {"ready": true, "mouth": 0.4 + 0.6 * absf(p.sway(8.0)) if p.talking or node == "wach" else 0.0})
	p.rect(28, -52, 50, 24, ScenePainter.PAPER.lightened(0.15))
	p.words("Halm, F.", 53, -42, 8, INK, 48)
	p.words(Language.t("nicht freiwillig"), 53, -33, 6, RED, 48)


static func _sleepers(p: ScenePainter, node: String) -> void:
	_ward(p)
	var up: bool = node in ["wach", "emma"]
	var gone: bool = node == "leer"
	var skins: Array = ["#e2b594", "#b07a58", "#d8a982", "#e6bfa0"]
	var hairs: Array = ["#8a8478", "#2a1c14", "#b88a3a", "#6a4a2a"]
	for row: int in 2:
		for i: int in 2 + row % 2:
			var x: float = -52.0 + i * 74.0 + row * 24.0
			var y: float = -96.0 + row * 26.0
			_bed(p, x, y, 0.5, Color(0.50, 0.62, 0.66))
			var look: Dictionary = {"kind": "person", "coat": "#8a9a94", "hat": "", "skin": skins[(i + row) % 4], "hair": hairs[(i * 2 + row) % 4]}
			if up:
				p.cut = 24.0
				p.person(look, x - 10, y + 6, 0.95, 0.3)
				p.cut = -14.0
				p.shape([x - 28, y - 21, x + 32, y - 21, x + 33, y - 8, x - 28, y - 8], Color(0.50, 0.62, 0.66))
			elif not gone:
				_lying(p, x, y, 0.5, look, Color(0.50, 0.62, 0.66), {"blink": true})
	var emma: Dictionary = Content.unit("emma")["look"]
	var woman: Dictionary = {"kind": "person", "coat": "#4a5a7a", "hat": "", "skin": "#d8a982", "hair": "#5a3a24", "hairdo": "bun", "wear": "scarf"}
	if up:
		p.person(emma, -30, -2, 2.4, 0.2, 0.0, {"mouth": maxf(0.0, p.sway(8.0)) if p.talking else 0.0})
		if node == "emma":
			p.person(woman, 18, -2, 2.3, -0.2)
			p.shape([42, -30, 76, -30, 78, -4, 40, -4], Color(0.36, 0.20, 0.11))
			p.path([52, -30, 54, -38, 64, -38, 66, -30], Color(0.20, 0.12, 0.06), 3.0)
		else:
			_bed(p, 46, -4, 0.75, Color(0.62, 0.42, 0.46))
		return
	_bed(p, 0, -6, 1.1, Color(0.62, 0.42, 0.46))
	if gone:
		p.shape([-6, -56, 42, -56, 45, -84, -9, -84], Color(0.36, 0.20, 0.11))
		p.path([8, -84, 10, -93, 26, -93, 28, -84], Color(0.20, 0.12, 0.06), 3.0)
		p.rect(2, -78, 32, 16, ScenePainter.PAPER.lightened(0.15))
		p.words(Language.t("Bitte Bonbon"), 18, -68, 6, INK, 32)
		for i: int in 4:
			p.oval(-26 + i * 6, -52 - i % 2 * 3, 3.4, 2.4, [RED, Color(0.8, 0.7, 0.2), TEAL, LINEN][i].darkened(0.25))
		return
	# Two in one picture: the hand between the beds is the point.
	_lying(p, 0, -6, 1.1, emma, Color(0.62, 0.42, 0.46), {"blink": true})
	p.shape([-16, -60, -10, -66, 10, -34, 4, -28], PersonModel.color_of(emma, "coat", "#c25a4a"))
	p.oval(10, -28, 5, 5, PersonModel.color_of(emma, "skin", "#e6bfa0"))
	p.oval(16, -25, 6, 5.4, Color(0.80, 0.60, 0.46))
	for i: int in 4:
		p.line(8 + i * 2.6, -30, 11 + i * 2.6, -21, Color(0.66, 0.46, 0.34), 1.0)
	p.shape([20, -30, 24, -20, 56, 2, 72, 2], Color(0.29, 0.35, 0.48))


static func _altar(p: ScenePainter, taken: bool) -> void:
	p.fade(-200, 2, Color(0.10, 0.09, 0.12), Color(0.24, 0.20, 0.20))
	for i: int in 3:
		var x: float = -50.0 + i * 50.0
		p.shape([x - 15, -96, x - 15, -168, x, -192, x + 15, -168, x + 15, -96], [Color(0.20, 0.30, 0.52), Color(0.60, 0.24, 0.18), Color(0.24, 0.42, 0.30)][i])
		p.oval(x, -164, 7, 7, Color(0.86, 0.70, 0.30))
		p.line(x, -190, x, -96, INK, 1.4)
		for j: int in 3:
			p.line(x - 15, -154 + j * 20, x + 15, -154 + j * 20, INK, 1.4)
	p.shape([-86, -70, 86, -70, 92, 4, -92, 4], Color(0.74, 0.70, 0.62))
	p.shape([-80, -76, 80, -76, 86, -54, -86, -54], Color(0.92, 0.90, 0.84))
	for i: int in 9:
		p.oval(-77 + i * 19, -54, 9, 7, Color(0.92, 0.90, 0.84))
	p.words("✝", 0, -14, 26, Color(0.58, 0.44, 0.20), 60, false)
	if taken:
		p.oval(-14, -65, 27, 7, Color(0.70, 0.67, 0.60))
		p.oval(-14, -65, 14, 4, Color(0.95, 0.93, 0.87))
		_candle(p, -14, -64)
	else:
		p.glow(-14, -86, 44, Color(1.0, 0.75, 0.3, 0.13 + 0.03 * p.sway(1.4)))
		p.thing("plug", -30, -68, 1.9, 0.5, 1.1, Color(0.17, 0.17, 0.19))
	_candle(p, -70, -62)
	p.oval(56, -65, 27, 8, Color(0.40, 0.10, 0.14))
	for i: int in 9:
		p.place(Vector2(36 + (i % 5) * 9 - (i / 5) * -4, -66 + (i / 5) * 6), 0.2 * sin(i * 3.0))
		p.rect(-1.4, -6, 2.8, 9, ScenePainter.BONE)
		p.oval(0, -6, 2.1, 1.7, ScenePainter.BONE)
		p.oval(0, 3, 2.1, 1.7, ScenePainter.BONE)
	p.place()
	p.canvas.draw_arc(Vector2(56, -68), 28, PI, TAU, 24, Color(0.85, 0.95, 1.0, 0.7), 1.6)
	p.rect(28, -69, 56, 14, Color(0.85, 0.95, 1.0, 0.13))
	p.path([40, -84, 46, -90, 52, -93], Color(1, 1, 1, 0.8), 2.4)


static func _candle(p: ScenePainter, x: float, y: float) -> void:
	p.rect(x - 3.5, y - 34, 7, 34, Color(0.94, 0.90, 0.78))
	p.glow(x, y - 42, 20, Color(1.0, 0.7, 0.25, 0.28))
	p.oval(x + 0.6 * p.sway(8.0), y - 41, 2.6, 6 + p.sway(11.0), Color(1.0, 0.82, 0.36))


static func _tower(p: ScenePainter, node: String) -> void:
	if node in ["aussicht", "geschafft", "oben"]:
		p.fade(-200, -120, Color(0.24, 0.22, 0.24), Color(0.68, 0.50, 0.30))
		p.fade(-120, 2, Color(0.40, 0.33, 0.22), Color(0.26, 0.22, 0.18))
		p.shape([-86, -100, -30, -106, 20, -96, 86, -110, 86, -102, 20, -87, -30, -98, -86, -91], Color(0.42, 0.54, 0.56))
		p.shape([44, -128, 44, -120, 78, -122, 78, -132, 70, -132, 70, -138, 62, -138, 62, -130], Color(0.24, 0.18, 0.14))
		for i: int in 40:
			var x: float = -84.0 + (i * 43) % 168
			var y: float = -84.0 + (i * 29) % 52
			p.shape([x, y, x + 5, y - 5, x + 10, y, x + 10, y + 7, x, y + 7], Color(0.42, 0.20, 0.14).darkened(0.1 * (i % 4)))
		# From up here the chalk outlines make a face.
		p.oval(2, -48, 34, 20, Color(0.44, 0.40, 0.34))
		var chalk: Color = Color(0.96, 0.95, 0.90)
		for side: float in [-1.0, 1.0]:
			p.ring(2 + 11 * side, -55, 3, chalk, 1.6)
			p.line(2 + 11 * side - 4, -49, 2 + 11 * side + 4, -49, chalk, 1.6)
		p.canvas.draw_arc(Vector2(2, -48), 13, 0.35, PI - 0.35, 14, chalk, 2.0)
		for i: int in 5:
			p.shape([-90 + i * 42, 4, -90 + i * 42, -14, -80 + i * 42, -24, -70 + i * 42, -14, -70 + i * 42, 4], Color(0.55, 0.50, 0.42))
		return
	p.fade(-200, 2, Color(0.03, 0.03, 0.04), Color(0.26, 0.23, 0.20))
	for i: int in 13:
		var turn: float = i * 0.52 + 0.4
		var y: float = 0.0 - i * 15.0
		var out: float = cos(turn) * (72.0 - i * 2.4)
		var light: float = 0.62 - i * 0.045
		var near: float = sin(turn) * 9.0
		p.shape([0, y - 12, out, y - 12 + near, out * 0.94, y + near, 0, y], Color(light, light * 0.92, light * 0.8))
		p.shape([0, y - 14, out, y - 14 + near, out * 1.02, y - 9 + near, 0, y - 10], Color(light + 0.1, light + 0.05, light))
	p.rect(-7, -200, 14, 204, Color(0.40, 0.36, 0.31))
	p.rect(-7, -200, 4, 204, Color(0.52, 0.47, 0.40))
	# The other way down.
	var fall: float = fmod(p.time, 7.0)
	if fall < 0.9:
		p.person({"kind": "person", "coat": "#5a4028", "hat": "", "skin": "#d8a982", "hair": "#4a3826", "robe": true, "hairdo": "bald"}, 54, -190 + fall * 330.0, 1.2, 0.2, 2.8 + fall, {"mouth": 1.0})
	for i: int in 3:
		var t: float = fmod(p.time * 0.13 + i * 0.33, 1.0)
		p.place(Vector2(-60 + 20 * p.sway(1.2, i), -200 + 200 * t), p.sway(1.4, i))
		p.shape([-7, 0, 0, -2.4, 7, 0, 0, 2], Color(0.75, 0.75, 0.78))
	p.place()


static func _leaves(p: ScenePainter, swept: bool) -> void:
	p.town(-84)
	var soil: Array = [ScenePainter.LEAF, Color(0.62, 0.40, 0.12), Color(0.42, 0.20, 0.10), Color(0.36, 0.30, 0.14)]
	p.shadow(0, -8, 82, 10)
	if swept:
		p.bones("lap", {"coat": "#5a4a3a", "trousers": "#38343a", "hat": "#6a4a28", "hatkind": "brim"}, 0, -10, 2.5, 0.15)
	else:
		p.oval(0, -26, 66, 38, soil[2])
		p.skull({"hat": "#6a4a28", "hatkind": "brim"}, 0, -52, 3.6, 0.15)
		p.oval(0, -28, 60, 30, soil[2])
		p.thing("hand", 52, -28, 1.7, 0.3, 0.2, ScenePainter.BONE)
	for i: int in 170:
		var t: float = Painter.noise(Vector2i(i, 1))
		var u: float = Painter.noise(Vector2i(i, 2))
		var x: float = (t * 2.0 - 1.0) * (84.0 if swept else 74.0)
		var high: float = (8.0 if swept else 60.0 * sqrt(maxf(0.0, 1.0 - pow(x / 76.0, 2.0))))
		if not swept and absf(x) < 17.0:
			high = 48.0
		p.place(Vector2(x, -5 - u * high), i * 1.3)
		p.shape([-7, 0, -1, -3.6, 7, 0, -1, 3.6], (soil[i % 4] as Color).lightened(0.12 * u))
	for i: int in 5:
		var t: float = fmod(p.time * 0.2 + i * 0.2, 1.0)
		p.place(Vector2(-90 + 190 * t, -150 + i * 16 + 60 * t + 8 * p.sway(2.0, i)), p.time * 2.0 + i)
		p.shape([-6, 0, -1, -3, 6, 0, -1, 3], soil[i % 4])
	p.place()


static func _drawers(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.16, 0.13, 0.10), Color(0.24, 0.18, 0.13))
	var names: Array = ["Aab", "Abt", "Baur", "Beck", "Cano", "Dorn", "Ebner", "Fink", "Gaus", "Hahn", "Ilg", "Junk", "Kolb", "Lutz", "Zyx"]
	for y: int in 5:
		for x: int in 3:
			var i: int = y * 3 + x
			var open: bool = i == 7
			var at: Vector2 = Vector2(-82 + x * 55, -192 + y * 38)
			if open:
				p.rect(at.x, at.y, 53, 36, INK)
				at += Vector2(-4, 9)
				p.rect(at.x + 4, at.y - 8, 53, 10, Color(0.20, 0.13, 0.08))
				# The only one that has something in it.
				p.rect(at.x + 13, at.y - 11, 6, 14, Color(0.80, 0.90, 0.92))
				p.oval(at.x + 16, at.y - 13, 4, 3.4, Color(0.86, 0.62, 0.30))
				p.shape([at.x + 36, at.y - 13, at.x + 48, at.y - 11, at.x + 46, at.y + 6, at.x + 34, at.y + 6], Color(0.92, 0.76, 0.78))
			p.rect(at.x, at.y, 53 + (8 if open else 0), 36, ScenePainter.WOOD.lightened(0.05 if (x + y) % 2 == 0 else 0.0))
			p.frame(at.x, at.y, 53 + (8 if open else 0), 36, ScenePainter.WOOD.darkened(0.5), 1.6)
			var mid: float = at.x + 26.5 + (4 if open else 0)
			p.rect(mid - 21, at.y + 5, 42, 17, ScenePainter.PAPER)
			p.words(names[i], mid, at.y + 12, 7, INK, 40)
			p.words(Language.t("Nie geboren"), mid, at.y + 19, 6, RED, 40)
			p.oval(mid, at.y + 28, 6, 2.6, FigureModel.BRASS)


static func _stamps(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.24, 0.20, 0.15), Color(0.36, 0.28, 0.20))
	for y: int in 3:
		p.rect(-84, -148 + y * 46, 168, 5, ScenePainter.WOOD.darkened(0.35))
		for x: int in 7:
			p.thing("stamp", -72 + x * 24, -150 + y * 46, 2.0, 0.2, 0.0, [ScenePainter.WOOD, Color(0.32, 0.18, 0.11), Color(0.58, 0.40, 0.22)][(x + y) % 3])
	var causes: Array = [Language.t("Hunger"), Language.t("Kälte"), Language.t("Neugier"), Language.t("Schwager")]
	for i: int in 4:
		p.place(Vector2(-54 + i * 36, -30 + 9 * (i % 2)), [-0.16, 0.1, -0.08, 0.2][i])
		p.rect(-20, -9, 40, 15, Color(0.90, 0.87, 0.76))
		p.frame(-18, -7, 36, 11, RED, 1.2)
		p.words(causes[i], 0, 1.6, 8, RED, 36)
	p.place()
	# Still in its wrapping.
	p.rect(35, -94, 26, 35, Color(0.85, 0.95, 1.0, 0.22))
	p.frame(35, -94, 26, 35, Color(0.92, 0.98, 1.0, 0.7), 1.2)
	p.path([39, -90, 45, -84, 41, -75], Color(1, 1, 1, 0.75), 1.6)
	p.words(Language.t("Lebt noch"), 48, -96, 6, Color(0.6, 1.0, 0.6), 34)


static func _flagpole(p: ScenePainter, gone: bool) -> void:
	p.sky(Color(0.22, 0.28, 0.36), Color(0.76, 0.58, 0.34), -62, Color(0.36, 0.34, 0.32))
	p.oval(-52, -160, 15, 15, Color(1.0, 0.86, 0.50))
	for i: int in 7:
		p.shape([-90 + i * 28, -62, -90 + i * 28, -70 - (i * 13) % 14, -78 + i * 28, -80 - (i * 13) % 14, -66 + i * 28, -62], Color(0.32, 0.22, 0.17))
	p.rect(-86, -64, 172, 6, Color(0.52, 0.49, 0.44))
	if gone:
		p.oval(52, -30, 16, 6, Color(0.24, 0.22, 0.21))
		for i: int in 4:
			p.oval(44 + (i % 2) * 16, -33 + (i / 2) * 6, 2.2, 1.4, INK)
	else:
		p.rect(50, -200, 5, 170, ScenePainter.STEEL)
		p.rect(50, -200, 1.8, 170, ScenePainter.STEEL.lightened(0.4))
		p.oval(52, -30, 14, 5, ScenePainter.STEEL.darkened(0.3))
		p.path([56, -200, 60 + 3 * p.sway(5.0), -120, 56, -46], LINEN, 1.2)
		p.shape([48, -196, 20 + 3 * p.sway(4.0), -190, 14 + 4 * p.sway(4.0, 1.0), -172, 26 + 3 * p.sway(4.0, 2.0), -160, 48, -166], Color(0.55, 0.22, 0.18))
	p.deck_chair(-28, -12, 2.2, Color(0.76, 0.50, 0.16))
	p.bones("deck", {"glasses": true, "hat": "#d8c070", "hatkind": "brim", "trousers": "#2f7a8a"}, -28, -12, 2.2, 1.1)
	p.rect(28, -26, 9, 18, Color(0.95, 0.62, 0.14))
	p.words("50", 32.5, -14, 7, INK, 10)
	p.rect(30, -30, 5, 4, LINEN)


static func _bench(p: ScenePainter, after: bool) -> void:
	p.country(-92, Color(0.26, 0.27, 0.18))
	p.shape([-86, -92, 86, -92, 86, -66, -86, -60], Color(0.24, 0.42, 0.50))
	for i: int in 5:
		p.line(-70 + i * 34 + 5 * p.sway(0.8, i), -84 + (i * 7) % 16, -52 + i * 34 + 5 * p.sway(0.8, i), -84 + (i * 7) % 16, Color(0.65, 0.78, 0.80, 0.5), 1.4)
	p.shadow(0, -10, 80, 8)
	for i: int in 3:
		p.rect(-76, -86 + i * 11, 152, 7, ScenePainter.WOOD.lightened(0.04 * i))
	p.rect(-76, -48, 152, 9, ScenePainter.WOOD.lightened(0.15))
	for x: float in [-64.0, 62.0]:
		p.rect(x, -88, 5, 80, INK)
	p.bones("lap", {"coat": "#5a6a3a", "trousers": "#6a5a40", "shoes": "#3a2818", "hat": "#5a4a28", "hatkind": "brim"}, -34, -12, 2.45, 0.35)
	p.place(Vector2(-22, -66), 0.12)
	p.rect(-8, -11, 16, 20, LINEN)
	p.rect(-6, -9, 12, 13, Color(0.40, 0.50, 0.46))
	p.oval(0, -4, 2.8, 3.2, ScenePainter.SKIN)
	p.shape([-5, 4, -3, 0, 3, 0, 5, 4], RED)
	p.line(4, 4, 6, -9, INK, 1.4)
	p.place()
	if after:
		p.shape([26, -64, 44, -64, 42, -49, 28, -49], LINEN)
		p.ring(46, -57, 4, LINEN, 2.0)
		p.oval(35, -64, 9, 2.6, Color(0.30, 0.20, 0.12))
		p.oval(29, -60, 3.4, 1.8, Color(0.80, 0.14, 0.26))
	else:
		# Wiped clean, every day, by somebody.
		p.rect(14, -48, 44, 9, ScenePainter.WOOD.lightened(0.42))
		var t: float = fmod(p.time, 3.0)
		if t < 0.6:
			p.line(46 - 5, -44, 46 + 5, -44, Color(1, 1, 0.9, 1.0 - t), 1.4)
			p.line(46, -49, 46, -39, Color(1, 1, 0.9, 1.0 - t), 1.4)


static func _dent(p: ScenePainter) -> void:
	p.room(Color(0.36, 0.33, 0.29), -84, Color(0.24, 0.21, 0.19))
	p.rect(-62, -176, 124, 60, Color(0.40, 0.42, 0.42))
	for i: int in 9:
		p.rect(-56 + i * 14, -170, 4, 52, Color(0.26, 0.28, 0.28))
	p.shape([-58, -126, 58, -126, 80, 2, -80, 2], LINEN.darkened(0.16))
	for i: int in 6:
		p.line(-70 + i * 4, -8 - i * 20, -50 + i * 8, -14 - i * 18, LINEN.darkened(0.32), 1.4)
	p.oval(0, -110, 38, 15, LINEN.lightened(0.2))
	p.oval(0, -108, 14, 8, LINEN.darkened(0.12))
	# The older dent has one arm more than usual.
	var old: Color = Color(0.56, 0.52, 0.44)
	p.oval(24, -78, 19, 21, old)
	p.oval(28, -34, 15, 32, old)
	for y: float in [-86.0, -70.0, -54.0]:
		p.path([28, y, 48, y + 4, 58, y + 18], old, 9.0)
	var mine: Color = Color(0.42, 0.38, 0.33)
	p.oval(-2, -70, 17, 23, mine)
	for side: float in [-1.0, 1.0]:
		p.path([-2 + 12 * side, -84, -2 + 24 * side, -66, -2 + 22 * side, -46], mine, 8.0)
		p.path([-2 + 7 * side, -54, -2 + 11 * side, -28, -2 + 10 * side, -6], mine, 11.0)
	p.oval(-4, -73, 11, 16, mine.darkened(0.14))


static func _stores(p: ScenePainter) -> void:
	p.room(Color(0.42, 0.42, 0.38), -40, Color(0.26, 0.25, 0.23))
	p.rect(-76, -172, 92, 96, Color(0.24, 0.25, 0.24))
	p.rect(-70, -166, 80, 84, Color(0.05, 0.05, 0.05))
	for i: int in 3:
		p.rect(-66, -142 + i * 22, 72, 2, Color(0.20, 0.19, 0.17))
		for j: int in 4:
			p.rect(-62 + j * 17, -154 + i * 22 + j % 2 * 3, 10, 12 - j % 2 * 3, [Color(0.28, 0.20, 0.13), Color(0.16, 0.22, 0.24), Color(0.24, 0.25, 0.17)][(i + j) % 3])
	p.rect(-82, -82, 104, 10, ScenePainter.STEEL)
	p.thing("hand", -10, -84 + 0.6 * p.sway(1.2), 2.7, 0.15, -0.12, Color(0.62, 0.68, 0.56))
	p.rect(32, -168, 50, 100, ScenePainter.PAPER)
	p.frame(32, -168, 50, 100, INK, 1.4)
	p.words(Language.t("PREISE"), 57, -155, 11, RED, 48)
	for i: int in 6:
		p.line(38, -143 + i * 12, 58 + (i * 5) % 8, -143 + i * 12, INK, 1.6)
		p.words(str([3, 12, 40, 8, 99, 1][i]), 74, -140 + i * 12, 8, INK, 16)
	p.words(Language.t("AUSGABE"), -30, -54, 15, Color(0.86, 0.72, 0.24), 100)


static func _gate(p: ScenePainter, open: bool) -> void:
	p.fade(-200, 2, Color(0.28, 0.25, 0.22), Color(0.20, 0.18, 0.16))
	if open:
		p.town(-60)
		for i: int in 5:
			p.bones("flat", {"coat": ["#5a4a3a", "#3a4a5a", "#6a3a3a", "#4a5a3a", "#5a5a5a"][i]}, -36 + (i * 41) % 76, -54 + i * 9, 0.7 + i * 0.12, 0.2, 0.0, i % 2 == 0)
		p.rect(-90, -200, 180, 34, Color(0.38, 0.34, 0.30))
		for side: float in [-1.0, 1.0]:
			p.rect(-90 if side < 0 else 56, -200, 34, 204, Color(0.42, 0.38, 0.33))
			p.shape([56 * side, -166, 38 * side, -158, 38 * side, 2, 56 * side, 4], ScenePainter.WOOD.darkened(0.3))
		return
	var push: float = 1.6 * maxf(0.0, p.sway(2.2))
	p.rect(-10, -190, 24, 192, Color(0.56, 0.42, 0.26))
	# Fir green, a ribbon and an elbow.
	for i: int in 26:
		var y: float = -6.0 - i * 6.6
		p.line(2, y, -9 + (i * 7) % 5, y - 8, Color(0.13, 0.30, 0.16).lightened(0.08 * (i % 3)), 3.0)
		p.line(2, y, 14 - (i * 5) % 5, y - 7, Color(0.16, 0.36, 0.18).lightened(0.06 * (i % 3)), 3.0)
	p.shape([-10, -122, 14, -132, 14, -114, -10, -104], Color(0.72, 0.62, 0.86))
	p.words("RUHE", 2, -114, 7, INK, 24)
	for side: float in [-1.0, 1.0]:
		var x: float = -90.0 if side < 0 else 14.0 + push
		var wide: float = 80.0 - (push if side < 0 else 0.0)
		p.rect(x, -194, wide, 198, ScenePainter.WOOD.darkened(0.12))
		for i: int in 5:
			p.line(x + i * 16, -194, x + i * 16, 4, ScenePainter.WOOD.darkened(0.5), 1.6)
		for y: float in [-170.0, -90.0, -26.0]:
			p.rect(x, y, wide, 10, Color(0.22, 0.22, 0.23))
			for i: int in 5:
				p.oval(x + 8 + i * 16, y + 5, 2.2, 2.2, ScenePainter.STEEL)
	# The elbow has made it through.
	p.shape([0, -78, 4, -66, 30 + push, -58, 34 + push, -66, 26 + push, -78], Color(0.20, 0.20, 0.24))
	p.shape([0, -66, 6, -48, 24 + push, -54, 30 + push, -62], Color(0.24, 0.24, 0.29))
	p.oval(29 + push, -65, 6, 7, Color(0.28, 0.28, 0.33))


# --- Ways down ----------------------------------------------------------------

static func _shipping(p: ScenePainter, node: String) -> void:
	if node in ["fahrt", "vertreter", "puls", "ankunft"]:
		_inside_coffin(p, node)
		return
	p.room(Color(0.33, 0.34, 0.33), -70, Color(0.20, 0.20, 0.20))
	for i: int in 4:
		p.rect(-84 + i * 46, -196, 30, 8, Color(0.26, 0.27, 0.27))
	for i: int in 3:
		p.thing("coffin", -62 + i * 60, -84, 1.5, 0.5, 0.0, ScenePainter.WOOD.darkened(0.35 - i * 0.08))
	p.shape([-92, -40, 92, -56, 92, -26, -92, -6], Color(0.13, 0.13, 0.14))
	for i: int in 9:
		var x: float = -90.0 + fmod(i * 22.0 + p.time * 6.0, 184.0)
		p.line(x, -39 - (x + 92) * 0.087, x, -7 - (x + 92) * 0.108, Color(0.30, 0.31, 0.32), 3.0)
	if node != "leer":
		p.thing("coffin_open", 0, -28, 3.0, 0.75, 0.0, ScenePainter.WOOD)
		p.rect(-26, -34, 52, 22, ScenePainter.PAPER)
		p.words(Language.t("An: SPATZ"), 0, -23, 9, RED, 50)
		p.words(Language.t("Knoten 12"), 0, -14, 8, INK, 50)
	else:
		p.oval(0, -44, 26, 7, LINEN)
		p.oval(2, -52, 13, 8, INK)
		p.oval(-10, -58, 6, 5.5, INK)
		p.shape([-15, -61, -14, -68, -10, -63], INK)
		p.shape([-9, -63, -5, -68, -5, -60], INK)
		p.path([13, -50, 24, -48, 25, -56 + 3.0 * p.sway(1.5)], INK, 3.0)


## Not much to see from in there, but a lot to hear.
static func _inside_coffin(p: ScenePainter, node: String) -> void:
	p.fade(-200, 2, Color(0.06, 0.04, 0.03), Color(0.12, 0.08, 0.05))
	var jolt: float = 1.2 * p.sway(11.0)
	p.place(Vector2(0, jolt))
	for i: int in 6:
		p.rect(-88 + i * 30, -196, 28, 196, Color(0.20, 0.13, 0.08).lightened(0.02 * (i % 3)))
		p.path([-78 + i * 30, -190, -74 + i * 30, -120, -80 + i * 30, -60, -76 + i * 30, -6], Color(0.13, 0.08, 0.05), 1.4)
	for i: int in 5:
		p.line(24 + i * 7, -150, 20 + i * 7, -118, Color(0.42, 0.30, 0.20), 1.6)
	p.line(18, -128, 62, -140, Color(0.42, 0.30, 0.20), 1.6)
	p.place()
	if node == "ankunft":
		p.shape([-92, -200, 92, -200, 92, -150, -92, -120], Color(0.75, 0.88, 0.95))
		p.glow(0, -170, 120, Color(0.7, 0.9, 1.0, 0.25))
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
	for side: float in [-1.0, 1.0]:
		p.shape([side * 60, 2, side * 26, 2, side * 6, -30, side * 16, -40], Color(0.72, 0.42, 0.14))
		p.oval(side * 8, -36, 11, 7, Color(0.85, 0.66, 0.52))
	for i: int in 3:
		p.oval(0, -46 - i * 7, 6 - i, 5, [Color(0.86, 0.30, 0.34), Color(0.92, 0.86, 0.60), Color(0.80, 0.50, 0.75)][i])


static func _slab(p: ScenePainter, node: String) -> void:
	if node in ["gang", "brief", "unten"]:
		_passage(p, node)
		return
	p.fade(-200, -96, Color(0.13, 0.11, 0.15), Color(0.24, 0.21, 0.24))
	for i: int in 3:
		p.shape([-78 + i * 60, -96, -78 + i * 60, -186, -60 + i * 60, -204, -42 + i * 60, -186, -42 + i * 60, -96], Color(0.10, 0.09, 0.13))
	p.shape([-92, -96, 92, -96, 92, 4, -92, 4], Color(0.38, 0.35, 0.33))
	for i: int in 5:
		p.line(-92 + i * 46, -96, -140 + i * 70, 4, Color(0.27, 0.25, 0.24), 1.4)
		p.line(-92, -90 + i * i * 6, 92, -90 + i * i * 6, Color(0.27, 0.25, 0.24), 1.4)
	var open: bool = node in ["heben", "spalier", "offen"]
	if open:
		p.oval(0, -38, 58, 26, Color(0.02, 0.02, 0.03))
		for i: int in 4:
			p.shape([-44 + i * 9, -44 + i * 9, 44 - i * 9, -44 + i * 9, 40 - i * 9, -37 + i * 9, -40 + i * 9, -37 + i * 9], Color(0.36, 0.32, 0.28).darkened(i * 0.22))
			_candle(p, -34 + i * 9, -42 + i * 9)
	var at: Vector2 = Vector2(40, -2) if open else Vector2(0, -38)
	p.oval(at.x, at.y + 4, 58, 26, Color(0.25, 0.18, 0.08))
	p.oval(at.x, at.y, 58, 26, FigureModel.BRASS.darkened(0.12))
	p.oval(at.x, at.y, 48, 21, FigureModel.BRASS.darkened(0.3))
	p.oval(at.x, at.y - 3, 21, 11, FigureModel.BRASS.lightened(0.15))
	p.rect(at.x - 11, at.y + 5, 22, 7, FigureModel.BRASS.lightened(0.15))
	for side: float in [-1.0, 1.0]:
		p.oval(at.x + side * 8, at.y - 3, 5, 3.6, INK)
	for i: int in 5:
		p.line(at.x - 8 + i * 4, at.y + 6, at.x - 8 + i * 4, at.y + 12, INK, 1.2)
	if node in ["besetzt", "spalier"]:
		for i: int in 5:
			var side: float = -70.0 + i * 35.0
			if node == "spalier" and i == 2:
				continue
			p.somebody("steckerwache" if i % 2 == 0 else "watt", side, -14 - (i % 2) * 22, 2.0, -0.1 * (i - 2), 0.0, {"mouth": maxf(0.0, p.sway(5.0, i * 0.6))})
	elif not open:
		var breath: float = 0.5 + 0.5 * p.sway(0.9)
		p.oval(-40, -62 - breath * 18, 9 + breath * 10, 5 + breath * 5, Color(0.9, 0.9, 0.95, 0.22 * (1.0 - breath)))


static func _passage(p: ScenePainter, node: String) -> void:
	p.fade(-200, 2, Color(0.12, 0.10, 0.09), Color(0.20, 0.17, 0.14))
	p.shape([-92, 4, -92, -204, -34, -150, -34, -52], Color(0.30, 0.26, 0.22))
	p.shape([92, 4, 92, -204, 34, -150, 34, -52], Color(0.26, 0.22, 0.19))
	p.shape([-34, -52, 34, -52, 92, 4, -92, 4], Color(0.22, 0.19, 0.17))
	p.rect(-34, -150, 68, 98, Color(0.04, 0.04, 0.05))
	for i: int in 6:
		p.place(Vector2(-86 + (i % 2) * 6, -160 + i * 19), 0.12 - i * 0.03)
		p.words(["VOLTA", "FARAD", "KEVIN", "HENRY", "WEBER", "JOULE"][i], 24, 0, 9, Color(0.62, 0.56, 0.48), 50)
	p.place()
	if node == "unten":
		p.rect(-26, -140, 52, 88, Color(0.30, 0.32, 0.34))
		p.frame(-26, -140, 52, 88, Color(0.5, 0.75, 1.0, 0.5 + 0.2 * p.sway(20.0)), 2.6)
		p.glow(0, -94, 80, Color(0.4, 0.65, 1.0, 0.14 + 0.05 * p.sway(20.0)))
		for i: int in 6:
			var x: float = -70.0 + i * 26.0
			p.oval(x, -12, 5, 9, Color(0.24, 0.15, 0.09).lightened(0.05 * (i % 3)))
			p.oval(x + 11, -12, 5, 9, Color(0.24, 0.15, 0.09).lightened(0.05 * (i % 3)))
			p.oval(x, -6, 2.6, 3.2, INK)
			p.oval(x + 11, -6, 2.6, 3.2, INK)
		return
	p.bones("lap", {"coat": "#4a4163", "trousers": "#33302f"}, 48, -6, 1.9, -0.6, 0.0)
	_candle(p, -52, -14)
	p.glow(-52, -30, 60, Color(1.0, 0.7, 0.3, 0.13 + 0.03 * p.sway(7.0)))
	if node == "brief":
		p.place(Vector2(-4, -8), -0.08)
		p.rect(-38, -84, 76, 84, ScenePainter.PAPER)
		for i: int in 6:
			p.line(-30, -72 + i * 10, 30 - (i * 11) % 22, -72 + i * 10, Color(0.25, 0.22, 0.35), 1.2)
		p.words(Language.t("aus Holz"), 0, -7, 11, RED, 70)
		p.place()
	else:
		p.shape([-6, -20, 22, -24, 26, -10, -2, -6], ScenePainter.PAPER)


## From the landing stage to the largest cellar of Ulm.
static func _river(p: ScenePainter, node: String) -> void:
	match node:
		"kammer": _bottles(p)
		"tauchen", "fahrt": _pipe(p, node == "fahrt")
		_: _boat(p, node == "leer")


static func _pipe(p: ScenePainter, by_boat: bool) -> void:
	p.fade(-200, 2, Color(0.03, 0.05, 0.06), Color(0.05, 0.09, 0.10))
	for i: int in 5:
		p.ring(0, -92, 104 - i * 19, Color(0.24, 0.27, 0.27).darkened(0.12 * i), 9.0 - i)
	for i: int in 3:
		var side: float = [-64.0, 62.0, 30.0][i]
		p.bones("sit", {"coat": ["#5a6a7a", "#7a5a4a", "#4a5a3a"][i], "trousers": "#33302f"}, side, -40 + 2.0 * p.sway(1.0, i), 1.6 - i * 0.25, -0.5 if side > 0 else 0.5)
	p.shape([-92, -34, 92, -34, 92, 4, -92, 4], Color(0.10, 0.20, 0.22, 0.9))
	for i: int in 6:
		p.line(-80 + (i * 31) % 120 + 6 * p.sway(0.8, i), -28 + i * 5, -50 + (i * 31) % 120 + 6 * p.sway(0.8, i), -28 + i * 5, Color(0.5, 0.62, 0.6, 0.4), 1.4)
	if by_boat:
		p.place(Vector2(0, 1.6 * p.sway(1.1)))
		p.somebody("egon", -20, -26, 2.0, 0.4, 0.0, {"sit": true})
		p.somebody("schorsch", 24, -26, 2.0, -0.4, 0.0, {"sit": true})
		p.shape([-64, -38, 64, -38, 46, -10, -46, -10], ScenePainter.WOOD.darkened(0.1))
		p.thing("lantern", 0, -36, 1.5, 0.3, 0.0, Color(0.34, 0.30, 0.24))
		p.glow(0, -58, 70, Color(1.0, 0.75, 0.35, 0.16 + 0.03 * p.sway(7.0)))
		p.place()
	else:
		p.thing("hand", -10, -46 + 3.0 * p.sway(1.2), 2.6, 0.4, 0.5, Color(0.55, 0.64, 0.60))
		for i: int in 6:
			var rise: float = fmod(p.time * 24.0 + i * 23.0, 110.0)
			p.ring(-30 + i * 13 + 4 * p.sway(2.0, i), -30 - rise, 2.0 + i % 3, Color(0.7, 0.85, 0.9, 0.6), 1.0)


static func _bottles(p: ScenePainter) -> void:
	p.fade(-200, 2, Color(0.07, 0.10, 0.12), Color(0.14, 0.20, 0.22))
	for row: int in 5:
		var y: float = -150.0 + row * 24.0
		var wide: float = 6.0 + row * 2.4
		p.rect(-92, y, 184, 3, Color(0.24, 0.20, 0.16))
		for i: int in ceili(184.0 / wide):
			var x: float = -90.0 + i * wide
			var glint: float = 0.12 * maxf(0.0, p.sway(1.4, i * 0.7 + row))
			p.rect(x, y - wide * 1.25, wide * 0.72, wide * 1.25, Color(0.36, 0.60, 0.68).lightened(glint))
			p.rect(x + wide * 0.22, y - wide * 1.7, wide * 0.28, wide * 0.5, Color(0.30, 0.50, 0.58))
	var names: Array[String] = ["Hedwig", "Maier", "?"]
	for i: int in 3:
		var x: float = -56.0 + i * 56.0
		p.shape([x - 17, 2, x - 17, -56, x - 6, -72, x - 6, -90, x + 6, -90, x + 6, -72, x + 17, -56, x + 17, 2], Color(0.42, 0.68, 0.76, 0.92))
		p.shape([x - 14, 0, x - 14, -54, x - 10, -60, x - 10, 0], Color(0.75, 0.92, 0.96, 0.6))
		p.rect(x - 7, -97, 14, 9, FigureModel.BRASS)
		p.rect(x - 17, -44, 34, 22, ScenePainter.PAPER)
		p.words(names[i] if names[i] != "?" else Language.t("Du"), x, -29, 10, INK if i < 2 else RED, 34)
