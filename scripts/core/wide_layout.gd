class_name WideLayout
extends RefCounted

## Decides what happens with the extra room on wide screens. All sizes are in units of the
## base picture, 1280 by 720. The height never changes, a wide window only adds width.

const BASE: Vector2 = Vector2(1280, 720)
## Less than this is no room for a readable backpack. 21:9 has about 400.
const SIDE_MIN: float = 380.0
const SIDE_MAX: float = 520.0
## Rounding of window sizes must not count as a wide window.
const TOLERANCE: float = 0.01
const ULTRAWIDE: float = 2.1


static func is_wide(window: Vector2) -> bool:
	return window.y > 0.0 and window.x / window.y > BASE.x / BASE.y + TOLERANCE


static func is_ultrawide(screen: Vector2) -> bool:
	return screen.y > 0.0 and screen.x / screen.y > ULTRAWIDE


## Width of the backpack that stays open next to the game, or 0 if there is no room for it.
static func side_width(picture_width: float) -> float:
	var extra: float = picture_width - BASE.x
	return clampf(extra, 0.0, SIDE_MAX) if extra >= SIDE_MIN else 0.0


## First window on an ultrawide screen: same shape as the screen, a bit smaller.
static func window_for(screen: Vector2i) -> Vector2i:
	return Vector2i((Vector2(screen) * 0.8).round())
