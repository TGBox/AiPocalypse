class_name DailyScenes
extends RefCounted

## Pictures for what happens anyway: the shoe of the third predecessor, who knows better by now,
## and the newspaper that brings the dead of tomorrow.

const Finish = FigureModel.Finish
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const PAPER: Color = ScenePainter.PAPER
const HIDE: Color = Color(0.36, 0.21, 0.12)
const SOLE: Color = Color(0.16, 0.12, 0.10)
const RED: Color = Color(0.70, 0.18, 0.13)
const BONE: Color = Color(0.90, 0.87, 0.76)

const SHOE: String = "ratschuh"
const NEWS: String = "zeitung"
const IDS: Array[String] = [SHOE, NEWS]


static func draw(id: String, node: String, p: ScenePainter) -> void:
	match id:
		SHOE: _shoe(p)
		NEWS: _stand(p, node)


## All that is left of number three. It has opinions.
static func _shoe(p: ScenePainter) -> void:
	p.room(Color(0.34, 0.31, 0.26), -52, Color(0.27, 0.21, 0.15), Finish.MASONRY, Finish.BOARDS)
	p.glow(0, -96, 96, Color(1.0, 0.72, 0.34, 0.30))
	p.shadow(0, -26, 78, 12)
	var open: float = 0.5 + 0.5 * sin(p.time * 7.0) * (1.0 if fmod(p.time, 5.0) < 3.2 else 0.0)
	var gape: int = roundi(open * 2.0)
	p.stage("ratschuh|%d" % gape, func(s: StageModel) -> void:
		var up: float = 5.0 + gape * 5.0
		s.ball(-36, -30, 6, Vector3(38, 6, 20), SOLE, Finish.LEATHER) # The sole has come off at the front and serves as a jaw.
		s.melt(3.0)
		s.ball(34, -31, 4, Vector3(30, 6, 18), SOLE, Finish.LEATHER)
		s.fresh()
		s.ball(-36, -44 - up, 6, Vector3(37, 17, 21), HIDE, Finish.LEATHER)
		s.melt(9.0)
		s.ball(6, -56 - up * 0.5, 4, Vector3(30, 24, 20), HIDE, Finish.LEATHER)
		s.ball(38, -50, 2, Vector3(24, 24, 19), HIDE, Finish.LEATHER)
		s.rod(32, -62, 38, -128, 2, 21, HIDE, Finish.LEATHER, 23)
		s.carve(1.0)
		s.ball(39, -138, 3, Vector3(19, 13, 16), INK, Finish.CLOTH)
		s.fresh()
		s.ball(-40, -34 - up * 0.4, 14, Vector3(28, 4 + up * 0.4, 13), Color(0.30, 0.08, 0.07), Finish.WET)
		for i: int in 7: # Nails, by now good for biting
			s.rod(-66 + i * 8, -36, -65 + i * 8, -41, 24 - absf(i - 3) * 1.6, 1.6, STEEL.lightened(0.2), Finish.METAL, 0.5)
			s.rod(-64 + i * 8, -36 - up, -64 + i * 8, -31 - up, 25 - absf(i - 3) * 1.6, 1.6, STEEL.lightened(0.1), Finish.METAL, 0.5)
		for i: int in 5: # Laces
			s.rod(-10 + i * 8, -72 - up * 0.5 - i * 13, 14 + i * 7, -66 - up * 0.5 - i * 14, 24, 1.7, PAPER, Finish.CLOTH)
			s.ball(-11 + i * 8, -72 - up * 0.5 - i * 13, 23, Vector3(2.4, 2.4, 1.6), FigureModel.BRASS, Finish.METAL)
		s.rod(24, -128, 6, -146, 24, 1.6, PAPER, Finish.CLOTH, 1.6)
		s.hoop(-2, -148, 24, 8, 1.4, PAPER, Finish.CLOTH)
		s.box(48, -92, 16, 18, 22, 3, Color(0.52, 0.34, 0.18), Finish.LEATHER, 1.0) # Kurt has mended it twice.
		for i: int in 4:
			s.rod(46, -89 + i * 4, 51, -89 + i * 4, 26, 0.7, PAPER, Finish.CLOTH)
		# Whatever is left inside looks out.
		s.rod(30, -128, 26, -152, 4, 4.6, BONE, Finish.SHELL, 4.0)
		s.ball(26, -154, 4, Vector3(6.4, 5.6, 5.6), BONE, Finish.SHELL)
		s.rod(44, -128, 48, -148, 2, 3.8, BONE, Finish.SHELL, 3.2)
		s.ball(48, -150, 2, Vector3(5.2, 4.6, 4.6), BONE, Finish.SHELL))
	var wink: bool = fmod(p.time, 4.3) < 0.18
	for x: float in [-32.0, -8.0]: # The eyelets have seen a lot.
		var y: float = -62.0 - (5.0 + gape * 5.0) * 0.8 - (4.0 if x > -20.0 else 0.0)
		p.piece("schuhauge|%s" % wink, func(s: StageModel) -> void:
			s.hoop(0, 0, 0, 7.4, 2.0, FigureModel.BRASS)
			s.ball(0, 0, -1, Vector3(6.4, 1.2 if wink else 6.4, 3), Color(0.94, 0.90, 0.78) if not wink else HIDE.darkened(0.3), Finish.GLASS)
			if not wink:
				s.ball(-1.6, 0.6, 2, Vector3(2.6, 2.8, 1.6), INK, Finish.GLASS), x, y, Vector3(10, 10, 6), 1.2)
	for i: int in 3:
		var t: float = fmod(p.time * 0.22 + i / 3.0, 1.0)
		p.mist(-150 - t * 40, Color(0.75, 0.85, 0.80, 0.10 * (1.0 - t)))


