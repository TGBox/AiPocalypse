class_name ScenePainter
extends RefCounted

## Brushes for the pictures beside a conversation. Everything is measured in a space 200 high and
## about 165 wide, with the origin at the middle of the lower edge. Solid models come from the studio.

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
var talking: bool = false
## Whatever is lower than this on a model stays hidden, for people behind a table or in a boat.
var cut: float = -14.0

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
	for i: int in 6:
		canvas.draw_circle(Vector2(x, y), radius * (1.0 - i * 0.15), Color(color, color.a / 4.0))


func fade(top: float, bottom: float, from: Color, to: Color) -> void:
	for i: int in 12:
		var high: float = (bottom - top) / 12.0
		rect(-HALF, top + i * high, HALF * 2.0, high + 0.6, from.lerp(to, i / 11.0))


## Centred on x. The text has to be translated already.
func words(text: String, x: float, y: float, size: int, color: Color, width: float = 120.0, headline: bool = true) -> void:
	# Large letters shrunk down stay sharp.
	var old: Transform2D = _here
	canvas.draw_set_transform_matrix(_base * old * Transform2D(0.0, Vector2.ONE * 0.25, 0.0, Vector2(x, y)))
	canvas.draw_string(UiKit.head_font() if headline else UiKit.body_font(), Vector2(-width * 2.0, 0), text, HORIZONTAL_ALIGNMENT_CENTER, width * 4.0, size * 4, color)
	canvas.draw_set_transform_matrix(_base * old)


func _points(values: Array) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in range(0, values.size(), 2):
		out.append(Vector2(float(values[i]), float(values[i + 1])))
	return out


# --- Solid things -------------------------------------------------------------

## A model with its feet at x and y. "grow" is the size of one map pixel. "room" is how far the model
## reaches to the sides and upwards.
func model(key: String, maker: Callable, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, room: Vector2 = Vector2(26, 62), flip: bool = false, slot: String = "") -> void:
	var detail: float = snappedf(grow * sharp, 0.05)
	var tile: Vector2i = Vector2i(ceili(room.x * 2.0 * detail), ceili((room.y - cut) * detail)).min(FigureStudio.SHEET)
	var origin: Vector2i = Vector2i(tile.x / 2, roundi(room.y * detail))
	var found: FigureStudio.Picture = FigureStudio.picture("scene|%s|%.2f|%.2f|%.0f" % [key, detail, yaw, cut], maker, yaw, detail, tile, origin, 0.16)
	var place_key: String = "%s|%.2f|%.2f|%.0f" % [slot if slot != "" else key, detail, yaw, cut]
	if found == null or found.texture == null:
		found = _last.get(place_key)
	if found == null:
		return
	_last[place_key] = found
	var old: Transform2D = _here
	canvas.draw_set_transform_matrix(_base * old * Transform2D(turn, Vector2(-1.0 if flip else 1.0, 1.0), 0.0, Vector2(x, y)))
	var size: float = grow / found.detail
	canvas.draw_texture_rect(found.texture, Rect2(found.offset * size, found.texture.get_size() * size), false)
	canvas.draw_set_transform_matrix(_base * old)


func bones(posture: String, look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, flip: bool = false) -> void:
	model("bones|%s|%s" % [posture, JSON.stringify(look)], BonesModel.build.bind(look, posture), x, y, grow, yaw, turn, Vector2(30, 62), flip)


func skull(look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0) -> void:
	model("skull|" + JSON.stringify(look), BonesModel.build_skull.bind(look), x, y, grow, yaw, turn, Vector2(12, 22))


