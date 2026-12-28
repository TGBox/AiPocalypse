class_name HexGrid
extends RefCounted

## Hexagonal grid math. Cells use axial coordinates whose two axes run along the
## walls of the isometric picture, so maps can be written as plain rows of text.

const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1),
]
const HALF_WIDTH: float = 16.0
const ROW_HEIGHT: float = 12.0
const CORNERS: Array[Vector2] = [Vector2(0, -8), Vector2(16, -4), Vector2(16, 4), Vector2(0, 8), Vector2(-16, 4), Vector2(-16, -4)]

## Quarter turns of the camera, 0 to 3. Changes only where cells appear in the picture.
static var turn: int = 0


static func distance(a: Vector2i, b: Vector2i) -> int:
	var d: Vector2i = b - a
	return maxi(maxi(absi(d.x), absi(d.y)), absi(d.x + d.y))


static func neighbors(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for direction: Vector2i in DIRECTIONS:
		out.append(cell + direction)
	return out


## Place in the picture without any turn of the camera.
static func flat(cell: Vector2) -> Vector2:
	return Vector2((cell.x - cell.y) * HALF_WIDTH, (cell.x + cell.y) * ROW_HEIGHT)


static func _unflat(pixel: Vector2) -> Vector2:
	var a: float = pixel.x / HALF_WIDTH
	var b: float = pixel.y / ROW_HEIGHT
	return Vector2((a + b) / 2.0, (b - a) / 2.0)


## Turns a cell or a direction by quarters around the origin of the map.
static func turned(cell: Vector2, quarters: int) -> Vector2:
	match posmod(quarters, 4):
		1:
			return Vector2(-cell.y, cell.x)
		2:
			return -cell
		3:
			return Vector2(cell.y, -cell.x)
	return cell


static func to_pixel(cell: Vector2) -> Vector2:
	return flat(turned(cell, turn))


## Exact spot on the map below a point of the picture, in cells.
static func to_ground(pixel: Vector2) -> Vector2:
	return turned(_unflat(pixel), -turn)


static func to_cell(pixel: Vector2) -> Vector2i:
	return _round(to_ground(pixel))


## Direction on the map that points this way in the picture.
static func seen_as(direction: Vector2i) -> Vector2i:
	return Vector2i(turned(Vector2(direction), -turn))


## Cells strictly between both ends.
static func line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var steps: int = distance(a, b)
	for i: int in range(1, steps):
		var point: Vector2 = Vector2(a).lerp(Vector2(b), float(i) / steps)
		out.append(_round(point + Vector2(0.001, 0.002)))
	return out


static func ring_polygon(cell: Vector2i, scale: float = 1.0) -> PackedVector2Array:
	var center: Vector2 = to_pixel(cell)
	var out: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in corners():
		out.append(center + corner * scale)
	return out


## Outline of a cell around its center. Seen from the side, a hexagon is narrow and tall.
static func corners() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for corner: Vector2 in CORNERS:
		out.append(to_pixel(_unflat(corner)))
	return out


static func _round(axial: Vector2) -> Vector2i:
	var third: float = -axial.x - axial.y
	var x: float = roundf(axial.x)
	var y: float = roundf(axial.y)
	var z: float = roundf(third)
	var dx: float = absf(x - axial.x)
	var dy: float = absf(y - axial.y)
	var dz: float = absf(z - third)
	if dx > dy and dx > dz:
		x = -y - z
	elif dy > dz:
		y = -x - z
	return Vector2i(int(x), int(y))