## Adele prints again. The first page is for the dead, the last one for those who still have to go.
static func _stand(p: ScenePainter, node: String) -> void:
	p.town(-58)
	p.shadow(0, -10, 78, 12)
	p.stage("zeitungskasten", func(s: StageModel) -> void:
		var red: Color = Color(0.58, 0.16, 0.12)
		for x: float in [-34.0, 34.0]:
			s.rod(x, -40, x * 1.2, -4, -4, 3.0, STEEL.darkened(0.3))
			s.rod(x, -40, x * 1.2, -4, 14, 3.0, STEEL.darkened(0.3))
		s.box(-46, -124, 92, 88, -8, 26, red, Finish.METAL, 4.0)
		s.box(-52, -132, 104, 12, -10, 32, red.darkened(0.2), Finish.METAL, 3.0)
		s.box(-38, -114, 76, 52, 14, 6, Color(0.16, 0.18, 0.16), Finish.GLASS, 2.0)
		s.box(-42, -56, 84, 12, 17, 4, red.darkened(0.35), Finish.METAL, 1.4)
		s.box(26, -92, 12, 20, 19, 5, STEEL, Finish.METAL, 1.6)
		s.box(30, -88, 4, 8, 23, 2, INK, Finish.METAL, 0.4)
		for i: int in 6: # Rust likes the corners.
			s.ball(-42 + i * 17, -40 - i % 2 * 4, 17, Vector3(7, 4, 2), Color(0.40, 0.22, 0.12), Finish.ROCK)
		s.ball(-30, -138, 2, Vector3(11, 6, 8), Color(0.34, 0.33, 0.36), Finish.HAIR) # A pigeon that reads along
		s.ball(-20, -146, 4, Vector3(5, 5, 5), Color(0.40, 0.40, 0.44), Finish.HAIR)
		s.rod(-16, -146, -10, -144, 5, 1.6, Color(0.76, 0.56, 0.24), Finish.SHELL, 0.4)
		s.ball(-18, -148, 8, Vector3(1.2, 1.2, 1.0), INK, Finish.GLASS))
	p.sheet(0, -88, 64, 44, 0.0)
	p.words(Language.t("SÜDWEST-KURIER"), 0, -101, 8, INK, 62)
	p.words(Language.t("Nachrufe im Voraus"), 0, -92, 5, INK, 60, false)
	for i: int in 3:
		p.frame(-28 + i * 20, -87, 16, 18, INK, 0.8)
		p.head([{"skin": "#d8a982", "hair": "#8a8278", "hatkind": "cap", "hat": "#3b4a3b"}, {"skin": "#c98f68", "hair": "#2a2018"}, {"skin": "#e2b896", "hair": "#b8a88a", "glasses": true}][i], -20 + i * 20, -73, 0.62, 0.1 - i * 0.1)
	if node != "start": # Somebody holds the paper up to the light.
		p.stage("zeitung_hand", func(s: StageModel) -> void:
			for side: float in [-1.0, 1.0]:
				s.rod(82 * side, 0, 62 * side, -34, 40, 10, Color(0.36, 0.30, 0.24), Finish.CLOTH, 8)
				s.ball(58 * side, -40, 44, Vector3(9, 8, 7), ScenePainter.SKIN, Finish.SKIN)
				for i: int in 4:
					s.rod(56 * side, -46 + i * 4, 47 * side, -45 + i * 4, 50, 2.4, ScenePainter.SKIN, Finish.SKIN))
		p.sheet(0, -40, 104, 74, 0.02 + 0.01 * p.sway(1.4))
		p.words(Language.t("SÜDWEST-KURIER"), 0, -62, 12, INK, 98)
		for i: int in 5:
			p.line(-46, -52 + i * 8, -4, -52 + i * 8, Color(INK, 0.6), 1.2)
			p.line(4, -52 + i * 8, 46 - i % 2 * 12, -52 + i * 8, Color(INK, 0.6), 1.2)
