class_name Compass
extends Control

## Small compass rose above the bar with one button for each way to turn the camera.

signal turned(quarters: int)
signal home_requested

const AREA: Vector2 = Vector2(156, 66)
const HOME_HEIGHT: float = 36.0
const ROSE: Vector2 = Vector2(78, 34)


var _home: Button = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	offset_right = -10
	offset_left = offset_right - AREA.x
	offset_bottom = -InterfaceBar.BAR_HEIGHT - 8
	offset_top = offset_bottom - AREA.y
	_add_button("turn_left", -1, Vector2(0, 16), Language.t("Kamera nach links drehen ({key:turn_left})"))
	_add_button("turn_right", 1, Vector2(116, 16), Language.t("Kamera nach rechts drehen ({key:turn_right})"))
	_home = UiKit.key_button(Language.t("Zur Figur"), "center", func() -> void: home_requested.emit(), Language.t("Kamera zurück zu dir"))
	_home.position = Vector2(0, -HOME_HEIGHT - 6)
	_home.size = Vector2(AREA.x, HOME_HEIGHT)
	_home.visible = false
	UiKit.light_up(_home, true)
	add_child(_home)


## The way back, as soon as the hero is out of the picture.
func show_home(away: bool) -> void:
	_home.visible = away


func _add_button(key: String, quarters: int, at: Vector2, tooltip: String) -> void:
	var button: Button = UiKit.button("", func() -> void: turned.emit(quarters))
	button.position = at
	button.size = Vector2(40, 44)
	button.draw.connect(func() -> void:
		var center: Vector2 = Vector2(20, 14)
		var from: float = PI * 0.9 if quarters > 0 else PI * 0.1
		var to: float = PI * 2.1 if quarters > 0 else -PI * 1.1
		button.draw_arc(center, 8.0, from, to, 14, UiKit.AMBER, 2.5)
		var tip: Vector2 = center + Vector2.from_angle(to) * 8.0
		button.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, -1), tip + Vector2(5, -1), tip + Vector2(0, 6)]), UiKit.AMBER)
		button.draw_string(UiKit.body_font(), Vector2(0, 39), KeyMap.name_of(key).left(5), HORIZONTAL_ALIGNMENT_CENTER, 40, 18, UiKit.PAPER))
	KeyMap.watch(button, func() -> void:
		button.tooltip_text = KeyMap.fill(tooltip)
		button.queue_redraw())
	add_child(button)


func _draw() -> void:
	draw_set_transform(ROSE, 0.0, Vector2(1.0, 0.75))
	draw_circle(Vector2.ZERO, 32.0, Color(0.04, 0.05, 0.03, 0.82))
	draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 32, UiKit.METAL_LIGHT, 2.0)
	draw_set_transform(Vector2.ZERO)
	var north: Vector2 = HexGrid.to_pixel(Vector2(0, -1)).normalized()
	var side: Vector2 = north.orthogonal() * 6.0
	var middle: Vector2 = ROSE
	draw_colored_polygon(PackedVector2Array([middle + north * 17.0, middle + side, middle - side]), UiKit.RED)
	draw_colored_polygon(PackedVector2Array([middle - north * 17.0, middle + side, middle - side]), UiKit.PAPER)
	draw_string(UiKit.head_font(), middle + north * 24.0 + Vector2(-10, 6), "N", HORIZONTAL_ALIGNMENT_CENTER, 20, 15, UiKit.AMBER)
