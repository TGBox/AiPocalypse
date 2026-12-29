class_name TraitPicture
extends Control

## Small moving picture for every quirk a hero can start with. The origin is at the middle of
## the lower edge, everything is measured in a space of 240 by 130.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const SPACE: Vector2 = Vector2(240, 130)
const SKIN: Color = ScenePainter.SKIN
const BLOOD: Color = ScenePainter.BLOOD
const BONE: Color = Color(0.90, 0.87, 0.76)
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = ScenePainter.INK
const LINEN: Color = Color(0.86, 0.82, 0.70)
const HIDE: Color = Color(0.50, 0.51, 0.53)
const GOLD: Color = Color(0.82, 0.62, 0.22)

var quirk: String = ""

var _painter: ScenePainter = ScenePainter.new()
var _time: float = 0.0


static func create(id: String, minimum: Vector2) -> TraitPicture:
	var out: TraitPicture = TraitPicture.new()
	out.quirk = id
	out.custom_minimum_size = minimum
	out.clip_contents = true
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return out


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.10, 0.09))
	_painter.time = _time
	_painter.begin_wide(self, size, clampf(snappedf(get_viewport().get_screen_transform().get_scale().x, 0.25), 1.0, 2.0), SPACE)
	paint(quirk, _painter)
	_painter.finish()
	for y: int in range(0, int(size.y), 3):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0, 0, 0, 0.13), 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6), false, 2.0)


static func paint(id: String, p: ScenePainter) -> void:
	match id:
		"kehrwoche": _broom(p)
		"bruddler": _grumbler(p)
		"vereinsmeier": _doctor(p)
		"flink": _hurry(p)
		"kaltmamsell": _hide(p)
		"abitur": _studies(p)
		"gluecklos": _lucky(p)
		"drastisch": _mess(p)
		"vorbelastet": _burglar(p)


## A stairwell, a clean strip through something red, and what the broom has collected.
static func _broom(p: ScenePainter) -> void:
	var push: float = 14.0 * p.sway(1.8)
	p.stage("treppenhaus", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 104, -40, 6, Color(0.50, 0.46, 0.36), Finish.PLASTER)
		s.box(-124, -76, 248, 44, -39, 6, Color(0.30, 0.38, 0.32), Finish.TILES, 0.2)
		s.slab(0, -14, -16, Vector3(124, 22, 2), Color(0.46, 0.42, 0.35), Finish.TILES, 0.2, Vector3(-0.5, 0, 0))
		for i: int in 5:
			s.box(38 + i * 20, -44 - i * 18, 100, 19, -8 - i * 5, 22, Color(0.56, 0.52, 0.44), Finish.ROCK, 1.0)
			s.rod(46 + i * 20, -46 - i * 18, 46 + i * 20, -84 - i * 18, -4 - i * 5, 1.2, STEEL.darkened(0.4))
		s.rod(42, -82, 130, -161, -4, 2.4, WOOD, Finish.WOOD, 2.4, -24)
		s.box(-22, -120, 44, 26, -37, 3, LINEN, Finish.CLOTH, 0.4))
	p.words(Language.t("Kehrwoche"), 0, -104, 9, INK, 40)
	p.stage("lache", func(s: StageModel) -> void:
		s.ball(-24, -16, 0, Vector3(80, 12, 2), BLOOD, Finish.WET)
		s.melt(3.0)
		s.ball(44, -12, 0, Vector3(22, 6, 2), BLOOD, Finish.WET)
		s.ball(-80, -8, 0, Vector3(24, 5, 2), BLOOD, Finish.WET))
	p.worn([-104, -25, -10 + push, -26, -4 + push, -7, -108, -6], Color(0.66, 0.61, 0.50))
	for i: int in 3:
		p.line(-100, -21 + i * 5, -12 + push, -21 + i * 5, Color(0.86, 0.82, 0.70, 0.6), 0.8)
	p.shadow(38 + push * 0.6, -8, 34, 7)
	p.piece("kehricht", func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(27, 13, 12), Color(0.30, 0.25, 0.20), Finish.ROCK)
		for i: int in 12:
			s.ball(-24 + i * 4.3, 6 - 13 * sin(i * 0.27), 8 + i % 3, Vector3(4, 3, 3), Color(0.36, 0.31, 0.25).darkened(0.1 * (i % 3)), Finish.ROCK)
		for i: int in 3:
			s.rod(-20 + i * 9, -6, -26 + i * 11, -17 + i * 3, 4, 1.5, BONE, Finish.SHELL), 40 + push * 0.6, -14, Vector3(32, 22, 14))
	p.skull({}, 54 + push * 0.6, -16, 1.35, -0.4, 0.3)
	p.thing("hand", 34 + push * 0.6, -20, 1.0, -0.2, -PI / 2.0 + 0.1 * p.sway(3.0), BONE)
	p.piece("besen", func(s: StageModel) -> void:
		s.rod(-62, -108, 0, 0, 0, 2.6, WOOD.lightened(0.12), Finish.WOOD)
		s.slab(1, 1, 0, Vector3(15, 4, 6), WOOD, Finish.WOOD, 1.6, Vector3(0, 0, 0.18))
		for i: int in 15:
			s.rod(-13 + i * 2, 4 - i * 0.35, -17 + i * 2.8, 20 - i * 0.3, 1 + i % 3 * 2 - 2, 1.5, Color(0.78, 0.62, 0.27).darkened(0.14 * (i % 3)), Finish.HAIR, 1.0)
		for i: int in 2: # Whoever sweeps has rolled up the sleeves.
			var x: float = -24.0 - i * 19.0
			var y: float = -42.0 - i * 33.0
			s.rod(x - 40, y - 12 - i * 10, x - 8, y - 1, 6, 6.4 + i * 0.4, SKIN, Finish.SKIN, 4.6)
			s.melt(2.0)
			s.ball(x - 1, y, 5, Vector3(6, 5.4, 5), SKIN, Finish.SKIN)
			for k: int in 4:
				s.rod(x - 2 + k * 1.5, y - 5 + k * 2.8, x + 4 + k * 1.3, y - 4 + k * 2.8, 5, 1.7, SKIN, Finish.SKIN)
			s.fresh()
			s.rod(x - 62, y - 22 - i * 14, x - 32, y - 10 - i * 8, 6, 9.4, Color(0.42, 0.30, 0.44), Finish.CLOTH, 8.0), -3 + push, -24, Vector3(112, 118, 26))
	for i: int in 6:
		p.glow(20 + i * 8 + push * 0.6, -30 - fmod(p.time * 14.0 + i * 11.0, 30.0), 6, Color(0.75, 0.70, 0.60, 0.35))


