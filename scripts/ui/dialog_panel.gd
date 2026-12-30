class_name DialogPanel
extends Control

## Conversation screen: talking head on top, answers on a green monitor below.

signal chosen(option: Dictionary)

var _portrait: Portrait = Portrait.new()
var _name: Label = null
var _text: RichTextLabel = RichTextLabel.new()
var _options: VBoxContainer = UiKit.column(2)
var _notice: Label = null
var _visible_options: Array[Dictionary] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var frame: PanelContainer = UiKit.panel(UiKit.metal_box(16))
	UiKit.center(frame, Vector2(1040, 688))
	add_child(frame)
	var column: VBoxContainer = UiKit.column(10)
	frame.add_child(column)
	var upper: HBoxContainer = UiKit.row(14)
	column.add_child(upper)
	var head: PanelContainer = UiKit.panel(UiKit.box(UiKit.METAL_DARK, UiKit.METAL_LIGHT, 3, 5))
	_portrait.custom_minimum_size = Vector2(262, 318)
	head.add_child(_portrait)
	upper.add_child(head)
	var speech: PanelContainer = UiKit.panel(UiKit.screen_box(16))
	speech.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upper.add_child(speech)
	var words: VBoxContainer = UiKit.column(6)
	speech.add_child(words)
	_name = UiKit.headline("", 26)
	words.add_child(_name)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("normal_font_size", 25)
	_text.add_theme_color_override("default_color", Color(0.74, 1.0, 0.76))
	words.add_child(_text)
	var answers: PanelContainer = UiKit.panel(UiKit.screen_box(14))
	answers.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(answers)
	answers.add_child(UiKit.scroll(_options))
	var footer: HBoxContainer = UiKit.row()
	_notice = UiKit.wrapped("", 21, UiKit.AMBER)
	_notice.max_lines_visible = 2
	footer.add_child(_notice)
	footer.add_child(UiKit.label(Language.t("Tasten 1 bis 9 antworten"), 19, Color(0.70, 0.64, 0.50)))
	column.add_child(footer)


func show_node(speaker: String, look: Dictionary, node: Dictionary, state: GameState, part: String = "start") -> void:
	if not visible:
		_notice.text = ""
	show()
	_name.text = speaker
	_portrait.show_look(look, part)
	_text.text = Fate.line(state, node).replace("{name}", str(state.hero["name"])).replace("{ahn}", str(state.ancestor.get("name", "")))
	_text.scroll_to_line(0)
	_portrait.talking = clampf(_text.text.length() / 45.0, 1.0, 5.0) if "“" in _text.text else 0.0
	UiKit.clear(_options)
	_visible_options.clear()
	for raw: Variant in node["options"]:
		var option: Dictionary = raw as Dictionary
		if state.option_visible(option):
			_add_option(option, state)


func words() -> String:
	return _text.text


## What the last answer has changed. The message monitor is hidden behind this panel.
func notice(text: String) -> void:
	if text != "":
		_notice.text = text if _notice.text == "" else _notice.text + "  " + text


func _add_option(option: Dictionary, state: GameState) -> void:
	_visible_options.append(option)
	var tag: String = ""
	if option.has("skill"):
		tag = "[%s %d] " % [Language.t(Rules.SKILLS[option["skill"]]["name"]), int(option["min"])]
	elif state.option_price(option) > 0:
		tag = "[%d %s] " % [state.option_price(option), Language.t("Bon") if state.option_price(option) == 1 else Language.t("Bons")]
	elif option.has("needs"):
		tag = "[%s] " % state.needs_text(option["needs"])
	var allowed: bool = state.option_allowed(option)
	var line: String = "%d. %s%s" % [_visible_options.size(), tag, option["text"]]
	if not allowed and option.has("skill"):
		line += Language.t(" (du hast %d)") % state.skill(str(option["skill"]))
	var color: Color = UiKit.AMBER if option.has("skill") else UiKit.GREEN
	var button: Button = UiKit.screen_button(line, func() -> void:
		_notice.text = ""
		chosen.emit(option), color, 25)
	button.disabled = not allowed
	_options.add_child(button)


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or event.is_echo():
		return
	var index: int = (event as InputEventKey).keycode - KEY_1
	if index >= 0 and index < _options.get_child_count():
		var button: Button = _options.get_child(index) as Button
		if not button.disabled:
			get_viewport().set_input_as_handled()
			button.pressed.emit()
