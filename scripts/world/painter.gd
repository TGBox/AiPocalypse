class_name Painter
extends RefCounted

## Drawing helpers for the isometric picture. All sizes are low-resolution pixels.

const OUTLINE: Color = Color(0.05, 0.045, 0.04)
## Two triangles for each of the three sides of a box.
const BOX_SIDES: PackedInt32Array = [0, 1, 2, 0, 2, 3, 4, 5, 6, 4, 6, 7, 8, 9, 10, 8, 10, 11]

## True while a mirrored thing is drawn. Its light still falls from the upper left.
static var mirrored: bool = false


## Repeatable pseudo random number between 0 and 1.
static func noise(cell: Vector2i, salt: int = 0) -> float:
	return float(absi(hash(Vector3i(cell.x, cell.y, salt))) % 1000) / 1000.0


static func diamond(center: Vector2, scale: float = 1.0) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -12) * scale, center + Vector2(16, 0) * scale,
		center + Vector2(0, 12) * scale, center + Vector2(-16, 0) * scale,
	])


## Block with an isometric footprint. Light falls from the upper left.
static func box(item: CanvasItem, base: Vector2, size: Vector2, height: float, color: Color) -> void:
	var a: Vector2 = Vector2(16, 12) * size.x * 0.5
	var b: Vector2 = Vector2(-16, 12) * size.y * 0.5
	var up: Vector2 = Vector2(0, -height)
	var top: Vector2 = base - a - b
	var right: Vector2 = base + a - b
	var bottom: Vector2 = base + a + b
	var left: Vector2 = base - a + b
	var near: Color = color.darkened(0.48 if mirrored else 0.22)
	var far: Color = color.darkened(0.22 if mirrored else 0.48)
	var lid: Color = color.lightened(0.08)
	# All sides in one go. Three polygons would be three draw calls in every frame.
	RenderingServer.canvas_item_add_triangle_array(item.get_canvas_item(), BOX_SIDES,
		PackedVector2Array([left, bottom, bottom + up, left + up, bottom, right, right + up, bottom + up, top + up, right + up, bottom + up, left + up]),
		PackedColorArray([near, near, near, near, far, far, far, far, lid, lid, lid, lid]))
	item.draw_line(left + up, bottom + up, color.lightened(0.28), 1.0)
	item.draw_line(bottom + up, right + up, color.lightened(0.05), 1.0)


## Point on the left (t from left to bottom corner) or right visible face of a full cell.
static func face(base: Vector2, on_left: bool, t: float, height: float) -> Vector2:
	var from: Vector2 = base + (Vector2(-16, 0) if on_left else Vector2(0, 12))
	var to: Vector2 = base + (Vector2(0, 12) if on_left else Vector2(16, 0))
	return from.lerp(to, t) + Vector2(0, -height)


static func panel(item: CanvasItem, base: Vector2, on_left: bool, t0: float, t1: float, low: float, high: float, color: Color) -> void:
	item.draw_colored_polygon(PackedVector2Array([
		face(base, on_left, t0, low), face(base, on_left, t1, low),
		face(base, on_left, t1, high), face(base, on_left, t0, high),
	]), color)


static func shadow(item: CanvasItem, center: Vector2, radius: float) -> void:
	item.draw_set_transform(center, 0.0, Vector2(1.0, 0.5))
	item.draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.35))
	item.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1) if mirrored else Vector2.ONE)


static func limb(item: CanvasItem, from: Vector2, to: Vector2, width: float, color: Color) -> void:
	item.draw_line(from, to, OUTLINE, width + 2.0)
	item.draw_line(from, to, color, width)
