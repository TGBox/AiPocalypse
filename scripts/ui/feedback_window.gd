class_name FeedbackWindow
extends GameWindow

## Asks a tester what happened and packs it into a file. The game below stands still meanwhile.

const PICTURE_WIDTH: float = 440.0

var _picture: Image = null
var _state: GameState = null
var _report: Dictionary = {}
var _kind: String = Feedback.KINDS[0]
var _kinds: Array[Button] = []
var _words: TextEdit = TextEdit.new()
var _with_picture: CheckBox = CheckBox.new()
var _result: Label = UiKit.wrapped("", 21, UiKit.AMBER)
var _pack: Button = null


func _init(picture: Image, state: GameState, report: Dictionary) -> void:
	super(Language.t("Feedback"), Vector2(1040, 600))
	process_mode = Node.PROCESS_MODE_ALWAYS
	_picture = picture
	_state = state
	_report = report
	var row: HBoxContainer = UiKit.row(8)
	content.add_child(row)
	for kind: String in Feedback.KINDS:
		var button: Button = UiKit.button(Language.t(kind), _choose.bind(kind))
		row.add_child(button)
		_kinds.append(button)
	var halves: HBoxContainer = UiKit.row(14)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(halves)
	halves.add_child(_build_words())
	halves.add_child(_build_picture())
	var footer: HBoxContainer = UiKit.row(10)
	content.add_child(footer)
	_pack = UiKit.button(Language.t("In eine Datei packen"), _write)
	footer.add_child(_pack)
	footer.add_child(UiKit.button(Language.t("Ordner öffnen"), Feedback.open_folder))
	_result.max_lines_visible = 2
	footer.add_child(_result)
	_choose(_kind)
	ready.connect(func() -> void:
		get_tree().paused = true
		_words.grab_focus())
	tree_exiting.connect(func() -> void: get_tree().paused = false)


func _build_words() -> Control:
	var column: VBoxContainer = UiKit.column(8)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_words.placeholder_text = Language.t("Was ist passiert, und was hättest du erwartet?")
	_words.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_words.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_words.add_theme_font_size_override("font_size", 23)
	_words.add_theme_color_override("font_color", UiKit.GREEN)
	_words.add_theme_color_override("font_placeholder_color", UiKit.GREEN_DIM)
	_words.add_theme_color_override("caret_color", UiKit.GREEN)
	for style: String in ["normal", "focus"]:
		_words.add_theme_stylebox_override(style, UiKit.screen_box(10))
	column.add_child(_words)
	column.add_child(UiKit.wrapped(Language.t("In die Datei kommen deine Notiz, der Spielstand, das Bild und was für ein Rechner das ist. Dein Name steht nicht darin, außer du hast deine Figur so genannt. Verschickt wird nichts, das machst du selbst."), 19, UiKit.PAPER))
	return column


func _build_picture() -> Control:
	var column: VBoxContainer = UiKit.column(8)
	_with_picture.text = Language.t("Bild beilegen")
	_with_picture.focus_mode = Control.FOCUS_NONE
	_with_picture.button_pressed = _picture != null
	_with_picture.disabled = _picture == null
	if _picture != null:
		var view: TextureRect = TextureRect.new()
		view.texture = ImageTexture.create_from_image(_picture)
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		view.custom_minimum_size = Vector2(PICTURE_WIDTH, PICTURE_WIDTH * _picture.get_height() / _picture.get_width())
		_with_picture.toggled.connect(func(on: bool) -> void: view.modulate.a = 1.0 if on else 0.2)
		column.add_child(view)
	column.add_child(_with_picture)
	return column


func _choose(kind: String) -> void:
	_kind = kind
	for index: int in _kinds.size():
		UiKit.light_up(_kinds[index], Feedback.KINDS[index] == kind)


func _write() -> void:
	var path: String = Feedback.pack(_kind, _words.text, _picture if _with_picture.button_pressed else null, _state, _report.get("situation", {}), _report.get("lines", ""))
	if path == "":
		_result.text = Language.t("Das ging nicht. Vielleicht ist die Platte voll oder beleidigt.")
		return
	_pack.disabled = true
	_result.text = Language.t("Liegt im Ordner: %s") % path.get_file()


## Everything typed belongs to the note, except for the way out.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()
