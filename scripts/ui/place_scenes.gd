class_name PlaceScenes
extends RefCounted

## Pictures for things in the places around the city, from Altheim to the university.

const RED: Color = Color(0.70, 0.18, 0.13)
const PLASTER: Color = Color(0.78, 0.74, 0.64)

const IDS: Array[String] = ["zapfsaeule", "altheim"]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		"zapfsaeule": _pump(p, node)
		"altheim": _candidate(p)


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
