class_name ScenePainter
extends RefCounted

## Brushes for the pictures beside a conversation. Everything is measured in a space 200 high and
## about 165 wide, with the origin at the middle of the lower edge. Solid models come from the studio.

## How far the camera looks down in pictures.
const PITCH: float = 0.16
const SKIN: Color = Color(0.85, 0.66, 0.51)
const BONE: Color = BonesModel.BONE
const BLOOD: Color = Color(0.50, 0.07, 0.05)
const WOOD: Color = Color(0.45, 0.30, 0.17)
const STEEL: Color = Color(0.60, 0.63, 0.65)
const INK: Color = Color(0.07, 0.06, 0.06)
const PAPER: Color = Color(0.86, 0.81, 0.67)
const ASPHALT: Color = Color(0.21, 0.20, 0.20)
const LEAF: Color = Color(0.50, 0.33, 0.13)
const HALF: float = 86.0

## Where all of it is drawn, for the odd arc.
var canvas: CanvasItem = null
var time: float = 0.0
## Window pixels for one unit of this space.
var sharp: float = 1.0
## How far the picture reaches to the sides and upwards.
var half: float = HALF
var tall: float = 200.0
var talking: bool = false
## Whatever is lower than this on a model stays hidden, for people behind a table or in a boat.
var cut: float = -14.0

## Set by the tests: every solid model is built at once and its number of shapes noted here.
var rehearsal: Dictionary = {}
var rehearsing: bool = false

static var _soft_spot: GradientTexture2D = null
static var _clouds: ImageTexture = null
static var _grain: ImageTexture = null

var _base: Transform2D = Transform2D.IDENTITY
var _here: Transform2D = Transform2D.IDENTITY
## The last picture of everybody, for the moment in which a new face is still being taken.
var _last: Dictionary = {}


func begin(on: CanvasItem, size: Vector2, window_scale: float) -> void:
	canvas = on
	var factor: float = size.y / 200.0
	sharp = factor * window_scale
	_base = Transform2D(0.0, Vector2(factor, factor), 0.0, Vector2(size.x / 2.0, size.y))
	place()


## For pictures of another shape. They fill all of "size", even if that cuts off something.
func begin_wide(on: CanvasItem, size: Vector2, window_scale: float, space: Vector2) -> void:
	canvas = on
	half = space.x / 2.0
	tall = space.y
	var factor: float = maxf(size.x / space.x, size.y / space.y)
	sharp = factor * window_scale
	_base = Transform2D(0.0, Vector2(factor, factor), 0.0, Vector2(size.x / 2.0, (size.y + space.y * factor) / 2.0))
	place()


func finish() -> void:
	canvas.draw_set_transform(Vector2.ZERO)


## Everything after this is drawn from here. Call it without arguments to go back.
func place(at: Vector2 = Vector2.ZERO, turn: float = 0.0, scale: Vector2 = Vector2.ONE) -> void:
	_here = Transform2D(turn, scale, 0.0, at)
	canvas.draw_set_transform_matrix(_base * _here)


## Swings between -1 and 1. The salt keeps things from moving in step.
func sway(speed: float, salt: float = 0.0) -> float:
	return sin(time * speed + salt)


# --- Flat things --------------------------------------------------------------

func rect(x: float, y: float, width: float, height: float, color: Color) -> void:
	canvas.draw_rect(Rect2(x, y, width, height), color)


## Flat, but with the texture of something that has been lying around.
func worn(points: Array, color: Color) -> void:
	var at: PackedVector2Array = _points(points)
	var spots: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in at:
		spots.append(point / 128.0)
	canvas.draw_colored_polygon(at, color, spots, grain())


