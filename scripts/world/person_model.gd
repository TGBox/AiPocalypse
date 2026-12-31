class_name PersonModel
extends RefCounted

## Builds people as solid models. Appearance lists what the look data may say.
## Right and left are seen from the front: +x is on the right of the picture.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const FIREARMS: Array[String] = ["pistol", "rifle", "shotgun", "nailgun", "blower"]
const POLES: Array[String] = ["broom", "sword", "prod"]
## Heads are a bit too large, otherwise nobody could be told apart on the map.
const HEAD_SIZE: float = 1.2
const HEAD: Vector3 = Vector3(0, 43.4, 0.6)
const UPRIGHT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))

var _m: FigureModel = FigureModel.new()
var _look: Dictionary = {}
var _armor: String = ""
var _icon: String = "fist"
var _pose: Dictionary = {}
var _wide: float = 1.0
var _wear: String = ""
var _robe: bool = false
var _coat: Color = Color.WHITE
var _coat_finish: Finish = Finish.CLOTH
var _second: Color = Color.WHITE
var _skin: Color = Color.WHITE
var _hair: Color = Color.WHITE
var _torso: int = 0
var _arms: Array[int] = []
var _step: float = 0.0
## Seen from far away, so only what is large enough gets built.
var _plain: bool = false

## Places on chests and backs, see _front.
static var _measured: Dictionary = {}


## "pose" may hold "walk" as an angle, "strike" 1 or 2 for the two pictures of an attack,
## "ready" for a raised gun, "fall" from 0 to 1 and "breath" from 0 to 1.
static func build(look: Dictionary, icon: String = "fist", pose: Dictionary = {}, is_hero: bool = false) -> FigureModel:
	var made: PersonModel = PersonModel.new()
	made._look = look
	made._icon = icon
	made._pose = pose
	made._build(is_hero)
	return made._m


## Only the head, with what the rest of the body left hanging on it.
static func build_severed(look: Dictionary, pose: Dictionary = {}) -> FigureModel:
	var made: PersonModel = _head_maker(look, pose)
	made._add_head()
	made._add_stump()
	return made._m


## Only the head, for people whose rest is under a blanket.
static func build_head(look: Dictionary, pose: Dictionary = {}) -> FigureModel:
	var made: PersonModel = _head_maker(look, pose)
	made._add_head()
	return made._m


## One more head on a model that already has something else. "at" is where it sits and how it is turned.
static func put_head(model: FigureModel, look: Dictionary, at: Transform3D, pose: Dictionary = {}) -> void:
	var made: PersonModel = _head_maker(look, pose)
	var old: Transform3D = model.frame
	made._m = model
	made._plain = true # Bodies with three heads have a lot to show already.
	model.frame = old * at.scaled_local(Vector3.ONE * HEAD_SIZE)
	made._add_head()
	model.frame = old


## Hair, beard, glasses and hat on somebody else's skull. The frame of the model has to sit in the head.
static func dress_head(model: FigureModel, look: Dictionary) -> void:
	var made: PersonModel = _head_maker(look, {})
	made._m = model
	if look.has("hair"):
		made._add_hair(model.group())
	if look.has("beard"):
		made._add_beard(model.group())
	made._add_glasses()
	if Appearance.wears_hat(look):
		made._add_hat()


static func _head_maker(look: Dictionary, pose: Dictionary) -> PersonModel:
	var made: PersonModel = PersonModel.new()
	made._look = look
	made._pose = pose
	made._skin = color_of(look, "skin", "#d8a982")
	made._hair = color_of(look, "hair", "#4a3826")
	made._second = color_of(look, "scarf", "#a0402c")
	made._m.frame = Transform3D(Basis.IDENTITY, HEAD).scaled_local(Vector3.ONE * HEAD_SIZE)
	return made


static func color_of(look: Dictionary, key: String, fallback: String) -> Color:
	var text: String = str(look.get(key, ""))
	return Color(text if text != "" else fallback)


func _build(is_hero: bool) -> void:
	var fall: float = float(_pose.get("fall", 0.0))
	_plain = _pose.get("coarse", false)
	_armor = str(_look.get("armor", ""))
	_wear = str(_look.get("wear", ""))
	_robe = _look.get("robe", false) or _armor == "robe"
	_wide = float(_look.get("build", 1.0))
	_skin = color_of(_look, "skin", "#d8a982")
	_hair = color_of(_look, "hair", "#4a3826")
	_second = color_of(_look, "scarf", "#a0402c")
	_coat = _coat_color()
	_coat_finish = Finish.LEATHER if _wear == "leather" and _armor == "" else Finish.CLOTH
	if _pose.get("dead", false):
		_skin = _skin.lerp(Color(0.62, 0.66, 0.58), 0.35)
	_m.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(_look.get("size", 1.0))), Vector3.ZERO)
	if fall > 0.0:
		_m.frame = Transform3D(Basis(Vector3.RIGHT, -PI * 0.49 * fall) * _m.frame.basis, Vector3(0, 3.2 * fall, 18.0 * fall))
	if _pose.has("walk"):
		_step = sin(float(_pose["walk"]))
	_add_legs()
	var bob: float = absf(cos(float(_pose["walk"]))) * 0.8 if _pose.has("walk") else float(_pose.get("breath", 0.0)) * 0.5
	_m.frame = _m.frame.translated_local(Vector3(0, bob, 0))
	_add_torso()
	if _robe:
		_add_robe()
	else:
		_add_clothes()
		_add_armor()
	_add_arms()
	if is_hero:
		_add_pack()
	if not _robe:
		_add_extra()
	_m.frame = _m.frame.translated_local(HEAD).scaled_local(Vector3.ONE * HEAD_SIZE)
	if _pose.get("headless", false):
		_add_neck()
		return
	_add_head()
	if _look.get("rider", false):
		_add_rider()


## What is left when the head has found a job of its own.
func _add_neck() -> void:
	_m.disc(Vector3(0, -4.2, -0.4), 2.1, 0.8, 0.4, _skin, Finish.SKIN)
	_m.disc(Vector3(0, -3.6, -0.4), 1.7, 0.4, 0.2, Color(0.56, 0.08, 0.08), Finish.WET)
	_m.disc(Vector3(0, -3.3, -0.7), 0.7, 0.5, 0.2, Color(0.90, 0.86, 0.74), Finish.SHELL)


## Something has moved in and does the steering from up here.
func _add_rider() -> void:
	MonsterModel.sit_on(_m, Vector3(0.3, 3.4, -0.4), 1.0 + float(_pose.get("breath", 0.0)) * 0.10)


func _coat_color() -> Color:
	match _armor:
		"coat":
			return Color(0.42, 0.47, 0.36)
		"harness":
			return Color(0.66, 0.68, 0.70)
		"guard":
			return Color(0.34, 0.41, 0.48)
		"robe":
			return Color(0.46, 0.35, 0.27)
	if _wear == "labcoat":
		return Color(0.88, 0.89, 0.86)
	return color_of(_look, "coat", "#6b6455")


# --- Body ---------------------------------------------------------------------

func _add_legs() -> void:
	var trousers: Color = color_of(_look, "trousers", "#4a443a")
	var patient: bool = _wear == "patient"
	var bare: bool = (_wear == "skirt" or patient) and not _robe
	var fall: float = float(_pose.get("fall", 0.0))
	for side: float in [-1.0, 1.0]:
		var way: float = _step * side
		var lift: float = maxf(0.0, -cos(float(_pose["walk"])) * side) * 2.4 if _pose.has("walk") else 0.0
		var hip: Vector3 = Vector3(2.5 * side * _wide, 21.5, 0)
		var ankle: Vector3 = Vector3((2.9 + fall * (1.0 + side)) * side, 3.2 + lift, way * 6.5 - 0.4)
		var knee: Vector3 = (hip + ankle) / 2.0 + Vector3(0.2 * side, 0.6, 1.4 + lift * 0.9 + fall * (2.0 - side * 2.0))
		if _pose.get("strike", 0) == 2:
			ankle.z += 4.0 * side
			knee.z += 2.5 * side
		if _pose.get("sit", false):
			knee = Vector3(3.6 * side, 21.0, 10.5)
			ankle = Vector3(3.6 * side, 7.0, 10.0)
		var cloth: Color = _skin if patient else Color(0.26, 0.22, 0.22) if bare else trousers
		var cover: Finish = Finish.SKIN if patient else Finish.CLOTH
		if patient:
			hip.x = 2.0 * side
			knee = Vector3(2.1 * side, knee.y, knee.z * 0.6)
			ankle.x = 2.4 * side
		var thick: float = 1.9 if patient else 2.4 if bare else 3.1 * lerpf(1.0, _wide, 0.6)
		_m.limb(hip, knee, thick, 1.9 if patient else 2.35, cloth, cover)
		_m.limb(knee, ankle, 1.9 if patient else 2.2 if bare else 2.35, 1.5 if bare else 1.75, cloth, cover, Join.SOFT, 0.8)
		if patient: # Barefoot, and nobody minds.
			_m.limb(ankle, ankle + Vector3(0.2 * side, -1.9, 2.2), 1.35, 1.3, _skin, Finish.SKIN, Join.SOFT, 0.6)
			for i: int in 4:
				_m.ball(ankle + Vector3((-0.9 + i * 0.6) * side, -2.4, 4.0 - i * 0.25), Vector3(0.42, 0.45, 0.7), _skin, Finish.SKIN, Join.SOFT, 0.2)
			continue
		if not bare:
			_add_trouser_details(hip, knee, ankle, side, trousers)
		_add_boot(ankle, side, bare)


## Seams, a patched knee and trousers that bunch up above the boots.
func _add_trouser_details(hip: Vector3, knee: Vector3, ankle: Vector3, side: float, cloth: Color) -> void:
	var shin: Vector3 = (ankle - knee).normalized()
	_m.ball(knee + Vector3(0, 0.3, 0.75), Vector3(1.75, 1.9, 1.75), cloth, Finish.CLOTH, Join.SOFT, 0.9)
	if _plain:
		_m.limb(ankle + Vector3(0, 3.6, 0), ankle + Vector3(0, 2.4, 0), 2.2, 2.2, cloth, Finish.CLOTH, Join.SOFT, 0.5)
		return
	_m.ball(knee + shin * 4.0 + Vector3(0, 0, -0.5), Vector3(1.9, 2.8, 2.0), cloth, Finish.CLOTH, Join.SOFT, 0.9)
	if side > 0.0: # Somebody was on their knees a lot, or fell a lot.
		_m.paint_block(knee + Vector3(0, 0.2, 2.6), Vector3(1.25, 1.45, 1.6), cloth.lerp(_coat, 0.30).lightened(0.10))
	_m.paint_limb(hip + Vector3(3.0 * side * _wide, 0, 0), knee + Vector3(2.3 * side, 0, 0), 0.28, cloth.darkened(0.45))
	_m.paint_limb(hip + Vector3(1.0 * side, -1.4, 3.6), hip + Vector3(3.2 * side, -4.4, 2.2), 0.24, cloth.darkened(0.5))
	for i: int in 2:
		_m.ring(ankle + Vector3(0, 3.0 + i * 1.15, 0) - shin * 0.2, 1.62 - i * 0.05, 0.72 - i * 0.12, cloth.darkened(0.06 * i), Finish.CLOTH)


