class_name GameWindow
extends Control

## Base of all windows above the map: shaded background, metal frame, title, close button.

signal closed

var content: VBoxContainer = UiKit.column(10)


func _init(title: String, window_size: Vector2, closable: bool = true) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var frame: PanelContainer = UiKit.panel(UiKit.metal_box(16))
	frame.position = (Vector2(1280, 720) - window_size) / 2.0
	frame.size = window_size
	add_child(frame)
	var column: VBoxContainer = UiKit.column(10)
	frame.add_child(column)
	var header: HBoxContainer = UiKit.row()
	var caption: Label = UiKit.headline(title, 30)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(caption)
	if closable:
		header.add_child(UiKit.button("Schließen", close))
	column.add_child(header)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(content)


func close() -> void:
	closed.emit()
	queue_free()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()


## Monitor with a scrolling column inside. Returns the column.
static func add_monitor(parent: Container, stretch: float = 1.0) -> VBoxContainer:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(12))
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen.size_flags_stretch_ratio = stretch
	parent.add_child(screen)
	var column: VBoxContainer = UiKit.column(3)
	screen.add_child(UiKit.scroll(column))
	return column
