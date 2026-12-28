class_name ActionMenu
extends PanelContainer

## Small column of actions next to the mouse, opened with the right button.

signal picked(action: String)


func _init(title: String, actions: Array[Dictionary], at: Vector2) -> void:
	add_theme_stylebox_override("panel", UiKit.metal_box(8))
	var column: VBoxContainer = UiKit.column(4)
	add_child(column)
	column.add_child(UiKit.headline(title, 19))
	for entry: Dictionary in actions:
		var id: String = entry["id"]
		var button: Button = UiKit.button(str(entry["text"]), func() -> void:
			picked.emit(id)
			queue_free())
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 17)
		column.add_child(button)
	position = at + Vector2(12, -20)
	ready.connect(func() -> void: position = position.clamp(Vector2.ZERO, (get_parent_area_size() - Vector2(0, InterfaceBar.BAR_HEIGHT) - get_combined_minimum_size()).max(Vector2.ZERO)))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not get_global_rect().has_point(event.position):
		get_viewport().set_input_as_handled()
		queue_free()
