class_name FaceModel
extends RefCounted

## Skull, eyes, nose, mouth, ears and everything life has written on them.
## The frame of the model has to sit in the head, +x is on the right of the picture.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const EYE: Vector3 = Vector3(1.32, 0.55, 2.42)
const UPRIGHT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const RAW: Color = Color(0.62, 0.16, 0.14)

var _m: FigureModel = null
var _look: Dictionary = {}
var _pose: Dictionary = {}
var _skin: Color = Color.WHITE
var _hair: Color = Color.WHITE
var _shape: Vector3 = Vector3.ONE
var _head: int = 0
## Everything that moves the skin.
var _face: int = 0
## Seen from far away: no lids, no nostrils, and the eyes are painted on.
var _plain: bool = false

## See _skin_at.
static var _measured: Dictionary = {}


## Returns the group of the skull.
static func add(model: FigureModel, look: Dictionary, pose: Dictionary, skin: Color, hair: Color, plain: bool) -> int:
	var made: FaceModel = FaceModel.new()
	made._m = model
	made._look = look
	made._pose = pose
	made._skin = skin
	made._hair = hair
	made._plain = plain
	made._build()
	return made._head


func _build() -> void:
	var mark: String = str(_look.get("mark", ""))
	_face = hash([_plain, _look.get("face"), _look.get("build"), _look.get("nose"), _look.get("mouth"), mark])
	_add_skull()
	_add_nose()
	_add_mouth()
	for side: float in [-1.0, 1.0]:
		if mark == "patch" and side > 0.0:
			continue
		_add_lids(side)
	for side: float in [-1.0, 1.0]:
		_add_ear(side)
	_add_mark(mark)
	if str(_look.get("mask", "")) == "eyes":
		_m.paint_block(Vector3(0, 0.6, 0), Vector3(5, 1.25, 5), FigureModel.BLACK, Finish.CLOTH)
		_m.limb(Vector3(0.5, 0.6, -4.0), Vector3(1.8, -1.8, -5.2), 0.5, 0.3, FigureModel.BLACK, Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		if mark == "patch" and side > 0.0:
			continue
		_add_eyeball(side)
	_add_brows(mark)
	if mark == "patch":
		_add_patch()
	_m.use_group(_head)


## Z of the skin at a point of the face. The same face is measured only once.
func _skin_at(x: float, y: float) -> float:
	var key: int = hash([_face, x, y])
	if not _measured.has(key):
		if _measured.size() > 4000:
			_measured.clear()
		_measured[key] = _m.surface(_head, x, y)
	return _measured[key]


## Something flat that lies on the skin looks where the skin looks.
func _lying(x: float, y: float, turn: float = 0.0) -> Basis:
	var middle: float = _skin_at(x, y)
	var out: Vector3 = Vector3(middle - _skin_at(x + 0.3, y), middle - _skin_at(x, y + 0.3), 0.3).normalized()
	return Basis(Quaternion(Vector3.BACK, out)) * Basis(Vector3.BACK, turn)


## A painted line on whatever is in front there.
func _line(from: Vector2, to: Vector2, thick: float, color: Color, finish: Finish = Finish.SKIN) -> void:
	var way: Vector2 = to - from
	var middle: Vector2 = (from + to) / 2.0
	_m.paint_block(Vector3(middle.x, middle.y, 3.2), Vector3(thick, way.length() / 2.0 + thick * 0.5, 2.4), color, finish, Basis(Vector3.BACK, way.angle() - PI / 2.0))


# --- Skull --------------------------------------------------------------------

func _add_skull() -> void:
	var face: String = str(_look.get("face", ""))
	_shape = {"round": Vector3(1.10, 0.96, 1.04), "square": Vector3(1.05, 1.0, 1.0), "narrow": Vector3(0.88, 1.05, 0.98)}.get(face, Vector3.ONE)
	var jaw: float = lerpf(1.0, float(_look.get("build", 1.0)), 0.5) * (1.2 if face == "square" else 1.0)
	_m.ball(Vector3(0, 1.0, -0.3), Vector3(3.10, 3.55, 3.55) * _shape, _skin, Finish.SKIN)
	_head = _m.group()
	_m.ball(Vector3(0, -1.9, 0.75), Vector3(2.32 * jaw, 2.05, 2.3) * _shape, _skin, Finish.SKIN, Join.SOFT, 1.7)
	_m.limb(Vector3(0, -7.4, -0.9), Vector3(0, -2.4, -0.7), 1.75, 1.45, _skin, Finish.SKIN, Join.SOFT, 0.7)
	if _plain:
		return
	_m.ball(Vector3(0, -3.35, 2.25), Vector3(0.95 * jaw, 0.6, 0.65), _skin, Finish.SKIN, Join.SOFT, 0.7)
	_m.limb(Vector3(-1.5 * _shape.x, 1.62, 2.55), Vector3(1.5 * _shape.x, 1.62, 2.45), 0.5, 0.5, _skin, Finish.SKIN, Join.SOFT, 0.7)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(1.75 * side * _shape.x, -0.85, 1.7), Vector3(1.05, 0.95, 1.0), _skin, Finish.SKIN, Join.SOFT, 1.1)
		if face == "square" or float(_look.get("build", 1.0)) > 1.17:
			_m.ball(Vector3(2.0 * side * jaw, -2.5, 0.2), Vector3(0.7, 0.8, 1.0), _skin, Finish.SKIN, Join.SOFT, 0.7)
		# The two muscles that hold up every head.
		_m.limb(Vector3(1.5 * side, -3.2, -1.2), Vector3(0.5 * side, -7.2, 0.5), 0.4, 0.36, _skin, Finish.SKIN, Join.SOFT, 0.7)