func _add_boot(ankle: Vector3, side: float, low: bool) -> void:
	var leather: Color = FigureModel.LEATHER
	_m.limb(ankle + Vector3(0, -1.0 if low else 2.2, -0.1), ankle + Vector3(0, -1.6, -0.1), 1.55 if low else 1.95, 1.6, leather, Finish.LEATHER)
	_m.ball(ankle + Vector3(0.15 * side, -1.75, 1.6), Vector3(1.55, 1.35, 2.6), leather, Finish.LEATHER, Join.SOFT, 0.8)
	_m.ball(ankle + Vector3(0.25 * side, -2.0, 3.5), Vector3(1.5, 1.05, 1.5), leather.darkened(0.18), Finish.LEATHER, Join.SOFT, 0.35)
	if _plain:
		_m.paint_block(ankle + Vector3(0, -3.0, 1.7), Vector3(3, 0.5, 5), FigureModel.BLACK, Finish.LEATHER)
		return
	_m.block(ankle + Vector3(0.2 * side, -2.85, 1.6), Vector3(1.62, 0.34, 3.5), 0.3, FigureModel.BLACK, Finish.SHELL)
	_m.block(ankle + Vector3(0.05, -2.55, -1.0), Vector3(1.4, 0.55, 1.0), 0.3, FigureModel.BLACK, Finish.SHELL, Join.SOFT, 0.1)
	for i: int in 3:
		var at: Vector3 = ankle + Vector3(0.1 * side, -0.15 - i * 0.42, 1.65 + i * 0.62)
		_m.limb(at + Vector3(-0.75, 0, -0.15), at + Vector3(0.75, 0.12, -0.15), 0.17, 0.17, FigureModel.LINEN.darkened(0.25), Finish.CLOTH)


## Where the cloth of the chest or the back is. The same body is measured only once.
func _front(x: float, y: float, way: float = 1.0) -> float:
	var key: Vector4 = Vector4(x, y, way, _wide + (10.0 if _wear == "skirt" else 0.0))
	if not _measured.has(key):
		if _measured.size() > 4000:
			_measured.clear()
		_measured[key] = _m.surface(_torso, x, y, way)
	return _measured[key]


## A strip that follows the chest or the back, like a strap.
func _strap(points: Array[Vector2], thick: float, color: Color, finish: Finish, way: float = 1.0) -> void:
	for i: int in points.size() - 1:
		var from: Vector3 = Vector3(points[i].x, points[i].y, _front(points[i].x, points[i].y, way))
		var to: Vector3 = Vector3(points[i + 1].x, points[i + 1].y, _front(points[i + 1].x, points[i + 1].y, way))
		_m.limb(from, to, thick, thick, color, finish, Join.NEW if i == 0 else Join.SOFT, 0.05)


## Two leaves of cloth around the neck, open at the front.
func _add_collar(color: Color, long: float = 1.0) -> void:
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(0, 37.7, -2.3), Vector3(1.95 * side, 37.4, -0.5), 0.62, 0.66, color, _coat_finish)
		_m.limb(Vector3(1.95 * side, 37.4, -0.5), Vector3(0.95 * side, 36.6, 2.1), 0.66, 0.5, color, _coat_finish, Join.SOFT, 0.15)
		if long <= 0.5: # A round one, for Sundays.
			var out: float = 1.75 * side
			_m.ball(Vector3(out, 35.6, _front(out, 35.6) + 0.1), Vector3(1.55, 0.85, 0.34), color, _coat_finish, Join.SOFT, 0.35, Basis.from_euler(Vector3(-0.45, 0.45 * side, -0.38 * side)))
			continue
		var x: float = 1.3 * side
		var y: float = 35.8 - 0.4 * long
		_m.ball(Vector3(x, y, _front(x, y) + 0.12), Vector3(1.0, 1.0 + 0.45 * long, 0.36), color, _coat_finish, Join.SOFT, 0.35, Basis.from_euler(Vector3(-0.30, 0.30 * side, 0.30 * side)))


func _add_buttons(x: float, top: float, step: float, many: int, color: Color, finish: Finish = Finish.SHELL) -> void:
	if _look.get("apron", false): # Everything that sticks out is under it.
		return
	for i: int in many:
		var y: float = top - step * i
		_m.disc(Vector3(x, y, _front(x, y) + 0.14), 0.40, 0.17, 0.12, color, finish, Join.NEW, UPRIGHT)


func _add_pocket(x: float, y: float, size: Vector2, color: Color, flap: bool = true) -> void:
	if _look.get("apron", false):
		return
	var middle: float = _front(x, y)
	var turn: Basis = Basis(Vector3.UP, atan2(middle - _front(x + 0.6 * signf(x), y), 0.6) * signf(x))
	_m.block(Vector3(x, y, middle - 0.05), Vector3(size.x, size.y, 0.32), 0.25, color, _coat_finish, Join.NEW, 0.0, turn)
	if flap:
		_m.block(Vector3(x, y + size.y * 0.72, middle + 0.12), Vector3(size.x * 1.08, size.y * 0.36, 0.34), 0.22, color.lightened(0.07), _coat_finish, Join.NEW, 0.0, turn)
		_m.ball(Vector3(x, y + size.y * 0.5, middle + 0.5), Vector3.ONE * 0.24, FigureModel.BRASS, Finish.METAL)


func _add_torso() -> void:
	var deep: float = lerpf(1.0, _wide, 0.7)
	_m.ball(Vector3(0, 22.3, 0), Vector3(4.4 * _wide, 3.6, 3.3 * deep), _coat, _coat_finish)
	_torso = _m.group()
	_m.ball(Vector3(0, 30.4, -0.1), Vector3(4.75 * _wide, 6.4, 3.35 * deep), _coat, _coat_finish, Join.SOFT, 3.0)
	_m.limb(Vector3(-4.5 * _wide, 33.9, -0.2), Vector3(4.5 * _wide, 33.9, -0.2), 2.0, 2.0, _coat, _coat_finish, Join.SOFT, 2.0)
	for side: float in [-1.0, 1.0]: # From the neck down to the shoulder, so that nobody looks like a wardrobe.
		_m.limb(Vector3(1.0 * side, 37.1, -0.8), Vector3(4.9 * side * _wide, 34.9, -0.4), 1.15, 1.35, _coat, _coat_finish, Join.SOFT, 1.1)
	if _wide > 1.17:
		_m.ball(Vector3(0, 25.8, 1.4), Vector3(4.4 * _wide, 5.2, 3.7 * _wide), _coat, _coat_finish, Join.SOFT, 2.5)
	elif _wear == "skirt":
		for side: float in [-1.0, 1.0]:
			_m.ball(Vector3(1.9 * side, 31.0, 1.9), Vector3(2.0, 1.9, 1.7), _coat, _coat_finish, Join.SOFT, 1.3)
	else:
		for side: float in [-1.0, 1.0]:
			_m.ball(Vector3(2.0 * side * _wide, 32.2, 1.7 * deep), Vector3(2.2, 1.7, 1.5), _coat, _coat_finish, Join.SOFT, 1.4)
	if _robe:
		return
	var trousers: Color = color_of(_look, "trousers", "#4a443a")
	if not _wear in ["skirt", "coat", "labcoat", "patient"]:
		_m.paint_block(Vector3(0, 18.6, 0), Vector3(9, 3.4, 9), trousers)
		_m.paint_block(Vector3(0, 19.6, 5), Vector3(0.14, 2.6, 4), trousers.darkened(0.5))
		# Cloth that hangs over the belt a little.
		_m.ring(Vector3(0, 24.0, 0), 4.35 * _wide, 0.62, _coat, _coat_finish, Join.NEW, Basis.IDENTITY, 4.35 * _wide / (3.15 * deep * (_wide if _wide > 1.17 else 1.0)))
	if _wear == "patient":
		return
	_m.use_group(_torso)
	_m.paint_block(Vector3(0, 22.6, 0), Vector3(9, 0.8, 9), FigureModel.LEATHER, Finish.LEATHER)
	_add_belt(deep)


func _add_belt(deep: float) -> void:
	var z: float = _front(0, 22.6)
	_m.ring(Vector3(0, 22.6, 0), 4.35 * _wide, 0.62, FigureModel.LEATHER.darkened(0.15), Finish.LEATHER, Join.NEW, Basis.IDENTITY, 4.35 * _wide / (3.2 * deep))
	_m.block(Vector3(0, 22.6, z + 0.3), Vector3(1.15, 0.95, 0.35), 0.25, FigureModel.BRASS, Finish.METAL)
	_m.paint_block(Vector3(0, 22.6, z + 0.5), Vector3(0.65, 0.48, 1.0), FigureModel.LEATHER.darkened(0.45), Finish.LEATHER)
	if _plain or str(_look.get("extra", "")) == "duck":
		return
	# Nobody leaves the house without a pouch.
	var x: float = -3.1 * _wide
	_m.block(Vector3(x, 21.6, _front(x, 22.0) + 0.3), Vector3(1.15, 1.25, 0.8), 0.4, FigureModel.LEATHER.lightened(0.05), Finish.LEATHER, Join.NEW, 0.0, Basis(Vector3.UP, -0.5))
	_m.paint_block(Vector3(x, 22.3, _front(x, 22.0) + 1.0), Vector3(2.0, 0.55, 1.6), FigureModel.LEATHER.darkened(0.25), Finish.LEATHER)


## A pointed opening below the neck that shows what is worn underneath.
func _add_opening(color: Color, depth: float) -> void:
	_m.limb(Vector3(0, 36.8, 4), Vector3(0, 36.8 - depth, 4), 2.3, 0.2, color, Finish.CLOTH, Join.PAINT)