## A sheet of paper with a shadow, turned around its middle. Write on it after place(x, y, turn).
func sheet(x: float, y: float, wide: float, high: float, turn: float = 0.0, color: Color = PAPER) -> void:
	var old: Transform2D = _here
	place(old * Vector2(x, y), old.get_rotation() + turn)
	var w: float = wide / 2.0
	var h: float = high / 2.0
	shape([-w + 2, -h + 3, w + 3, -h + 2, w + 2.4, h + 3, -w + 2.4, h + 2.6], Color(0, 0, 0, 0.30))
	worn([-w, -h + 0.6, -w * 0.3, -h, w - 0.4, -h + 0.4, w, -h * 0.2, w - 0.6, h - 0.4, w * 0.2, h, -w + 0.5, h - 0.5, -w - 0.3, h * 0.3], color)
	line(-w, -h + 0.6, w - 0.4, -h + 0.4, color.lightened(0.35), 0.7)
	line(-w + 0.5, h - 0.5, w - 0.6, h - 0.4, color.darkened(0.35), 0.7)
	shape([w - 0.6, h - 0.4, w - 7, h - 0.4, w - 0.8, h - 6.4], color.darkened(0.22))
	shape([w - 7, h - 0.4, w - 6.2, h - 5.6, w - 0.8, h - 6.4], color.lightened(0.25))
	canvas.draw_set_transform_matrix(_base * old)
	_here = old


func frame(x: float, y: float, width: float, height: float, color: Color, thick: float = 1.5) -> void:
	canvas.draw_rect(Rect2(x, y, width, height), color, false, thick)


func line(x1: float, y1: float, x2: float, y2: float, color: Color, width: float = 1.0) -> void:
	canvas.draw_line(Vector2(x1, y1), Vector2(x2, y2), color, width)


func shape(points: Array, color: Color) -> void:
	canvas.draw_colored_polygon(_points(points), color)


func path(points: Array, color: Color, width: float) -> void:
	canvas.draw_polyline(_points(points), color, width)


func oval(x: float, y: float, wide: float, high: float, color: Color) -> void:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in 24:
		out.append(Vector2(x, y) + Vector2.from_angle(TAU * i / 24.0) * Vector2(wide, high))
	canvas.draw_colored_polygon(out, color)


func ring(x: float, y: float, radius: float, color: Color, width: float = 1.5) -> void:
	canvas.draw_arc(Vector2(x, y), radius, 0.0, TAU, 28, color, width)


## Light that fades to the outside.
func glow(x: float, y: float, radius: float, color: Color) -> void:
	canvas.draw_texture_rect(soft_spot(), Rect2(x - radius, y - radius, radius * 2.0, radius * 2.0), false, Color(color, minf(1.0, color.a * 1.35)))


func fade(top: float, bottom: float, from: Color, to: Color) -> void:
	canvas.draw_polygon(_points([-half, top, half, top, half, bottom + 0.6, -half, bottom + 0.6]), PackedColorArray([from, from, to, to]))


## Centred on x. The text has to be translated already.
func words(text: String, x: float, y: float, size: int, color: Color, width: float = 120.0, headline: bool = true) -> void:
	# Large letters shrunk down stay sharp.
	var old: Transform2D = _here
	canvas.draw_set_transform_matrix(_base * old * Transform2D(0.0, Vector2.ONE * 0.25, 0.0, Vector2(x, y)))
	canvas.draw_string(UiKit.head_font() if headline else UiKit.body_font(), Vector2(-width * 2.0, 0), text, HORIZONTAL_ALIGNMENT_CENTER, width * 4.0, size * 4, color)
	canvas.draw_set_transform_matrix(_base * old)


static func soft_spot() -> GradientTexture2D:
	if _soft_spot == null:
		_soft_spot = GradientTexture2D.new()
		_soft_spot.width = 128
		_soft_spot.height = 128
		_soft_spot.fill = GradientTexture2D.FILL_RADIAL
		_soft_spot.fill_from = Vector2(0.5, 0.5)
		_soft_spot.fill_to = Vector2(1.0, 0.5)
		var ramp: Gradient = Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
		ramp.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.14), Color(1, 1, 1, 0.0)])
		_soft_spot.gradient = ramp
	return _soft_spot


