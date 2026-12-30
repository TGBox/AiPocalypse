class_name InterfaceBar
extends Control

## The metal bar at the bottom: messages, windows, weapon, life, water and turn buttons.

signal action(name: String)

const BAR_HEIGHT: float = 150.0
const LOG_LINES: int = 60
const VISIBLE_LINES: int = 5
const LOG_SIZE: int = 21
const LOG_WIDTH: float = 414.0

## Everything right of the messages. Keeps its shape, a wider bar only gets a wider monitor.
var _fixed: Control = Control.new()
var _monitor: PanelContainer = UiKit.panel(UiKit.screen_box(8))
var _log: RichTextLabel = RichTextLabel.new()
var _buttons: Dictionary = {}
var _hp: Label = null
var _hp_meter: Meter = null
var _evasion: Label = null
var _weapon_name: Label = null
var _weapon_mode: Label = null
var _weapon_icon: ItemIcon = null
var _weapon_button: Button = null
var _reload: Button = null
var _clock: Label = null
var _water: Label = null
var _water_meter: Meter = null
var _level_box: VBoxContainer = null
var _level: Label = null
var _level_meter: Meter = null
var _combat_box: VBoxContainer = null
var _end_turn: Button = null
var _ap: int = 0
var _max_ap: int = 0
var _in_combat: bool = false
var _hero_turn: bool = false
var _points_free: bool = false
var _lines: Array[String] = []
var _weather: String = "klar"
var _dark: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -BAR_HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fixed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fixed.size = Vector2(WideLayout.BASE.x, BAR_HEIGHT)
	add_child(_fixed)
	resized.connect(_stretch)
	_build_log()
	_build_buttons()
	_build_weapon()
	_build_life()
	_build_clock()
	UiKit.keep_size(_fixed)


## The monitor is exactly as high as its lines, so none of them is ever cut in half.
func _build_log() -> void:
	_monitor.position = Vector2(22, 12)
	add_child(_monitor)
	_log.scroll_following = true
	_log.bbcode_enabled = true
	UiKit.size_text(_log, LOG_SIZE, true, &"normal_font_size")
	_log.add_theme_constant_override("line_separation", 0)
	_monitor.add_child(_log)
	_log.theme_changed.connect(_fit_log)
	_fit_log()


func _fit_log() -> void:
	var room: float = UiKit.body_font().get_height(LOG_SIZE) * VISIBLE_LINES
	var line_height: float = UiKit.body_font().get_height(TextSize.text(LOG_SIZE))
	_monitor.size = Vector2(_monitor.size.x if _monitor.size.x > LOG_WIDTH else LOG_WIDTH, line_height * floorf(room / line_height) + 16)


func _stretch() -> void:
	var extra: float = maxf(0.0, size.x - WideLayout.BASE.x)
	_fixed.position.x = extra
	_monitor.size.x = LOG_WIDTH + extra
	queue_redraw()


func _build_buttons() -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.theme = _low_buttons()
	grid.position = Vector2(446, 12)
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 3)
	for entry: Array in [
		[Language.t("Rucksack"), "inventory", Language.t("Ansehen, anlegen, benutzen")], [Language.t("Werte"), "character", Language.t("Werte und Fertigkeiten")],
		[Language.t("Missionen"), "quests", Language.t("Alle Missionen, wie weit sie sind und welche du verfolgst")], [Language.t("Notizen"), "registry", Language.t("Uhr, Rast, Begleitung, Leute und Chronik")],
		[Language.t("Schleichen"), "sneak", Language.t("Langsamer, leiser, schwerer zu sehen")], [Language.t("Wände"), "walls", Language.t("Hohe Wände flach legen, um in die Ecken zu sehen")],
		[Language.t("Kampf"), "combat", Language.t("Jemanden angreifen, der noch nichts ahnt")], [Language.t("Menü"), "menu", Language.t("Speichern, Laden, Lautstärke, Hilfe")],
	]:
		var id: String = entry[1]
		var button: Button = UiKit.key_button(entry[0], id, func() -> void: action.emit(id), entry[2])
		button.custom_minimum_size = Vector2(112, 30)
		grid.add_child(button)
		_buttons[id] = button
	_fixed.add_child(grid)


