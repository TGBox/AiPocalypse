class_name SlideShow
extends Control

## Narrated pictures for the opening and the ending.

signal finished

const LETTERS_PER_SECOND: float = 38.0
const FRAME: Rect2 = Rect2(240, 40, 800, 450)

var _slides: Array = []
var _index: int = 0
var _shown: float = 0.0
var _time: float = 0.0
var _text: Label = null
## Holds the slide in the middle of wide screens.
var _stage: Control = Control.new()
var _picture: Control = Control.new()


func _init(slides: Array) -> void:
	_slides = slides
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.center(_stage, WideLayout.BASE)
	_stage.resized.connect(queue_redraw)
	_stage.item_rect_changed.connect(queue_redraw)
	add_child(_stage)
	_picture.position = FRAME.position
	_picture.size = FRAME.size
	_picture.clip_contents = true
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.draw.connect(_draw_picture)
	_stage.add_child(_picture)
	_text = UiKit.wrapped("", 27, Color(0.92, 0.84, 0.62))
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.position = Vector2(170, 520)
	_text.size = Vector2(940, 170)
	_stage.add_child(_text)
	_show()


func _show() -> void:
	_text.text = str(_slides[_index]["text"])
	_text.visible_characters = 0
	_shown = 0.0


func _process(delta: float) -> void:
	_time += delta
	_shown += delta * LETTERS_PER_SECOND
	var before: int = _text.visible_characters
	_text.visible_characters = mini(int(_shown), _text.text.length())
	if _text.visible_characters != before and _text.visible_characters % 3 == 0:
		AudioManager.play("type")
	_picture.queue_redraw()


func advance() -> void:
	if _text.visible_characters < _text.text.length():
		_shown = _text.text.length()
		return
	_index += 1
	if _index >= _slides.size():
		finished.emit()
		queue_free()
		return
	_show()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		advance()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			_index = _slides.size() - 1
			_shown = _text.text.length()
			_text.visible_characters = _text.text.length()
		advance()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.02))
	draw_set_transform(_stage.position)
	draw_rect(FRAME.grow(6), Color(0.20, 0.16, 0.11))
	draw_string(UiKit.body_font(), Vector2(940, 706), Language.t("Klick: weiter   Esc: überspringen"), HORIZONTAL_ALIGNMENT_RIGHT, 320, 16, Color(0.45, 0.40, 0.30))


func _draw_picture() -> void:
	SlideArt.draw(_picture, Rect2(Vector2.ZERO, FRAME.size), str(_slides[mini(_index, _slides.size() - 1)].get("art", "")), _time)
	for y: int in range(0, int(FRAME.size.y), 3):
		_picture.draw_line(Vector2(0, y), Vector2(FRAME.size.x, y), Color(0, 0, 0, 0.18), 1.0)
