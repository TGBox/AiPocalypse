class_name FigurePreview
extends Control

## The hero as the map shows them, enlarged, to be turned around and set walking.

const ZOOM: float = 3.5
const FACINGS: Array[int] = [1, 4, 3, 0]

var _unit: Unit = Unit.new()
var _view: UnitView = null
var _turned: int = 0


func _init() -> void:
	custom_minimum_size = Vector2(130, 170)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_unit.is_hero = true
	_unit.max_hp = 1
	_unit.hp = 1
	_unit.equip("fists")
	_unit.facing = FACINGS[0]
	_view = UnitView.create(_unit)
	_view.scale = Vector2.ONE * ZOOM
	_view.detail = ZOOM
	add_child(_view)
	resized.connect(func() -> void: _view.position = Vector2(size.x / 2.0, size.y - 22.0))


func show_look(look: Dictionary) -> void:
	_unit.look = look


func turn() -> void:
	_turned = (_turned + 1) % FACINGS.size()
	_unit.facing = FACINGS[_turned]


func toggle_walk() -> void:
	_view.walking = not _view.walking


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.20, 0.19, 0.16))
	for i: int in 5:
		draw_line(Vector2(0, size.y - 6.0 - i * 9.0), Vector2(size.x, size.y - 6.0 - i * 9.0), Color(0.28, 0.26, 0.21), 1.0)