func _add_clothes() -> void:
	var dark: Color = _coat.darkened(0.35)
	var front: float = 3.6 * lerpf(1.0, _wide, 0.8)
	var sway: float = _step * 0.8
	match _wear:
		"suspenders":
			_add_placket(dark)
			_add_collar(_coat.lightened(0.10), 0.8)
			for side: float in [-1.0, 1.0]:
				var x: float = 2.6 * side * _wide
				_strap([Vector2(x, 36.0), Vector2(x, 32.6), Vector2(x, 28.6), Vector2(x * 0.95, 23.4)], 0.46, FigureModel.LEATHER.darkened(0.25), Finish.LEATHER)
				_m.block(Vector3(x, 26.4, _front(x, 26.4) + 0.4), Vector3(0.66, 0.6, 0.2), 0.12, FigureModel.BRASS, Finish.METAL)
				_strap([Vector2(x, 36.0), Vector2(0.0, 28.6), Vector2(0.0, 23.4)], 0.46, FigureModel.LEATHER.darkened(0.25), Finish.LEATHER, -1.0)
		"coat", "labcoat", "skirt":
			var short: bool = _wear == "skirt"
			_add_opening(FigureModel.LINEN if short else _second if _wear == "labcoat" else _second.darkened(0.2), 6.0)
			if not short:
				_m.paint_block(Vector3(0, 27, 5), Vector3(0.22, 5, 5), dark)
				_add_buttons(1.1, 29.4, 2.4, 3, FigureModel.BRASS, Finish.METAL)
				_add_buttons(-1.1, 29.4, 2.4, 3 if _wear == "coat" else 0, FigureModel.BRASS, Finish.METAL)
				for side: float in [-1.0, 1.0]: # Lapels, and a collar that can be turned up.
					_m.limb(Vector3(0, 37.8, -2.4), Vector3(2.1 * side, 37.4, 0.4), 0.8, 0.9, _coat.lightened(0.06), Finish.CLOTH)
					_m.limb(Vector3(2.1 * side, 37.4, 0.4), Vector3(1.9 * side, 34.4, _front(1.9 * side, 34.4) + 0.1), 0.9, 0.95, _coat.lightened(0.06), Finish.CLOTH, Join.SOFT, 0.2)
					_m.limb(Vector3(1.9 * side, 34.4, _front(1.9 * side, 34.4) + 0.1), Vector3(0.35 * side, 30.8, _front(0.4, 30.8)), 0.9, 0.35, _coat.lightened(0.06), Finish.CLOTH, Join.SOFT, 0.2)
				_add_pocket(3.1 * _wide, 31.4, Vector2(1.1, 0.35), _coat.darkened(0.12), false)
			else:
				_add_collar(FigureModel.LINEN, 0.5)
				_m.ring(Vector3(0, 23.4, 0), 4.3 * _wide, 0.5, _second, Finish.CLOTH, Join.NEW, Basis.IDENTITY, 1.36)
			_m.skirt(Vector3(sway * 0.3, 15.5 if short else 14.5, 0), 6.8 * lerpf(1.0, _wide, 0.6), 7.0 if short else 8.4, 5.3 * _wide, 1.22, _coat)
			if short:
				_m.paint_block(Vector3(0, 9.6, 0), Vector3(12, 0.5, 12), _second)
				_m.paint_block(Vector3(0, 11.2, 0), Vector3(12, 0.2, 12), _second.lightened(0.2))
			else:
				_m.paint_block(Vector3(0, 14, 5), Vector3(0.25, 9, 5), dark)
				_m.paint_block(Vector3(0, 6.9, 0), Vector3(12, 0.35, 12), dark)
				for side: float in [-1.0, 1.0]:
					_m.block(Vector3(3.3 * side * _wide, 17.6, 3.9 * lerpf(1.0, _wide, 0.7)), Vector3(1.5, 0.55, 0.45), 0.3, _coat.lightened(0.05), Finish.CLOTH, Join.NEW, 0.0, Basis.from_euler(Vector3(-0.12, 0.45 * side, 0.12 * side)))
			if _wear == "labcoat":
				_m.use_group(_torso)
				_m.paint_ball(Vector3(-2.6, 26.5, front), Vector3(1.4, 1.0, 2), FigureModel.BLOOD)
				_m.paint_ball(Vector3(-2.0, 24.6, front), Vector3(0.6, 1.2, 2), FigureModel.BLOOD)
		"tie":
			_add_suit(dark)
		"scarf":
			_add_placket(dark)
			_m.ring(Vector3(0, 36.6, 0.1), 2.7, 1.0, _second, Finish.CLOTH, Join.NEW, Basis(Vector3.BACK, 0.10))
			_m.ring(Vector3(0, 37.9, -0.2), 2.3, 0.85, _second.lightened(0.05), Finish.CLOTH, Join.NEW, Basis(Vector3.BACK, -0.14))
			_m.ball(Vector3(1.7, 36.0, 2.9), Vector3(1.05, 1.15, 0.95), _second, Finish.CLOTH)
			var tip: Vector3 = Vector3(2.4 + sway * 0.4, 28.6, front + 0.5)
			_m.limb(Vector3(1.8, 35.6, 3.2), tip, 0.75, 1.05, _second, Finish.CLOTH)
			_m.paint_block(tip + Vector3(0, 0.9, 0), Vector3(2, 0.35, 2), _second.lightened(0.35))
			for i: int in 4:
				_m.limb(tip + Vector3(-0.75 + i * 0.5, -0.6, 0.1), tip + Vector3(-0.85 + i * 0.57, -2.1, 0.2), 0.2, 0.12, _second.darkened(0.12), Finish.CLOTH)
		"uniform":
			_m.paint_block(Vector3(0, 30, 5), Vector3(0.22, 7, 5), dark)
			_add_buttons(0.75, 34.2, 2.4, 4, FigureModel.BRASS, Finish.METAL)
			for side: float in [-1.0, 1.0]:
				_add_pocket(2.9 * side * _wide, 31.4, Vector2(1.25, 1.2), _coat.darkened(0.10))
				_m.block(Vector3(5.0 * side * _wide, 36.5, -0.2), Vector3(1.9, 0.45, 1.5), 0.3, FigureModel.BRASS, Finish.CLOTH)
			_m.ring(Vector3(0, 37.0, 0), 2.3, 0.7, dark, Finish.CLOTH)
		"rags":
			_strap([Vector2(-3.6, 35.4), Vector2(-1.4, 32.0), Vector2(1.6, 27.8), Vector2(3.6, 24.0)], 0.6, FigureModel.LEATHER, Finish.LEATHER)
			for i: int in 3: # Mended by somebody who was in a hurry.
				var y: float = 32.4 - i * 1.1
				_m.limb(Vector3(1.7, y, _front(1.7, y) + 0.05), Vector3(3.9, y - 0.3, _front(3.9, y - 0.3) + 0.05), 0.14, 0.14, FigureModel.LINEN, Finish.CLOTH)
			_m.ring(Vector3(0, 36.9, 0), 2.4, 0.75, _coat.darkened(0.2), Finish.CLOTH, Join.NEW, Basis(Vector3.BACK, 0.12))
			_m.use_group(_torso)
			_m.paint_ball(Vector3(2.8, 31, 3), Vector3(1.5, 1.8, 3), _coat.darkened(0.45))
			_m.paint_ball(Vector3(-2.6, 26, 3), Vector3(1.6, 1.3, 3), _coat.lightened(0.18))
			_m.paint_ball(Vector3(1.0, 30, -4), Vector3(1.8, 2.2, 3), _coat.darkened(0.4))
			for i: int in 9: # What is left of the hem.
				var turn: Basis = Basis(Vector3.UP, i * TAU / 9.0 + 0.2)
				var spot: Vector3 = turn * Vector3(0, 0, 3.5) * Vector3(lerpf(1.0, _wide, 0.8) * 1.25, 1, 1)
				var long: float = 1.4 + (i * 5 % 4) * 0.55
				_m.block(spot + Vector3(0, 22.4 - long, 0), Vector3(1.25, long, 0.28), 0.25, _coat.darkened(0.10 + 0.06 * (i % 3)), Finish.CLOTH, Join.NEW, 0.0, turn * Basis.from_euler(Vector3(-0.12, 0, 0.16 * (i % 3 - 1))))
		"patient":
			_m.skirt(Vector3(sway * 0.3, 16.6, 0), 6.4 * lerpf(1.0, _wide, 0.6), 7.2, 4.5 * _wide, 1.14, _coat)
			for i: int in 6:
				_m.paint_ball(Vector3(-3.6 + i % 3 * 3.6, 20.0 - i / 3 * 5.4, 5), Vector3(0.45, 0.45, 3), Color(0.30, 0.48, 0.55))
			for spot: Vector3 in [Vector3(2.2, 14.6, 1.2), Vector3(3.2, 12.8, 1.5), Vector3(1.6, 11.4, 0.8), Vector3(2.8, 10.2, 0.6), Vector3(3.6, 16.2, 0.5)]:
				_m.paint_ball(Vector3(spot.x, spot.y, 5), Vector3(spot.z, spot.z * 1.3, 3), FigureModel.BLOOD)
			_m.paint_block(Vector3(0, 14, -6), Vector3(0.8, 9, 4), _skin, Finish.SKIN)
			_m.use_group(_torso)
			_m.paint_ball(Vector3(0, 37.4, 3), Vector3(2.6, 2.4, 3), _skin, Finish.SKIN)
			for i: int in 6:
				_m.paint_ball(Vector3(-3.4 + i % 3 * 3.4, 32.4 - i / 3 * 5.0, 4), Vector3(0.45, 0.45, 3), Color(0.30, 0.48, 0.55))
			for spot: Vector3 in [Vector3(-1.4, 33.4, 0.6), Vector3(-1.9, 32.0, 0.9), Vector3(-1.0, 30.6, 0.7), Vector3(-2.2, 29.4, 0.5)]:
				_m.paint_ball(Vector3(spot.x, spot.y, 4), Vector3(spot.z * 1.2, spot.z, 3), FigureModel.BLOOD)
			_m.paint_block(Vector3(0, 27, -5), Vector3(0.8, 9, 3), _skin, Finish.SKIN)
			for i: int in 2: # Tied at the back, by somebody else.
				_m.limb(Vector3(-1.4, 33.0 - i * 6.0, -3.5), Vector3(1.4, 33.0 - i * 6.0, -3.5), 0.3, 0.3, _coat.darkened(0.3))
			# The dose of happiness came in through here.
			_m.block(Vector3(7.0 * _wide, 27.4, 0.4), Vector3(0.6, 1.0, 0.9), 0.3, FigureModel.LINEN, Finish.CLOTH)
			_m.limb(Vector3(7.4 * _wide, 27.2, 0.9), Vector3(8.6 * _wide, 23.0, 2.0), 0.25, 0.25, Color(0.62, 0.86, 0.42), Finish.GLASS)
			_m.limb(Vector3(8.6 * _wide, 23.0, 2.0), Vector3(7.8 * _wide, 17.0 + sway, 2.6), 0.25, 0.25, Color(0.62, 0.86, 0.42), Finish.GLASS, Join.SOFT, 0.3)
			_m.ring(Vector3(-7.2 * _wide, 23.2, 1.4), 1.35, 0.35, Color(0.92, 0.90, 0.84), Finish.SHELL)
		"leather":
			_add_opening(_second, 6.0)
			_m.paint_block(Vector3(0, 27, 5), Vector3(0.25, 5, 5), FigureModel.STEEL, Finish.METAL)
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(0, 37.8, -2.3), Vector3(1.9 * side, 37.5, 0.6), 0.7, 0.75, _coat.darkened(0.15), Finish.LEATHER)
				_m.limb(Vector3(1.9 * side, 37.5, 0.6), Vector3(2.6 * side, 33.6, _front(2.6 * side, 33.6) + 0.2), 0.75, 0.95, _coat.darkened(0.15), Finish.LEATHER, Join.SOFT, 0.2)
				_m.limb(Vector3(2.6 * side, 33.6, _front(2.6 * side, 33.6) + 0.2), Vector3(0.6 * side, 30.4, _front(0.6, 30.4)), 0.95, 0.4, _coat.darkened(0.15), Finish.LEATHER, Join.SOFT, 0.2)
				for i: int in 2:
					_m.ball(Vector3((4.2 + i * 1.3) * side * _wide, 36.4 - i * 0.55, 0.7), Vector3.ONE * 0.42, FigureModel.STEEL, Finish.METAL)
				var from: Vector3 = Vector3(2.0 * side, 28.8, _front(2.0 * side, 28.8) + 0.05)
				_m.limb(from, Vector3(3.6 * side, 27.8, _front(3.6 * side, 27.8) + 0.05), 0.2, 0.2, FigureModel.STEEL, Finish.METAL)
		"hoodie":
			_add_hanging_hood()
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(1.2 * side, 35.2, front + 0.2), Vector3(1.3 * side, 31.6, front + 0.3), 0.3, 0.35, FigureModel.LINEN, Finish.CLOTH)
				_m.ball(Vector3(1.3 * side, 31.3, front + 0.35), Vector3.ONE * 0.42, FigureModel.BRASS, Finish.METAL)
			_m.block(Vector3(0, 26.3, _front(0, 26.3) - 0.1), Vector3(3.0, 1.7, 0.7), 0.5, _coat.darkened(0.06), Finish.CLOTH)
			for side: float in [-1.0, 1.0]:
				_m.paint_limb(Vector3(3.2 * side, 26.4, 4), Vector3(2.0 * side, 28.2, 4), 0.35, dark)
		"zipper":
			_add_hanging_hood()
			_m.use_group(_torso)
			_m.paint_ball(Vector3(0, 35.6, 4), Vector3(1.7, 2.6, 5), FigureModel.LINEN)
			_m.paint_block(Vector3(0, 27.0, 5), Vector3(0.28, 6.0, 4), FigureModel.STEEL, Finish.METAL)
			_m.block(Vector3(0, 32.6, _front(0, 32.6) + 0.2), Vector3(0.3, 0.6, 0.2), 0.1, FigureModel.STEEL.lightened(0.2), Finish.METAL)
			for side: float in [-1.0, 1.0]:
				_strap([Vector2(3.6 * side, 28.0), Vector2(2.4 * side, 25.0)], 0.3, _coat.darkened(0.2), Finish.CLOTH)
		"stripes":
			_m.use_group(_torso)
			for i: int in 4:
				_m.paint_block(Vector3(0, 24.8 + i * 3.4, 0), Vector3(12, 0.8, 9), _second)
			_m.ring(Vector3(0, 37.0, -0.2), 2.05, 0.8, _second, Finish.CLOTH)
		"poncho":
			_m.skirt(Vector3(0, 28.0, 0), 10.2 * lerpf(1.0, _wide, 0.7), 8.2, 2.6, 1.25, _coat)
			_m.paint_block(Vector3(0, 21.2, 0), Vector3(14, 0.8, 12), _second)
			_m.paint_block(Vector3(0, 25.6, 0), Vector3(14, 0.6, 12), _second.lightened(0.25))
			for i: int in 13:
				var way: Vector3 = Basis(Vector3.UP, (i - 6) * 0.24) * Vector3(0, 0, 1)
				var hem: Vector3 = Vector3(way.x * 9.6 * lerpf(1.0, _wide, 0.7), 20.0, way.z * 7.8 * lerpf(1.0, _wide, 0.7))
				_m.limb(hem, hem + Vector3(0, -1.9, 0), 0.32, 0.16, _second.darkened(0.1), Finish.CLOTH)
			_m.ring(Vector3(0, 36.8, 0), 2.3, 0.8, _second, Finish.CLOTH)
		_:
			_add_placket(dark)
			_add_collar(_coat.lightened(0.10))
			_add_pocket(2.7 * _wide, 31.6, Vector2(1.25, 1.3), _coat.darkened(0.06))
	if _look.get("apron", false):
		_add_apron(front)


