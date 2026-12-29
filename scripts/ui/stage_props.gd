class_name StageProps
extends RefCounted

## Solid things that several pictures need. Every function puts one of them on a stage, standing on
## the origin unless it says something else.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const WOOD: Color = ScenePainter.WOOD
const STEEL: Color = ScenePainter.STEEL
const INK: Color = Color(0.09, 0.08, 0.08)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const RED: Color = Color(0.66, 0.17, 0.12)
const BRASS: Color = FigureModel.BRASS


## Around its middle. The post reaches down to "low".
static func board(s: StageModel, wide: float, high: float, color: Color, rim: Color, low: float) -> void:
	if low > high / 2.0 + 1.0:
		s.box(-2.2, -high / 2.0 - 3.0, 4.4, low + high / 2.0 + 3.0, -2, 4, WOOD.darkened(0.15), Finish.WOOD, 0.8)
	s.box(-wide / 2.0 - 1.6, -high / 2.0 - 1.6, wide + 3.2, high + 3.2, 1, 3, rim, Finish.WOOD, 1.0)
	s.box(-wide / 2.0 + 0.6, -high / 2.0 + 0.6, wide - 1.2, high - 1.2, 1.8, 2, color, Finish.PLASTER, 0.6)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			s.ball(x * (wide / 2.0 - 2.6), y * (high / 2.0 - 2.6), 2.0, Vector3(0.9, 0.9, 0.8), FigureModel.DARK_STEEL, Finish.METAL)


# --- Vehicles -----------------------------------------------------------------

## What is behind the driver: the inside, the roof and the pillars. The car looks at the viewer.
static func car_back(s: StageModel, color: Color) -> void:
	s.box(-22, -52, 44, 24, -16, 4, Color(0.08, 0.08, 0.09), Finish.LEATHER, 2.0)
	for side: float in [-1.0, 1.0]:
		s.box(-9 + 11 * side - 6, -42, 12, 18, -10, 5, Color(0.30, 0.22, 0.16), Finish.LEATHER, 3.0)
	s.slab(0, -57, -8, Vector3(18, 2.6, 14), color.darkened(0.08), Finish.METAL, 2.4)
	s.box(-15, -62, 14, 6, -4, 10, Color(0.42, 0.27, 0.15), Finish.LEATHER, 1.6)
	s.box(1, -61, 12, 5, -4, 9, Color(0.34, 0.38, 0.30), Finish.CLOTH, 2.0)
	for x: float in [-11.0, 6.0]:
		s.rod(x, -62.4, x, -56, 1.4, 0.7, INK, Finish.LEATHER)


static func car_front(s: StageModel, color: Color) -> void:
	for side: float in [-1.0, 1.0]:
		s.rod(23 * side, -32, 17 * side, -56, 2, 1.7, color.darkened(0.1), Finish.METAL, 1.5, -2)
		s.box(26 * side - 3.4, -9, 6.8, 10, 14, 14, FigureModel.RUBBER, Finish.LEATHER, 2.0)
		s.rod(24 * side, -34, 29 * side, -38, 4, 0.7, INK)
		s.box(31 * side - 3.4, -42, 6.8, 5.6, 6, 3, color, Finish.METAL, 1.6)
	s.rod(-17, -56.4, 17, -56.4, 3, 1.5, color, Finish.METAL)
	s.box(-31.6, -29, 63.2, 22, 16, 30, color, Finish.METAL, 5.0)
	s.melt(4.0)
	s.slab(0, -29.4, 2, Vector3(25, 4, 11), color.lightened(0.05), Finish.METAL, 3.0)
	s.fresh()
	s.box(-14, -24.6, 28, 9, 17.0, 3, INK, Finish.METAL, 1.0)
	for i: int in 4:
		s.rod(-12.6, -22.8 + i * 1.8, 12.6, -22.8 + i * 1.8, 17.6, 0.45, STEEL.lightened(0.1), Finish.METAL)
	s.ball(0, -19.8, 18, Vector3(2.2, 2.2, 0.9), STEEL.lightened(0.2), Finish.METAL)
	s.box(-33, -11.6, 66, 4.4, 19.0, 4, STEEL, Finish.METAL, 2.0)
	s.box(-9, -11.8, 18, 6.0, 20.2, 1.2, LINEN, Finish.SHELL, 0.5)
	for side: float in [-1.0, 1.0]:
		s.plate(23 * side, -20.4, 16.6, 6.2, 1.2, STEEL.lightened(0.15))
		s.ball(23 * side, -20.4, 17.2, Vector3(4.9, 4.9, 1.8), Color(0.88, 0.82, 0.60), Finish.GLASS)
		s.rod(14 * side, -33.6, 3 * side, -36.4, 7, 0.45, INK, Finish.LEATHER)
	s.hoop(6, -36, 3, 7.4, 0.9, INK, Finish.LEATHER)
	s.rod(6, -36, 6, -29, 3, 0.9, INK, Finish.LEATHER)