func _add_ear(side: float) -> void:
	var at: Vector3 = Vector3(3.2 * side * _shape.x, 0.1, -0.35)
	_m.use_group(_head)
	_m.ball(at + Vector3(0.12 * side, 0.1, 0), Vector3(0.42, 1.1, 0.78), _skin, Finish.SKIN, Join.SOFT, 0.25, Basis(Vector3.UP, -0.35 * side))
	if _plain:
		return
	_m.ball(at + Vector3(0.12 * side, -0.95, 0.15), Vector3(0.3, 0.38, 0.4), _skin, Finish.SKIN, Join.SOFT, 0.3)
	_m.paint_ball(at + Vector3(0.5 * side, 0.15, 0.25), Vector3(0.34, 0.68, 0.4), _skin.lerp(RAW, 0.30).darkened(0.35), Finish.SKIN)


func _add_nose() -> void:
	var kind: String = str(_look.get("nose", ""))
	var size: Vector2 = Vector2(0.50, 3.95)
	var low: float = -0.55
	var wing: float = 0.55
	match kind:
		"small":
			size = Vector2(0.40, 3.55)
			low = -0.3
			wing = 0.42
		"broad":
			size = Vector2(0.72, 3.9)
			wing = 0.85
		"hook":
			size = Vector2(0.48, 4.45)
			low = -1.05
	var bend: float = 0.42 if kind == "broken" else 0.0
	if _plain:
		_m.limb(Vector3(0, 1.0, 3.1), Vector3(bend, low, size.y), 0.38, size.x + 0.1, _skin, Finish.SKIN, Join.SOFT, 0.5)
		return
	var bridge: Vector3 = Vector3(bend, 0.42, (3.75 if kind == "hook" else 3.45))
	_m.limb(Vector3(0, 1.35, 2.95), bridge, 0.34, 0.40, _skin, Finish.SKIN, Join.SOFT, 0.45)
	_m.limb(bridge, Vector3(-bend * 0.6, low, size.y - 0.1), 0.38, size.x, _skin, Finish.SKIN, Join.SOFT, 0.3)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(wing * side - bend * 0.6, low - 0.08, size.y - 0.72), Vector3(0.36, 0.34, 0.46), _skin, Finish.SKIN, Join.SOFT, 0.28)
		_m.paint_ball(Vector3(wing * 0.55 * side - bend * 0.6, low - 0.50, size.y - 0.45), Vector3(0.20, 0.22, 0.34), _skin.darkened(0.72), Finish.SKIN)
	_m.paint_ball(Vector3(-bend * 0.6, low, size.y + 0.2), Vector3(0.75, 0.6, 0.6), _skin.lerp(RAW, 0.16), Finish.SKIN)