## A face like a rainy Monday, a raised finger and a speech balloon full of complaints.
static func _grumbler(p: ScenePainter) -> void:
	p.stage("stammtisch", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 140, -40, 6, Color(0.36, 0.23, 0.15), Finish.BOARDS, 0.6)
		s.box(-124, -48, 248, 5, -36, 6, WOOD, Finish.WOOD)
		for i: int in 3: # Antlers of whoever contradicted him
			s.box(-112 + i * 27, -126, 16, 14, -35, 3, WOOD.lightened(0.1), Finish.WOOD, 3)
			for side: float in [-1.0, 1.0]:
				s.rod(-104 + i * 27 + 2 * side, -120, -104 + i * 27 + 8 * side, -131, -31, 1.2, BONE, Finish.SHELL, 0.7))
	var look: Dictionary = {"kind": "person", "skin": "#d3a080", "hair": "#8c877c", "face": "square", "brows": "thick", "eyes": "narrow", "mouth": "grim", "nose": "broad", "beard": "handlebar", "wear": "suspenders", "coat": "#55603f", "hatkind": "cap", "hat": "#4a4a38", "build": 1.2}
	p.person(look, -56, 78 + 0.8 * p.sway(5.0), 4.1, 0.18, 0.0, {"mouth": absf(p.sway(5.0))})
	p.thing("hand", 14, -6 + 4.0 * p.sway(5.0), 1.9, 0.3, -PI / 2.0 + 0.14 * p.sway(5.0), SKIN)
	p.piece("sprechblase", func(s: StageModel) -> void:
		s.box(-50, -34, 100, 66, 0, 5, Color(0.92, 0.89, 0.80), Finish.PLASTER, 5)
		s.melt(1.0)
		s.rod(-40, 18, -60, 42, -3, 7, Color(0.92, 0.89, 0.80), Finish.PLASTER, 0.6), 66, -84, Vector3(64, 38, 46))
	for i: int in mini(int(fmod(p.time * 1.6, 5.0)) + 1, 4):
		var points: Array = []
		for j: int in 13:
			points.append_array([22 + j * 6.0, -106 + i * 13 + sin(j * 2.1 + i) * 3.4])
		p.path(points, Color(0.42, 0.10, 0.08), 1.8)
	p.words("!!", 104, -58, 22, Color(0.72, 0.12, 0.08), 30)


## Operating lamp, a saw, a patient who has changed his mind, and a doubtful diploma.
static func _doctor(p: ScenePainter) -> void:
	p.stage("op", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 140, -44, 6, Color(0.30, 0.44, 0.42), Finish.TILES, 0.2)
		s.box(-108, -122, 54, 40, -39, 4, WOOD, Finish.WOOD, 1.2)
		s.box(-104, -118, 46, 32, -37.6, 3, LINEN, Finish.CLOTH, 0.3)
		s.plate(-64, -92, -36, 4, 1.4, Color(0.66, 0.10, 0.08), Finish.GLASS)
		s.rod(42, -140, 42, -122, -20, 3, STEEL)
		s.drum(42, -124, -20, 36, 9, STEEL.lightened(0.15), Finish.METAL, 4)
		for i: int in 5:
			s.ball(18 + i * 12, -113, -12 + 5 * sin(i * 0.8), Vector3(5, 3, 5), Color(1.0, 0.96, 0.76), Finish.GLOW)
		s.box(-10, -30, 134, 7, 0, 34, STEEL, Finish.METAL, 1.6)
		for x: float in [0.0, 106.0]:
			s.rod(x, -24, x, 4, -8, 3, STEEL.darkened(0.3))
		s.ball(34, -38, -10, Vector3(42, 16, 13), Color(0.82, 0.88, 0.84), Finish.CLOTH)
		s.melt(6.0)
		s.ball(-2, -34, -10, Vector3(14, 9, 12), Color(0.82, 0.88, 0.84), Finish.CLOTH)
		s.ball(70, -38, -10, Vector3(18, 13, 14), Color(0.82, 0.88, 0.84), Finish.CLOTH)
		s.stain()
		s.ball(40, -50, 2, Vector3(17, 9, 9), BLOOD, Finish.WET)
		s.ball(28, -36, 4, Vector3(4, 14, 6), BLOOD, Finish.WET)
		s.fresh()
		for i: int in 2: # Bare feet, one with a label
			s.ball(-15, -39 + i * 2, -14 + i * 10, Vector3(5, 9, 4), SKIN.lerp(Color(0.6, 0.7, 0.6), 0.3), Finish.SKIN))
	p.words(Language.t("Dr."), -84, -99, 14, INK, 40)
	p.line(-100, -93, -70, -93, Color(0.55, 0.12, 0.10), 1.4)
	p.sheet(-22, -20, 12, 9, 0.2, LINEN)
	p.head({"skin": "#c9b496", "hair": "#4a3826", "eyes": "wide", "hairdo": "wild", "coat": "#c8d4cc"}, 88, -30, 1.75, -0.5, -0.45 + 0.06 * p.sway(9.0), {"mouth": 1.0})
	p.glow(42, -70, 74, Color(1.0, 0.97, 0.75, 0.20))
	p.person({"kind": "person", "skin": "#d8a982", "wear": "labcoat", "coat": "#8fb8b0", "hatkind": "beanie", "hat": "#6fa8a2", "eyes": "wide", "brows": "thick", "extra": "", "hair": "#4a3826"}, -52, 28, 2.8, 0.45)
	p.piece("mundschutz", func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(13, 9, 9), Color(0.56, 0.78, 0.76), Finish.CLOTH)
		for i: int in 3:
			s.rod(-10, -3 + i * 3.4, 10, -3 + i * 3.4, 7, 0.8, Color(0.46, 0.66, 0.64), Finish.CLOTH)
		s.ball(5, 4, 6, Vector3(3, 2, 3), BLOOD, Finish.WET), -47, -85, Vector3(17, 12, 12))
	var saw: float = 9.0 * p.sway(6.0)
	p.piece("saege", func(s: StageModel) -> void:
		s.slab(27, 3, 0, Vector3(30, 7, 0.8), STEEL.lightened(0.15), Finish.METAL, 0.4, Vector3(0, 0, -0.08))
		s.stain()
		s.ball(34, 10, 0, Vector3(20, 5, 5), BLOOD, Finish.WET)
		s.fresh()
		for i: int in 13:
			s.slab(1 + i * 4.4, 9 + i * 0.36, 0, Vector3(2, 2, 0.7), STEEL.lightened(0.1), Finish.METAL, 0.1, Vector3(0, 0, PI / 4.0))
		s.box(-14, -5, 15, 15, 3, 6, WOOD, Finish.WOOD, 3)
		s.rod(-56, -14, -30, 10, 3, 7, Color(0.86, 0.88, 0.85), Finish.CLOTH, 6)
		s.rod(-30, 10, -14, 3, 3, 6, Color(0.86, 0.88, 0.85), Finish.CLOTH, 5)
		s.ball(-8, 2, 5, Vector3(7, 7, 5), Color(0.70, 0.84, 0.82), Finish.LEATHER)
		for k: int in 4:
			s.ball(-8 + k * 0.6, -3 + k * 3.4, 9, Vector3(4, 1.9, 2.4), Color(0.70, 0.84, 0.82), Finish.LEATHER), 6 + saw, -56, Vector3(66, 24, 24))


