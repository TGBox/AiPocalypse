class_name FigureModel
extends RefCounted

## A solid figure put together from soft shapes, like clay on a wire. The figure stands on the
## origin, looks along +z and is measured in pixels of the map: a grown person is 50 high.
## The shader figure.gdshader turns it into pictures.

enum Shape { BALL, LIMB, BLOCK, RING, DISC, SKIRT }
enum Join { NEW, SOFT, CUT, PAINT }
## How a surface takes the light.
enum Finish { CLOTH, SKIN, HAIR, METAL, LEATHER, SHELL, WOOD, GLASS, GLOW, WATER, MASONRY, PLASTER, BOARDS, GRASS, TILES, ROCK, WET }

const MAX_SHAPES: int = 256
const ROWS: int = 5
const MAX_DOTS: int = 8

const STEEL: Color = Color(0.62, 0.63, 0.64)
const DARK_STEEL: Color = Color(0.32, 0.33, 0.35)
const LEATHER: Color = Color(0.44, 0.32, 0.21)
const BLACK: Color = Color(0.12, 0.11, 0.11)
const BRASS: Color = Color(0.80, 0.64, 0.30)
const WOOD: Color = Color(0.56, 0.38, 0.22)
const LINEN: Color = Color(0.88, 0.85, 0.77)
const BLOOD: Color = Color(0.48, 0.07, 0.05)
const RUBBER: Color = Color(0.17, 0.17, 0.18)

## Everything added from now on is moved, turned and scaled by this.
var frame: Transform3D = Transform3D.IDENTITY
var data: PackedVector4Array = PackedVector4Array()
var count: int = 0
## Marks of one or two pixels, {"at", "out", "size", "color"}. They only show if "out" looks at the camera.
var dots: Array[Dictionary] = []

var _group: int = -1
var _last_group: int = -1


## The group that new shapes with Join.SOFT, CUT and PAINT belong to.
func group() -> int:
	return _group


func use_group(id: int) -> void:
	_group = id


func ball(at: Vector3, radii: Vector3, color: Color, finish: Finish = Finish.CLOTH, join: Join = Join.NEW, soft: float = 0.0, turn: Basis = Basis.IDENTITY) -> void:
	var size: float = _scale()
	_add(Shape.BALL, join, frame * at, _wide(radii * size, 0.0), turn, color, finish, soft, 0.0, maxf(radii.x, maxf(radii.y, radii.z)) * size)


func limb(from: Vector3, to: Vector3, thick: float, thin: float, color: Color, finish: Finish = Finish.CLOTH, join: Join = Join.NEW, soft: float = 0.0) -> void:
	var size: float = _scale()
	_add(Shape.LIMB, join, frame * from, _wide(frame * to, thick * size), Basis.IDENTITY, color, finish, soft, thin * size, (from.distance_to(to) / 2.0 + maxf(thick, thin)) * size)


func block(at: Vector3, half: Vector3, edge: float, color: Color, finish: Finish = Finish.METAL, join: Join = Join.NEW, soft: float = 0.0, turn: Basis = Basis.IDENTITY) -> void:
	var size: float = _scale()
	_add(Shape.BLOCK, join, frame * at, _wide(half * size, edge * size), turn, color, finish, soft, 0.0, half.length() * size)


## Lies flat unless turned.
func ring(at: Vector3, radius: float, thick: float, color: Color, finish: Finish = Finish.METAL, join: Join = Join.NEW, turn: Basis = Basis.IDENTITY, squash: float = 1.0) -> void:
	var size: float = _scale()
	_add(Shape.RING, join, frame * at, Vector4(radius * size, squash, 0.0, thick * size), turn, color, finish, 0.0, 0.0, (radius + thick) * size)


func disc(at: Vector3, radius: float, half: float, edge: float, color: Color, finish: Finish = Finish.METAL, join: Join = Join.NEW, turn: Basis = Basis.IDENTITY, soft: float = 0.0) -> void:
	var size: float = _scale()
	_add(Shape.DISC, join, frame * at, Vector4(radius * size, half * size, 0.0, edge * size), turn, color, finish, soft, 0.0, Vector2(radius, half).length() * size)


## Hanging cloth between two heights. "squash" above 1 makes it narrower from front to back.
func skirt(at: Vector3, low: float, half: float, high: float, squash: float, color: Color, finish: Finish = Finish.CLOTH, join: Join = Join.NEW) -> void:
	var size: float = _scale()
	_add(Shape.SKIRT, join, frame * at, Vector4(low * size, half * size, high * size, squash), Basis.IDENTITY, color, finish, 0.0, 0.0, Vector2(maxf(low, high) + 0.4, half).length() * size)


func paint_ball(at: Vector3, radii: Vector3, color: Color, finish: Finish = Finish.CLOTH) -> void:
	ball(at, radii, color, finish, Join.PAINT)


func paint_block(at: Vector3, half: Vector3, color: Color, finish: Finish = Finish.CLOTH, turn: Basis = Basis.IDENTITY) -> void:
	block(at, half, 0.0, color, finish, Join.PAINT, 0.0, turn)


func paint_limb(from: Vector3, to: Vector3, thick: float, color: Color, finish: Finish = Finish.CLOTH) -> void:
	limb(from, to, thick, thick, color, finish, Join.PAINT)


## Where somebody looking along the z axis meets the shapes of a group: z in front of the point,
## or behind it with "way" -1. Things that lie on skin or cloth get their place from this.
func surface(id: int, x: float, y: float, way: float = 1.0) -> float:
	var z: float = 9.0 * way
	var size: float = _scale()
	for step: int in 14:
		var gap: float = _distance(id, frame * Vector3(x, y, z)) / size
		if gap < 0.02:
			break
		z -= gap * way
		if z * way < -4.0:
			return 0.0
	return z