# --- Eyes ---------------------------------------------------------------------

func _awake() -> bool:
	return not _pose.get("dead", false) and not _pose.get("blink", false)


func _tall() -> float:
	return {"wide": 0.66, "narrow": 0.26, "tired": 0.32}.get(str(_look.get("eyes", "")), 0.41)


## Lids that lie around the eye, with an opening shaped like an almond.
func _add_lids(side: float) -> void:
	var at: Vector3 = Vector3(EYE.x * side, EYE.y, EYE.z)
	var eyes: String = str(_look.get("eyes", ""))
	var lower: float = -0.16 if eyes == "tired" else 0.0
	_m.use_group(_head)
	if _plain:
		return
	_m.ball(at, Vector3(1.02, 0.88, 0.98), _skin, Finish.SKIN, Join.SOFT, 0.35)
	_m.paint_ball(at + Vector3(0, 0.42, 0.5), Vector3(1.05, 0.52, 0.9), _skin.lerp(RAW, 0.10).darkened(0.16), Finish.SKIN)
	if eyes == "tired":
		_m.paint_ball(at + Vector3(0, -0.85, 0.5), Vector3(0.95, 0.42, 1.2), _skin.lerp(Color(0.32, 0.20, 0.34), 0.45), Finish.SKIN)
	if _awake():
		var tilt: Basis = Basis(Vector3.BACK, 0.10 * side)
		_m.block(at + Vector3(0, lower, 1.2), Vector3(0.80, _tall(), 1.0), _tall() * 0.98, _skin, Finish.SKIN, Join.CUT, 0.06, tilt)
		_m.block(at + Vector3(0, lower + 0.07, 1.2), Vector3(0.90, _tall() + 0.07, 1.6), _tall(), _skin.darkened(0.78), Finish.SKIN, Join.PAINT, 0.0, tilt)
	else:
		_line(Vector2(at.x - 0.8, at.y - 0.28), Vector2(at.x + 0.8, at.y - 0.28), 0.07, _skin.darkened(0.72))


func _add_eyeball(side: float) -> void:
	if _plain:
		_add_far_eye(side)
		return
	if not _awake():
		return
	var eyes: String = str(_look.get("eyes", ""))
	var glass: bool = eyes == "glass" and side > 0.0
	var iris: Color = Color(0.62, 0.88, 0.92) if glass else PersonModel.color_of(_look, "iris", "#3a2a20")
	var at: Vector3 = Vector3(EYE.x * side, EYE.y, EYE.z)
	var gaze: Vector3 = at + Vector3(0.0 if not glass else 0.16, -0.10 if eyes == "tired" else 0.0, 0.85)
	_m.ball(at, Vector3(0.90, 0.80, 0.84), Color(0.88, 0.85, 0.79), Finish.SHELL)
	_m.paint_ball(gaze, Vector3(0.43, 0.43, 0.5), iris.darkened(0.55), Finish.SHELL)
	_m.paint_ball(gaze, Vector3(0.36, 0.36, 0.5), iris.lightened(0.10), Finish.GLASS)
	_m.paint_ball(gaze, Vector3(0.18, 0.18, 0.5), Color(0.02, 0.02, 0.02), Finish.GLASS)
	_m.paint_ball(gaze + Vector3(-0.15, 0.16, 0), Vector3(0.09, 0.09, 0.5), Color(0.95, 0.95, 0.90), Finish.GLOW)
	_m.mark(at + Vector3(0, -0.1, 1.2), Vector3(0.25 * side, 0, 1), Vector2(1, 1 if _tall() < 0.4 else 2), Color(0.62, 0.86, 0.90) if glass else FigureModel.BLACK.darkened(0.4))