## The strip with the buttons.
func _add_placket(dark: Color) -> void:
	_m.use_group(_torso)
	_m.paint_block(Vector3(0, 30, 5), Vector3(0.75, 7, 5), _coat.lightened(0.07), _coat_finish)
	_m.paint_block(Vector3(-0.78, 30, 5), Vector3(0.10, 7, 5), dark, _coat_finish)
	_add_buttons(0.0, 34.0, 2.6, 4, FigureModel.LINEN)


## Jacket over a white shirt, and a tie for the end of the world.
func _add_suit(dark: Color) -> void:
	var stripe: Color = Color(0.62, 0.16, 0.14)
	_add_opening(FigureModel.LINEN, 9.0)
	_m.paint_block(Vector3(0, 25.6, 5), Vector3(0.14, 3.0, 5), dark)
	_strap([Vector2(0, 35.2), Vector2(0, 31.8), Vector2(0, 28.6)], 0.52, stripe, Finish.CLOTH)
	for i: int in 4:
		_m.paint_block(Vector3(0, 34.2 - i * 1.6, 5), Vector3(2, 0.22, 4), Color(0.86, 0.72, 0.42), Finish.CLOTH, Basis(Vector3.BACK, 0.6))
	_m.ball(Vector3(0, 35.6, _front(0, 35.6) + 0.3), Vector3(0.75, 0.7, 0.6), stripe.darkened(0.1), Finish.CLOTH)
	var linen: Color = _coat
	_coat = FigureModel.LINEN
	_add_collar(FigureModel.LINEN, 0.6)
	_coat = linen
	for side: float in [-1.0, 1.0]:
		var wide: Vector3 = Vector3(2.7 * side, 33.6, _front(2.7 * side, 33.6) + 0.05)
		_m.limb(Vector3(2.0 * side, 36.9, _front(2.0 * side, 35.6) - 0.5), wide, 0.65, 0.9, _coat.lightened(0.08), Finish.CLOTH)
		_m.limb(wide, Vector3(0.4 * side, 28.4, _front(0.4, 28.4)), 0.9, 0.3, _coat.lightened(0.08), Finish.CLOTH, Join.SOFT, 0.2)
	_add_buttons(0.5, 27.4, 2.2, 2, FigureModel.BLACK)
	_add_pocket(3.3 * _wide, 31.2, Vector2(0.95, 0.3), _coat.darkened(0.15), false)
	_m.ball(Vector3(3.3 * _wide, 31.8, _front(3.3 * _wide, 31.8)), Vector3(0.7, 0.55, 0.4), FigureModel.LINEN)


## A hood nobody has put up lies on the shoulders.
func _add_hanging_hood() -> void:
	var cloth: Color = _coat.lightened(0.05)
	_m.ring(Vector3(0, 36.5, -0.5), 2.75, 1.05, cloth, Finish.CLOTH, Join.NEW, Basis(Vector3.RIGHT, 0.16))
	_m.ball(Vector3(0, 34.8, -4.0), Vector3(3.6, 3.2, 1.6), cloth, Finish.CLOTH)
	_m.ball(Vector3(0, 37.2, -3.6), Vector3(2.4, 1.4, 1.5), cloth.darkened(0.4), Finish.CLOTH, Join.CUT, 0.4)


func _add_apron(front: float) -> void:
	_m.use_group(_torso)
	_m.paint_block(Vector3(0, 28.4, 6), Vector3(3.9 * _wide, 5.2, 6), FigureModel.LINEN)
	_m.paint_block(Vector3(0, 23.0, 0), Vector3(12, 0.5, 9), FigureModel.BLACK)
	_m.paint_ball(Vector3(1.6, 28.6, front), Vector3(1.5, 1.8, 3), FigureModel.BLOOD)
	_m.paint_ball(Vector3(-1.8, 26.0, front), Vector3(1.0, 0.8, 3), FigureModel.BLOOD)
	_m.block(Vector3(0, 16.4, front + 0.9 + absf(_step) * 1.6), Vector3(4.9 * _wide, 6.2, 0.45), 0.4, FigureModel.LINEN, Finish.CLOTH, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.10 - absf(_step) * 0.2))
	for spot: Vector3 in [Vector3(-2.0, 18, 1.5), Vector3(1.8, 14.4, 2.1), Vector3(0.2, 20.4, 1.0), Vector3(-3.0, 13.2, 0.9)]:
		_m.paint_ball(Vector3(spot.x, spot.y, front + 1.0), Vector3(spot.z, spot.z * 0.8, 4), FigureModel.BLOOD)


func _add_robe() -> void:
	_m.skirt(Vector3(_step * 0.4, 13.2, 0), 7.6 * lerpf(1.0, _wide, 0.6), 12.4, 4.6 * _wide, 1.12, _coat)
	_m.use_group(_torso)
	_m.paint_block(Vector3(0, 23.6, 0), Vector3(12, 0.7, 9), Color(0.74, 0.66, 0.45))
	_m.limb(Vector3(2.0, 23.4, 4.0), Vector3(2.8 + _step * 0.6, 12.5, 6.4), 0.55, 0.65, Color(0.74, 0.66, 0.45), Finish.CLOTH)


func _add_armor() -> void:
	_m.use_group(_torso)
	match _armor:
		"vest":
			_m.paint_block(Vector3(0, 30.4, 0), Vector3(4.9 * _wide, 6.9, 9), Color(0.96, 0.50, 0.13))
			_m.paint_block(Vector3(0, 28.6, 0), Vector3(4.9 * _wide, 1.0, 9), Color(0.95, 0.94, 0.78), Finish.SHELL)
			_m.paint_block(Vector3(0, 30.4, 5), Vector3(0.25, 7, 5), Color(0.40, 0.20, 0.08))
		"harness", "guard", "coat":
			var plate: Color = _coat.lightened(0.12)
			var finish: Finish = Finish.CLOTH if _armor == "coat" else Finish.METAL
			_m.paint_block(Vector3(0, 27.0, 0), Vector3(12, 0.5, 9), _coat.darkened(0.45))
			_m.ball(Vector3(0, 31.2, 0.6), Vector3(4.9 * _wide, 4.6, 3.9 * lerpf(1.0, _wide, 0.8)), plate, finish)
			for side: float in [-1.0, 1.0]:
				_m.ball(Vector3(6.4 * side * _wide, 35.0, -0.2), Vector3(3.0, 2.4, 3.0), plate, finish)


# --- Arms and what they hold --------------------------------------------------

func _add_arms() -> void:
	var hands: Array[Vector3] = [Vector3(-7.3 * _wide, 21.6, 1.6 + _step * 4.6), Vector3(7.3 * _wide, 21.6, 1.6 - _step * 4.6)]
	var bend: Array[Vector3] = [Vector3(-0.6, 0, -1.6), Vector3(0.6, 0, -1.6)]
	var strike: int = int(_pose.get("strike", 0))
	var ready: bool = strike > 0 or _pose.get("ready", false)
	var fall: float = float(_pose.get("fall", 0.0))
	if fall > 0.0:
		hands = [Vector3(-7.3 - 5.0 * fall, 21.6 + 14.0 * fall, 1.6 - 3.0 * fall), Vector3(7.3 + 2.0 * fall, 21.6 + 3.0 * fall, 1.6 - 2.5 * fall)]
	elif _pose.get("sit", false):
		hands = [Vector3(-3.8, 24.4, 8.0), Vector3(3.8, 24.4, 8.0)]
	elif _icon in FIREARMS:
		hands[1] = Vector3(6.4, 25.0, 5.2)
		if _icon != "pistol":
			hands = [Vector3(-2.6, 29.4, 6.6), Vector3(3.8, 25.4, 4.6)]
		if ready:
			var kick: float = 1.6 if strike == 1 else 0.0
			hands = [Vector3(1.4, 32.6, 9.8 - kick), Vector3(2.8, 33.4 + kick * 0.6, 10.4 - kick)]
			if _icon != "pistol":
				hands = [Vector3(1.4, 32.4, 11.6 - kick), Vector3(3.8, 32.0 + kick * 0.4, 5.0 - kick)]
		bend = [Vector3(-3.0, -2.4, 0.6), Vector3(2.6, -1.8, -1.4)]
	elif strike == 1:
		hands[1] = Vector3(6.6, 41.0, -1.0) if _icon != "fist" else Vector3(7.0, 30.0, -4.0)
		bend[1] = Vector3(3.0, 0, -1.5)
	elif strike == 2:
		hands[1] = Vector3(2.4, 27.5, 10.6) if _icon != "fist" else Vector3(1.6, 34.5, 11.4)
		bend = [Vector3(-2.0, 0, -2.5), Vector3(1.0, -0.5, 0)]
		hands[0] = Vector3(-7.0, 25.0, -3.4)
	elif _icon in POLES:
		hands[1] = Vector3(8.0, 25.0, 4.2 - _step * 1.5)
		bend[1] = Vector3(1.6, -1.0, -1.6)
	var reach: Array = _pose.get("reach", [])
	for i: int in reach.size(): # A picture says where the hands are, null leaves one alone.
		if reach[i] != null:
			hands[i] = reach[i]
			bend[i] = Vector3(i * 3.0 - 1.5, -2.2, -0.6)
	var gloves: String = str(_look.get("gloves", ""))
	var palm: Color = _skin if gloves == "" else Color(gloves)
	var grip: int = Finish.SKIN if gloves == "" else Finish.LEATHER
	var rolled: bool = _wear in ["suspenders", "rags", "patient"] or _look.get("apron", false)
	var bare: float = 0.45 if rolled and _armor == "" and not _robe else 0.92
	for i: int in 2:
		var side: float = i * 2.0 - 1.0
		var shoulder: Vector3 = Vector3(5.7 * _wide * side, 33.8, -0.2)
		var elbow: Vector3 = (shoulder + hands[i]) / 2.0 + bend[i]
		var cuff: Vector3 = elbow.lerp(hands[i], bare)
		var loose: float = 0.7 if _robe else 0.0
		_m.limb(shoulder, elbow, 2.15 * lerpf(1.0, _wide, 0.6), 1.7 + loose * 0.5, _coat, _coat_finish)
		_arms.append(_m.group())
		_m.ball(elbow, Vector3.ONE * (1.85 + loose * 0.5), _coat, _coat_finish, Join.SOFT, 0.6)
		_m.limb(elbow, cuff, 1.7 + loose * 0.5, 1.5 + loose * 1.4, _coat, _coat_finish, Join.SOFT, 0.7)
		if _wear == "stripes" and _armor == "":
			for band: int in 3:
				_m.paint_ball(shoulder.lerp(elbow, 0.35 + band * 0.5) if band < 2 else elbow.lerp(cuff, 0.55), Vector3(3.2, 0.8, 3.2), _second)
		elif _wear == "leather" and _armor == "":
			_m.paint_ball(elbow + Vector3(0.6 * side, 0, -1.2), Vector3(1.2, 1.7, 1.2), _coat.darkened(0.35), Finish.LEATHER)
		if not _robe:
			_add_cuff(elbow, cuff, bare < 0.5)
		_m.limb(cuff, hands[i], 1.4 * lerpf(1.0, _wide, 0.5), 0.98, palm, grip)
		if gloves != "":
			_m.ball(hands[i] + (cuff - hands[i]).normalized() * 1.2, Vector3.ONE * 1.35, palm.darkened(0.2), grip)
		_add_hand(hands[i], side, palm, grip, i < reach.size() or i == 1 and _icon != "fist" and _icon != "" or ready or _icon in FIREARMS or bool(_pose.get("sit", false)))
	if _pose.get("finger", false): # Raised, because somebody is right.
		_m.limb(hands[1] + Vector3(-0.2, 0.4, 0.4), hands[1] + Vector3(-0.2, 4.0, 0.5), 0.6, 0.45, palm, grip, Join.SOFT, 0.4)
	if fall < 0.5:
		_add_weapon(hands, ready, strike)


