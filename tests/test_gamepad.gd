extends RefCounted

## What the buttons mean and how the pointer finds its way.

const GAMEPAD: GDScript = preload("res://scripts/core/gamepad.gd")


func test_every_button_does_something_that_exists() -> bool:
	for own: Dictionary in [GAMEPAD.ALWAYS, GAMEPAD.EXPLORING, GAMEPAD.FIGHTING]:
		for button: JoyButton in own:
			if not KeyMap.DEFAULTS.has(own[button]):
				return false
	return GAMEPAD.action_for(JOY_BUTTON_DPAD_UP, GAMEPAD.Place.COMBAT) == "aim" and GAMEPAD.action_for(JOY_BUTTON_DPAD_UP, GAMEPAD.Place.EXPLORE) == "character" and GAMEPAD.action_for(JOY_BUTTON_GUIDE, GAMEPAD.Place.EXPLORE) == ""


func test_a_loose_stick_does_not_drift() -> bool:
	var slow: float = GAMEPAD.bent(Vector2(0.4, 0.0)).x
	return GAMEPAD.bent(Vector2(0.12, -0.1)) == Vector2.ZERO and slow > 0.0 and slow < 0.2 and is_equal_approx(GAMEPAD.bent(Vector2.DOWN).y, 1.0)


func test_the_pad_goes_to_the_next_button() -> bool:
	var spots: Array[Vector2] = [Vector2(100, 200), Vector2(100, 160), Vector2(400, 130), Vector2(100, 60)]
	var from: Vector2 = Vector2(100, 100)
	return GAMEPAD.nearest(from, Vector2.DOWN, spots) == 1 and GAMEPAD.nearest(from, Vector2.RIGHT, spots) == 2 and GAMEPAD.nearest(from, Vector2.UP, spots) == 3 and GAMEPAD.nearest(from, Vector2.LEFT, spots) == -1


func test_a_long_line_is_touched_straight_below() -> bool:
	var line: Rect2 = Rect2(0, 100, 600, 40)
	return GAMEPAD.spot_on(line, Vector2(500, 20), Vector2.DOWN) == Vector2(500, 120) and GAMEPAD.spot_on(line, Vector2(900, 20), Vector2.DOWN) == Vector2(588, 120)


## The buttons of whatever lies below must not be reached.
func test_only_the_uppermost_window_counts() -> bool:
	var root: Control = Control.new()
	var below: HelpWindow = HelpWindow.new()
	var above: ConfirmWindow = ConfirmWindow.new("", "")
	root.add_child(below)
	root.add_child(above)
	var first: bool = GAMEPAD.top_layer(root) == above
	above.hide()
	var second: bool = GAMEPAD.top_layer(root) == below
	below.hide()
	var none: bool = GAMEPAD.top_layer(root) == root
	root.free()
	return first and second and none