## White clouds on nothing, without a seam at the sides.
static func clouds() -> ImageTexture:
	if _clouds == null:
		var wind: FastNoiseLite = FastNoiseLite.new()
		wind.seed = 71
		wind.frequency = 0.012
		wind.fractal_octaves = 5
		var made: Image = wind.get_seamless_image(256, 128)
		made.convert(Image.FORMAT_RGBA8)
		for y: int in 128:
			for x: int in 256:
				var much: float = smoothstep(0.42, 0.85, made.get_pixel(x, y).r) * (1.0 - y / 128.0)
				made.set_pixel(x, y, Color(1, 1, 1, much))
		_clouds = ImageTexture.create_from_image(made)
	return _clouds


static func grain() -> ImageTexture:
	if _grain == null:
		var dirt: FastNoiseLite = FastNoiseLite.new()
		dirt.seed = 7
		dirt.frequency = 0.03
		dirt.fractal_octaves = 5
		var made: Image = dirt.get_seamless_image(128, 128)
		made.convert(Image.FORMAT_RGBA8)
		for y: int in 128:
			for x: int in 128:
				var tone: float = 0.80 + 0.26 * made.get_pixel(x, y).r
				made.set_pixel(x, y, Color(tone, tone, tone * 0.98, 1.0))
		_grain = ImageTexture.create_from_image(made)
	return _grain


func _points(values: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, values.size(), 2):
		out.append(Vector2(float(values[i]), float(values[i + 1])))
	return out


# --- Solid things -------------------------------------------------------------

## A model with its feet at x and y. "grow" is the size of one map pixel. "room" is how far the model
## reaches to the sides and upwards.
func model(key: String, maker: Callable, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, room: Vector2 = Vector2(26, 62), flip: bool = false, slot: String = "", tint: Color = Color.WHITE, below: float = NAN) -> void:
	var foot: float = cut if is_nan(below) else -below
	var most: Vector2 = Vector2(FigureStudio.SHEET) / Vector2(room.x * 2.0, room.y - foot)
	var detail: float = minf(snappedf(grow * sharp, 0.05), snappedf(minf(most.x, most.y) - 0.05, 0.05))
	var tile: Vector2i = Vector2i(ceili(room.x * 2.0 * detail), ceili((room.y - foot) * detail)).min(FigureStudio.SHEET)
	var origin: Vector2i = Vector2i(tile.x / 2, roundi(room.y * detail))
	var name: String = "scene|%s|%.2f|%.2f|%.0f" % [key, detail, yaw, foot]
	if rehearsing:
		if not rehearsal.has(name):
			rehearsal[name] = (maker.call() as FigureModel).count
		return
	var found: FigureStudio.Picture = FigureStudio.picture(name, maker, yaw, detail, tile, origin, PITCH)
	var place_key: String = "%s|%.2f|%.2f|%.0f" % [slot if slot != "" else key, detail, yaw, foot]
	if found == null or found.texture == null:
		found = _last.get(place_key)
	if found == null:
		return
	_last[place_key] = found
	var old: Transform2D = _here
	canvas.draw_set_transform_matrix(_base * old * Transform2D(turn, Vector2(-1.0 if flip else 1.0, 1.0), 0.0, Vector2(x, y)))
	var size: float = grow / found.detail
	canvas.draw_texture_rect(found.texture, Rect2(found.offset * size, found.texture.get_size() * size), false, tint)
	canvas.draw_set_transform_matrix(_base * old)


## Solid scenery in the places of this space. "maker" gets a StageModel. The key has to name
## everything that changes the picture.
func stage(key: String, maker: Callable, tint: Color = Color.WHITE) -> void:
	model("stage|" + key, StageModel.build.bind(maker), 0, 0, 1.0 / StageModel.SCALE, 0.0, 0.0, Vector2(half, tall + 2.0) * StageModel.SCALE, false, "", tint, 3.0)