## Four rows of buttons fit into the bar only with less air around their words.
func _low_buttons() -> Theme:
	var out: Theme = UiKit.theme()
	for style: String in ["normal", "hover", "pressed", "disabled"]:
		var box: StyleBoxFlat = out.get_stylebox(style, "Button") as StyleBoxFlat
		box.content_margin_top = 2
		box.content_margin_bottom = 2
	return out


func _build_weapon() -> void:
	_weapon_button = UiKit.button("", func() -> void: action.emit("weapon"))
	KeyMap.watch(_weapon_button, func() -> void: _weapon_button.tooltip_text = KeyMap.fill(Language.t("Linksklick: zielen ({key:weapon})\nRechtsklick: Angriffsart wechseln ({key:mode})")))
	_weapon_button.position = Vector2(686, 32)
	_weapon_button.size = Vector2(228, 104)
	_weapon_button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			action.emit("mode"))
	_fixed.add_child(_weapon_button)
	_weapon_name = UiKit.label("", 20, Color(1.0, 0.92, 0.72))
	_weapon_name.position = Vector2(10, 4)
	_weapon_name.size = Vector2(210, 24)
	_weapon_name.clip_text = true
	_weapon_button.add_child(_weapon_name)
	_weapon_icon = ItemIcon.create("fists", Vector2(130, 54))
	_weapon_icon.position = Vector2(49, 25)
	_weapon_icon.size = Vector2(130, 54)
	_weapon_button.add_child(_weapon_icon)
	_weapon_mode = UiKit.label("", 20, UiKit.AMBER)
	_weapon_mode.position = Vector2(10, 79)
	_weapon_button.add_child(_weapon_mode)
	var swap: Button = UiKit.key_button(Language.t("Tauschen"), "swap", func() -> void: action.emit("swap"), Language.t("Zweitwaffe aus dem Gürtel nehmen"))
	swap.position = Vector2(920, 32)
	swap.size = Vector2(92, 50)
	_fixed.add_child(swap)
	_reload = UiKit.key_button(Language.t("Laden|Waffe"), "reload", func() -> void: action.emit("reload"), Language.t("Magazin nachladen"))
	_reload.position = Vector2(920, 86)
	_reload.size = Vector2(92, 50)
	_fixed.add_child(_reload)


func _build_life() -> void:
	var plate: PanelContainer = UiKit.panel(UiKit.screen_box(8))
	plate.position = Vector2(1020, 12)
	plate.size = Vector2(112, 124)
	_fixed.add_child(plate)
	var column: VBoxContainer = UiKit.column(1)
	plate.add_child(column)
	column.add_child(UiKit.label(Language.t("Leben"), 19, UiKit.GREEN))
	_hp = UiKit.label("", 27, UiKit.AMBER)
	column.add_child(_hp)
	_hp_meter = Meter.create(Vector2(90, 12), 1, 1, UiKit.GREEN)
	column.add_child(_hp_meter)
	_evasion = UiKit.label("", 19, UiKit.GREEN)
	_evasion.clip_text = true
	_evasion.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(_evasion)


