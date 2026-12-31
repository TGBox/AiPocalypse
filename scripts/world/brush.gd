class_name Brush
extends RefCounted

## Collects colored shapes and hands them to the renderer in one go. Thousands of single
## polygons would cost thousands of draw calls in every frame, even if nothing ever changes.

var _points: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()
var _indices: PackedInt32Array = PackedInt32Array()


## Convex shapes only.
func polygon(shape: PackedVector2Array, color: Color) -> void:
	var first: int = _points.size()
	_points.append_array(shape)
	if shape.size() == 4: # Nearly everything has four corners, and there are tens of thousands of them.
		_colors.append_array(PackedColorArray([color, color, color, color]))
		_indices.append_array(PackedInt32Array([first, first + 1, first + 2, first, first + 2, first + 3]))
		return
	for index: int in shape.size():
		_colors.append(color)
	for index: int in range(1, shape.size() - 1):
		_indices.append_array(PackedInt32Array([first, first + index, first + index + 1]))


func line(from: Vector2, to: Vector2, color: Color, width: float = 1.0) -> void:
	var side: Vector2 = (to - from).normalized().orthogonal() * width * 0.5
	polygon(PackedVector2Array([from + side, to + side, to - side, from - side]), color)


func path(points: PackedVector2Array, color: Color, width: float = 1.0) -> void:
	for index: int in range(1, points.size()):
		line(points[index - 1], points[index], color, width)


func rect(area: Rect2, color: Color) -> void:
	polygon(PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]), color)


func shapes() -> int:
	return floori(_indices.size() / 3.0)


func paint(item: CanvasItem) -> void:
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(item.get_canvas_item(), _indices, _points, _colors)