## Too many legs for one person, breakfast in both hands.
static func _hurry(p: ScenePainter) -> void:
	p.fade(-130, -20, Color(0.38, 0.24, 0.14), Color(0.78, 0.52, 0.24))
	for i: int in 2: # The town cannot keep up.
		p.piece("vorbei|%d" % i, func(s: StageModel) -> void:
			for k: int in 6:
				var x: float = -118.0 + k * 40.0
				var high: float = 44.0 + 26.0 * Painter.noise(Vector2i(k + i * 6, 5))
				s.box(x, -high, 37, high + 4, -20, 10, Color(0.42, 0.28, 0.18).lightened(0.08 * (k % 3)), Finish.PLASTER, 0.6)
				s.slab(x + 18.5, -high, -24, Vector3(13, 13, 5), Color(0.40, 0.20, 0.13), Finish.TILES, 0.6, Vector3(0, 0, PI / 4.0))
				for w: int in 4:
					s.box(x + 7 + w % 2 * 14, -high + 14 + w / 2 * 18, 7, 10, -19, 3, Color(0.86, 0.58, 0.24) if (w + k) % 5 == 0 else Color(0.10, 0.07, 0.06), Finish.GLASS, 0.6), fposmod(-p.time * 90.0 + i * 240.0, 480.0) - 240.0, -20, Vector3(122, 104, 6), 1.0, 0.0, 0.0, false, Color(1, 1, 1, 0.8))
	p.stage("gehsteig", func(s: StageModel) -> void:
		s.slab(0, -9, -6, Vector3(124, 16, 2), Color(0.36, 0.31, 0.27), Finish.TILES, 0.4, Vector3(-0.5, 0, 0)))
	for i: int in 9:
		var x: float = fposmod(300.0 - p.time * 260.0 + i * 67.0, 300.0) - 120.0
		p.line(x - 60, -116 + i * 11, x, -116 + i * 11, Color(1.0, 0.90, 0.66, 0.35), 1.6)
	p.shadow(0, -7, 34, 6)
	var look: Dictionary = {"kind": "person", "skin": "#d8a982", "hair": "#5a3420", "hairdo": "wild", "eyes": "wide", "coat": "#a8382a", "wear": "scarf", "scarf": "#d0a03a", "trousers": "#34445a", "hatkind": "none"}
	var step: int = int(p.time * 14.0)
	for i: int in 4: # The same person, a moment ago
		var phase: float = ((step - (3 - i) * 2) % 8) * TAU / 8.0
		if i == 3:
			p.person(look, -12, -8, 1.75, 0.95, 0.14, {"walk": snappedf(fposmod(phase, TAU), 0.01), "mouth": 1.0})
		else:
			p.model("eile|%.2f" % fposmod(phase, TAU), PersonModel.build.bind(look, "fist", {"walk": fposmod(phase, TAU)}), -12.0 - (3 - i) * 13.0, -8, 1.75, 0.95, 0.14, Vector2(26, 66), false, "eile", Color(1, 1, 1, 0.22 + 0.13 * i))
	p.piece("wurstsemmel", func(s: StageModel) -> void:
		s.ball(0, -4, 0, Vector3(15, 7, 9), Color(0.80, 0.54, 0.24), Finish.LEATHER)
		s.ball(0, 5, 0, Vector3(14, 5, 9), Color(0.72, 0.46, 0.20), Finish.LEATHER)
		s.box(-15, -1, 30, 4, 9, 18, Color(0.74, 0.28, 0.22), Finish.WET, 2)
		for i: int in 5:
			s.ball(-12 + i * 6, 2.6, 8, Vector3(4, 2, 3), Color(0.40, 0.58, 0.22), Finish.GRASS), 12, -75 + p.sway(14.0), Vector3(18, 14, 13), 0.62, -0.15)
	for i: int in 2:
		p.piece("eilarm|%d" % i, func(s: StageModel) -> void:
			var way: Array = [[-12, 10, -30, 16, -42, 2], [-8, 12, 8, 20, 14, 5]][i]
			s.rod(way[0], way[1], way[2], way[3], 4, 5, Color("#a8382a"), Finish.CLOTH, 4.4)
			s.melt(1.5)
			s.rod(way[2], way[3], way[4], way[5], 6, 4.2, Color("#a8382a"), Finish.CLOTH, 3.6)
			s.fresh()
			s.ball(way[4], way[5], 7, Vector3(4, 4.4, 4), SKIN, Finish.SKIN), -2, -73, Vector3(52, 8, 30))
	p.piece("becher", func(s: StageModel) -> void:
		s.drum(0, -7, 0, 7, 15, LINEN, Finish.SHELL, 1.6)
		s.drum(0, -7.6, 0, 5.6, 1.4, Color(0.20, 0.11, 0.06), Finish.WET)
		s.hoop(-9, 0, 0, 4, 1.4, LINEN, Finish.SHELL), -50, -76, Vector3(16, 14, 12), 0.9, -0.5 + 0.2 * p.sway(9.0))
	for i: int in 6:
		var fall: float = fmod(p.time * 1.3 + i * 0.17, 1.0)
		p.piece("kaffeetropfen", func(s: StageModel) -> void:
			s.ball(0, 0, 0, Vector3(3, 2.6, 2.6), Color(0.28, 0.15, 0.07), Finish.WET), -56 - fall * 48, -84 - sin(fall * PI) * 16 + fall * 26, Vector3(4, 4, 4))


