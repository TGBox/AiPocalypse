class_name ChapterCard
extends Control

## Announces a new chapter of the main quest across the picture, like the title of an old film.

const SHOW_TIME: float = 4.2
const HEIGHT: float = 190.0

var _number: Label = UiKit.label("", 24, UiKit.PAPER)
var _title: Label = UiKit.headline("", 50)
var _text: Label = UiKit.wrapped("", 24, UiKit.PAPER)
var _tween: Tween = null


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = UiKit.column(4)
	column.set_anchors_preset(Control.PRESET_CENTER_TOP)
	column.custom_minimum_size = Vector2(900, HEIGHT)
	column.offset_left = -450
	column.offset_right = 450
	column.offset_top = 336
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for label: Label in [_number, _title, _text]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)
	add_child(column)
	hide()


## Call after every change. Shows the card once per chapter, as soon as the map is visible.
func refresh(state: GameState, covered: bool) -> void:
	var chapter: Dictionary = QuestGuide.chapter(state, GameState.MAIN_QUEST)
	if covered or chapter.is_empty() or state.quest_state(GameState.MAIN_QUEST) == "done" or int(state.counters.get("kapitel", 0)) >= int(chapter["page"]):
		return
	state.counters["kapitel"] = int(chapter["page"])
	_number.text = Language.t("Kapitel %d") % chapter["number"]
	_title.text = str(chapter["title"])
	_text.text = str(chapter["text"])
	AudioManager.play("knell")
	if _tween != null:
		_tween.kill()
	modulate.a = 0.0
	show()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.5)
	_tween.tween_interval(SHOW_TIME)
	_tween.tween_property(self, "modulate:a", 0.0, 0.8)
	_tween.tween_callback(hide)


func _draw() -> void:
	draw_rect(Rect2(0, 320, size.x, HEIGHT), Color(0.02, 0.02, 0.015, 0.86))
	for y: float in [320.0, 320.0 + HEIGHT]:
		draw_line(Vector2(0, y), Vector2(size.x, y), UiKit.AMBER, 2.0)
