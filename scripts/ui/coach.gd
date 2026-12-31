class_name Coach
extends Control

## A note at the edge of the screen: one thing worth knowing, the keys for it and the shoe it comes from.
## Nothing stops for it. It goes away by itself or with a click.

signal silenced

const WIDTH: float = 344.0
const TOP: float = 122.0
const MARGIN: float = 12.0
const STAY: float = 26.0
const SLIDE: float = 0.35

## Something larger is open. Only lessons about just that are shown over it.
var covered: bool = false

var _over: bool = false
var _panel: PanelContainer = UiKit.panel(UiKit.box(Color(0.09, 0.08, 0.05, 0.96), UiKit.AMBER, 2, 10))
var _from: Label = UiKit.label("", 18, UiKit.GREEN)
var _title: Label = UiKit.headline("", 24)
var _text: Label = UiKit.wrapped("", 20, UiKit.PAPER)
var _keys: HFlowContainer = HFlowContainer.new()
var _face: Portrait = Portrait.new()
var _queue: Array[String] = []
var _left: float = 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.custom_minimum_size.x = WIDTH
	_panel.offset_left = -WIDTH - MARGIN
	_panel.offset_right = -MARGIN
	_panel.offset_top = TOP
	_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_panel.tooltip_text = Language.t("Klick: verstanden")
	_panel.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			dismiss())
	add_child(_panel)
	var column: VBoxContainer = UiKit.column(8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(column)
	var head: HBoxContainer = UiKit.row(10)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(head)
	_face.custom_minimum_size = Vector2(82, 100)
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.show_look({"scene": DailyScenes.SHOE})
	head.add_child(_face)
	var words: VBoxContainer = UiKit.column(2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_child(_from)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(_title)
	head.add_child(words)
	column.add_child(_text)
	_keys.add_theme_constant_override("h_separation", 6)
	_keys.add_theme_constant_override("v_separation", 6)
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_keys)
	var quiet: Button = UiKit.button(Language.t("Ruhe im Schuh"), func() -> void:
		Lessons.choose(false)
		_queue.clear()
		dismiss()
		silenced.emit(), KeyMap.fill(Language.t("Keine Ratschläge mehr. In der Hilfe ({key:help}) lässt sich das zurücknehmen.")))
	UiKit.size_text(quiet, 18)
	var clear: Button = UiKit.button(Language.t("Verstanden"), dismiss)
	UiKit.size_text(clear, 18)
	var answers: HBoxContainer = UiKit.row(8)
	answers.alignment = BoxContainer.ALIGNMENT_END
	answers.add_child(quiet)
	answers.add_child(clear)
	column.add_child(answers)
	_panel.hide()


## Shows a lesson now, or after the one that is still being read. Every one comes up only once.
func teach(state: GameState, id: String) -> void:
	if state == null or not Lessons.is_due(state, id):
		return
	Lessons.remember(state, id)
	_queue.append(id)
	if _left <= 0.0:
		_next()


## Something more urgent has come up than whatever is being read.
func interrupt() -> void:
	_queue.clear()
	_left = 0.0
	_panel.hide()


func dismiss() -> void:
	_left = 0.0
	_panel.hide()
	_next()


func is_talking() -> bool:
	return _left > 0.0


func _next() -> void:
	if _queue.is_empty():
		return
	var lesson: Dictionary = Lessons.all()[_queue.pop_front()]
	_from.text = str(lesson.get("from", Language.t("Nummer drei rät:")))
	_title.text = str(lesson["title"])
	_text.text = KeyMap.fill(str(lesson["text"]))
	UiKit.clear(_keys)
	for key: String in lesson["keys"]:
		_keys.add_child(_key_cap(KeyMap.fill(key)))
	_over = lesson.get("over", false)
	_left = STAY
	_panel.show()
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, SLIDE)
	AudioManager.play("click")


## Looks like something that can be pressed.
static func _key_cap(key: String) -> PanelContainer:
	var style: StyleBoxFlat = UiKit.box(UiKit.PAPER, Color(0.55, 0.48, 0.34), 2, 6)
	style.border_width_bottom = 5
	style.set_corner_radius_all(4)
	var cap: PanelContainer = UiKit.panel(style)
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.add_child(UiKit.label(key, 19, Color(0.12, 0.10, 0.07)))
	return cap


func _process(delta: float) -> void:
	_panel.visible = _left > 0.0 and (_over or not covered)
	if not _panel.visible:
		return
	var width: float = WIDTH * TextSize.factor() # Large letters grow sideways, because the compass is below.
	_panel.custom_minimum_size.x = width
	_panel.offset_left = -width - MARGIN
	_panel.size.y = 0.0 # Shrinks to whatever the text needs.
	_left -= delta
	if _left <= 0.0:
		dismiss()
