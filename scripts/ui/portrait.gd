class_name Portrait
extends Control

## Talking head for dialogs: a close picture of the same solid model that walks over the map.

## What to look at, how much of the height fits into the picture, how far the head is
## turned and, for long animals, how far the picture moves to the right.
const FRAMING: Dictionary = {
	"person": [41.0, 27.0, -0.30], "webbi": [31.0, 46.0, -0.25], "android": [40.0, 27.0, -0.30], "nymph": [43.0, 32.0, -0.25],
	"boar": [16.0, 38.0, -0.55, 6.0], "dog": [17.0, 32.0, -0.60, 6.0], "sparrow": [56.0, 64.0, -0.50, 5.0], "desk": [32.0, 46.0, -0.25],
	"kiosk": [36.0, 42.0, -0.30], "clerk": [34.0, 38.0, -0.30], "sweeper": [30.0, 44.0, -0.35], "delegate": [32.0, 38.0, -0.30],
	"guard": [38.0, 34.0, -0.35], "drone": [36.0, 36.0, -0.40], "walker": [30.0, 48.0, -0.40], "diver": [41.0, 32.0, -0.35],
	"mortar": [22.0, 48.0, -0.70], "vacuum": [8.0, 30.0, -0.40], "pigeon": [13.0, 26.0, -0.60, 2.0], "penguin": [18.0, 28.0, -0.40],
	"croc": [9.0, 40.0, -0.75, 9.0], "mower": [10.0, 34.0, -0.45], "silverfish": [7.0, 34.0, -0.60],
	"olm": [8.0, 40.0, -0.75, 9.0], "brain": [31.0, 30.0, -0.30], "dough": [14.0, 36.0, -0.30],
	"merged": [36.0, 44.0, -0.25], "catfish": [13.0, 46.0, -0.45], "organ": [8.0, 24.0, -0.30], "builder": [58.0, 62.0, -0.30],
	"scales": [36.0, 50.0, -0.25],
	"dummy": [36.0, 34.0, -0.25],
	"jar": [40.2, 26.5, -0.22],
}
## Nobody looks up to a talking head, so the camera is lower than on the map.
const CAMERA_PITCH: float = 0.10
const MOUTHS: int = 3

var look: Dictionary = {}
var talking: float = 0.0
## Part of the conversation, because some scenes change on the way.
var node: String = "start"

var _painter: ScenePainter = ScenePainter.new()
var _time: float = 0.0
var _picture: FigureStudio.Picture = null
var _whose: int = 0
## From the middle of the picture down to the feet.
var _middle: Vector2 = Vector2.ZERO


func _init() -> void:
	clip_contents = true


func show_look(new_look: Dictionary, new_node: String = "start") -> void:
	look = new_look
	node = new_node
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	talking = maxf(0.0, talking - delta)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.11, 0.09))
	for i: int in 9:
		draw_rect(Rect2(0, i * size.y / 9.0, size.x, size.y / 18.0), Color(0.13, 0.13, 0.10))
	# A figure may step into a whole scene for some moments of a conversation.
	var scene: String = str(look.get("scene", look["figure_scene"] if node in look.get("moments", []) else ""))
	if scene != "":
		_painter.time = _time
		_painter.talking = talking > 0.0
		_painter.begin(self, size, _sharpness())
		SceneBook.draw(scene, node, _painter)
		_painter.finish()
	elif look.has("kind"):
		_draw_figure()
	else:
		draw_set_transform_matrix(_base())
		_draw_object()
		draw_set_transform(Vector2.ZERO)
	for y: int in range(0, int(size.y), 4):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0, 0, 0, 0.13), 1.0)
	var sweep: float = fmod(_time * 60.0, size.y)
	draw_rect(Rect2(0, sweep, size.x, 10), Color(0.6, 1.0, 0.7, 0.04))


func _base() -> Transform2D:
	var factor: float = size.y / 200.0
	return Transform2D(0.0, Vector2(factor, factor), 0.0, Vector2(size.x / 2.0, size.y))


## "blink", or how far the mouth is open: "talk0", "talk1" and so on.
func _face() -> String:
	if talking > 0.0:
		return "talk%d" % int(absf(sin(_time * 9.0)) * (MOUTHS - 0.01))
	return "blink" if fmod(_time, 3.7) < 0.13 else "talk0"