## Bullets fall off a grey chest. The handbag next to it shows where this is going.
static func _hide(p: ScenePainter) -> void:
	p.stage("schaufenster", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 140, -44, 6, Color(0.28, 0.30, 0.40), Finish.PLASTER)
		s.box(30, -16, 100, 22, -4, 30, WOOD, Finish.WOOD, 1.6)
		s.box(26, -20, 108, 5, 0, 36, WOOD.lightened(0.1), Finish.WOOD, 1.6)
		s.box(34, -118, 92, 4, -36, 10, WOOD, Finish.WOOD)
		for i: int in 3: # Purses made of the last ones
			s.box(40 + i * 28, -134, 20, 16, -30, 6, HIDE.darkened(0.1 * i), Finish.LEATHER, 3)
			s.ball(50 + i * 28, -128, -26, Vector3(1.6, 1.6, 1.6), GOLD, Finish.METAL))
	p.stage("dickhaut", func(s: StageModel) -> void:
		s.ball(-46, -2, 0, Vector3(54, 76, 26), HIDE, Finish.LEATHER)
		s.melt(8.0)
		for side: float in [-1.0, 1.0]:
			s.rod(-46 + 40 * side, -62, -46 + 60 * side, 4, 2, 17, HIDE, Finish.LEATHER, 13)
			s.ball(-46 + 19 * side, -48, 18, Vector3(22, 16, 10), HIDE, Finish.LEATHER)
		s.ball(-46, -98, 4, Vector3(20, 23, 18), HIDE.lightened(0.05), Finish.LEATHER)
		s.fresh()
		for side: float in [-1.0, 1.0]:
			s.ball(-46 + 23 * side, -99, 2, Vector3(9, 12, 3), HIDE.darkened(0.08), Finish.LEATHER, Vector3(0, 0.4 * side, 0))
			s.ball(-46 + 8 * side, -101, 20, Vector3(3.6, 2.6, 2.4), Color(0.92, 0.90, 0.84), Finish.GLASS)
			s.ball(-45.4 + 8 * side, -100.8, 22, Vector3(1.6, 1.9, 1.2), INK, Finish.GLASS)
			s.rod(-46 + 3 * side, -106, -46 + 14 * side, -107, 20, 2.0, HIDE.darkened(0.25), Finish.LEATHER, 1.6)
		s.ball(-46, -94, 23, Vector3(5.4, 7, 5), HIDE.lightened(0.02), Finish.LEATHER)
		s.rod(-54, -84, -38, -85.6, 20, 1.2, HIDE.darkened(0.6), Finish.LEATHER)
		for i: int in 34: # Folds and scars
			var x: float = -84.0 + fmod(i * 31.7, 76.0)
			var y: float = -66.0 + fmod(i * 17.3, 66.0)
			var out: float = 26.0 * sqrt(maxf(0.05, 1.0 - pow((x + 46.0) / 56.0, 2.0) - pow((y + 2.0) / 78.0, 2.0)))
			s.rod(x, y, x + 9, y + 3 * sin(i * 1.3), out + (6 if y < -40 else 1), 0.9, HIDE.darkened(0.30), Finish.LEATHER, 0.4)
		for i: int in 4: # Some got stuck
			s.ball(-70 + i * 17, -58 + i % 2 * 22, 29, Vector3(2.4, 2.4, 3), GOLD, Finish.METAL))
	for i: int in 4:
		var t: float = fmod(p.time * 0.9 + i * 0.25, 1.0)
		var at: Vector2 = Vector2(lerpf(130.0, 14.0, t / 0.45), -72 + i * 13)
		if t < 0.45:
			p.line(at.x + 4, at.y, at.x + 34, at.y, Color(1.0, 0.85, 0.5, 0.45), 1.6)
		else:
			var fall: float = (t - 0.45) / 0.55
			at = Vector2(14 + fall * 24.0, -72 + i * 13 - sin(fall * PI) * 14.0 + fall * (68.0 - i * 13.0))
		p.piece("geschoss", func(s: StageModel) -> void:
			s.rod(2, 0, 7, 0, 0, 3, Color(0.78, 0.46, 0.27), Finish.METAL)
			s.ball(0, 0, 0, Vector3(6, 3, 3), Color(0.78, 0.46, 0.27), Finish.METAL), at.x, at.y, Vector3(12, 8, 8), 1.0, 0.0 if t < 0.45 else t * 20.0)
	p.piece("handtasche", func(s: StageModel) -> void:
		for i: int in 8: # The handle
			var a: float = PI + i * PI / 8.0
			s.rod(cos(a) * 20, -20 + sin(a) * 26, cos(a + PI / 8.0) * 20, -20 + sin(a + PI / 8.0) * 26, 0, 2.6, HIDE.darkened(0.3), Finish.LEATHER)
			s.melt(1.0)
		s.fresh()
		s.box(-32, -22, 64, 46, 8, 16, HIDE.darkened(0.04), Finish.LEATHER, 7)
		s.box(-31, -23, 62, 22, 10, 18, HIDE.lightened(0.06), Finish.LEATHER, 6)
		for i: int in 9:
			s.rod(-24 + i * 6, 8 + i % 3 * 4, -18 + i * 6, 9 + i % 2 * 5, 8.4, 0.8, HIDE.darkened(0.35), Finish.LEATHER, 0.4)
		for i: int in 14:
			s.rod(-28 + i * 4.2, -3.6, -26 + i * 4.2, -3.6, 10.6, 0.5, LINEN, Finish.HAIR)
		s.box(-6, -8, 12, 12, 13, 4, GOLD, Finish.METAL, 2)
		s.ball(0, -1, 13, Vector3(1.6, 2.4, 1.4), INK, Finish.METAL)
		for side: float in [-1.0, 1.0]:
			s.hoop(20 * side, -21, 6, 3, 1.0, GOLD), 78, -43, Vector3(36, 52, 28))
	p.place(Vector2(100, -66), 0.12 * p.sway(1.6))
	p.line(0, 0, 0, 12, LINEN, 0.8)
	p.sheet(0, 19, 27, 14, 0.0, LINEN)
	p.words("49,-", 0, 23, 11, INK, 27)
	p.place()