## The same sum as in the shader, for the soft shapes bodies are made of.
func _distance(id: int, point: Vector3) -> float:
	var out: float = 1000.0
	for i: int in count:
		var row: int = i * ROWS
		if roundi(data[row + 4].w) != id:
			continue
		var kind: int = roundi(data[row].w)
		@warning_ignore("integer_division")
		var join: int = kind / 16
		if join == Join.PAINT:
			continue
		var from: Vector3 = point - _narrow(data[row])
		var form: Vector3 = _narrow(data[row + 1])
		var gap: float = 1000.0
		match kind % 16:
			Shape.BALL:
				var turned: Vector3 = Quaternion(data[row + 2].x, data[row + 2].y, data[row + 2].z, data[row + 2].w).inverse() * from
				var near: float = (turned / form).length()
				gap = near * (near - 1.0) / maxf((turned / (form * form)).length(), 0.0001)
			Shape.LIMB:
				var along: Vector3 = form - _narrow(data[row])
				var share: float = clampf(from.dot(along) / maxf(along.length_squared(), 0.0001), 0.0, 1.0)
				gap = (from - along * share).length() - lerpf(data[row + 1].w, data[row + 4].y, share)
			_:
				continue
		var soft: float = maxf(data[row + 4].x, 0.001)
		if join == Join.CUT:
			var bite: float = maxf(soft - absf(out + gap), 0.0) / soft
			out = maxf(out, -gap) + bite * bite * soft * 0.25
		else:
			var blend: float = maxf(soft - absf(out - gap), 0.0) / soft
			out = minf(out, gap) - blend * blend * soft * 0.25
	return out


## "size" is in pixels.
func mark(at: Vector3, out: Vector3, size: Vector2, color: Color) -> void:
	if dots.size() < MAX_DOTS:
		dots.append({"at": frame * at, "out": (frame.basis * out).normalized(), "size": size, "color": color})


## Takes the figure apart. "share" runs from 0, still in one piece, to 1, when every part has
## come to rest on the ground. Parts of one group stay together.
func scatter(seed_number: int, share: float, reach: float) -> void:
	var chance: RandomNumberGenerator = RandomNumberGenerator.new()
	chance.seed = seed_number
	var moves: Dictionary = {}
	for i: int in count:
		var row: int = i * ROWS
		var id: int = roundi(data[row + 4].w)
		var at: Vector3 = _narrow(data[row])
		var is_limb: bool = roundi(data[row].w) % 16 == Shape.LIMB
		if not moves.has(id):
			var middle: Vector3 = (at + _narrow(data[row + 1])) / 2.0 if is_limb else at
			var way: Vector3 = Basis(Vector3.UP, chance.randf() * TAU) * Vector3(0, 0, reach * sqrt(chance.randf()))
			var rest: Vector3 = Vector3(middle.x * 0.5 + way.x, 1.5 + chance.randf() * 2.5, middle.z * 0.5 + way.z)
			var spin: Vector3 = Vector3(chance.randf_range(-1, 1), chance.randf_range(-0.3, 0.3), chance.randf_range(-1, 1)).normalized()
			var spot: Vector3 = middle.lerp(rest, share) + Vector3(0, sin(PI * share) * reach * (0.4 + chance.randf() * 0.6), 0)
			moves[id] = Transform3D(Basis.IDENTITY, spot) * Transform3D(Basis(spin, chance.randf_range(1.0, 2.4) * share), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -middle)
		var move: Transform3D = moves[id]
		data[row] = _wide(move * at, data[row].w)
		if is_limb:
			data[row + 1] = _wide(move * _narrow(data[row + 1]), data[row + 1].w)
		var old: Vector4 = data[row + 2]
		var quat: Quaternion = move.basis.get_rotation_quaternion() * Quaternion(old.x, old.y, old.z, old.w)
		if quat.w < 0.0:
			quat = -quat
		data[row + 2] = Vector4(quat.x, quat.y, quat.z, quat.w)
		if roundi(data[row + 3].w) == Finish.GLOW:
			data[row + 3] = Vector4(0.02, 0.02, 0.02, float(Finish.GLASS))
	dots.clear()


static func _narrow(value: Vector4) -> Vector3:
	return Vector3(value.x, value.y, value.z)


func _scale() -> float:
	return frame.basis.x.length()


static func _wide(value: Vector3, last: float) -> Vector4:
	return Vector4(value.x, value.y, value.z, last)


func _add(shape: Shape, join: Join, at: Vector3, form: Vector4, turn: Basis, color: Color, finish: Finish, soft: float, end: float, reach: float) -> void:
	if count >= MAX_SHAPES:
		push_warning("Figure has too many shapes.")
		return
	if join == Join.NEW:
		_last_group += 1
		_group = _last_group
	var quat: Quaternion = (frame.basis.orthonormalized() * turn).get_rotation_quaternion()
	if quat.w < 0.0:
		quat = -quat
	var light: Color = color.srgb_to_linear() if finish != Finish.GLOW else color
	data.append(_wide(at, float(shape + 16 * join)))
	data.append(form)
	data.append(Vector4(quat.x, quat.y, quat.z, quat.w))
	data.append(Vector4(light.r, light.g, light.b, float(finish)))
	data.append(Vector4(soft * _scale(), end, reach + soft * _scale() * 0.7, float(_group)))
	count += 1