func _add_far_eye(side: float) -> void:
	var at: Vector3 = Vector3(EYE.x * side, 0.6, 3.0)
	_m.use_group(_head)
	if not _awake():
		_m.paint_limb(at + Vector3(-0.9, -0.2, 0), at + Vector3(0.9, -0.2, 0), 0.16, _skin.darkened(0.6), Finish.SKIN)
		return
	_m.paint_ball(at, Vector3(0.95, _tall() + 0.1, 1.6), Color(0.93, 0.90, 0.84), Finish.SHELL)
	_m.paint_ball(at, Vector3(0.44, minf(_tall() + 0.1, 0.46), 1.8), PersonModel.color_of(_look, "iris", "#3a2a20").darkened(0.3), Finish.GLASS)
	_m.mark(at + Vector3(0, -0.1, 0.6), Vector3(0.25 * side, 0, 1), Vector2(1, 1 if _tall() < 0.4 else 2), FigureModel.BLACK.darkened(0.4))


func _add_brows(mark: String) -> void:
	var brows: String = str(_look.get("brows", ""))
	if brows == "none":
		return
	var thick: float = {"thick": 0.34, "mono": 0.26, "thin": 0.09}.get(brows, 0.16)
	var angry: float = -0.32 if str(_look.get("mouth", "")) == "grim" else 0.0
	for side: float in [-1.0, 1.0]:
		if mark == "patch" and side > 0.0:
			continue
		var from: Vector2 = Vector2(0.05 if brows == "mono" else 0.55 * side, 1.96 + angry)
		var arch: Vector2 = Vector2(1.45 * side, 2.08 + angry * 0.2)
		var to: Vector2 = Vector2(2.25 * side, 1.70)
		var points: Array[Vector3] = []
		for spot: Vector2 in [from, arch, to]:
			points.append(Vector3(spot.x, spot.y, _skin_at(spot.x, spot.y) + thick * 0.15))
		_m.limb(points[0], points[1], thick, thick * 0.9, _hair.darkened(0.18), Finish.HAIR)
		_m.limb(points[1], points[2], thick * 0.9, thick * 0.35, _hair.darkened(0.18), Finish.HAIR, Join.SOFT, 0.15)


# --- Mouth --------------------------------------------------------------------