## Rolled up sleeves are thick, buttoned ones are not.
func _add_cuff(elbow: Vector3, cuff: Vector3, rolled: bool) -> void:
	var along: Vector3 = (cuff - elbow).normalized()
	var turn: Basis = Basis(Quaternion(Vector3.UP, along))
	var color: Color = _coat.lightened(0.10) if rolled else _coat.darkened(0.18)
	_m.disc(cuff - along * 0.5, 1.95 if rolled else 1.78, 0.75 if rolled else 0.62, 0.35, color, _coat_finish, Join.NEW, turn)
	if rolled:
		_m.disc(cuff - along * 1.5, 1.85, 0.6, 0.35, color.darkened(0.08), _coat_finish, Join.NEW, turn)


## An open hand hangs down with four fingers and a thumb. One that holds something is a fist.
func _add_hand(at: Vector3, side: float, palm: Color, grip: int, closed: bool) -> void:
	if _plain:
		_m.ball(at + Vector3(0, -0.6, 0.3), Vector3(1.1, 1.6, 1.35), palm, grip, Join.SOFT, 0.5)
		return
	if closed:
		_m.ball(at + Vector3(0, -0.6, 0.3), Vector3(1.1, 1.35, 1.25), palm, grip, Join.SOFT, 0.5)
		for i: int in 4:
			var knuckle: Vector3 = at + Vector3(0.55 * side, 0.15 - i * 0.52, 1.15 - i * 0.10)
			_m.limb(knuckle, knuckle + Vector3(-1.1 * side, -0.05, 0.35), 0.36, 0.32, palm, grip, Join.SOFT, 0.08)
		_m.limb(at + Vector3(-0.5 * side, 0.3, 0.6), at + Vector3(-0.9 * side, -0.2, 1.7), 0.42, 0.34, palm, grip, Join.SOFT, 0.2)
		return
	_m.ball(at + Vector3(0.05 * side, -0.75, 0.25), Vector3(0.72, 1.25, 1.18), palm, grip, Join.SOFT, 0.5)
	for i: int in 4:
		var knuckle: Vector3 = at + Vector3(0.1 * side, -1.55 + absf(i - 1.4) * 0.12, 1.0 - i * 0.52)
		var long: float = 1.35 - absf(i - 1.3) * 0.18
		_m.limb(knuckle, knuckle + Vector3(-0.42 * side, -long, 0.12), 0.34, 0.26, palm, grip, Join.SOFT, 0.10)
	_m.limb(at + Vector3(-0.35 * side, -0.35, 1.0), at + Vector3(-0.65 * side, -1.55, 1.75), 0.38, 0.28, palm, grip, Join.SOFT, 0.25)


func _add_weapon(hands: Array[Vector3], ready: bool, strike: int) -> void:
	var hand: Vector3 = hands[1] + Vector3(0, -0.4, 0.4)
	match _icon:
		"pistol":
			var tip: Vector3 = Vector3(0, 0.2 if ready else -0.35, 1).normalized()
			_m.limb(hand + Vector3(0, -1.0, -0.2), hand + Vector3(0, 0.9, 0.2), 0.8, 0.7, FigureModel.WOOD, Finish.WOOD)
			_m.block(hand + Vector3(0, 1.4, 0) + tip * 2.4, Vector3(0.65, 0.85, 3.4), 0.25, FigureModel.STEEL, Finish.METAL, Join.NEW, 0.0, Basis.looking_at(tip, Vector3.UP, true))
		"rifle", "shotgun", "nailgun", "blower":
			_add_long_gun(hands)
		"broom", "sword", "prod":
			_add_pole(hand, strike)
		"cleaver", "press", "book":
			_add_tool(hand, strike)


func _add_long_gun(hands: Array[Vector3]) -> void:
	var aim: Vector3 = (hands[0] - hands[1]).normalized()
	var grip: Vector3 = hands[1] + Vector3(0, 0.5, 0.2)
	var length: float = 13.0 if _icon == "shotgun" else 16.0
	var metal: Color = Color(0.86, 0.64, 0.20) if _icon == "nailgun" else FigureModel.DARK_STEEL.lightened(0.15)
	if _icon == "blower":
		_m.limb(grip - aim * 3.0, grip + aim * 3.0, 2.8, 2.4, Color(0.90, 0.45, 0.12), Finish.SHELL)
		_m.limb(grip + aim * 3.0, grip + aim * 14.0, 1.2, 1.5, FigureModel.RUBBER, Finish.SHELL)
		return
	_m.limb(grip - aim * 6.0 + Vector3(0, -1.6, 0), grip, 1.4, 0.8, FigureModel.WOOD, Finish.WOOD)
	_m.limb(grip, grip + aim * 7.5, 0.9, 0.8, FigureModel.WOOD, Finish.WOOD, Join.SOFT, 0.5)
	_m.limb(grip + Vector3(0, 0.7, 0) + aim, grip + Vector3(0, 0.7, 0) + aim * length, 0.6, 0.55, metal, Finish.METAL)
	if _icon == "shotgun":
		_m.limb(grip + Vector3(0.9, 0.7, 0) + aim, grip + Vector3(0.9, 0.7, 0) + aim * length, 0.6, 0.55, metal, Finish.METAL)
	elif _icon == "nailgun":
		_m.block(grip + aim * 4.0 + Vector3(0, -1.8, 0), Vector3(0.9, 2.0, 1.4), 0.3, metal, Finish.METAL)


func _add_pole(hand: Vector3, strike: int) -> void:
	var up: Vector3 = Vector3(0.05, 1, -0.06).normalized()
	if strike == 1:
		up = Vector3(-0.1, 0.8, -0.6).normalized()
	elif strike == 2:
		up = Vector3(-0.2, -0.25, 1).normalized()
	match _icon:
		"broom":
			_m.limb(hand - up * 14.0, hand + up * 17.0, 0.6, 0.6, FigureModel.WOOD, Finish.WOOD)
			var head: Vector3 = hand + up * 17.0
			_m.limb(head, head + up * 5.0, 1.2, 2.2, Color(0.78, 0.64, 0.32), Finish.HAIR)
		"sword":
			var blade: Basis = Basis(Quaternion(Vector3.UP, up))
			_m.limb(hand - up * 3.5, hand + up * 2.0, 0.7, 0.7, FigureModel.LEATHER, Finish.LEATHER)
			_m.block(hand + up * 2.4, Vector3(2.8, 0.5, 0.6), 0.3, FigureModel.BRASS, Finish.METAL, Join.NEW, 0.0, blade)
			_m.block(hand + up * 14.0, Vector3(1.1, 11.5, 0.3), 0.2, FigureModel.STEEL.lightened(0.2), Finish.METAL, Join.NEW, 0.0, blade)
		_:
			_m.limb(hand - up * 10.0, hand + up * 16.0, 0.65, 0.6, Color(0.42, 0.47, 0.52), Finish.METAL)
			for side: float in [-1.0, 1.0]:
				_m.limb(hand + up * 16.0, hand + up * 19.0 + Vector3(1.3 * side, 0, 0), 0.4, 0.35, FigureModel.BRASS, Finish.METAL)
			_m.ball(hand + up * 19.6, Vector3.ONE * 1.1, Color(0.55, 0.85, 1.0), Finish.GLOW)


func _add_tool(hand: Vector3, strike: int) -> void:
	var up: Vector3 = Vector3(0, -0.2, 1).normalized()
	if strike == 1:
		up = Vector3(0, 1, -0.3).normalized()
	elif strike == 2:
		up = Vector3(-0.2, -0.3, 1).normalized()
	var turn: Basis = Basis(Quaternion(Vector3.UP, up))
	match _icon:
		"cleaver":
			_m.limb(hand - up, hand + up * 2.0, 0.65, 0.6, FigureModel.WOOD, Finish.WOOD)
			_m.block(hand + up * 5.2, Vector3(0.3, 3.2, 1.9), 0.2, FigureModel.STEEL.lightened(0.15), Finish.METAL, Join.NEW, 0.0, turn)
			_m.paint_ball(hand + up * 7.0, Vector3(1, 1.8, 1.4), FigureModel.BLOOD)
		"press":
			for side: float in [-1.0, 1.0]:
				_m.limb(hand - up, hand + up * 6.0 + Vector3(0.9 * side, 0, 0), 0.5, 0.5, FigureModel.STEEL, Finish.METAL)
			_m.disc(hand + up * 7.2, 2.0, 1.8, 0.4, FigureModel.STEEL, Finish.METAL, Join.NEW, turn)
		"book":
			_m.block(hand + up * 2.0, Vector3(1.0, 3.6, 2.8), 0.3, Color(0.48, 0.20, 0.16), Finish.LEATHER, Join.NEW, 0.0, turn)
			_m.block(hand + up * 2.2, Vector3(0.7, 3.5, 2.9), 0.1, FigureModel.LINEN, Finish.CLOTH, Join.NEW, 0.0, turn)


func _add_pack() -> void:
	var canvas: Color = Color(0.50, 0.43, 0.27)
	var blanket: Color = Color(0.42, 0.46, 0.36)
	_m.block(Vector3(0, 29.6, -5.6), Vector3(3.8, 4.9, 2.0), 1.3, canvas, Finish.CLOTH)
	_m.block(Vector3(0, 32.8, -6.0), Vector3(4.0, 1.7, 2.1), 0.9, canvas.darkened(0.12), Finish.CLOTH)
	_m.block(Vector3(0, 27.4, -7.6), Vector3(2.5, 1.9, 0.8), 0.6, canvas.lightened(0.06), Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(1.9 * side, 33.4, -8.2), Vector3(1.9 * side, 29.0, -8.0), 0.36, 0.36, FigureModel.LEATHER, Finish.LEATHER)
		_m.ball(Vector3(1.9 * side, 30.9, -8.4), Vector3(0.5, 0.55, 0.25), FigureModel.BRASS, Finish.METAL)
		_m.limb(Vector3(2.4 * side, 36.0, -5.4), Vector3(2.4 * side, 36.05, -5.4), 1.75, 1.75, FigureModel.LEATHER.darkened(0.1), Finish.LEATHER)
	_m.limb(Vector3(-4.3, 36.0, -5.4), Vector3(4.3, 36.0, -5.4), 1.65, 1.65, blanket, Finish.CLOTH)
	if _plain:
		return
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(5.9 * side, 36.0, -5.4), Vector3(0.6, 0.9, 0.9), blanket.darkened(0.5))
	# A cup, because civilization has to start somewhere.
	_m.disc(Vector3(4.5, 28.0, -5.8), 1.0, 1.0, 0.2, FigureModel.STEEL, Finish.METAL)
	_m.ring(Vector3(5.7, 28.0, -5.8), 0.55, 0.16, FigureModel.STEEL, Finish.METAL, Join.NEW, UPRIGHT)


