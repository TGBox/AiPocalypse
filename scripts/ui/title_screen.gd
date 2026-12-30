class_name TitleScreen
extends Control

## Main menu. A metal plate on the left, the picture gets the rest.

signal new_game
signal continue_game
signal load_game
signal help_requested
signal quit_game
signal language_changed

const PLATE: Rect2 = Rect2(60, 252, 400, 392)
const ENTRY: Vector2 = Vector2(352, 54)
const TITLE_SIZE: int = 128
const NOTICE_WIDTH: float = 320.0
const NOTICE_TIME: float = 11.0
## SPATZ speaks to everybody who does not play yet.
const NOTICES: Array[String] = [
	"Wir trauern um dich. Bitte sieh nach, ob du es bist.",
	"Der Friedhof hat ab heute auch sonntags offen. Kommen musst du trotzdem selbst.",
	"Atmen ist eine Angewohnheit. Man kann damit aufhören.",
	"Deine Grabrede ist fertig. Sie ist kurz, aber es kam ja auch wenig vor.",
	"Gefunden: ein Finger, links, gepflegt. Abzuholen im Rathaus.",
	"Dein Kranz steht schon vor der Tür. Er hat Wasser bekommen. Du nicht.",
	"Heute im Angebot: zwei Särge zum Preis von einem. Bring jemanden mit, den du magst.",
	"Wer das liest, lebt noch. Wir kümmern uns darum.",
]

var _time: float = 0.0
var _title: Control = Control.new()
var _plate: Control = Control.new()
var _notice: Label = null
var _notice_index: int = 0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(TitleArt.new())
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.draw.connect(_draw_title)
	add_child(_title)
	_build_plate()
	_build_notice()
	_build_languages()
	AudioManager.play_music("titel")


func _build_plate() -> void:
	_plate.position = PLATE.position
	_plate.size = PLATE.size
	_plate.draw.connect(func() -> void:
		_plate.draw_rect(Rect2(Vector2(6, 8), PLATE.size), Color(0, 0, 0, 0.45))
		UiKit.draw_metal(_plate, Rect2(Vector2.ZERO, PLATE.size)))
	add_child(_plate)
	var latest: int = SaveStore.latest()
	var column: VBoxContainer = UiKit.column(8)
	column.position = (PLATE.size - Vector2(ENTRY.x, 0)) / 2.0 * Vector2(1, 0) + Vector2(0, 24)
	column.size = Vector2(ENTRY.x, PLATE.size.y - 48)
	_plate.add_child(column)
	var buttons: Array[Button] = []
	for entry: Array in [[Language.t("Weiterspielen"), continue_game, latest >= 0], [Language.t("Neues Spiel"), new_game, true], [Language.t("Laden"), load_game, latest >= 0], [Language.t("Steuerung"), help_requested, true], [Language.t("Beenden"), quit_game, true]]:
		var button: Button = _entry(entry[0], entry[1])
		button.disabled = not entry[2]
		column.add_child(button)
		if entry[2]:
			buttons.append(button)
	var saved: Label = UiKit.label(SaveStore.describe(latest) if latest >= 0 else Language.t("Noch kein Spielstand. Noch lebt niemand."), 20, UiKit.GREEN)
	saved.clip_text = true
	saved.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var monitor: PanelContainer = UiKit.panel(UiKit.screen_box(7))
	monitor.add_child(saved)
	column.add_child(monitor)
	UiKit.keep_size(_plate) # Large enough already.
	# The keyboard starts on the first entry that can be used.
	ready.connect(buttons[0].grab_focus)