## Two terms of medicine. The practical part winks.
static func _studies(p: ScenePainter) -> void:
	p.stage("anatomie", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 140, -44, 6, Color(0.30, 0.38, 0.33), Finish.TILES, 0.2)
		for i: int in 3:
			s.box(-118, -112 + i * 27, 76, 4, -26, 14, WOOD, Finish.WOOD)
			for j: int in 9:
				var tall: float = 15.0 + Painter.noise(Vector2i(i, j + 70)) * 7.0
				s.box(-116 + j * 8, -112 + i * 27 - tall, 7, tall, -28, 9, [Color(0.55, 0.20, 0.16), Color(0.24, 0.35, 0.50), Color(0.60, 0.48, 0.22), Color(0.26, 0.42, 0.28)][(i * 2 + j) % 4], Finish.LEATHER, 1.0, 0.12 if j == 7 else 0.0)
				s.box(-115.6 + j * 8, -112 + i * 27 - tall * 0.75, 6, 1.6, -27.6, 1, GOLD, Finish.METAL, 0.2)
		s.box(-54, -34, 180, 6, 0, 34, STEEL, Finish.METAL, 1.6)
		for x: float in [-38.0, 86.0]:
			s.rod(x, -30, x, 4, -6, 3, STEEL.darkened(0.3))
		s.box(-110, -16, 56, 5, 6, 30, Color(0.44, 0.18, 0.14), Finish.LEATHER, 1)
		for side: float in [-1.0, 1.0]:
			s.slab(-82 + 13 * side, -19, 4, Vector3(14, 1.6, 12), LINEN, Finish.CLOTH, 0.6, Vector3(0.6, 0, 0.12 * side))
		s.ball(38, -42, -12, Vector3(40, 14, 13), Color(0.84, 0.88, 0.85), Finish.CLOTH)
		s.melt(7.0)
		s.ball(80, -40, -12, Vector3(40, 11, 13), Color(0.84, 0.88, 0.85), Finish.CLOTH)
		s.ball(118, -46, -12, Vector3(10, 14, 12), Color(0.84, 0.88, 0.85), Finish.CLOTH)
		s.fresh()
		for i: int in 9:
			s.rod(6 + i * 12, -50 + i % 3 * 3, 10 + i * 12, -32, 0.6 + i % 2, 1.4, Color(0.78, 0.83, 0.80), Finish.CLOTH, 0.8))
	p.head({"skin": "#a9b89a", "hair": "#2a2520", "hairdo": "slick", "mouth": "smile", "mark": "stitches", "coat": "#c8d4cc"}, -10, -34, 2.3, -0.2, -0.5, {"blink": fmod(p.time, 2.6) < 0.5})
	p.thing("hand", 46, -52, 1.45, 0.0, -PI / 2.0 + 0.2 * p.sway(4.0), Color(0.66, 0.74, 0.62))
	p.piece("doktorhut", func(s: StageModel) -> void:
		var cloth: Color = Color(0.16, 0.16, 0.20)
		s.drum(0, -2, 0, 15, 12, cloth, Finish.CLOTH, 2)
		s.slab(0, -4, 0, Vector3(23, 1.6, 23), cloth.lightened(0.04), Finish.CLOTH, 0.6, Vector3(0.35, PI / 4.0, 0))
		s.carve(0.2)
		s.slab(-16, -12, 0, Vector3(1.6, 14, 14), cloth, Finish.CLOTH, 0.2, Vector3(0, 0, 0.5))
		s.fresh()
		s.ball(0, -7, 1, Vector3(2.4, 1.6, 2.4), GOLD, Finish.METAL)
		s.rod(0, -6, 24, 0, 10, 0.9, GOLD, Finish.HAIR)
		s.rod(24, 0, 24, 11, 10, 0.9, GOLD, Finish.HAIR)
		s.rod(24, 11, 24, 21, 10, 1.6, GOLD, Finish.HAIR, 3), 84, -88 + 2 * p.sway(1.5), Vector3(36, 24, 26))


