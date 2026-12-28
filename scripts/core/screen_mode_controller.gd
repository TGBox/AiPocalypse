extends Node

## Manages switching between windowed and fullscreen mode (F11 / Alt+Enter), and lets the
## picture grow sideways when the window is wider than 16:9.

signal screen_mode_changed(is_fullscreen: bool)

const DEFAULT_WINDOW_SIZE: Vector2i = Vector2i(1280, 720)

var _windowed_size: Vector2i = DEFAULT_WINDOW_SIZE
var _windowed_position: Vector2i = Vector2i.ZERO
var _has_windowed_position: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size_changed.connect(_fit_picture)
	_open_wide()
	_fit_picture()
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		_remember_window_geometry()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo:
			var is_f11: bool = key_event.keycode == KEY_F11
			var is_alt_enter: bool = (key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER) and key_event.alt_pressed
			if is_f11 or is_alt_enter:
				toggle_fullscreen()
				get_viewport().set_input_as_handled()


func is_fullscreen() -> bool:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func toggle_fullscreen() -> void:
	set_fullscreen(not is_fullscreen())


func set_fullscreen(enabled: bool) -> void:
	if enabled:
		if not is_fullscreen():
			_remember_window_geometry()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(_windowed_size)
		if _has_windowed_position:
			DisplayServer.window_set_position(_windowed_position)
	screen_mode_changed.emit(enabled)


## Narrower windows keep their black bars, wider ones show more.
func _fit_picture() -> void:
	var window: Window = get_window()
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP_HEIGHT if WideLayout.is_wide(Vector2(window.size)) else Window.CONTENT_SCALE_ASPECT_KEEP


## On an ultrawide screen the first window already has the shape of the screen.
func _open_wide() -> void:
	if DisplayServer.get_name() == "headless" or Engine.is_embedded_in_editor() or DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		return
	var area: Rect2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if not WideLayout.is_ultrawide(Vector2(area.size)):
		return
	var size: Vector2i = WideLayout.window_for(area.size)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(area.position + (area.size - size) / 2)


func _remember_window_geometry() -> void:
	var current_size: Vector2i = DisplayServer.window_get_size()
	if current_size.x > 0 and current_size.y > 0:
		_windowed_size = current_size
	_windowed_position = DisplayServer.window_get_position()
	_has_windowed_position = true