func _draw_figure() -> void:
	var in_jar: bool = look["kind"] == "jar"
	if in_jar:
		_painter.time = _time
		_painter.talking = talking > 0.0
		_painter.begin(self, size, _sharpness())
		PickleJar.draw_back(_painter)
		_painter.finish()
	# A soft light behind the head keeps dark hair apart from the dark room.
	for ring: int in (0 if in_jar else 6):
		draw_circle(Vector2(size.x / 2.0, size.y * 0.42), size.y * (0.62 - ring * 0.08), Color(0.50, 0.46, 0.30, 0.05))
	if look.hash() != _whose:
		_whose = look.hash()
		_picture = null
		for face: String in ["blink", "talk1", "talk2"]:
			_photo(face)
	var found: FigureStudio.Picture = _photo(_face())
	if found == null and _picture == null:
		found = _photo("talk0")
	if found != null:
		_picture = found
	if _picture == null:
		return
	if in_jar:
		# Whoever floats turns slowly and never quite stops.
		draw_set_transform(Vector2(size.x / 2.0, size.y / 2.0 + sin(_time * 0.9) * 4.0), sin(_time * 0.6) * 0.05, Vector2.ONE / _sharpness())
		draw_texture(_picture.texture, _picture.offset + _middle)
		_painter.begin(self, size, _sharpness())
		PickleJar.draw_front(_painter)
		_painter.finish()
		return
	var nod: float = sin(_time * 1.6) * 1.5 + (sin(_time * 11.0) * 1.2 if talking > 0.0 else 0.0)
	draw_set_transform(Vector2(size.x / 2.0, size.y / 2.0 + nod), 0.0, Vector2.ONE / _sharpness())
	draw_texture(_picture.texture, _picture.offset + _middle)
	draw_set_transform(Vector2.ZERO)


## Window pixels per pixel of the interface, so that the picture stays crisp on large screens.
func _sharpness() -> float:
	return clampf(snappedf(get_viewport().get_screen_transform().get_scale().x, 0.25), 1.0, 2.0)


func _photo(face: String) -> FigureStudio.Picture:
	var kind: String = str(look["kind"])
	var framing: Array = FRAMING.get(kind, FRAMING["person"])
	if look.get("rider", false): # Whoever sits on top of the head wants to be seen as well.
		framing = [44.0, 35.0, -0.30]
	var share: float = float(look.get("size", 1.0))
	var sharp: float = _sharpness()
	# A little larger than the frame, because the head nods.
	var tile: Vector2i = Vector2i((size + Vector2(4, 8)) * sharp)
	tile = tile.min(FigureStudio.SHEET)
	var detail: float = size.y * sharp / (float(framing[1]) * share)
	var origin: Vector2i = Vector2i(roundi(tile.x / 2.0 + (float(framing[3]) * share * detail if framing.size() > 3 else 0.0)), roundi(tile.y / 2.0 + float(framing[0]) * share * detail))
	var key: String = "portrait|%s|%s|%s|%.2f" % [JSON.stringify(look), face, tile, detail]
	var found: FigureStudio.Picture = FigureStudio.picture(key, Portrait.build_model.bind(look.duplicate(), face), float(framing[2]), detail, tile, origin, CAMERA_PITCH)
	if found != null and found.texture == null:
		return null
	_middle = Vector2(origin) - Vector2(tile) / 2.0
	return found


static func build_model(of: Dictionary, face: String) -> FigureModel:
	var pose: Dictionary = {"blink": true} if face == "blink" else {"mouth": int(face.right(1)) / float(MOUTHS - 1)}
	if of.get("kind", "") == "jar":
		return PersonModel.build_severed(of, pose)
	if of.get("kind", "") == "person":
		return PersonModel.build(of, "", pose)
	pose["idle"] = float(pose.get("mouth", 0.0)) * 0.6
	return CreatureModel.build(of, pose)


func _draw_object() -> void:
	draw_rect(Rect2(-50, -128, 100, 84), Color(0.17, 0.17, 0.14))
	draw_rect(Rect2(-44, -122, 88, 72), Color(0.05, 0.10, 0.06))
	for i: int in 5:
		draw_line(Vector2(-36, -112 + i * 13), Vector2(-36 + 30 + 40 * Painter.noise(Vector2i(i, 7)), -112 + i * 13), UiKit.GREEN_DIM, 3.0)
	if fmod(_time, 1.0) < 0.5:
		draw_rect(Rect2(28, -62, 7, 9), UiKit.GREEN)