func person(look: Dictionary, x: float, y: float, grow: float, yaw: float = -0.3, turn: float = 0.0, pose: Dictionary = {}, icon: String = "fist") -> void:
	var face: Dictionary = _calm(pose)
	model("person|%s|%s|%s" % [JSON.stringify(look), face, icon], PersonModel.build.bind(look, icon, face), x, y, grow * float(look.get("size", 1.0)), yaw, turn, Vector2(26, 66), false, "person|" + JSON.stringify(look))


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
	var g: float = grow
	shadow(x + 4 * g, y, 24 * g, 3 * g)
	for i: int in 2:
		var o: float = i * 3.0 * g
		line(x - 14 * g + o, y - 27 * g - o, x + 14 * g + o, y, WOOD, 1.6 * g)
		line(x + 17 * g + o, y - 12 * g - o, x - 14 * g + o, y, WOOD.darkened(0.2), 1.6 * g)
	for i: int in 5:
		var t: float = i / 5.0
		shape([x + (-13 + 12 * t) * g, y - (27 - 20 * t) * g, x + (-9 + 12 * t) * g, y - (30 - 20 * t) * g, x + (-7 + 12 * t) * g, y - (26 - 20 * t) * g, x + (-11 + 12 * t) * g, y - (23 - 20 * t) * g], cloth if i % 2 == 0 else Color(0.88, 0.85, 0.77))
	shape([x - 2 * g, y - 8 * g, x + 18 * g, y - 12 * g, x + 20 * g, y - 14 * g, x + 1 * g, y - 10 * g], cloth)


# --- Places -------------------------------------------------------------------

func sky(top: Color, low: Color, ground: float, soil: Color) -> void:
	fade(-200, ground, top, low)
	fade(ground, 4, soil.lightened(0.08), soil.darkened(0.35))


## The usual brown sky over ruins and the Minster, whose tower lost its top.
func town(ground: float, soil: Color = ASPHALT) -> void:
	sky(Color(0.20, 0.17, 0.16), Color(0.60, 0.42, 0.24), ground, soil)
	oval(38, ground - 62, 17, 17, Color(0.90, 0.68, 0.38, 0.55))
	var far: Color = Color(0.30, 0.22, 0.17)
	shape([-52, ground, -52, ground - 46, -46, ground - 60, -45, ground - 84, -42, ground - 78, -40, ground - 88, -37, ground - 60, -31, ground - 46, 2, ground - 40, 8, ground], far)
	for i: int in 9:
		var x: float = -92.0 + i * 21.0
		var high: float = 16.0 + Painter.noise(Vector2i(i, 5)) * 24.0
		shape([x, ground, x, ground - high, x + 6, ground - high - 7, x + 11, ground - high + 3, x + 22, ground - high + 6, x + 22, ground], Color(0.20, 0.15, 0.12))
		rect(x + 5, ground - high + 6, 4, 5, Color(0.09, 0.07, 0.06))


func country(ground: float, soil: Color = Color(0.30, 0.28, 0.16)) -> void:
	sky(Color(0.27, 0.25, 0.24), Color(0.66, 0.50, 0.29), ground, soil)
	oval(-45, ground, 60, 22, Color(0.32, 0.27, 0.17))
	oval(48, ground, 66, 30, Color(0.28, 0.24, 0.15))
	rect(-HALF, ground, HALF * 2.0, 22, soil.lightened(0.08))


## A wall with a floor in front of it.
func room(wall: Color, floor_line: float, ground: Color) -> void:
	fade(-200, floor_line, wall.darkened(0.45), wall)
	fade(floor_line, 4, ground.lightened(0.05), ground.darkened(0.4))
	line(-HALF, floor_line, HALF, floor_line, wall.darkened(0.55), 2.0)


func tiles(top: float, bottom: float, color: Color, step: float = 14.0) -> void:
	for i: int in ceili((bottom - top) / step):
		line(-HALF, top + i * step, HALF, top + i * step, color, 0.8)
	for i: int in ceili(HALF * 2.0 / step):
		line(-HALF + i * step, top, -HALF + i * step, bottom, color, 0.8)


func shadow(x: float, y: float, wide: float, high: float = 5.0) -> void:
	oval(x, y, wide, high, Color(0, 0, 0, 0.35))


func snow(count: int, color: Color = Color(0.92, 0.96, 1.0, 0.8)) -> void:
	for i: int in count:
		var fall: float = fmod(time * (9.0 + i % 5 * 3.0) + i * 37.0, 200.0)
		canvas.draw_circle(Vector2(-HALF + fmod(i * 53.7, HALF * 2.0) + 4.0 * sway(1.0, i), -200.0 + fall), 0.7 + i % 3 * 0.4, color)


func mist(y: float, color: Color) -> void:
	for i: int in 7:
		oval(-90.0 + fmod(i * 41.0 + time * (3.0 + i % 3), 200.0), y + i % 3 * 6.0, 38, 9, color)