func _add_mouth() -> void:
	var mouth: String = str(_look.get("mouth", ""))
	var lips: Color = _skin.lerp(Color(0.52, 0.17, 0.16), 0.42)
	var open: float = float(_pose.get("mouth", 0.0))
	if mouth == "grin":
		_add_grin()
		return
	var curve: float = {"smile": 0.44, "gap": 0.32, "gold": 0.30, "grim": -0.26}.get(mouth, 0.03)
	if _plain:
		_m.paint_ball(Vector3(0, -2.2 - open * 0.3, 3.2), Vector3(1.15, 0.24 + open * 0.5, 1.6), lips if open <= 0.0 else Color(0.20, 0.05, 0.05), Finish.SKIN)
		return
	var shows: bool = mouth in ["smile", "gap", "gold"] or open > 0.0
	var gap: float = (0.11 if mouth == "smile" else 0.17 if mouth in ["gap", "gold"] else 0.0) + open * 0.42
	var front: float = _skin_at(0, -2.2)
	var edge: float = _skin_at(1.1, -2.15) - 0.05
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(0, -1.98 + gap * 0.3, front - 0.05), Vector3(1.12 * side, -2.16 + curve, edge), 0.24, 0.10, lips, Finish.SKIN, Join.SOFT, 0.18)
		_m.limb(Vector3(0, -2.44 - gap, front - 0.05), Vector3(1.0 * side, -2.2 + curve - gap * 0.5, edge), 0.28, 0.10, lips.lightened(0.06), Finish.SKIN, Join.SOFT, 0.18)
	if shows:
		var hole: Vector3 = Vector3(0, -2.2 - gap * 0.35 + curve * 0.25, front + 0.25)
		_m.ball(hole, Vector3(0.92, 0.16 + gap * 0.62, 0.75), lips, Finish.SKIN, Join.CUT, 0.08)
		_m.paint_ball(hole + Vector3(0, 0, -0.45), Vector3(0.95, 0.17 + gap * 0.64, 0.55), Color(0.16, 0.03, 0.04), Finish.WET)
		_m.block(hole + Vector3(0, 0.05 + gap * 0.42, -0.52), Vector3(0.72, 0.17, 0.2), 0.08, Color(0.90, 0.86, 0.74), Finish.SHELL)
		for i: int in 5:
			_m.paint_block(hole + Vector3(-0.56 + i * 0.28, 0, -0.3), Vector3(0.02, 0.6, 0.5), Color(0.40, 0.32, 0.26), Finish.SHELL)
		if mouth in ["gap", "gold"]:
			var gold: bool = mouth == "gold"
			_m.paint_block(hole + Vector3(0.14, 0, -0.3), Vector3(0.13, 0.6, 0.5), Color(1.0, 0.72, 0.22) if gold else Color(0.10, 0.02, 0.03), Finish.METAL if gold else Finish.WET)
		_m.use_group(_head)
	else:
		for side: float in [-1.0, 1.0]:
			_line(Vector2(0, -2.2), Vector2(1.08 * side, -2.18 + curve), 0.045, lips.darkened(0.62))


## From ear to ear, and it does not go away. Somebody has helped with a stapler.
func _add_grin() -> void:
	for side: float in [-1.0, 1.0]:
		_m.paint_limb(Vector3(0, -2.35, 3.0), Vector3(1.5 * side, -1.95, 2.8), 0.72, Color(0.36, 0.03, 0.05), Finish.WET)
		_m.paint_limb(Vector3(1.5 * side, -1.95, 2.8), Vector3(2.8 * side, -0.5, 1.6), 0.46, Color(0.46, 0.05, 0.06), Finish.WET)
		for i: int in 5:
			_m.paint_block(Vector3((0.22 + i * 0.44) * side, -2.02 + i * i * 0.055, 3.1 - i * 0.18), Vector3(0.18, 0.26, 1.0), Color(0.93, 0.90, 0.80), Finish.SHELL)
			if i < 4:
				_m.paint_block(Vector3((0.22 + i * 0.44) * side, -2.72 + i * i * 0.075, 3.1 - i * 0.18), Vector3(0.17, 0.2, 1.0), Color(0.88, 0.84, 0.70), Finish.SHELL)
		for i: int in 2:
			_m.limb(Vector3((2.1 + i * 0.5) * side, -1.0 + i * 0.5, 2.75 - i * 0.55), Vector3((2.5 + i * 0.4) * side, -1.7 + i * 0.6, 2.3 - i * 0.5), 0.12, 0.12, FigureModel.STEEL, Finish.METAL)
		_m.use_group(_head)


# --- What life has left behind ------------------------------------------------