## A piece of scenery that moves, turns or comes in several sizes. "room" is how far it reaches to
## the sides, upwards and downwards from x and y.
func piece(key: String, maker: Callable, x: float, y: float, room: Vector3, grow: float = 1.0, turn: float = 0.0, yaw: float = 0.0, flip: bool = false, tint: Color = Color.WHITE) -> void:
	model("piece|" + key, StageModel.build.bind(maker), x, y, grow / StageModel.SCALE, yaw, turn, Vector2(room.x, room.y) * StageModel.SCALE, flip, "", tint, room.z * StageModel.SCALE)


## A board to write on, with a rim and nails. "foot" is where its post ends, if it has one.
func board(x: float, y: float, wide: float, high: float, color: Color = PAPER, rim: Color = WOOD, foot: float = NAN, turn: float = 0.0) -> void:
	var low: float = high / 2.0 if is_nan(foot) else foot - y - high / 2.0
	var key: String = "board|%.0f|%.0f|%s|%s|%.0f" % [wide, high, color.to_html(), rim.to_html(), low]
	piece(key, StageProps.board.bind(wide, high, color, rim, low), x + wide / 2.0, y + high / 2.0, Vector3(wide / 2.0 + 5.0, high / 2.0 + 5.0, maxf(low, high / 2.0) + 5.0), 1.0, turn)


func bones(posture: String, look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, flip: bool = false) -> void:
	model("bones|%s|%s" % [posture, JSON.stringify(look)], BonesModel.build.bind(look, posture), x, y, grow, yaw, turn, Vector2(30, 62), flip)


func skull(look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0) -> void:
	model("skull|" + JSON.stringify(look), BonesModel.build_skull.bind(look), x, y, grow, yaw, turn, Vector2(12, 22))


func person(look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, pose: Dictionary = {}, icon: String = "fist") -> void:
	var face: Dictionary = _calm(pose)
	model("person|%s|%s|%s" % [JSON.stringify(look), face, icon], PersonModel.build.bind(look, icon, face), x, y, grow * float(look.get("size", 1.0)), yaw, turn, Vector2(26, 66), false, "person|" + JSON.stringify(look))


## Where a point of a person ends up in the picture, for whatever they hold in their hands.
static func spot(at: Vector3, x: float, y: float, grow: float, yaw: float, turn: float = 0.0) -> Vector2:
	var seen: Vector3 = Basis(Vector3.UP, yaw) * at
	return Vector2(x, y) + Vector2(seen.x, seen.z * sin(PITCH) - seen.y * cos(PITCH)).rotated(turn) * grow


## The other way round: where a hand has to be to end up at "target". "near" is how far it is in
## front of the body, seen from here.
static func grasp(target: Vector2, near: float, x: float, y: float, grow: float, yaw: float, turn: float = 0.0) -> Vector3:
	var seen: Vector2 = (target - Vector2(x, y)).rotated(-turn) / grow
	var high: float = (near * sin(PITCH) - seen.y) / cos(PITCH)
	return (Basis(Vector3.UP, -yaw) * Vector3(seen.x, high, near)).snapped(Vector3.ONE * 0.1)


## Three positions of the mouth are enough, otherwise every frame would need a new picture.
func _calm(pose: Dictionary) -> Dictionary:
	if not pose.has("mouth"):
		return pose
	var out: Dictionary = pose.duplicate()
	out["mouth"] = snappedf(float(pose["mouth"]), 0.5)
	return out


## Somebody from units.json, whatever they are made of.
func somebody(type: String, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, pose: Dictionary = {}) -> void:
	var look: Dictionary = Content.unit(type)["look"]
	if look["kind"] == "person":
		person(look, x, y, grow, yaw, turn, pose)
	else:
		model("unit|%s|%s" % [type, _calm(pose)], CreatureModel.build.bind(look, _calm(pose)), x, y, grow, yaw, turn, Vector2(34, 66))


