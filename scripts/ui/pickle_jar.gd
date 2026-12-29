class_name PickleJar
extends RefCounted

## The jar around the head from "Ein Gurkenglas". The head swims between the two layers.
## Drawn for a picture 200 high, with the origin at the middle of its lower edge.

const Finish = FigureModel.Finish
const BRINE: Color = Color(0.46, 0.52, 0.20)
const GHERKIN: Color = Color(0.36, 0.46, 0.16)
const PAPER: Color = Color(0.86, 0.80, 0.62)
const DILL: Color = Color(0.42, 0.54, 0.20)
const HALF: float = 68.0
const TOP: float = -168.0
const FLOOR: float = -12.0
const SURFACE: float = -160.0
## Place, length and slant of the gherkins at the bottom.
const PICKLES: Array[Array] = [[Vector2(-46, -34), 16.0, 1.2], [Vector2(-29, -20), 15.0, 0.15], [Vector2(48, -30), 17.0, -1.1], [Vector2(33, -20), 14.0, -0.1]]


static func _outline(inset: float) -> Array:
	var half: float = HALF - inset
	return [
		-half + 14, TOP + inset, half - 14, TOP + inset, half - 3, TOP + 14, half, TOP + 26,
		half, FLOOR - 12, half - 4, FLOOR - 4, half - 12, FLOOR - inset,
		-half + 12, FLOOR - inset, -half + 4, FLOOR - 4, -half, FLOOR - 12, -half, TOP + 26, -half + 3, TOP + 14,
	]


static func draw_back(p: ScenePainter) -> void:
	# The ledge it stands on, and the wall of the lane behind it.
	p.stage("glas_sims", func(s: StageModel) -> void:
		s.box(-92, -206, 184, 200, -40, 6, Color(0.30, 0.27, 0.23), Finish.MASONRY, 0.4)
		s.box(-92, FLOOR - 4, 184, 30, 16, 60, Color(0.40, 0.36, 0.29), Finish.ROCK, 2))
	p.fade(-200, FLOOR - 4, Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.25))
	p.shadow(6, FLOOR + 1, HALF + 8, 7)
	p.shape(_outline(0.0), Color(0.20, 0.25, 0.12, 0.93))
	p.glow(0, -98, 74, Color(BRINE.lightened(0.25), 0.65)) # Light from behind makes the brine glow.
	for i: int in 3:
		_dill(p, -50 + i * 48, -44 - i % 2 * 30, 0.3 * p.sway(0.5, i * 2.0), DILL.darkened(0.5))
	_gherkin(p, 52, -84, 15, 1.35 + 0.06 * p.sway(0.7), Color(0.55, 0.60, 0.50))
	_gherkin(p, -54, -100, 13, 1.75 + 0.06 * p.sway(0.6), Color(0.50, 0.55, 0.46))


static func draw_front(p: ScenePainter) -> void:
	p.shape([-HALF + 2, SURFACE, HALF - 2, SURFACE, HALF, FLOOR - 12, HALF - 12, FLOOR, -HALF + 12, FLOOR, -HALF, FLOOR - 12], Color(BRINE, 0.15))
	p.line(-HALF + 6, SURFACE, HALF - 6, SURFACE, Color(0.80, 0.85, 0.50, 0.55), 1.5)
	for i: int in 5: # After nineteen years it still leaks a little.
		p.glow(-12 + i * 6 + 3.0 * p.sway(0.8, i), -52 + i * 7 % 11, 11.0 + 3.0 * p.sway(0.5, i * 1.3), Color(0.55, 0.08, 0.06, 0.34))
	for i: int in PICKLES.size():
		_gherkin(p, PICKLES[i][0].x, PICKLES[i][0].y, PICKLES[i][1], PICKLES[i][2] + 0.02 * p.sway(0.6, i), Color.WHITE.darkened(0.12 * (i % 2)))
	_dill(p, 38, -46, 0.25 * p.sway(0.6), DILL)
	p.stage("senfkoerner", func(s: StageModel) -> void:
		for i: int in 11:
			s.ball(-56 + i * 11.6, FLOOR - 4 - i * 7 % 5, 0, Vector3(2.4, 2.2, 2.2), Color(0.80, 0.64, 0.24).darkened(0.1 * (i % 3)), Finish.SHELL))
	for i: int in 9 if p.talking else 3:
		var share: float = fmod(p.time * (0.28 + 0.05 * (i % 3)) + i * 0.37, 1.0)
		var x: float = 7 + i * 11 % 17 + 3.0 * p.sway(3.0, i * 1.7)
		p.ring(x, lerpf(-84, SURFACE + 2, share), 1.6 + i % 3 * 0.9, Color(0.90, 0.96, 0.72, 0.75), 0.8)
		p.oval(x - 0.6, lerpf(-84, SURFACE + 2, share) - 0.7, 0.6, 0.6, Color(1, 1, 0.94, 0.9))
	_draw_label(p)
	_draw_glass(p)
	p.stage("glasdeckel", _lid)