## Seen from the side, rides to the right. The wheels turn on their own.
static func bike(s: StageModel, color: Color) -> void:
	var tubes: Array[Vector4] = [Vector4(-7, -25, 11, -27), Vector4(11, -27, 1, -10), Vector4(1, -10, -8, -28), Vector4(1, -10, -17, -11), Vector4(-17, -11, -7, -24)]
	for i: int in tubes.size():
		s.rod(tubes[i].x, tubes[i].y, tubes[i].z, tubes[i].w, 0, 1.15 if i < 3 else 0.8, color, Finish.SHELL)
	s.rod(17, -11, 11, -33, 1.4, 0.9, color.darkened(0.1), Finish.SHELL)
	s.rod(11, -33, 16, -36, 0, 0.8, STEEL)
	s.rod(16, -36, 17, -34.6, 3, 1.1, INK, Finish.LEATHER)
	s.ball(-9.4, -29.4, 0, Vector3(4.6, 1.3, 2.2), INK, Finish.LEATHER)
	s.plate(1, -10, 1.8, 3.4, 0.5, STEEL)
	s.rod(1, -10, 4.4, -4.6, 2.8, 0.7, STEEL)
	s.rod(3, -4.4, 6.4, -4.4, 3.2, 0.9, INK, Finish.LEATHER)
	s.rod(1, -13.2, -17, -12.4, 2.0, 0.3, INK, Finish.METAL)
	s.rod(1, -6.8, -17, -9.6, 2.0, 0.3, INK, Finish.METAL)
	s.plate(-17, -11, 2, 1.8, 0.5, STEEL)
	s.rod(-24, -19, -11, -22, 0, 0.7, STEEL) # Rack and mudguards.
	s.rod(-29, -14, -25, -20, 0, 0.8, INK, Finish.SHELL)
	s.rod(-25, -20, -18, -23, 0, 0.8, INK, Finish.SHELL)
	s.ball(14.6, -30, 3, Vector3(1.8, 1.8, 1.4), Color(0.95, 0.85, 0.55), Finish.GLASS)
	s.plate(13, -34.6, 3, 1.4, 0.8, BRASS)


## Around its hub.
static func bike_wheel(s: StageModel) -> void:
	s.hoop(0, 0, 0, 10.2, 1.05, FigureModel.RUBBER, Finish.LEATHER)
	s.hoop(0, 0, 0, 9.0, 0.4, STEEL)
	for i: int in 6:
		var way: Vector2 = Vector2.from_angle(i * PI / 6.0) * 9.0
		s.rod(-way.x, -way.y, way.x, way.y, 0.4 if i % 2 == 0 else -0.4, 0.16, STEEL.lightened(0.2))
	s.ball(0, 0, 0, Vector3(1.3, 1.3, 1.8), FigureModel.DARK_STEEL, Finish.METAL)
	s.box(4.6, -3.0, 3, 1.6, 0.8, 1, Color(0.95, 0.50, 0.12), Finish.SHELL, 0.4)