## A head on its own, x and y are at the chin.
func head(look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, pose: Dictionary = {}) -> void:
	var old: Transform2D = _here
	place(old * Vector2(x, y), turn + old.get_rotation(), Vector2.ONE)
	var face: Dictionary = _calm(pose)
	model("head|%s|%s" % [JSON.stringify(look), face], PersonModel.build_head.bind(look, face), 0, 38.0 * grow, grow, yaw, 0.0, Vector2(12, 62), false, "head|" + JSON.stringify(look))
	place(old.origin, old.get_rotation(), old.get_scale())


func thing(kind: String, x: float, y: float, grow: float, yaw: float = -0.4, turn: float = 0.0, color: Color = WOOD, flip: bool = false) -> void:
	model("thing|%s|%s" % [kind, color.to_html()], ThingModel.build.bind(kind, color), x, y, grow, yaw, turn, Vector2(34, 50), flip)


## Seen from the side, whoever sits in it looks to the right.
func deck_chair(x: float, y: float, grow: float, cloth: Color) -> void:
	shadow(x + 4 * grow, y, 24 * grow, 3 * grow)
	piece("deckchair|" + cloth.to_html(), StageProps.deck_chair.bind(cloth), x, y, Vector3(24, 36, 4), grow)


# --- Places -------------------------------------------------------------------

func sky(top: Color, low: Color, ground: float, soil: Color) -> void:
	fade(-tall, ground, top, low)
	var drift: float = fposmod(time * 1.2, 256.0)
	var wide: float = half * 2.0 / 256.0
	for i: int in 2:
		# The part of the clouds that has left on one side comes back on the other.
		var from: float = 0.0 if i == 0 else 256.0 - drift
		var part: float = 256.0 - drift if i == 0 else drift
		var high: float = ground + tall
		canvas.draw_texture_rect_region(clouds(), Rect2(-half + from * wide, -tall, part * wide, high), Rect2(drift if i == 0 else 0.0, 0, part, 128), Color(low.lightened(0.25), 0.50))
	fade(ground, 4, soil.lightened(0.08), soil.darkened(0.35))


## A strip of ground up to the horizon, with stones and tufts.
func ground(top: float, soil: Color, finish: FigureModel.Finish = FigureModel.Finish.ROCK) -> void:
	stage("ground|%.0f|%s|%d" % [top, soil.to_html(), finish], func(s: StageModel) -> void:
		s.slab(0, top / 2.0 + 2.0, -6, Vector3(92, -top / 2.0 + 4.0, 2), soil, finish, 1.0, Vector3(-0.35, 0, 0))
		for i: int in 14:
			var x: float = -84.0 + fmod(i * 47.3, 168.0)
			var y: float = top * (0.12 + 0.8 * Painter.noise(Vector2i(i, 3)))
			var size: float = 1.2 + 2.4 * (1.0 - y / top)
			s.ball(x, y, 0, Vector3(size * 1.5, size * 0.7, size), soil.lightened(0.12), FigureModel.Finish.ROCK))


## The usual brown sky over ruins and the Minster, whose tower lost its top.
func town(ground_line: float, soil: Color = ASPHALT) -> void:
	sky(Color(0.20, 0.17, 0.16), Color(0.66, 0.45, 0.25), ground_line, soil)
	glow(38, ground_line - 62, 62, Color(1.0, 0.68, 0.32, 0.45))
	glow(38, ground_line - 62, 20, Color(1.0, 0.86, 0.60, 0.9))
	stage("town|%.0f" % ground_line, _build_town.bind(ground_line), Color(0.80, 0.66, 0.56))
	fade(ground_line - 34, ground_line, Color(0.60, 0.42, 0.26, 0.0), Color(0.60, 0.42, 0.26, 0.35))
	ground(ground_line, soil)