static func _gherkin(p: ScenePainter, x: float, y: float, length: float, slant: float, tint: Color) -> void:
	p.piece("gurke", func(s: StageModel) -> void:
		for i: int in 5: # Never quite straight
			var from: float = -12.0 + i * 5.0
			s.rod(from, from * from * 0.022, from + 5, (from + 5) * (from + 5) * 0.022, 0, 5.2 + 1.8 * sin((i + 0.3) * 0.7), GHERKIN, Finish.LEATHER, 5.2 + 1.8 * sin((i + 1.3) * 0.7))
			s.melt(1.6)
		s.fresh()
		for i: int in 16:
			var along: float = -13.0 + i * 1.8
			s.ball(along, along * along * 0.022 + [-4.6, 0.4, 4.2, -2.0][i % 4], [4.8, 6.8, 5.0, 6.4][i % 4], Vector3(1.1, 1.1, 0.9), GHERKIN.lightened(0.16), Finish.LEATHER)
		for i: int in 3:
			s.rod(-11, 2 - 3 + i * 3, 11, 2 - 3 + i * 3, 6 - absf(i - 1.0), 0.5, GHERKIN.lightened(0.10), Finish.SKIN)
		s.rod(17, 5, 22, 3, 0, 1.3, Color(0.44, 0.40, 0.20), Finish.WOOD, 0.8), x, y, Vector3(25, 12, 14), length / 17.0, slant, 0.0, false, tint)


static func _dill(p: ScenePainter, x: float, y: float, sway: float, color: Color) -> void:
	p.piece("dill|" + color.to_html(), func(s: StageModel) -> void:
		s.rod(0, 0, 0, -36, 0, 0.9, color, Finish.GRASS, 0.5)
		for i: int in 9:
			var from: float = -7.0 - i * 3.2
			for side: float in [-1.0, 1.0]:
				var reach: float = (10.0 - i * 0.8) * side
				s.rod(0, from, reach, from - 7, i % 3 - 1, 0.6, color, Finish.GRASS, 0.4)
				s.rod(reach * 0.45, from - 3, reach * 0.6, from - 9, i % 3 - 1, 0.5, color, Finish.GRASS, 0.3)
				s.rod(reach * 0.7, from - 5, reach * 1.1, from - 4, i % 3 - 1, 0.5, color, Finish.GRASS, 0.3), x, y, Vector3(14, 50, 3), 1.0, sway * 0.4)


## What used to be inside, and what somebody made of it with a pen.
static func _draw_label(p: ScenePainter) -> void:
	p.sheet(0, -24, 58, 22, 0.0, PAPER)
	p.frame(-27, -33, 54, 18, Color(0.28, 0.40, 0.16), 0.9)
	p.words(Language.t("Gurken"), 0, -25.5, 8, Color(0.24, 0.36, 0.14), 54)
	p.line(-17, -27.5, 17, -29.5, Color(0.62, 0.10, 0.08), 1.5)
	p.words(Language.t("1 Kopf"), 0, -17, 8, Color(0.62, 0.10, 0.08), 54)


static func _draw_glass(p: ScenePainter) -> void:
	var edge: Array = _outline(0.0)
	edge.append_array([edge[0], edge[1]])
	p.path(edge, Color(0.72, 0.82, 0.66, 0.75), 2.0)
	edge = _outline(2.6)
	edge.append_array([edge[0], edge[1]])
	p.path(edge, Color(0.90, 0.96, 0.80, 0.22), 1.6)
	p.shape([-HALF + 8, TOP + 30, -HALF + 16, TOP + 24, -HALF + 16, -52, -HALF + 8, -44], Color(1, 1, 0.92, 0.24))
	p.line(-HALF + 21, TOP + 28, -HALF + 21, -90, Color(1, 1, 0.92, 0.18), 2.0)
	p.line(HALF - 7, TOP + 36, HALF - 7, -40, Color(1, 1, 0.92, 0.22), 2.5)
	p.path([-HALF + 5, FLOOR - 6, -HALF + 14, FLOOR - 2.5, HALF - 14, FLOOR - 2.5, HALF - 5, FLOOR - 6], Color(1, 1, 0.92, 0.35), 1.4)


static func _lid(s: StageModel) -> void:
	var tin: Color = Color(0.70, 0.56, 0.24)
	s.box(-HALF + 8, TOP - 14, HALF * 2 - 16, 17, 10, 40, tin, Finish.METAL, 4)
	s.box(-HALF + 6, TOP, HALF * 2 - 12, 5, 11, 42, tin.lightened(0.08), Finish.METAL, 2)
	for i: int in 24:
		s.rod(-HALF + 12 + i * 4.9, TOP - 9, -HALF + 12 + i * 4.9, TOP - 1, 10, 1.0, tin.darkened(0.14), Finish.METAL)
	for i: int in 4: # Air holes, somebody meant well.
		s.ball(-24 + i * 16, TOP - 12.4, 6, Vector3(2.2, 1.4, 3), Color(0.10, 0.08, 0.05), Finish.GLASS)