## A rubber dinghy or a wooden barge from slightly above. "back" is only the far edge, for the people in between.
static func boat(s: StageModel, color: Color, back: bool) -> void:
	if back:
		s.ball(0, -10, -8, Vector3(36, 5, 8), color.darkened(0.55), Finish.LEATHER)
		for i: int in 8:
			s.rod(-34 + i * 8.5, -14 - sin(PI * i / 8.0) * 3, -25.5 + i * 8.5, -14 - sin(PI * (i + 1) / 8.0) * 3, -10, 2.4, color, Finish.LEATHER)
		return
	s.ball(0, -7, 0, Vector3(38, 7, 12), color.darkened(0.12), Finish.LEATHER)
	s.carve(1.0)
	s.box(-40, -22, 80, 12.4, 14, 28, color, Finish.LEATHER, 0.2)
	s.fresh()
	for i: int in 8:
		var a: float = PI * i / 8.0
		var b: float = PI * (i + 1) / 8.0
		s.rod(-cos(a) * 37, -10.6 + sin(a) * 2.6, -cos(b) * 37, -10.6 + sin(b) * 2.6, sin(a) * 9 + 1, 2.7, color, Finish.LEATHER, 2.7, sin(b) * 9 + 1)
	for i: int in 7:
		s.ball(-27 + i * 9, -5.4 + sin(PI * (i + 1) / 8.0) * 1.2, 9.6 + sin(PI * (i + 1) / 8.0) * 3, Vector3(1.2, 1.2, 0.8), BRASS, Finish.METAL)
		if i < 6:
			s.rod(-27 + i * 9, -5, -22.5 + i * 9, -3.0, 13, 0.5, LINEN, Finish.HAIR)
			s.rod(-22.5 + i * 9, -3.0, -18 + i * 9, -5, 13, 0.5, LINEN, Finish.HAIR)


# --- Animals ------------------------------------------------------------------

## Curled up around the origin, with the face to the left.
static func cat(s: StageModel, fur: Color, awake: bool = true) -> void:
	s.ball(4, -7, 0, Vector3(15, 9, 9), fur, Finish.HAIR)
	s.melt(3.0)
	s.ball(12, -8, 1, Vector3(8, 7.4, 8), fur, Finish.HAIR)
	s.ball(-6, -9, 3, Vector3(7, 7, 6), fur, Finish.HAIR)
	s.stain()
	for i: int in 4: # Stripes
		s.slab(2 + i * 5, -16, 0, Vector3(1.0, 5, 12), fur.darkened(0.35), Finish.HAIR, 0.0, Vector3(0, 0, -0.2))
	s.fresh()
	s.ball(-11, -13, 7, Vector3(7, 6.2, 6), fur.lightened(0.03), Finish.HAIR)
	for x: float in [-1.0, 1.0]:
		s.rod(-11 + 4.4 * x, -17, -11 + 5.6 * x, -23, 7, 2.4, fur, Finish.HAIR, 0.4)
		s.rod(-11 + 4.4 * x, -17.6, -11 + 5.4 * x, -21, 9, 1.2, Color(0.66, 0.42, 0.40), Finish.SKIN, 0.3)
		if awake:
			s.ball(-11 + 2.8 * x, -13.8, 12.2, Vector3(1.6, 1.4, 0.9), Color(0.80, 0.86, 0.24), Finish.GLASS)
			s.rod(-11 + 2.8 * x, -14.8, -11 + 2.8 * x, -12.8, 13.0, 0.35, INK, Finish.GLASS)
		else:
			s.rod(-11 + 1.6 * x, -13.4, -11 + 4.2 * x, -13.8, 12.8, 0.35, INK, Finish.HAIR)
		s.ball(-11 + 1.4 * x, -10.4, 12.0, Vector3(2, 1.6, 1.6), fur.lightened(0.12), Finish.HAIR)
		s.rod(-11 + 3 * x, -10.4, -11 + 11 * x, -11.6, 13, 0.2, LINEN, Finish.SHELL)
		s.ball(-12 + 5 * x, -3, 10, Vector3(5, 2.4, 3), fur.lightened(0.02), Finish.HAIR)
	s.ball(-11, -11.6, 13.2, Vector3(1.0, 0.7, 0.6), Color(0.66, 0.42, 0.40), Finish.WET)