static func _build_town(s: StageModel, low: float) -> void:
	var far: Color = Color(0.42, 0.32, 0.25)
	# The Minster: nave with buttresses, then the tower with its broken top.
	s.box(-34, low - 44, 40, 46, -30, 10, far, FigureModel.Finish.MASONRY)
	s.slab(-14, low - 46, -34, Vector3(20, 6, 6), far.darkened(0.3), FigureModel.Finish.TILES, 1.0, Vector3(-0.6, 0, 0))
	for i: int in 5:
		s.box(-30 + i * 8.5, low - 40, 2.4, 42, -26, 4, far.lightened(0.05), FigureModel.Finish.PLASTER)
		s.rod(-29 + i * 8.5, low - 41, -29 + i * 8.5, low - 50, -27, 0.9, far, FigureModel.Finish.PLASTER, 0.2)
	s.box(-54, low - 70, 21, 72, -24, 16, far.lightened(0.04), FigureModel.Finish.MASONRY)
	s.carve(0.4)
	s.ball(-43.5, low - 50, -24, Vector3(3.2, 13, 5), Color(0.10, 0.07, 0.06), FigureModel.Finish.PLASTER)
	s.fresh()
	for x: float in [-53.0, -34.0]:
		s.box(x - 1.5, low - 78, 4, 80, -21, 5, far, FigureModel.Finish.PLASTER)
		s.rod(x + 0.5, low - 78, x + 0.5, low - 90, -23, 1.6, far, FigureModel.Finish.PLASTER, 0.2)
	s.box(-49, low - 88, 11, 20, -27, 9, far, FigureModel.Finish.PLASTER)
	s.rod(-47, low - 86, -45.5, low - 98, -28, 1.6, far, FigureModel.Finish.PLASTER, 0.8)
	s.rod(-40, low - 86, -41.5, low - 93, -28, 1.6, far, FigureModel.Finish.PLASTER, 0.6)
	# Houses with pointed gables. Most of them have been looked into from above.
	for i: int in 9:
		var x: float = -88.0 + i * 20.0
		var high: float = 15.0 + Painter.noise(Vector2i(i, 5)) * 20.0
		var tone: Color = Color(0.34, 0.25, 0.19).lightened(Painter.noise(Vector2i(i, 9)) * 0.14)
		s.box(x, low - high, 19, high + 4, -10 - i % 3 * 3, 12, tone, FigureModel.Finish.PLASTER, 0.4)
		if i % 4 != 2:
			for side: float in [-1.0, 1.0]:
				s.slab(x + 9.5 + 5.4 * side, low - high - 4.6, -15 - i % 3 * 3, Vector3(7.6, 0.9, 7.6), Color(0.36, 0.17, 0.11), FigureModel.Finish.TILES, 0.3, Vector3(0, 0, -0.72 * side))
			s.slab(x + 9.5, low - high - 1.5, -16 - i % 3 * 3, Vector3(6.4, 6.4, 5.4), tone, FigureModel.Finish.PLASTER, 0.2, Vector3(0, 0, PI / 4.0))
		else:
			for k: int in 3:
				s.rod(x + 3 + k * 6, low - high, x + 5 + k * 6, low - high - 9 + k * 2, -14, 0.8, tone.darkened(0.4), FigureModel.Finish.WOOD)
		for k: int in 2:
			s.box(x + 3.4 + k * 7.6, low - high + 5, 4, 5, -9.4 - i % 3 * 3, 2, Color(0.05, 0.04, 0.04) if (i + k) % 5 != 0 else Color(0.80, 0.50, 0.18), FigureModel.Finish.GLASS, 0.2)