func _add_extra() -> void:
	var front: float = 3.7 * lerpf(1.0, _wide, 0.8)
	match str(_look.get("extra", "")):
		"teeth":
			for i: int in 5:
				_m.limb(Vector3(-2.4 + i * 1.2, 34.4 - (2.0 - absf(i - 2.0)) * 0.7, front - 0.2), Vector3(-2.4 + i * 1.2, 33.2 - (2.0 - absf(i - 2.0)) * 0.7, front + 0.2), 0.5, 0.25, FigureModel.LINEN, Finish.SHELL)
		"flower":
			for i: int in 7:
				var petal: Basis = Basis(Vector3.BACK, i * TAU / 7.0)
				_m.ball(Vector3(3.0, 33.0, front) + petal * Vector3(0, 0.95, 0), Vector3(0.42, 0.8, 0.22), Color(0.95, 0.94, 0.90).darkened(0.05 * (i % 2)), Finish.CLOTH, Join.NEW, 0.0, petal)
			_m.ball(Vector3(3.0, 33.0, front + 0.2), Vector3(0.5, 0.5, 0.4), Color(0.92, 0.70, 0.20))
			_m.limb(Vector3(3.0, 32.2, front - 0.1), Vector3(2.7, 30.4, front), 0.15, 0.13, Color(0.30, 0.46, 0.22))
		"medal":
			_m.block(Vector3(3.0, 33.4, front), Vector3(0.8, 1.3, 0.3), 0.1, Color(0.70, 0.16, 0.14), Finish.CLOTH)
			_m.disc(Vector3(3.0, 31.2, front + 0.2), 1.15, 0.3, 0.2, FigureModel.BRASS, Finish.METAL, Join.NEW, UPRIGHT)
		"bandolier":
			_m.use_group(_torso)
			_m.paint_limb(Vector3(5.5 * _wide, 36, 0), Vector3(-5.0 * _wide, 23, 0), 1.0, FigureModel.LEATHER, Finish.LEATHER)
			_m.paint_limb(Vector3(4.6 * _wide, 36, 4), Vector3(-4.6 * _wide, 23, 4), 1.1, FigureModel.LEATHER, Finish.LEATHER)
			for i: int in 5:
				var spot: Vector3 = Vector3(3.6 * _wide, 34.4, front - 0.4).lerp(Vector3(-3.6 * _wide, 24.6, front), i / 4.0)
				_m.limb(spot, spot + Vector3(0.5, 1.4, 0.1), 0.5, 0.35, FigureModel.BRASS, Finish.METAL)
		"tools":
			var x: float = 3.6 * _wide
			_m.block(Vector3(x, 20.6, front - 0.9), Vector3(1.3, 1.9, 0.7), 0.4, FigureModel.LEATHER.lightened(0.08), Finish.LEATHER, Join.NEW, 0.0, Basis(Vector3.UP, 0.5))
			_m.limb(Vector3(x - 0.7, 19.0, front - 0.1), Vector3(x - 0.6, 24.6, front), 0.34, 0.34, FigureModel.STEEL, Finish.METAL)
			_m.disc(Vector3(x - 0.6, 25.3, front), 1.0, 0.3, 0.15, FigureModel.STEEL, Finish.METAL, Join.SOFT, UPRIGHT, 0.2)
			_m.ball(Vector3(x - 0.6, 25.9, front), Vector3(0.42, 0.75, 1.0), FigureModel.STEEL, Finish.METAL, Join.CUT, 0.1)
			_m.limb(Vector3(x + 0.7, 21.0, front - 0.6), Vector3(x + 0.8, 24.8, front - 0.6), 0.45, 0.55, Color(0.86, 0.62, 0.14), Finish.SHELL)
			_m.limb(Vector3(-4.4 * _wide, 21.6, 1.2), Vector3(-5.0 * _wide, 15.6, 1.4), 0.4, 0.45, FigureModel.WOOD, Finish.WOOD)
			_m.block(Vector3(-4.5 * _wide, 21.9, 1.2), Vector3(0.65, 0.7, 1.7), 0.2, FigureModel.DARK_STEEL, Finish.METAL)
		"duck":
			_m.ball(Vector3(-3.8 * _wide, 21.6, front), Vector3(1.9, 1.5, 2.1), Color(0.98, 0.80, 0.16), Finish.SHELL)
			_m.ball(Vector3(-3.8 * _wide, 23.6, front + 1.0), Vector3.ONE * 1.25, Color(0.98, 0.80, 0.16), Finish.SHELL, Join.SOFT, 0.5)
			_m.ball(Vector3(-3.8 * _wide, 23.3, front + 2.3), Vector3(0.7, 0.3, 0.7), Color(0.95, 0.45, 0.12), Finish.SHELL)


# --- Head ---------------------------------------------------------------------

func _add_head() -> void:
	var head: int = FaceModel.add(_m, _look, _pose, _skin, _hair, _plain)
	if _look.get("robe", false):
		_add_hood()
		return
	_add_hair(head)
	_add_beard(head)
	if str(_look.get("mask", "")) == "surgeon":
		_add_surgeon_mask()
	_add_glasses()
	if Appearance.wears_hat(_look):
		_add_hat()


## Covers nose, mouth and chin. The ribbons run around the head and below the ears.
func _add_surgeon_mask() -> void:
	var cloth: Color = color_of(_look, "maskcolor", "#a9d0cb")
	_m.ball(Vector3(0, -1.9, 1.3), Vector3(3.05, 2.35, 3.25), cloth, Finish.CLOTH)
	_m.block(Vector3(0, -1.9, -2.6), Vector3(5, 5, 3.4), 0.1, cloth, Finish.CLOTH, Join.CUT, 0.2)
	_m.ball(Vector3(0, -0.7, 3.7), Vector3(1.0, 1.0, 1.0), cloth, Finish.CLOTH, Join.SOFT, 0.8)
	for i: int in 3:
		_m.paint_block(Vector3(0, -1.1 - i * 0.85, 4.0), Vector3(2.7, 0.09, 3.0), cloth.darkened(0.3), Finish.CLOTH)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(2.8 * side, -0.9, 1.6), Vector3(3.45 * side, 0.7, -1.2), 0.2, 0.2, cloth.lightened(0.3), Finish.CLOTH)
		_m.limb(Vector3(2.6 * side, -2.9, 1.4), Vector3(3.0 * side, -2.0, -1.6), 0.2, 0.2, cloth.lightened(0.3), Finish.CLOTH)


func _add_stump() -> void:
	var raw: Color = Color(0.56, 0.10, 0.09)
	_m.use_group(0) # The head was the first thing added.
	_m.block(Vector3(0, -10.4, 0), Vector3(6, 5.0, 6), 0.1, raw, Finish.SKIN, Join.CUT, 0.1)
	for i: int in 13: # Torn skin around the cut.
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 13.0) * Vector3(0, 0, 1.6)
		_m.limb(Vector3(0, -5.0, -0.9) + way, Vector3(0, -5.5 - (i * 5 % 4) * 0.32, -0.9) + way * 1.12, 0.36, 0.1, _skin.lerp(raw, 0.55), Finish.SKIN)
	_m.ball(Vector3(0, -5.7, -0.9), Vector3(1.75, 1.0, 1.75), raw, Finish.WATER)
	for i: int in 3: # What is left of the spine.
		_m.ball(Vector3(0.1 * i, -6.6 - i * 1.05, -1.3), Vector3(0.75 - i * 0.1, 0.5, 0.7), FigureModel.LINEN, Finish.SHELL)
	for i: int in 3:
		var from: Vector3 = Vector3(-0.9 + i * 0.9, -6.0, -0.1)
		var bend: Vector3 = from + Vector3(-0.5 + i * 0.6, -1.6 - i % 2, 0.5)
		_m.limb(from, bend, 0.3, 0.24, raw if i != 1 else Color(0.32, 0.36, 0.55), Finish.WATER)
		_m.limb(bend, bend + Vector3(0.7 - i * 0.8, -1.2, 0.3), 0.24, 0.12, raw if i != 1 else Color(0.32, 0.36, 0.55), Finish.WATER, Join.SOFT, 0.2)