func _add_mark(mark: String) -> void:
	match mark:
		"scar":
			_add_scar()
		"tattoo":
			var ink: Color = _skin.lerp(Color(0.06, 0.14, 0.26), 0.82)
			# A bolt below the eye and a row of dots that count something.
			_line(Vector2(2.25, -0.25), Vector2(1.75, -1.0), 0.10, ink)
			_line(Vector2(1.75, -1.0), Vector2(2.2, -1.0), 0.09, ink)
			_line(Vector2(2.2, -1.0), Vector2(1.65, -1.95), 0.10, ink)
			for i: int in 3:
				_m.paint_ball(Vector3(-1.45 - i * 0.42, -0.72 + i * 0.12, 2.6), Vector3(0.13, 0.13, 2.0), ink, Finish.SKIN)
		"burn":
			var sore: Color = _skin.lerp(Color(0.66, 0.24, 0.20), 0.55)
			for spot: Vector4 in [Vector4(2.5, 1.2, 1.1, 1.3), Vector4(2.1, -0.9, 1.0, 1.0), Vector4(2.6, -2.2, 1.0, 1.1), Vector4(1.5, -1.7, 0.6, 0.5)]:
				_m.paint_ball(Vector3(spot.x, spot.y, 1.8), Vector3(spot.z, spot.w, 2.2), sore, Finish.WET)
			for spot: Vector3 in [Vector3(2.4, 1.5, 0.4), Vector3(2.7, -1.6, 0.42), Vector3(1.9, -1.1, 0.34)]:
				_m.paint_ball(Vector3(spot.x, spot.y, 1.8), Vector3(spot.z, spot.z * 1.3, 2.2), sore.darkened(0.35), Finish.WET)
			for spot: Vector2 in [Vector2(1.95, -0.5), Vector2(1.55, -1.0), Vector2(1.7, -1.8)]:
				_m.limb(Vector3(spot.x, spot.y, _skin_at(spot.x, spot.y) - 0.05), Vector3(spot.x + 0.2, spot.y - 0.6, _skin_at(spot.x + 0.2, spot.y - 0.6) - 0.05), 0.16, 0.10, sore.lightened(0.16), Finish.WET, Join.SOFT, 0.2)
		"soot":
			for spot: Vector4 in [Vector4(1.75, -0.85, 0.75, 0.42), Vector4(2.35, -0.35, 0.45, 0.35), Vector4(1.3, -1.25, 0.35, 0.2), Vector4(-1.3, 2.25, 0.75, 0.28), Vector4(-0.55, 2.45, 0.35, 0.2), Vector4(-0.6, -3.1, 0.55, 0.3), Vector4(0.1, -0.4, 0.4, 0.22)]:
				for i: int in 3: # Thin at the rim.
					_m.paint_ball(Vector3(spot.x, spot.y, 3.0), Vector3(spot.z * (1.15 - i * 0.22), spot.w * (1.25 - i * 0.28), 2.2), _skin.darkened(0.22 + i * 0.17), Finish.CLOTH)
		"plaster":
			var lying: Basis = _lying(1.75, -0.95, 0.5)
			var at: Vector3 = Vector3(1.75, -0.95, _skin_at(1.75, -0.95))
			_m.block(at, Vector3(1.0, 0.34, 0.12), 0.1, Color(0.90, 0.74, 0.54), Finish.CLOTH, Join.NEW, 0.0, lying)
			_m.block(at + lying * Vector3(0, 0, 0.06), Vector3(0.36, 0.30, 0.13), 0.08, Color(0.95, 0.88, 0.74), Finish.CLOTH, Join.NEW, 0.0, lying)
			_m.use_group(_head)
		"freckles":
			for i: int in 16:
				var side: float = i % 2 * 2.0 - 1.0
				var spot: Vector2 = Vector2((0.55 + Painter.noise(Vector2i(i, 21)) * 1.75) * side, -0.15 - Painter.noise(Vector2i(i, 22)) * 1.0)
				_m.paint_ball(Vector3(spot.x, spot.y, 3.0), Vector3.ONE * (0.09 + 0.05 * (i % 3)) + Vector3(0, 0, 2), _skin.lerp(Color(0.42, 0.20, 0.10), 0.55), Finish.SKIN)
		"stitches":
			_add_seam([Vector2(0.35, 2.75), Vector2(1.3, 2.45), Vector2(2.35, 1.95)], 6)