func _build_clock() -> void:
	var column: VBoxContainer = UiKit.column(2)
	column.position = Vector2(1140, 10)
	column.size.x = 122
	_fixed.add_child(column)
	_clock = UiKit.label("", 21, UiKit.AMBER)
	_clock.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(_clock)
	_water = UiKit.label("", 19, UiKit.PAPER)
	column.add_child(_water)
	_water_meter = Meter.create(Vector2(122, 10), 1, 1, UiKit.WATER)
	column.add_child(_water_meter)
	_level_box = UiKit.column(2)
	_level_box.position = Vector2(1140, 82)
	_level = UiKit.label("", 19, UiKit.PAPER)
	_level_box.add_child(_level)
	_level_meter = Meter.create(Vector2(122, 10), 1, 1, UiKit.AMBER)
	_level_box.add_child(_level_meter)
	_fixed.add_child(_level_box)
	_combat_box = UiKit.column(4)
	_combat_box.position = Vector2(1140, 67)
	_end_turn = UiKit.key_button(Language.t("Zug beenden"), "", func() -> void: action.emit("end_turn"))
	KeyMap.watch(_end_turn, func() -> void: _end_turn.tooltip_text = KeyMap.name_of("end_turn"))
	_end_turn.custom_minimum_size = Vector2(122, 36)
	_combat_box.add_child(_end_turn)
	var leave: Button = UiKit.key_button(Language.t("Aufhören"), "", func() -> void: action.emit("end_combat"), Language.t("Kampf verlassen, wenn niemand in der Nähe ist, oder die Waffe senken, wenn du angefangen hast"))
	leave.custom_minimum_size = Vector2(122, 30)
	UiKit.size_text(leave, 15)
	_combat_box.add_child(leave)
	_fixed.add_child(_combat_box)


func say(text: String, color: Color = UiKit.GREEN) -> void:
	if text == "":
		return
	_lines.append("[color=#%s]• %s[/color]" % [color.to_html(false), text])
	if _lines.size() > LOG_LINES:
		_lines.pop_front()
	_log.text = "\n".join(_lines)


func last_lines() -> Array[String]:
	return _lines


func refresh(hero: Unit, state: GameState, mode_text: String, combat: bool, hero_turn: bool, armed: bool, sneaking: bool) -> void:
	var share: float = float(hero.hp) / hero.max_hp
	var life: Color = UiKit.RED if share < 0.34 else UiKit.AMBER if share < 0.67 else UiKit.GREEN
	_hp.text = "%d/%d" % [hero.hp, hero.max_hp]
	_hp.add_theme_color_override("font_color", life)
	_hp_meter.set_value(hero.hp, hero.max_hp, life)
	var hurt: bool = not state.injuries.is_empty()
	_evasion.text = Wounds.describe(state.injuries) if hurt else Language.t("Ausweich. %d") % hero.evasion
	_evasion.add_theme_color_override("font_color", UiKit.RED if hurt else UiKit.GREEN)
	_evasion.tooltip_text = Language.t("Rasten, ein Wundspray oder der Doktor helfen.") if hurt else Language.t("Zieht Gegnern so viele Prozent vom Treffen ab.")
	_refresh_clock(state)
	_weapon_name.text = str(hero.weapon.get("name", ""))
	_weapon_icon.show_item(hero.weapon_id)
	var ammo: String = ""
	var empty: bool = false
	if hero.weapon.has("ammo"):
		ammo = "  %d/%d (%d)" % [hero.loaded, int(hero.weapon["magazine"]), state.ammo_for(hero.weapon_id)]
		empty = hero.loaded <= 0
	_weapon_mode.text = mode_text + ammo
	_weapon_mode.add_theme_color_override("font_color", UiKit.RED.lightened(0.25) if empty else UiKit.AMBER)
	_reload.disabled = not hero.weapon.has("ammo") or hero.loaded >= int(hero.weapon["magazine"])
	UiKit.light_up(_weapon_button, armed)
	UiKit.light_up(_buttons["sneak"], sneaking)
	UiKit.light_up(_buttons["walls"], WallSight.mode == WallSight.ALWAYS)
	UiKit.light_up(_end_turn, hero_turn)
	_end_turn.disabled = not hero_turn
	_points_free = int(state.hero["points"]) > 0 or int(state.hero["perk_picks"]) > 0
	_ap = hero.ap
	_max_ap = hero.max_ap
	_in_combat = combat
	_hero_turn = hero_turn
	_combat_box.visible = combat
	_level_box.visible = not combat
	queue_redraw()