func _add_hair(head: int) -> void:
	var hairdo: String = str(_look.get("hairdo", ""))
	var covered: bool = Appearance.covers_hair(_look)
	if hairdo == "bald":
		_m.use_group(head)
		for side: float in [-1.0, 1.0]:
			_m.paint_ball(Vector3(3.0 * side, 0.3, -1.4), Vector3(1.4, 1.3, 2.2), _hair, Finish.HAIR)
		_m.paint_ball(Vector3(0, 0.0, -4), Vector3(3.2, 1.3, 1.6), _hair, Finish.HAIR)
		return
	var shaved: bool = hairdo in ["buzz", "mohawk"]
	var full: Vector3 = Vector3(3.62, 3.75, 3.85)
	if shaved:
		full = Vector3(3.28, 3.7, 3.72)
	elif hairdo == "slick":
		full = Vector3(3.4, 3.8, 3.9)
	elif hairdo in ["curls", "wild", "bob"]:
		full = Vector3(3.95, 4.0, 4.1)
	var color: Color = _skin.lerp(_hair, 0.6) if shaved else _hair
	_m.ball(Vector3(0, 1.4, -0.7), full, color, Finish.HAIR)
	var cap: int = _m.group()
	# The face stays free. A low forehead makes a fringe.
	var fringe: float = {"slick": 0.9, "buzz": 0.7, "mohawk": 0.7, "bob": -1.1, "long": -0.2, "wild": -0.5, "curls": -0.4}.get(hairdo, 0.0)
	_m.ball(Vector3(0, -1.7 + fringe, 4.4), Vector3(3.3, 4.9, 4.3), color, Finish.HAIR, Join.CUT, 0.25)
	_m.block(Vector3(0, -7.6, 0), Vector3(8, 5.6, 8), 0.1, color, Finish.HAIR, Join.CUT, 0.4)
	if not covered:
		_add_locks(hairdo)
	if not shaved and not hairdo in ["bob", "long", "dreads", "curls", "slick"]:
		for side: float in [-1.0, 1.0]: # In front of the ears.
			_m.limb(Vector3(3.05 * side, 1.4, 0.7), Vector3(2.95 * side, -0.7, 0.75), 0.42, 0.14, _hair, Finish.HAIR, Join.SOFT, 0.3)
	match hairdo:
		"slick":
			_m.ball(Vector3(0, 1.0, -3.0), Vector3(2.9, 3.3, 2.2), _hair, Finish.HAIR)
		"wild":
			for i: int in 12:
				var way: Vector3 = Vector3(cos(i * 2.4) * 0.9, 0.35 + 0.6 * Painter.noise(Vector2i(i, 3)), sin(i * 2.4) * 0.8 - 0.35).normalized()
				if not covered or way.y < 0.6:
					_m.limb(Vector3(0, 1.2, -0.7) + way * 3.2, Vector3(0, 1.4, -0.7) + way * (5.2 + Painter.noise(Vector2i(i, 4)) * 1.2), 1.2, 0.2, _hair, Finish.HAIR, Join.SOFT, 0.5)
		"bob":
			_m.ball(Vector3(0, -1.0, -1.3), Vector3(4.1, 3.5, 3.4), _hair, Finish.HAIR)
			_m.ball(Vector3(0, -1.8, 3.6), Vector3(2.9, 4.6, 4.2), _hair, Finish.HAIR, Join.CUT, 0.25)
			_m.block(Vector3(0, -8.4, 0), Vector3(8, 4.6, 8), 0.1, _hair, Finish.HAIR, Join.CUT, 0.4)
			for i: int in 7:
				var turn: float = (i - 3) * 0.27
				_m.limb(Vector3(sin(turn) * 3.0, 3.6, cos(turn) * 3.0 - 0.4), Vector3(sin(turn) * 3.15, 1.85, cos(turn) * 3.55 - 0.15), 0.7, 0.42, _hair, Finish.HAIR, Join.NEW if i == 0 else Join.SOFT, 0.15)
		"long":
			_m.ball(Vector3(0, -2.4, -2.2), Vector3(3.9, 6.6, 2.6), _hair, Finish.HAIR)
			for side: float in [-1.0, 1.0]:
				for i: int in 3:
					var root: Vector3 = Vector3((2.9 + i * 0.35) * side, 2.6 - i * 0.5, 1.0 - i * 1.0)
					_m.limb(root, Vector3((3.35 + i * 0.2) * side, -2.0, 0.9 - i * 1.0), 0.8, 0.85, _hair, Finish.HAIR, Join.SOFT, 0.35)
					_m.limb(Vector3((3.35 + i * 0.2) * side, -2.0, 0.9 - i * 1.0), Vector3((3.0 + i * 0.3) * side, -6.6 - i * 0.8, 1.3 - i * 1.1), 0.85, 0.3, _hair, Finish.HAIR, Join.SOFT, 0.35)
		"dreads":
			for i: int in 11:
				var way: Vector3 = Vector3(sin(PI * 0.30 + i * PI * 0.14), 0, cos(PI * 0.30 + i * PI * 0.14))
				var low: float = -5.6 - i * 3 % 4 * 0.7
				_m.limb(way * 3.0 + Vector3(0, 2.4, -0.6), way * 3.95 + Vector3(0, low, -0.9), 0.72, 0.55, _hair.darkened(0.12 * (i % 2)), Finish.HAIR)
				if i % 3 == 0:
					_m.paint_ball(way * 3.9 + Vector3(0, low + 1.4, -0.9), Vector3(1, 0.35, 1), _second, Finish.SHELL)
		"braid", "pigtails":
			for side: float in [1.0] if hairdo == "braid" else [-1.0, 1.0]:
				for i: int in 7:
					var bend: float = 0.28 * (i % 2 * 2 - 1)
					_m.ball(Vector3((2.7 + i * 0.12) * side + bend, -1.2 - i * 1.12, -1.8 + i * 0.5), Vector3(0.88 - i * 0.05, 0.92, 0.85), _hair, Finish.HAIR, Join.NEW if i == 0 else Join.SOFT, 0.12, Basis(Vector3.BACK, bend * 2.4))
				_m.ball(Vector3(3.45 * side, -8.7, 1.4), Vector3(0.62, 0.42, 0.62), _second, Finish.CLOTH)
				_m.limb(Vector3(3.45 * side, -9.0, 1.4), Vector3(3.5 * side, -10.3, 1.6), 0.42, 0.62, _hair, Finish.HAIR)
		"tail":
			_m.limb(Vector3(0, 2.8, -3.8), Vector3(0, 2.8, -5.2), 1.0, 1.4, _hair, Finish.HAIR)
			for i: int in 3:
				_m.limb(Vector3((i - 1) * 0.5, 2.6, -5.2), Vector3((i - 1) * 0.9 + 0.4, -4.6 + absf(i - 1) * 1.2, -5.4 + _step * 0.8), 1.25, 0.25, _hair, Finish.HAIR, Join.SOFT, 0.3)
			_m.ball(Vector3(0, 2.9, -4.3), Vector3.ONE * 1.05, _second, Finish.CLOTH)
		"bun":
			if not covered:
				_m.ball(Vector3(0, 4.7, -2.7), Vector3(1.9, 1.7, 1.9), _hair, Finish.HAIR)
				for i: int in 3: # Wound up, with a pencil through it.
					_m.ring(Vector3(0, 4.2 + i * 0.75, -2.7), 1.55 - i * 0.35, 0.55, _hair.darkened(0.08 * (i % 2)), Finish.HAIR)
				_m.limb(Vector3(-2.7, 5.6, -2.2), Vector3(2.6, 4.2, -3.0), 0.2, 0.2, FigureModel.BRASS, Finish.WOOD)
		"curls":
			for i: int in 26:
				var turn: float = i * 2.4
				var high: float = 0.97 - i / 25.0 * 1.2
				var wide: float = sqrt(maxf(0.0, 1.0 - high * high))
				var way: Vector3 = Vector3(cos(turn) * wide, high, sin(turn) * wide)
				if way.z > 0.45 and way.y < 0.42 or covered and way.y > 0.35:
					continue
				_m.ball(Vector3(0, 1.2, -0.7) + way * 3.8, Vector3.ONE * (1.0 + 0.3 * Painter.noise(Vector2i(i, 9))), _hair.lightened(0.05 * (i % 3)), Finish.HAIR, Join.SOFT, 0.2)
		"sidecut":
			_m.use_group(cap)
			_m.paint_block(Vector3(-4.6, 0.6, -0.6), Vector3(2.4, 2.4, 6), _skin.lerp(_hair, 0.45), Finish.SKIN)
			for i: int in 3:
				_m.limb(Vector3(0.2 + i * 0.3, 4.8, 1.2 - i * 1.3), Vector3(3.5, 2.6, 1.2 - i * 1.2), 0.85, 1.0, _hair, Finish.HAIR, Join.NEW if i == 0 else Join.SOFT, 0.2)
				_m.limb(Vector3(3.5, 2.6, 1.2 - i * 1.2), Vector3(3.6, -3.6 + i * 0.7, 1.2 - i * 1.1), 1.0, 0.3, _hair, Finish.HAIR, Join.SOFT, 0.2)
		"mohawk":
			if not covered:
				for i: int in 9:
					var turn: float = -0.85 + i * 0.34
					var way: Vector3 = Vector3(0, cos(turn), -sin(turn))
					_m.limb(Vector3(0, 1.0, -0.4) + way * 3.2, Vector3(0.15 * (i % 2 * 2 - 1), 1.0, -0.4) + way * (6.6 - absf(i - 3.0) * 0.3 - 0.3 * (i % 2)), 0.72, 0.18, _hair.lightened(0.08 * (i % 2)), Finish.HAIR, Join.NEW if i == 0 else Join.SOFT, 0.12)


## Strands that were combed into some direction, or not combed at all.
func _add_locks(hairdo: String) -> void:
	match hairdo:
		"", "tail", "braid", "pigtails", "bun":
			var strict: bool = hairdo != ""
			for i: int in 7:
				var turn: float = (i - 3) * 0.34
				var root: Vector3 = Vector3(sin(turn) * 2.2 + 0.4, 4.35 - absf(turn) * 0.5, -0.2)
				var tip: Vector3 = Vector3(sin(turn) * 3.05, 3.55 - absf(turn) * 1.35, cos(turn) * 2.95 - 0.2)
				if strict: # Pulled back.
					_m.limb(tip, Vector3(sin(turn) * 2.6, 3.4 - absf(turn) * 0.8, -2.8), 0.5, 0.75, _hair, Finish.HAIR, Join.SOFT, 0.18)
				else:
					_m.limb(root, tip + Vector3(-0.35, 0, 0.25), 0.85, 0.36, _hair, Finish.HAIR, Join.SOFT, 0.18)
		"parted":
			for i: int in 5:
				_m.limb(Vector3(-1.4, 4.75 - i * 0.05, 2.0 - i * 1.2), Vector3(3.2, 2.7, 2.2 - i * 1.2), 0.75, 0.6, _hair, Finish.HAIR, Join.SOFT, 0.15)
			for i: int in 3:
				_m.limb(Vector3(-1.7, 4.7, 1.8 - i * 1.4), Vector3(-3.3, 2.4, 1.5 - i * 1.3), 0.6, 0.55, _hair, Finish.HAIR, Join.SOFT, 0.15)
		"slick":
			for i: int in 5:
				var x: float = (i - 2) * 0.85
				_m.limb(Vector3(x, 4.5 - absf(i - 2.0) * 0.35, 1.6), Vector3(x * 0.95, 3.6 - absf(i - 2.0) * 0.3, -3.6), 0.5, 0.55, _hair, Finish.HAIR, Join.SOFT, 0.12)


func _add_beard(head: int) -> void:
	match Appearance.style(_look, "beard", "full"):
		"full", "long":
			var long: bool = Appearance.style(_look, "beard", "full") == "long"
			_m.ball(Vector3(0, -2.3, 1.3), Vector3(2.75, 2.3, 2.55), _hair, Finish.HAIR)
			_m.ball(Vector3(0, -0.4, 4.3), Vector3(1.7, 2.0, 2.0), _hair, Finish.HAIR, Join.CUT, 0.3)
			if long:
				_m.limb(Vector3(0, -3.4, 2.2), Vector3(0, -8.4, 3.0), 2.1, 0.6, _hair, Finish.HAIR)
			_m.limb(Vector3(-1.4, -1.6, 3.2), Vector3(1.4, -1.6, 3.2), 0.5, 0.5, _hair, Finish.HAIR)
			_m.paint_ball(Vector3(0, -2.3, 4), Vector3(0.8, 0.25, 2), _skin.darkened(0.5), Finish.SKIN)
		"stubble":
			_m.use_group(head)
			for i: int in 3: # Denser towards the chin.
				_m.paint_ball(Vector3(0, -2.9, 1.6), Vector3(3.2 - i * 0.3, 1.95 - i * 0.28, 2.9), _skin.lerp(_hair, 0.10 + i * 0.09), Finish.SKIN)
			_m.paint_ball(Vector3(0, -2.3, 3.4), Vector3(1.25, 0.42, 1.2), _skin.lerp(Color(0.52, 0.17, 0.16), 0.36), Finish.SKIN)
			_m.paint_limb(Vector3(-0.95, -2.2, 3.2), Vector3(0.95, -2.2, 3.2), 0.06, _skin.darkened(0.6), Finish.SKIN)
			for i: int in 24:
				var way: float = (Painter.noise(Vector2i(i, 31)) - 0.5) * 5.0
				var y: float = -1.45 - Painter.noise(Vector2i(i, 32)) * 2.2
				if absf(way) > 1.15 or y > -1.75 or y < -2.75:
					_m.paint_ball(Vector3(way, y, 2.2), Vector3(0.10, 0.13, 2.6), _skin.lerp(_hair, 0.75), Finish.SKIN)
		"moustache", "handlebar":
			var proud: bool = Appearance.style(_look, "beard", "full") == "handlebar"
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(0.2 * side, -1.4, 3.8), Vector3(1.9 * side, -1.7, 3.1), 0.6, 0.4, _hair, Finish.HAIR)
				if proud:
					_m.limb(Vector3(1.9 * side, -1.7, 3.1), Vector3(2.8 * side, -0.4, 3.2), 0.42, 0.15, _hair, Finish.HAIR, Join.SOFT, 0.3)
		"goatee":
			_m.limb(Vector3(0, -3.2, 3.0), Vector3(0, -5.2, 3.6), 0.95, 0.3, _hair, Finish.HAIR)
		"outline":
			_m.ball(Vector3(0, -3.5, 2.7), Vector3(1.3, 0.6, 0.9), _hair, Finish.HAIR)
			_m.limb(Vector3(0, -2.6, 3.5), Vector3(0, -3.4, 3.4), 0.36, 0.5, _hair, Finish.HAIR)
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(0.1 * side, -1.3, 3.75), Vector3(1.55 * side, -1.6, 3.2), 0.36, 0.36, _hair, Finish.HAIR)
				_m.limb(Vector3(1.55 * side, -1.6, 3.2), Vector3(1.3 * side, -3.3, 2.9), 0.36, 0.5, _hair, Finish.HAIR)
				_m.limb(Vector3(1.2 * side, -3.6, 2.6), Vector3(2.75 * side, -1.9, 0.9), 0.5, 0.36, _hair, Finish.HAIR)
				_m.limb(Vector3(2.75 * side, -1.9, 0.9), Vector3(3.15 * side, 0.6, 0.3), 0.36, 0.22, _hair, Finish.HAIR)
		"sideburns":
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(2.9 * side, 0.6, 1.0), Vector3(2.4 * side, -2.4, 1.8), 0.7, 0.8, _hair, Finish.HAIR)