# --- Furniture ----------------------------------------------------------------

## A park bench, 150 wide. "front" is only what comes before the person on it.
static func bench(s: StageModel, color: Color) -> void:
	for x: float in [-60.0, 60.0]:
		s.box(x - 2.6, -78, 5.2, 78, -12, 5, FigureModel.DARK_STEEL, Finish.METAL, 1.4)
		s.box(x - 2.6, -34, 5.2, 34, 14, 5, FigureModel.DARK_STEEL, Finish.METAL, 1.4)
		s.box(x - 2.2, -36, 4.4, 4, 14, 26, FigureModel.DARK_STEEL, Finish.METAL, 1.2)
		s.rod(x, -52, x, -54, 14, 1.8, FigureModel.DARK_STEEL, Finish.METAL, 1.8, -10)
		s.rod(x, -36, x, -52, 13, 1.4, FigureModel.DARK_STEEL, Finish.METAL)
	for i: int in 3:
		s.box(-76, -78 + i * 11, 152, 7.4, -7, 3, color.darkened(0.08 * (i % 2)), Finish.WOOD, 1.0)
		for x: float in [-60.0, 60.0]:
			s.ball(x, -74.4 + i * 11, -6.6, Vector3(1.2, 1.2, 0.8), STEEL, Finish.METAL)
	for i: int in 3:
		s.box(-76, -39.6, 152, 3.4, 15 - i * 9, 7.6, color.darkened(0.06 * (i % 2)), Finish.WOOD, 1.0)


## Seen from the side, whoever sits in it looks to the right.
static func deck_chair(s: StageModel, cloth: Color) -> void:
	for z: float in [-7.0, 7.0]:
		s.rod(-14, -29, 14, 0, z, 1.0, WOOD.lightened(0.15), Finish.WOOD)
		s.rod(18, -13, -13, 0, z, 1.0, WOOD.lightened(0.05), Finish.WOOD)
		s.ball(2, -12.4, z + 1, Vector3(0.9, 0.9, 0.8), STEEL, Finish.METAL)
	s.rod(-14, -29, -14, -29, -8, 1.1, WOOD, Finish.WOOD, 1.1, 8)
	s.rod(18, -13, 18, -13, -8, 1.1, WOOD, Finish.WOOD, 1.1, 8)
	var way: Array[Vector2] = [Vector2(-13.4, -29), Vector2(-9.4, -21), Vector2(-4.6, -13), Vector2(1, -8), Vector2(8, -8), Vector2(17.6, -13)]
	for i: int in 5:
		var mid: Vector2 = (way[i] + way[i + 1]) / 2.0
		s.slab(mid.x, mid.y, 0, Vector3(way[i].distance_to(way[i + 1]) / 2.0 + 0.6, 0.7, 6.4), cloth if i % 2 == 0 else LINEN, Finish.CLOTH, 0.5, Vector3(0, 0, -(way[i + 1] - way[i]).angle()))


## A chest from the front, 142 wide. The lid stands open.
static func chest(s: StageModel) -> void:
	s.slab(0, -72, -22, Vector3(72, 27, 3), WOOD.darkened(0.30), Finish.WOOD, 1.5, Vector3(-0.22, 0, 0))
	s.carve(0.4)
	s.slab(0, -72, -17.6, Vector3(66, 22, 4), WOOD.darkened(0.6), Finish.WOOD, 1.0, Vector3(-0.22, 0, 0))
	s.fresh()
	for x: float in [-1.0, 1.0]:
		s.slab(57 * x, -73, -20, Vector3(4.6, 28, 4), FigureModel.DARK_STEEL.lightened(0.12), Finish.METAL, 1.2, Vector3(-0.22, 0, 0))
	s.box(-70, -50, 140, 6, -16, 4, Color(0.10, 0.07, 0.05), Finish.WOOD, 0.4)


