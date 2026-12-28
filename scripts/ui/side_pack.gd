class_name SidePack
extends Control

## The backpack that stays open beside the game on wide screens.

signal used(item_id: String)
signal changed

const MARGIN: float = 14.0

var _backpack: Backpack = null
## Catches the mouse while the backpack must not be used.
var _lid: Control = Control.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_lid.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_lid)
	hide()


func show_state(state: GameState) -> void:
	if _backpack != null:
		_backpack.queue_free()
	_backpack = Backpack.new(state, true)
	_backpack.used.connect(func(id: String) -> void: used.emit(id))
	_backpack.changed.connect(func() -> void: changed.emit())
	_backpack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(MARGIN))
	add_child(_backpack)
	move_child(_lid, -1)


## While something else is open, the backpack can be read but not touched.
func set_usable(usable: bool) -> void:
	if _backpack == null or _lid.visible == not usable:
		return
	_lid.visible = not usable
	_backpack.modulate = Color.WHITE if usable else Color(0.62, 0.62, 0.62)


func refresh() -> void:
	if _backpack != null and visible:
		_backpack.sync()


func _draw() -> void:
	UiKit.draw_metal(self, Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(0, 0, 4, size.y), UiKit.METAL_DARK)
