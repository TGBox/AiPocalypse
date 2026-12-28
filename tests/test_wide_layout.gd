extends RefCounted

## Room for the backpack on wide screens.


func _picture_width(window: Vector2) -> float:
	return WideLayout.BASE.y * window.x / window.y


func test_normal_screens_have_no_side_pack() -> bool:
	for window: Vector2 in [Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1080), Vector2(1920, 1200), Vector2(3840, 2160)]:
		if WideLayout.is_wide(window) or WideLayout.is_ultrawide(window) or WideLayout.side_width(1280.0) > 0.0:
			return false
	return true


func test_ultrawide_screens_keep_the_full_game_next_to_the_pack() -> bool:
	for window: Vector2 in [Vector2(2560, 1080), Vector2(3440, 1440), Vector2(3840, 1600), Vector2(5120, 1440)]:
		var width: float = _picture_width(window)
		var side: float = WideLayout.side_width(width)
		if not WideLayout.is_wide(window) or not WideLayout.is_ultrawide(window) or side < WideLayout.SIDE_MIN or width - side < WideLayout.BASE.x - 0.01:
			return false
	return true


func test_a_little_extra_width_goes_to_the_map() -> bool:
	return WideLayout.is_wide(Vector2(2000, 1000)) and WideLayout.side_width(_picture_width(Vector2(2000, 1000))) == 0.0