static func chest_front(s: StageModel) -> void:
	for i: int in 4:
		s.box(-71, -48 + i * 12.2, 142, 12.0, 14, 30, WOOD.lightened(0.03 + 0.05 * (i % 2)), Finish.WOOD, 1.2)
	s.box(-73, -50, 146, 4.4, 16, 6, WOOD.darkened(0.12), Finish.WOOD, 1.2)
	for x: float in [-57.0, 57.0]:
		s.box(x - 5, -50.6, 10, 51, 17, 5, FigureModel.DARK_STEEL.lightened(0.16), Finish.METAL, 1.0)
		for i: int in 4:
			s.ball(x, -44 + i * 12, 17.6, Vector3(1.7, 1.7, 1.2), STEEL, Finish.METAL)
	for x: float in [-1.0, 1.0]:
		s.slab(69 * x, -3, 15, Vector3(4, 4, 4), FigureModel.DARK_STEEL, Finish.METAL, 1.4)
		s.hoop(38 * x, -26, 16.4, 5.4, 1.1, FigureModel.DARK_STEEL.lightened(0.1))
		s.ball(38 * x, -31.4, 16, Vector3(3.0, 2.0, 1.8), FigureModel.DARK_STEEL, Finish.METAL)
	s.box(-9.4, -51, 18.8, 18, 18, 4, BRASS.darkened(0.12), Finish.METAL, 1.6)
	s.plate(0, -43, 18.6, 2.7, 0.8, INK)
	s.box(-1.2, -42, 2.4, 6, 18.9, 1, INK, Finish.METAL, 0.4)
	for x: float in [-1.0, 1.0]:
		for y: float in [-48.0, -36.0]:
			s.ball(7 * x, y, 18.2, Vector3(0.9, 0.9, 0.7), BRASS.lightened(0.2), Finish.METAL)


## A metal locker with its doors open, 172 wide and 190 high.
static func locker(s: StageModel) -> void:
	var paint: Color = Color(0.36, 0.44, 0.48)
	s.box(-52, -190, 104, 188, -26, 4, paint.darkened(0.62), Finish.METAL, 0.6)
	for x: float in [-1.0, 1.0]:
		s.box(48 * x - 4, -192, 8, 190, -2, 26, paint.darkened(0.12), Finish.METAL, 1.0)
		s.slab(66 * x, -97, 6, Vector3(16.5, 95, 1.6), paint, Finish.METAL, 1.0, Vector3(0, 0.72 * x, 0))
		for i: int in 4:
			s.slab(66 * x, -166 + i * 5, 8.6, Vector3(8.6, 0.8, 0.8), paint.darkened(0.55), Finish.METAL, 0.4, Vector3(0, 0.72 * x, 0))
			s.slab(66 * x, -34 + i * 5, 8.6, Vector3(8.6, 0.8, 0.8), paint.darkened(0.55), Finish.METAL, 0.4, Vector3(0, 0.72 * x, 0))
		for y: float in [-170.0, -97.0, -24.0]:
			s.rod(50.6 * x, y - 5, 50.6 * x, y + 5, 0, 1.6, STEEL)
	s.box(-52, -196, 104, 8, 0, 28, paint.lightened(0.06), Finish.METAL, 1.4)
	s.box(-52, -8, 104, 8, 0, 28, paint.darkened(0.1), Finish.METAL, 1.4)
	s.box(-73, -104, 3, 12, 14, 3, STEEL.lightened(0.1), Finish.METAL, 1.0)