func _refresh_clock(state: GameState) -> void:
	var days: int = state.water_days_left()
	var flowing: bool = state.flags.has("wasser_fliesst")
	_clock.text = state.clock_text()
	_clock.tooltip_text = Language.t("Wetter: %s") % Atmosphere.describe(state)
	_weather = Atmosphere.weather(state)
	_dark = Atmosphere.is_dark(state.minutes)
	_water.text = Language.t("Wasser: fließt") if flowing else Language.t("Wasser: %d %s") % [days, Language.t("Tag") if days == 1 else Language.t("Tage")]
	_water.add_theme_color_override("font_color", UiKit.RED if days <= 3 and not flowing else UiKit.PAPER)
	_water_meter.set_value(1.0 if flowing else float(days), 1.0 if flowing else 20.0, UiKit.WATER if days > 3 or flowing else UiKit.RED)
	var level: int = state.level()
	var from: int = Rules.xp_for_level(level)
	_level.text = Language.t("Stufe %d") % level
	_level_meter.set_value(int(state.hero["xp"]) - from, Rules.xp_for_level(level + 1) - from, UiKit.AMBER)


## Free points make their button glow until they are spent.
func _process(_delta: float) -> void:
	var button: Button = _buttons["character"]
	var glow: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 260.0) if _points_free else 0.0
	button.modulate = Color.WHITE.lerp(Color(1.6, 1.3, 0.6), glow)


## Small picture of the sky next to the clock.
func _draw_weather(at: Vector2) -> void:
	if _weather in ["klar", "werbung"] or _dark and _weather == "wolken":
		draw_circle(at, 6.0, Color(0.75, 0.80, 0.95) if _dark else Color(1.0, 0.80, 0.30))
		if _dark:
			draw_circle(at + Vector2(3, -2), 5.0, UiKit.METAL_DARK)
	else:
		var cloud: Color = Color(0.45, 0.47, 0.52) if _dark or _weather == "gewitter" else Color(0.75, 0.76, 0.76)
		for puff: Vector3 in [Vector3(-5, 1, 4), Vector3(0, -2, 5.5), Vector3(5, 1, 4)]:
			draw_circle(at + Vector2(puff.x, puff.y), puff.z, cloud)
	match _weather:
		"regen":
			for i: int in 3:
				draw_line(at + Vector2(-4 + i * 4, 6), at + Vector2(-6 + i * 4, 10), UiKit.WATER, 1.5)
		"gewitter":
			draw_polyline(PackedVector2Array([at + Vector2(1, 3), at + Vector2(-3, 8), at + Vector2(1, 8), at + Vector2(-2, 13)]), Color(1.0, 0.85, 0.3), 2.0)
		"nebel":
			for i: int in 2:
				draw_line(at + Vector2(-8, 7 + i * 4), at + Vector2(8, 7 + i * 4), Color(0.75, 0.76, 0.76), 1.5)
		"asche":
			for i: int in 3:
				draw_circle(at + Vector2(-5 + i * 5, 8 + (i % 2) * 3), 1.3, Color(0.62, 0.58, 0.55))
		"werbung":
			draw_rect(Rect2(at + Vector2(2, 4), Vector2(6, 7)), Color(0.92, 0.86, 0.68))


func _draw() -> void:
	UiKit.draw_metal(self, Rect2(Vector2.ZERO, size))
	draw_set_transform(_fixed.position)
	_draw_weather(Vector2(1258, 22))
	draw_string(UiKit.body_font(), Vector2(686, 25), "AP", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, UiKit.PAPER)
	for i: int in maxi(_max_ap, 5):
		var at: Vector2 = Vector2(716 + i * 18.0, 19)
		draw_rect(Rect2(at - Vector2(7, 6), Vector2(14, 12)), UiKit.METAL_DARK)
		var color: Color = Color(0.10, 0.28, 0.12)
		if not _in_combat or _hero_turn and i < _ap:
			color = Color(0.35, 1.0, 0.35)
		elif not _hero_turn:
			color = Color(0.75, 0.15, 0.10)
		draw_rect(Rect2(at - Vector2(5, 4), Vector2(10, 8)), color)
