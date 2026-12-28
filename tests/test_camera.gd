extends RefCounted

## The picture can leave the hero and finds back.


func _view() -> WorldView:
	var view: WorldView = WorldView.new()
	view.map = HexMap.new("platz", Content.map("platz").duplicate(true))
	view.center_on(Vector2(30, 30))
	return view


func _camera(view: WorldView) -> Camera2D:
	return view.get("_camera") as Camera2D


func test_picture_moves_without_the_hero() -> bool:
	var view: WorldView = _view()
	var camera: Camera2D = _camera(view)
	camera.position_smoothing_enabled = false
	var home: Vector2 = camera.position
	view.scroll(Vector2(200, 0))
	var away: bool = view.wandering and camera.position.is_equal_approx(home + Vector2(200, 0) / WorldView.PIXEL_SIZE)
	view.center_on(Vector2(30, 30))
	var back: bool = not view.wandering and camera.position == home
	view.free()
	return away and back


func test_picture_never_leaves_the_map() -> bool:
	var view: WorldView = _view()
	view.scroll(Vector2(900000, 0))
	var spot: Vector2 = HexGrid.to_ground(_camera(view).position)
	var inside: bool = Rect2(Vector2.ZERO, Vector2(view.map.size)).grow(0.01).has_point(spot)
	view.free()
	return inside