## Everybody else on this picture is dead. The one who whistles has noticed nothing.
static func _lucky(p: ScenePainter) -> void:
	p.fade(-130, -40, Color(0.46, 0.44, 0.40), Color(0.88, 0.70, 0.38))
	p.glow(-86, -98, 62, Color(1.0, 0.80, 0.36, 0.8))
	p.piece("sonne", func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(17, 17, 10), Color(1.0, 0.84, 0.36), Finish.GLOW)
		for i: int in 12:
			var ray: Vector2 = Vector2.from_angle(i * TAU / 12.0)
			s.rod(ray.x * 21, ray.y * 21, ray.x * (28 + i % 2 * 4), ray.y * (28 + i % 2 * 4), 0, 2.2, Color(1.0, 0.80, 0.32), Finish.GLOW, 0.6), -86, -98, Vector3(34, 34, 34), 1.0, p.time * 0.2)
	p.stage("friedhof", func(s: StageModel) -> void:
		s.ball(-70, -20, -44, Vector3(90, 24, 16), Color(0.34, 0.36, 0.18), Finish.GRASS)
		s.ball(70, -20, -48, Vector3(100, 32, 16), Color(0.30, 0.33, 0.17), Finish.GRASS)
		s.slab(0, -14, -10, Vector3(126, 24, 3), Color(0.30, 0.37, 0.17), Finish.GRASS, 1.0, Vector3(-0.5, 0, 0))
		for i: int in 5:
			var x: float = [-104, -68, -30, 88, 112][i]
			var tall: float = [30, 26, 22, 30, 24][i]
			var stone: Color = Color(0.56, 0.56, 0.54).darkened(0.05 * (i % 3))
			s.box(x - 10, -36 - tall + 10, 20, tall, -14, 5, stone, Finish.ROCK, 1.6, 0.06 * (i % 3 - 1))
			s.melt(1.0)
			s.plate(x, -36 - tall + 10, -16.5, 10, 2.5, stone, Finish.ROCK, 1.2)
			s.fresh()
			s.rod(x, -26 - tall - 5, x, -26 - tall + 10, -13, 1.2, stone.darkened(0.4), Finish.ROCK)
			s.rod(x - 5, -26 - tall, x + 5, -26 - tall, -13, 1.2, stone.darkened(0.4), Finish.ROCK)
			s.ball(x, -26, -10, Vector3(12, 3.4, 5), Color(0.30, 0.22, 0.14), Finish.ROCK)
		s.ball(58, -14, 2, Vector3(33, 8, 3), Color(0.30, 0.21, 0.13), Finish.ROCK)
		s.ball(58, -13, 4, Vector3(27, 5.6, 3), Color(0.05, 0.04, 0.03), Finish.ROCK)
		for i: int in 26:
			var x: float = -118.0 + fmod(i * 53.0, 236.0)
			s.rod(x, -4 - i % 5 * 5, x + 2 - i % 3 * 2, -12 - i % 5 * 5, 4, 0.9, Color(0.42, 0.50, 0.22), Finish.GRASS, 0.2))
	p.bones("lap", {"coat": "#4c5560", "trousers": "#38322c", "hat": ""}, 100, -12, 0.8, -0.4)
	p.shadow(4, -9, 16, 5)
	p.person({"kind": "person", "skin": "#d8a982", "hair": "#6b3f24", "coat": "#c29a3c", "wear": "suspenders", "hatkind": "baseball", "hat": "#8a3b2a", "mouth": "smile"}, 4, -8, 1.55, 0.75, 0.0, {"walk": snappedf(fmod(p.time * 5.0, TAU), TAU / 8.0), "blink": true})
	for i: int in 2:
		p.words("♪", 32 + i * 13 + 2 * p.sway(2.0, i), -90 - i * 10, 15, INK, 20, false)
	var drop: float = fmod(p.time * 0.7, 1.0)
	var fall: float = minf(1.0, drop * 1.6)
	p.shadow(-36, -8, 18 * fall, 5 * fall)
	p.piece("tresor", func(s: StageModel) -> void:
		s.box(-15, -17, 30, 32, 6, 22, STEEL.darkened(0.35), Finish.METAL, 2)
		s.box(-11, -13, 22, 24, 8, 4, STEEL.darkened(0.15), Finish.METAL, 1.4)
		s.plate(-2, -1, 8, 5.4, 1.6, STEEL.lightened(0.1))
		s.plate(-2, -1, 10, 2, 1.2, INK)
		s.rod(5, -4, 5, 5, 9.4, 1.2, GOLD)
		for i: int in 4:
			s.ball(-9 + i % 2 * 18, -11 + i / 2 * 20, 8.4, Vector3(1.2, 1.2, 0.8), INK, Finish.METAL)
		for x: float in [-11.0, 11.0]:
			s.ball(x, 16, 2, Vector3(3, 2.4, 3), INK, Finish.METAL), -36, -176 + fall * 152.0, Vector3(20, 22, 22), 1.0, 0.0 if fall >= 1.0 else 0.25)
	if drop > 0.62:
		for i: int in 6:
			p.glow(-60 + i * 10, -8 - (drop - 0.62) * 22.0, 15, Color(0.72, 0.64, 0.46, 1.0 - drop))
	p.piece("kleeblatt", func(s: StageModel) -> void:
		s.rod(0, 0, 2, 13, 0, 0.9, Color(0.32, 0.55, 0.22), Finish.GRASS)
		for i: int in 4:
			var way: Vector2 = Vector2.from_angle(TAU * i / 4.0 + 0.8)
			for side: float in [-1.0, 1.0]:
				var leaf: Vector2 = way * 5.6 + way.orthogonal() * 1.8 * side
				s.ball(leaf.x, leaf.y, 1, Vector3(3.4, 3.4, 1.4), Color(0.38, 0.68, 0.26), Finish.GRASS), 28, -20, Vector3(11, 11, 15), 1.0, 0.1 * p.sway(1.4))