## A hospital bed or somebody's own. The head end is on the left, 150 wide, the mattress top at -40.
static func bed(s: StageModel, frame_color: Color, sheet: Color, finish: FigureModel.Finish = Finish.METAL) -> void:
	var metal: bool = finish == Finish.METAL
	for i: int in 2:
		var x: float = -76.0 if i == 0 else 76.0
		var high: float = 62.0 if i == 0 else 48.0
		if metal:
			for z: float in [-16.0, 16.0]:
				s.rod(x, -high, x, 0, z, 2.0, frame_color)
			for k: int in 3:
				s.rod(x, -high + k * 9, x, -high + k * 9, -16, 1.4 if k == 0 else 0.9, frame_color, finish, -1.0, 16)
		else:
			s.box(x - 3, -high, 6, high, 17, 6, frame_color, finish, 1.6)
			s.ball(x, -high - 2, 14, Vector3(3.6, 3.6, 3.6), frame_color, finish)
			s.box(x - 2, -high + 6, 4, high - 26, 12, 28, frame_color.darkened(0.12), finish, 1.0)
	s.box(-76, -26, 152, 6, 18, 36, frame_color.darkened(0.08), finish, 1.2)
	s.box(-73, -39, 146, 14, 17, 34, sheet, Finish.CLOTH, 5.0)
	s.ball(-56, -44, 2, Vector3(17, 6.4, 13), sheet.lightened(0.25), Finish.CLOTH)
	if metal:
		for x: float in [-76.0, 76.0]:
			s.plate(x, -2, 17, 3.6, 1.2, INK, Finish.LEATHER)


## An oar around its middle, blade down.
static func oar(s: StageModel) -> void:
	s.rod(0, -40, 0, 36, 0, 1.7, WOOD.lightened(0.18), Finish.WOOD)
	s.box(-6, 32, 12, 26, 1.2, 2.4, Color(0.80, 0.62, 0.20), Finish.WOOD, 1.2)
	s.rod(-3.4, -40, 3.4, -40, 0, 1.6, WOOD, Finish.WOOD)


static func warning_triangle(s: StageModel) -> void:
	for i: int in 3:
		var a: Vector2 = Vector2.from_angle(-PI / 2.0 + i * TAU / 3.0) * 16.0
		var b: Vector2 = Vector2.from_angle(-PI / 2.0 + (i + 1) * TAU / 3.0) * 16.0
		s.rod(a.x, a.y - 10, b.x, b.y - 10, 0, 2.6, Color(0.80, 0.16, 0.10), Finish.SHELL)
		s.rod(a.x * 0.98, a.y * 0.98 - 10, b.x * 0.98, b.y * 0.98 - 10, 1.8, 0.9, Color(0.95, 0.90, 0.86), Finish.SHELL)
	s.rod(-14, -1, 14, -1, -8, 1.2, STEEL)


## A bunch of leaves, stones or whatever lies around in heaps. The top is at -high.
static func heap(s: StageModel, wide: float, high: float, colors: Array[Color], finish: FigureModel.Finish, count: int, size: Vector3) -> void:
	s.ball(0, 4, -8, Vector3(wide * 0.92, high * 0.84, wide * 0.2), colors[0].darkened(0.5), Finish.GRASS)
	for i: int in count:
		var a: float = i * 2.4
		var share: float = sqrt((i + 0.5) / count)
		var x: float = cos(a) * wide * 0.92 * share
		var y: float = -(high - 1.0) * sqrt(maxf(0.0, 1.0 - share * share * 0.95)) * (0.75 + 0.25 * absf(sin(a)))
		s.slab(x, y, wide * 0.38 * sqrt(1.0 - share * share * 0.9) * absf(sin(a)) + 2.0, size, colors[i % colors.size()], finish, minf(size.x, minf(size.y, size.z)) * 0.8, Vector3(sin(i * 1.3) * 0.9, i * 0.7, cos(i * 2.1) * 1.2))