## Across brow and cheek. The eye was lucky.
func _add_scar() -> void:
	var tissue: Color = _skin.lerp(Color(0.94, 0.62, 0.56), 0.62)
	var points: Array[Vector2] = [Vector2(1.25, 2.95), Vector2(1.6, 1.75), Vector2(2.0, -0.40), Vector2(1.98, -1.35), Vector2(1.55, -2.45)]
	for i: int in points.size() - 1:
		if i != 1: # The lid keeps its place.
			_line(points[i], points[i + 1], 0.21, _skin.lerp(RAW, 0.42))
			_ridge(points[i], points[i + 1], 0.12, tissue)
	_line(points[1], points[1] + Vector2(0.12, -0.55), 0.16, tissue)
	for i: int in 4:
		var at: Vector2 = points[2].lerp(points[3], i / 1.5) if i < 2 else points[3].lerp(points[4], (i - 2) / 1.6 + 0.25)
		_line(at + Vector2(-0.38, 0.05 + 0.09 * (i % 2)), at + Vector2(0.30 + 0.08 * (i % 2), -0.10), 0.06, _skin.lerp(RAW, 0.45))


func _add_seam(points: Array[Vector2], count: int) -> void:
	for i: int in points.size() - 1:
		_line(points[i], points[i + 1], 0.20, _skin.lerp(RAW, 0.75))
		_ridge(points[i], points[i + 1], 0.10, _skin.lerp(RAW, 0.35))
	for i: int in count:
		var share: float = (i + 0.5) / count * (points.size() - 1)
		var at: Vector2 = points[int(share)].lerp(points[int(share) + 1], fmod(share, 1.0))
		var z: float = _skin_at(at.x, at.y) + 0.08
		_m.limb(Vector3(at.x - 0.06, at.y + 0.42, _skin_at(at.x - 0.06, at.y + 0.42)), Vector3(at.x, at.y, z), 0.06, 0.06, FigureModel.BLACK, Finish.CLOTH)
		_m.limb(Vector3(at.x, at.y, z), Vector3(at.x + 0.06, at.y - 0.42, _skin_at(at.x + 0.06, at.y - 0.42)), 0.06, 0.06, FigureModel.BLACK, Finish.CLOTH, Join.SOFT)
		_m.use_group(_head)


## Raised skin between two points.
func _ridge(from: Vector2, to: Vector2, thick: float, color: Color) -> void:
	_m.limb(Vector3(from.x, from.y, _skin_at(from.x, from.y)), Vector3(to.x, to.y, _skin_at(to.x, to.y)), thick, thick, color, Finish.SKIN, Join.SOFT, 0.08)


## Leather over the eye and a band around the whole head, tilted so that it stays up.
func _add_patch() -> void:
	var leather: Color = Color(0.13, 0.11, 0.10)
	var at: Vector3 = Vector3(EYE.x, 0.5, 0)
	at.z = _skin_at(at.x, at.y)
	var lying: Basis = _lying(at.x, at.y)
	_m.ball(at, Vector3(1.32, 1.22, 0.55), leather, Finish.LEATHER, Join.NEW, 0.0, lying)
	_m.paint_ball(at, Vector3(1.10, 1.0, 2.0), leather.lightened(0.10), Finish.LEATHER)
	var tilt: Basis = Basis(Vector3.BACK, -0.46)
	var middle: Vector3 = Vector3(0, 1.22, -0.55)
	_m.ball(middle, Vector3(3.74, 3.9, 4.02), leather, Finish.LEATHER)
	for side: float in [-1.0, 1.0]:
		_m.block(middle + tilt * Vector3(0, 5.27 * side, 0), Vector3(9, 5, 9), 0.05, leather, Finish.LEATHER, Join.CUT, 0.05, tilt)
	_m.mark(Vector3(1.4, 0.6, 3.5), Vector3(0.3, 0, 1), Vector2(2, 2), FigureModel.BLACK)