## Death as a stage play. The front rows were told to bring an umbrella.
static func _mess(p: ScenePainter) -> void:
	p.stage("buehne", func(s: StageModel) -> void:
		s.box(-124, -136, 248, 110, -50, 6, Color(0.24, 0.07, 0.07), Finish.CLOTH)
		s.slab(0, -18, -20, Vector3(124, 20, 2), Color(0.42, 0.26, 0.15), Finish.BOARDS, 0.4, Vector3(-0.6, 0, 0))
		s.box(-124, -8, 248, 14, 4, 8, WOOD.darkened(0.2), Finish.WOOD, 1.0)
		s.ball(0, -18, -4, Vector3(58, 7, 4), BLOOD, Finish.WET)
		s.melt(3.0)
		s.ball(46, -13, -2, Vector3(20, 4, 4), BLOOD, Finish.WET)
		s.rod(-26, -14, -26, 0, 5, 2.4, BLOOD, Finish.WET, 1.8)
		s.rod(8, -12, 8, -3, 5, 2.4, BLOOD, Finish.WET, 1.8)
		s.fresh()
		for side: float in [-1.0, 1.0]:
			for i: int in 7:
				s.rod((120 - i * 7) * side, -134, (118 - i * 5.4) * side, -10, -10 - i % 2 * 5, 5.4, Color(0.62, 0.09, 0.09).darkened(0.12 * (i % 2)), Finish.CLOTH, 5)
			s.rod(76 * side, -58, 122 * side, -52, -2, 2.4, GOLD, Finish.HAIR)
		for i: int in 9:
			s.ball(-112 + i * 28, -130, -4, Vector3(17, 16, 7), Color(0.68, 0.11, 0.10).darkened(0.06 * (i % 2)), Finish.CLOTH)
			s.ball(-112 + i * 28, -113, -2, Vector3(2, 4, 2), GOLD, Finish.HAIR))
	p.glow(0, -60, 86, Color(1.0, 0.85, 0.65, 0.25))
	var beat: float = fmod(p.time * 0.55, 1.0)
	var burst: float = sqrt(beat)
	for i: int in 14:
		var way: Vector2 = Vector2.from_angle(-PI * (0.06 + i * 0.068))
		var at: Vector2 = Vector2(0, -32) + way * (46.0 + Painter.noise(Vector2i(i, 81)) * 52.0) * burst + Vector2(0, beat * beat * 46.0)
		var turn: float = beat * 9.0 + i
		match i % 7:
			0, 3:
				p.piece("knochen", func(s: StageModel) -> void:
					s.rod(-10, 0, 10, 0, 0, 2.4, BONE, Finish.SHELL)
					s.melt(1.0)
					for k: int in 4:
						s.ball(-11 + k % 2 * 22, -2.2 + k / 2 * 4.4, 0, Vector3(3.2, 3.0, 3), BONE, Finish.SHELL), at.x, at.y, Vector3(16, 16, 16), 1.0, turn)
			1:
				p.thing("hand", at.x, at.y, 0.95, 0.0, turn, SKIN)
			2, 5:
				p.piece("augapfel", func(s: StageModel) -> void:
					s.rod(0, 0, -12, 3, 0, 1.4, BLOOD.lightened(0.15), Finish.WET, 0.7)
					s.ball(0, 0, 0, Vector3(6.4, 6.4, 6.4), Color(0.96, 0.94, 0.90), Finish.GLASS)
					s.stain()
					s.ball(3, 0, 5.6, Vector3(3.4, 3.4, 3), Color(0.25, 0.48, 0.66), Finish.GLASS)
					s.ball(3.4, 0, 6.6, Vector3(1.6, 1.6, 2), INK, Finish.GLASS), at.x, at.y, Vector3(14, 14, 14), 1.0, turn)
			4 when i == 4:
				p.skull({}, at.x, at.y + 6, 1.0, 0.0, turn * 0.3)
			_:
				p.piece("spritzer", func(s: StageModel) -> void:
					s.ball(0, 0, 0, Vector3(4.6, 4.2, 4), BLOOD.lightened(0.12), Finish.WET)
					s.melt(1.5)
					s.rod(0, 0, -12, 0, 0, 2.6, BLOOD.lightened(0.12), Finish.WET, 0.6), at.x, at.y, Vector3(16, 16, 16), 1.0, way.angle())
	p.stage("publikum", func(s: StageModel) -> void:
		for i: int in 7:
			var x: float = -108.0 + i * 36.0
			if i == 2:
				continue
			s.ball(x, -10, 20, Vector3(8, 9, 8), [Color(0.24, 0.16, 0.10), Color(0.52, 0.48, 0.42), Color(0.12, 0.10, 0.09)][i % 3], Finish.HAIR)
			s.ball(x, 6, 18, Vector3(17, 9, 9), Color(0.16, 0.16, 0.20), Finish.CLOTH)
		for i: int in 6: # The umbrella of whoever has been here before
			var a: float = PI + i * PI / 6.0
			s.ball(-36 + cos(a + PI / 12.0) * 15, -8 + sin(a + PI / 12.0) * 5, 24, Vector3(9, 11, 9), Color(0.20, 0.28, 0.46).lightened(0.06 * (i % 2)), Finish.CLOTH)
			s.melt(2.0)
		s.fresh()
		s.rod(-36, -20, -36, -27, 24, 1.0, STEEL)
		s.ball(-44, -16, 32, Vector3(5, 3, 3), BLOOD, Finish.WET))