func country(ground_line: float, soil: Color = Color(0.30, 0.28, 0.16)) -> void:
	sky(Color(0.27, 0.25, 0.24), Color(0.68, 0.50, 0.29), ground_line, soil)
	stage("country|%.0f|%s" % [ground_line, soil.to_html()], func(s: StageModel) -> void:
		s.ball(-45, ground_line + 4, -60, Vector3(64, 27, 20), Color(0.36, 0.31, 0.19), FigureModel.Finish.GRASS)
		s.ball(48, ground_line + 4, -40, Vector3(70, 35, 20), Color(0.32, 0.28, 0.16), FigureModel.Finish.GRASS)
		for i: int in 9: # Dead trees on the ridge.
			var x: float = 8.0 + i * 9.0 + Painter.noise(Vector2i(i, 2)) * 5.0
			var y: float = ground_line + 4.0 - 35.0 * sqrt(maxf(0.0, 1.0 - pow((x - 48.0) / 70.0, 2.0)))
			s.rod(x, y + 2, x + 1, y - 9, -40, 0.8, Color(0.20, 0.15, 0.11), FigureModel.Finish.WOOD, 0.3)
			s.rod(x + 0.5, y - 4, x + 4, y - 9, -40, 0.5, Color(0.20, 0.15, 0.11), FigureModel.Finish.WOOD, 0.2)
			s.rod(x + 0.5, y - 5, x - 3, y - 9, -40, 0.5, Color(0.20, 0.15, 0.11), FigureModel.Finish.WOOD, 0.2)
		s.slab(0, ground_line / 2.0 + 2.0, -6, Vector3(92, -ground_line / 2.0 + 4.0, 2), soil, FigureModel.Finish.GRASS, 1.0, Vector3(-0.35, 0, 0)))


## A wall with a floor in front of it.
func room(wall: Color, floor_line: float, floor_color: Color, wall_finish: FigureModel.Finish = FigureModel.Finish.PLASTER, floor_finish: FigureModel.Finish = FigureModel.Finish.PLASTER, skirting: bool = true) -> void:
	fade(-200, floor_line, wall.darkened(0.45), wall)
	fade(floor_line, 4, floor_color.lightened(0.05), floor_color.darkened(0.4))
	var reach: float = half + 2.0 # Slides are wider than portraits.
	stage("room|%.0f|%s|%.0f|%s|%d|%d|%s" % [reach, wall.to_html(), floor_line, floor_color.to_html(), wall_finish, floor_finish, skirting], func(s: StageModel) -> void:
		s.box(-reach, -206, reach * 2.0, 206 + floor_line + 4, -20, 6, wall.lightened(0.06), wall_finish, 0.2)
		s.slab(0, floor_line / 2.0 + 2.0, -8, Vector3(reach, -floor_line / 2.0 + 5.0, 2), floor_color, floor_finish, 0.2, Vector3(-0.45, 0, 0))
		if skirting:
			s.box(-reach, floor_line - 5, reach * 2.0, 6, -17, 3, wall.darkened(0.4), FigureModel.Finish.WOOD, 0.6))
	# The lamp is somewhere in front, the corners stay to themselves.
	fade(-200, -130, Color(0, 0, 0, 0.50), Color(0, 0, 0, 0.0))


func tiles(top: float, bottom: float, color: Color, step: float = 14.0) -> void:
	for i: int in ceili((bottom - top) / step):
		line(-HALF, top + i * step, HALF, top + i * step, color, 0.8)
	for i: int in ceili(HALF * 2.0 / step):
		line(-HALF + i * step, top, -HALF + i * step, bottom, color, 0.8)


func shadow(x: float, y: float, wide: float, high: float = 5.0) -> void:
	canvas.draw_texture_rect(soft_spot(), Rect2(x - wide * 1.25, y - high * 1.5, wide * 2.5, high * 3.0), false, Color(0, 0, 0, 0.75))


func snow(count: int, color: Color = Color(0.92, 0.96, 1.0, 0.8)) -> void:
	for i: int in count:
		var fall: float = fmod(time * (9.0 + i % 5 * 3.0) + i * 37.0, 200.0)
		canvas.draw_circle(Vector2(-HALF + fmod(i * 53.7, HALF * 2.0) + 4.0 * sway(1.0, i), -200.0 + fall), 0.7 + i % 3 * 0.4, color)


func mist(y: float, color: Color) -> void:
	for i: int in 7:
		oval(-90.0 + fmod(i * 41.0 + time * (3.0 + i % 3), 200.0), y + i % 3 * 6.0, 38, 9, color)