func _add_glasses() -> void:
	var kind: String = Appearance.style(_look, "glasses", "round")
	if _look.get("goggles", false) or kind == "goggles":
		_m.ring(Vector3(0, 3.0, -0.5), 3.75, 0.45, FigureModel.LEATHER, Finish.LEATHER)
		for side: float in [-1.0, 1.0]:
			_m.disc(Vector3(1.5 * side, 3.1, 3.5), 1.35, 0.75, 0.2, FigureModel.BRASS, Finish.METAL, Join.NEW, UPRIGHT)
			_m.disc(Vector3(1.5 * side, 3.1, 3.8), 0.95, 0.65, 0.1, Color(0.40, 0.66, 0.70), Finish.GLASS, Join.NEW, UPRIGHT)
		return
	if not kind in ["round", "taped", "sun", "monocle"]:
		return
	var rim: Color = FigureModel.BRASS if kind == "monocle" else FigureModel.BLACK
	for side: float in [1.0] if kind == "monocle" else [-1.0, 1.0]:
		if kind == "sun":
			_m.disc(Vector3(1.4 * side, 0.6, 3.75), 1.2, 0.2, 0.1, FigureModel.BLACK, Finish.GLASS, Join.NEW, UPRIGHT)
		else:
			_m.ring(Vector3(1.4 * side, 0.6, 3.8), 1.15, 0.13, rim, Finish.METAL, Join.NEW, UPRIGHT)
		if kind != "monocle":
			_m.limb(Vector3(2.5 * side, 0.8, 3.5), Vector3(3.3 * side, 0.6, 0), 0.16, 0.16, rim, Finish.METAL)
	if kind != "monocle":
		_m.limb(Vector3(-0.4, 0.8, 3.95), Vector3(0.4, 0.8, 3.95), 0.4 if kind == "taped" else 0.16, 0.4 if kind == "taped" else 0.16, FigureModel.LINEN if kind == "taped" else rim, Finish.CLOTH)


func _add_hood() -> void:
	var color: Color = color_of(_look, "hat", "#4a4260")
	_m.ball(Vector3(0, 1.2, -0.9), Vector3(4.2, 4.7, 4.5), color)
	_m.ball(Vector3(0, -2.6, -0.8), Vector3(4.0, 4.4, 3.6), color, Finish.CLOTH, Join.SOFT, 1.5)
	_m.limb(Vector3(0, 4.4, -2.4), Vector3(0, 4.8, -4.8), 1.8, 0.6, color, Finish.CLOTH, Join.SOFT, 1.5)
	_m.ball(Vector3(0, -0.4, 4.6), Vector3(2.7, 4.1, 4.2), color.darkened(0.5), Finish.CLOTH, Join.CUT, 0.3)


func _add_hat() -> void:
	var hat: String = str(_look.get("hat", ""))
	var color: Color = Color(hat if hat != "" else "#3a3a30")
	var kind: String = str(_look.get("hatkind", "cap"))
	match kind:
		"brim":
			_m.disc(Vector3(0, 2.7, -0.4), 6.2, 0.35, 0.3, color, Finish.CLOTH)
			_m.disc(Vector3(0, 4.9, -0.5), 3.7, 2.3, 0.9, color, Finish.CLOTH, Join.SOFT, Basis.IDENTITY, 0.7)
			_m.paint_block(Vector3(0, 3.7, 0), Vector3(4.6, 0.6, 5), color.darkened(0.5))
			_m.ball(Vector3(0, 7.6, -0.5), Vector3(0.9, 0.8, 3.2), color, Finish.CLOTH, Join.CUT, 0.6)
		"top":
			_m.disc(Vector3(0, 2.8, -0.4), 5.6, 0.35, 0.3, color, Finish.CLOTH)
			_m.disc(Vector3(0, 7.4, -0.5), 3.8, 4.7, 0.4, color, Finish.CLOTH, Join.SOFT, Basis.IDENTITY, 0.6)
			_m.paint_block(Vector3(0, 4.0, 0), Vector3(4.6, 0.7, 5), Color(0.55, 0.13, 0.15))
		"helmet", "sieve":
			var metal: Color = color if kind == "helmet" else Color(0.74, 0.76, 0.78)
			_m.ball(Vector3(0, 2.2, -0.5), Vector3(4.3, 4.6, 4.7), metal, Finish.SHELL if kind == "helmet" else Finish.METAL)
			_m.block(Vector3(0, -2.4, 0), Vector3(8, 4.6, 8), 0.1, metal, Finish.METAL, Join.CUT, 0.2)
			_m.disc(Vector3(0, 2.4, 0.1), 4.9, 0.3, 0.25, metal.darkened(0.15), Finish.SHELL if kind == "helmet" else Finish.METAL)
			if kind == "helmet":
				_m.ball(Vector3(0, 6.3, -0.5), Vector3(0.7, 0.8, 4.0), metal, Finish.SHELL)
			else:
				for i: int in 10:
					var way: Vector3 = Vector3(cos(i * 1.9) * 0.75, 0.55 + 0.1 * (i % 3), sin(i * 1.9) * 0.75).normalized()
					_m.ball(Vector3(0, 2.2, -0.5) + way * 4.5, Vector3.ONE * 0.42, FigureModel.BLACK, Finish.CLOTH)
				_m.limb(Vector3(4.4, 2.6, 0), Vector3(8.0, 2.8, 0), 0.5, 0.5, metal, Finish.METAL)
		"cook":
			_m.disc(Vector3(0, 3.6, -0.4), 3.8, 1.5, 0.3, color, Finish.CLOTH)
			for i: int in 6:
				_m.ball(Vector3(sin(i * TAU / 6.0) * 2.4, 6.6, cos(i * TAU / 6.0) * 2.4 - 0.4), Vector3(2.3, 2.1, 2.3), color, Finish.CLOTH, Join.NEW if i == 0 else Join.SOFT, 0.7)
		"kerchief":
			_m.ball(Vector3(0, 1.7, -0.6), Vector3(3.85, 3.9, 4.1), color)
			_m.ball(Vector3(0, -2.0, 4.4), Vector3(3.5, 4.9, 4.2), color, Finish.CLOTH, Join.CUT, 0.2)
			_m.block(Vector3(0, -7.0, 0), Vector3(8, 6.6, 8), 0.1, color, Finish.CLOTH, Join.CUT, 0.3)
			for i: int in 6:
				_m.paint_ball(Vector3(sin(i * 1.1) * 3.4, 3.2 + (i % 2) * 1.4, cos(i * 1.1) * 3.2), Vector3.ONE * 0.6, color.lightened(0.5))
			_m.limb(Vector3(0.4, 0.4, -4.4), Vector3(1.4, -3.6, -4.8), 0.9, 0.6, color, Finish.CLOTH)
		"beanie":
			_m.ball(Vector3(0, 2.3, -0.6), Vector3(3.9, 4.4, 4.1), color)
			_m.block(Vector3(0, -3.4, 0), Vector3(8, 5.4, 8), 0.1, color, Finish.CLOTH, Join.CUT, 0.2)
			_m.ring(Vector3(0, 2.4, -0.5), 3.55, 0.75, color.lightened(0.16), Finish.CLOTH)
			_m.ball(Vector3(0, 7.2, -0.6), Vector3.ONE * 1.5, color.lightened(0.35), Finish.HAIR)
		"surgeon":
			_m.ball(Vector3(0, 2.3, -0.7), Vector3(3.95, 3.6, 4.25), color)
			_m.block(Vector3(0, -3.2, 0), Vector3(8, 5.4, 8), 0.1, color, Finish.CLOTH, Join.CUT, 0.2)
			_m.ring(Vector3(0, 2.3, -0.6), 3.7, 0.4, color.darkened(0.15), Finish.CLOTH)
			for side: float in [-1.0, 1.0]:
				_m.limb(Vector3(0, 2.0, -4.6), Vector3(1.3 * side, 0.0, -5.4), 0.4, 0.25, color.darkened(0.15), Finish.CLOTH)
		"baseball":
			_m.ball(Vector3(0, 2.4, -0.5), Vector3(3.9, 3.7, 4.0), color)
			_m.block(Vector3(0, -2.6, 0), Vector3(8, 4.6, 8), 0.1, color, Finish.CLOTH, Join.CUT, 0.2)
			_m.ball(Vector3(0, 2.2, 5.4), Vector3(2.8, 0.4, 3.6), color.darkened(0.3), Finish.CLOTH)
			_m.ball(Vector3(0, 6.1, -0.5), Vector3.ONE * 0.45, color.darkened(0.3), Finish.CLOTH)
			_m.paint_ball(Vector3(0, 3.9, 3.0), Vector3(1.1, 0.9, 1.4), color.lightened(0.6))
		"lion":
			# A mask: a mane all around, round ears and a muzzle over the nose.
			for i: int in 12:
				var way: Vector3 = Vector3(sin(i * TAU / 12.0), cos(i * TAU / 12.0), 0)
				_m.limb(way * 3.4 + Vector3(0, 0.4, 0.2), way * (6.6 + (i % 2) * 1.2) + Vector3(0, 0.2, -1.4), 2.0, 0.7, color.darkened(0.12 * (i % 2)), Finish.HAIR)
			for side: float in [-1.0, 1.0]:
				_m.ball(Vector3(3.4 * side, 5.2, 0.4), Vector3(1.5, 1.6, 0.8), color.lightened(0.2), Finish.HAIR)
			_m.ball(Vector3(0, 3.6, 1.8), Vector3(3.6, 1.7, 2.6), color.lightened(0.2), Finish.HAIR)
			_m.ball(Vector3(0, -0.6, 4.4), Vector3(1.9, 1.3, 1.5), color.lightened(0.34), Finish.HAIR)
			_m.ball(Vector3(0, 0.2, 5.7), Vector3(0.9, 0.6, 0.6), FigureModel.BLACK, Finish.SHELL)
		"band":
			_m.ring(Vector3(0, 2.5, -0.5), 3.65, 0.55, color, Finish.CLOTH)
			_m.limb(Vector3(0.6, 2.2, -4.2), Vector3(1.6, -1.6, -5.4), 0.6, 0.4, color.darkened(0.15), Finish.CLOTH)
		"cone":
			var orange: Color = Color(0.95, 0.40, 0.12)
			_m.block(Vector3(0, 3.0, -0.4), Vector3(4.8, 0.45, 4.8), 0.3, orange.darkened(0.2), Finish.SHELL)
			_m.limb(Vector3(0, 4.0, -0.4), Vector3(0, 13.0, -0.4), 3.1, 0.6, orange, Finish.SHELL)
			_m.paint_block(Vector3(0, 8.2, -0.4), Vector3(5, 1.4, 5), Color(0.95, 0.93, 0.88), Finish.SHELL)
		_:
			_m.ball(Vector3(0, 2.6, -0.8), Vector3(4.0, 2.9, 4.4), color)
			_m.block(Vector3(0, -2.6, 0), Vector3(8, 4.6, 8), 0.1, color, Finish.CLOTH, Join.CUT, 0.3)
			_m.ball(Vector3(0, 2.3, 3.7), Vector3(2.6, 0.45, 2.4), color.darkened(0.25), Finish.CLOTH)
