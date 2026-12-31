class_name LevelNotice
extends Control

## Tells the player about a new level: a large banner when it happens, and a glowing
## button that stays in the corner until all points and perks are used.

signal opened

const BANNER_TIME: float = 3.2

var _button: Button = null
var _button_title: Label = UiKit.headline("", 24)
var _button_text: Label = UiKit.label("", 20, UiKit.PAPER)
var _banner: PanelContainer = UiKit.panel(UiKit.box(Color(0.07, 0.06, 0.03, 0.94), UiKit.AMBER, 3, 18))
var _banner_title: Label = UiKit.headline("", 60)
var _banner_text: Label = UiKit.label("", 26, UiKit.PAPER)
var _state: GameState = null
var _level: int = 0
var _waiting: bool = false
var _time: float = 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button = UiKit.button("", func() -> void: opened.emit())
	KeyMap.watch(_button, func() -> void: _button.tooltip_text = KeyMap.fill(Language.t("Werte öffnen ({key:character})")))
	_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_button.offset_left = -326
	_button.offset_right = -12
	_button.offset_top = 12
	_button.offset_bottom = 108
	_button_title.position = Vector2(14, 6)
	_button_text.position = Vector2(14, 38)
	for label: Label in [_button_title, _button_text]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_button.add_child(label)
	UiKit.light_up(_button, true)
	add_child(_button)
	var column: VBoxContainer = UiKit.column(4)
	for label: Label in [_banner_title, _banner_text]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(label)
	_banner.add_child(column)
	_banner.custom_minimum_size = Vector2(560, 150)
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.offset_left = -280
	_banner.offset_right = 280
	_banner.offset_top = 150
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner)
	_banner.hide()
	_button.hide()


## What is still to be chosen, one line each. Empty if everything is spent.
static func open_choices(state: GameState) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var points: int = int(state.hero["points"])
	var perks: int = int(state.hero["perk_picks"])
	if perks > 0 and not state.available_perks().is_empty():
		out.append(Language.t("Neue Eigenheit wählen!") if perks == 1 else Language.t("%d neue Eigenheiten wählen!") % perks)
	if points > 0:
		out.append((Language.t("%d Punkt verteilen") if points == 1 else Language.t("%d Punkte verteilen")) % points)
	return out


## Call after every change. A higher level than last time starts the banner, as soon as
## no window or conversation covers the map.
func refresh(state: GameState, fighting: bool, covered: bool) -> void:
	if state != _state:
		_state = state
		_level = state.level()
	_waiting = _waiting or state.level() > _level
	_level = state.level()
	var choices: PackedStringArray = open_choices(state)
	_button.visible = not choices.is_empty() and not fighting
	_button_title.text = Language.t("▲ Stufe %d") % state.level()
	_button_text.text = "\n".join(choices)
	if _waiting and not covered:
		_waiting = false
		_celebrate(_level, choices)


func _celebrate(level: int, choices: PackedStringArray) -> void:
	_banner_title.text = Language.t("STUFE %d") % level
	_banner_text.text = KeyMap.fill(Language.t("Du lebst noch und hast daraus gelernt.\n%s\nTaste {key:character}")) % "  ·  ".join(choices)
	_banner.modulate.a = 0.0
	_banner.show()
	var tween: Tween = create_tween()
	tween.tween_property(_banner, "modulate:a", 1.0, 0.25)
	tween.tween_interval(BANNER_TIME)
	tween.tween_property(_banner, "modulate:a", 0.0, 0.5)
	tween.tween_callback(_banner.hide)


func _process(delta: float) -> void:
	_time += delta
	_button.modulate = Color.WHITE.lerp(Color(1.45, 1.3, 0.95), 0.5 + 0.5 * sin(_time * 4.0))