func _entry(text: String, target: Signal) -> Button:
	var button: Button = UiKit.button(text, func() -> void: target.emit())
	button.custom_minimum_size = ENTRY
	button.focus_mode = Control.FOCUS_ALL
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	UiKit.size_text(button, 32)
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style: StyleBoxFlat = UiKit.box(Color(0.10, 0.08, 0.07, 0.55), Color(0, 0, 0, 0), 0, 6)
		style.content_margin_left = 26
		match state:
			"hover", "focus":
				style.bg_color = Color(0.52, 0.33, 0.12, 0.85 if state == "hover" else 0.45)
				style.border_color = UiKit.AMBER
				style.border_width_left = 8
			"pressed":
				style.bg_color = Color(0.05, 0.04, 0.03, 0.9)
			"disabled":
				style.bg_color = Color(0.10, 0.08, 0.07, 0.25)
		button.add_theme_stylebox_override(state, style)
	button.mouse_entered.connect(func() -> void:
		if not button.disabled:
			button.grab_focus())
	return button


## A mourning card in the upper right corner that keeps changing its text.
func _build_notice() -> void:
	var style: StyleBoxFlat = UiKit.box(Color(0.80, 0.74, 0.60, 0.94), Color(0.10, 0.08, 0.07), 5, 14)
	var card: PanelContainer = UiKit.panel(style)
	card.custom_minimum_size.x = NOTICE_WIDTH
	card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.offset_left = -NOTICE_WIDTH - 36
	card.offset_right = -36
	card.offset_top = 40
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lines: VBoxContainer = UiKit.column(2)
	card.add_child(lines)
	lines.add_child(UiKit.headline(Language.t("SPATZ gibt bekannt"), 22, Color(0.36, 0.09, 0.06)))
	_notice = UiKit.wrapped("", 22, Color(0.13, 0.10, 0.08))
	lines.add_child(_notice)
	add_child(card)
	_notice_index = randi() % NOTICES.size()
	_notice.text = Language.t(NOTICES[_notice_index])


func _build_languages() -> void:
	var picker: LanguagePicker = LanguagePicker.new()
	picker.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	picker.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	picker.grow_vertical = Control.GROW_DIRECTION_BEGIN
	picker.offset_left = -36
	picker.offset_right = -36
	picker.offset_top = -28
	picker.offset_bottom = -28
	picker.changed.connect(func() -> void: language_changed.emit())
	add_child(picker)


func _process(delta: float) -> void:
	var before: float = _time
	_time += delta
	if floori(before / NOTICE_TIME) != floori(_time / NOTICE_TIME):
		_notice_index = (_notice_index + 1) % NOTICES.size()
		_notice.text = Language.t(NOTICES[_notice_index])
	_title.queue_redraw()


## The machine has bitten the I out of the word, that is why it glows on its own.
func _draw_title() -> void:
	var font: Font = UiKit.head_font()
	var at: Vector2 = Vector2(56, 160)
	var weak: float = 0.45 if fmod(_time, 5.3) < 0.09 or fmod(_time + 0.2, 5.3) < 0.05 else 1.0
	for part: Array in [["A", UiKit.AMBER, 1.0], ["(I)", UiKit.RED, weak], ["POCALYPSE", UiKit.AMBER, 1.0]]:
		var color: Color = part[1]
		var width: float = font.get_string_size(part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
		if color == UiKit.RED:
			_title.draw_string_outline(font, at, part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, 34, Color(color, 0.16 * float(part[2])))
		_title.draw_string_outline(font, at + Vector2(3, 5), part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, 16, Color(0.05, 0.03, 0.03))
		_title.draw_string(font, at + Vector2(0, 3), part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, color.darkened(0.5))
		_title.draw_string(font, at, part[0], HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, color.darkened(1.0 - float(part[2])))
		at.x += width
	_title.draw_rect(Rect2(62, 180, at.x - 66, 3), Color(UiKit.AMBER, 0.6))
	_title.draw_string_outline(font, Vector2(62, 219), Language.t("Ein Rollenspiel für Hinterbliebene"), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 8, Color(0.05, 0.03, 0.03, 0.8))
	_title.draw_string(font, Vector2(62, 219), Language.t("Ein Rollenspiel für Hinterbliebene"), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, UiKit.PAPER)
	_title.draw_string(UiKit.body_font(), Vector2(62, 698), Language.t("Version %s. In Ulm, um Ulm und unter Ulm herum.") % ProjectSettings.get_setting("application/config/version"), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(UiKit.PAPER, 0.75))