## A coffin at night. Somebody works on the lock from outside, somebody else helps from inside.
static func _burglar(p: ScenePainter) -> void:
	p.fade(-130, -18, Color(0.06, 0.08, 0.15), Color(0.17, 0.22, 0.34))
	for i: int in 14:
		p.oval(-116 + fmod(i * 67.0, 232.0), -126 + fmod(i * 23.0, 44.0), 0.7, 0.7, Color(1, 1, 0.9, 0.4 + 0.3 * p.sway(2.0, i)))
	p.glow(86, -104, 46, Color(0.9, 0.9, 0.7, 0.4))
	p.stage("nacht", func(s: StageModel) -> void:
		s.ball(86, -104, -40, Vector3(15, 15, 6), Color(0.95, 0.92, 0.76), Finish.ROCK)
		s.carve(0.5)
		s.ball(78, -108, -34, Vector3(13, 13, 14), Color(0.95, 0.92, 0.76), Finish.ROCK)
		s.fresh()
		s.slab(0, -10, -10, Vector3(126, 18, 3), Color(0.17, 0.23, 0.15), Finish.GRASS, 1.0, Vector3(-0.5, 0, 0))
		for i: int in 5:
			s.rod(-116 + i * 14, -20, -116 + i * 14, -50, -30, 1.4, INK.lightened(0.1))
			s.rod(-116 + i * 14, -50, -116 + i * 14, -56, -30, 2.0, INK.lightened(0.1), Finish.METAL, 0.2)
		s.rod(-124, -44, -56, -44, -30, 1.2, INK.lightened(0.1)))
	p.shadow(34, -10, 80, 9)
	p.stage("sarg", func(s: StageModel) -> void:
		s.box(-22, -84, 118, 72, 0, 34, WOOD, Finish.WOOD, 3)
		s.carve(0.3)
		for y: float in [-1.0, 1.0]:
			s.slab(-30, -48 + 42 * y, 0, Vector3(20, 14, 60), WOOD, Finish.WOOD, 0.2, Vector3(0, 0, 0.9 * y))
			s.slab(104, -48 + 42 * y, 0, Vector3(20, 14, 60), WOOD, Finish.WOOD, 0.2, Vector3(0, 0, -0.9 * y))
		s.fresh()
		s.box(-14, -76, 102, 56, 2.4, 4, WOOD.lightened(0.07), Finish.BOARDS, 1.6)
		s.box(34, -70, 5, 42, 5, 4, GOLD.darkened(0.2), Finish.METAL, 1)
		s.box(23, -60, 27, 5, 5.4, 4, GOLD.darkened(0.2), Finish.METAL, 1)
		s.box(-16, -58, 22, 24, 6, 5, GOLD, Finish.METAL, 2)
		s.plate(-5, -49, 6.6, 3.8, 1, INK)
		s.slab(-5, -42, 6.6, Vector3(1.8, 5, 1), INK, Finish.METAL, 0.3)
		for x: float in [18.0, 66.0]:
			s.hoop(x, -28, 5, 5, 1.4, GOLD)
		for i: int in 8:
			s.ball(-10 + i % 4 * 31, -73 + i / 4 * 50, 4.4, Vector3(1.6, 1.6, 1), GOLD, Finish.METAL))
	var peek: float = clampf(p.sway(0.9) * 3.0, 0.0, 1.0)
	p.piece("finger", func(s: StageModel) -> void:
		for i: int in 4:
			s.rod(-14 + i * 8, 0, -14 + i * 8, -10 + absf(i - 1.4) * 2, 0, 2.2, BONE, Finish.SHELL, 1.8)
			s.ball(-14 + i * 8, -10 + absf(i - 1.4) * 2, 0, Vector3(2.8, 2.6, 2.6), BONE, Finish.SHELL)
			s.rod(-14 + i * 8, -10 + absf(i - 1.4) * 2, -14 + i * 8, -3, 5, 1.8, BONE, Finish.SHELL, 1.3), 66, -78 - 6 * peek, Vector3(22, 18, 6 + 0.1 * roundf(peek * 3.0)))
	var work: float = p.sway(5.0)
	p.person({"kind": "person", "skin": "#d8a982", "hair": "#26201a", "wear": "stripes", "coat": "#23242c", "scarf": "#d8d2c0", "hatkind": "beanie", "hat": "#2c303c", "beard": "stubble", "eyes": "wide"}, -72, 24, 2.15, 0.65)
	p.piece("augenmaske", func(s: StageModel) -> void:
		s.ball(0, 0, 0, Vector3(11.4, 4.2, 9), INK, Finish.CLOTH)
		for x: float in [0.0, 7.4]:
			s.ball(x, 0, 8.6 - x * 0.35, Vector3(2.8, 2.2, 1.6), Color(0.95, 0.93, 0.88), Finish.GLASS)
			s.ball(x + 0.8, 0, 9.8 - x * 0.35, Vector3(1.2, 1.4, 1.0), Color(0.05, 0.03, 0.03), Finish.GLASS), -69, -72, Vector3(14, 9, 9), 0.9)
	p.piece("dietrichhand", func(s: StageModel) -> void:
		s.rod(-54, -4, -34, 10, 0, 7, Color(0.14, 0.14, 0.18), Finish.CLOTH, 6)
		s.rod(-34, 10, -12, 2, 2, 5.6, Color(0.14, 0.14, 0.18), Finish.CLOTH, 4.4)
		s.ball(-6, 0, 3, Vector3(6, 5.4, 4.4), INK.lightened(0.10), Finish.LEATHER)
		for k: int in 3:
			s.rod(-6, -3 + k * 3, 1, -3 + k * 2.4, 6, 1.8, INK.lightened(0.10), Finish.LEATHER)
		s.rod(-2, -1, 18, 0, 5, 1.1, STEEL.lightened(0.3))
		s.rod(18, 0, 19, 4, 5, 1.0, STEEL.lightened(0.3)), -22, -50 + work * 1.6, Vector3(62, 18, 20), 1.0, 0.05 * work)
