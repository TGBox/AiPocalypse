class_name InterfaceBar
extends Control

## The metal bar at the bottom: message monitor, weapon slot, counters, action lights.

signal action(name: String)

const BAR_HEIGHT: float = 140.0
const LOG_LINES: int = 60

var _log: RichTextLabel = RichTextLabel.new()
var _hp: Label = null
var _ac: Label = null
var _weapon_name: Label = null
var _weapon_mode: Label = null
var _weapon_icon: ItemIcon = null
var _weapon_button: Button = null
var _clock: Label = null
var _combat_box: HBoxContainer = null
var _ap: int = 0
var _max_ap: int = 0
var _in_combat: bool = false
var _hero_turn: bool = false
var _lines: Array[String] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -BAR_HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_log()
	_build_buttons()
	_build_weapon()
	_build_counters()


func _build_log() -> void:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(8))
	screen.position = Vector2(24, 14)
	screen.size = Vector2(416, 114)
	add_child(screen)
	_log.scroll_following = true
	_log.bbcode_enabled = true
	_log.add_theme_font_size_override("normal_font_size", 19)
	_log.add_theme_constant_override("line_separation", -2)
	screen.add_child(_log)


func _build_buttons() -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(454, 14)
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	for entry: Array in [
		["Rucksack", "inventory", "Rucksack öffnen (I)"], ["Werte", "character", "Werte und Fertigkeiten (C)"],
		["Notizen", "registry", "Aufgaben, Uhr und Rast (R)"], ["Schleichen", "sneak", "Schleichen an oder aus (S)"],
		["Kampf", "combat", "Kampf beginnen (A)"], ["Menü", "menu", "Speichern, Laden, Beenden (Esc)"],
	]:
		var id: String = entry[1]
		var button: Button = UiKit.button(entry[0], func() -> void: action.emit(id), entry[2])
		button.custom_minimum_size = Vector2(104, 34)
		button.add_theme_font_size_override("font_size", 18)
		grid.add_child(button)
	add_child(grid)


func _build_weapon() -> void:
	_weapon_button = UiKit.button("", func() -> void: action.emit("weapon"), "Linksklick: Angriff wählen und zielen (Leertaste)\nRechtsklick: Angriffsart wechseln (F)")
	_weapon_button.position = Vector2(684, 30)
	_weapon_button.size = Vector2(250, 98)
	_weapon_button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			action.emit("mode"))
	add_child(_weapon_button)
	_weapon_name = UiKit.label("", 19, Color(1.0, 0.92, 0.72))
	_weapon_name.position = Vector2(10, 4)
	_weapon_name.size = Vector2(230, 22)
	_weapon_name.clip_text = true
	_weapon_button.add_child(_weapon_name)
	_weapon_icon = ItemIcon.create("fists", Vector2(130, 56))
	_weapon_icon.position = Vector2(60, 22)
	_weapon_icon.size = Vector2(130, 56)
	_weapon_button.add_child(_weapon_icon)
	_weapon_mode = UiKit.label("", 19, UiKit.AMBER)
	_weapon_mode.position = Vector2(10, 74)
	_weapon_button.add_child(_weapon_mode)
	var swap: Button = UiKit.button("↔", func() -> void: action.emit("swap"), "Zweitwaffe nehmen (Q)")
	swap.position = Vector2(940, 30)
	swap.size = Vector2(38, 46)
	add_child(swap)
	var reload: Button = UiKit.button("R", func() -> void: action.emit("reload"), "Nachladen (L)")
	reload.position = Vector2(940, 82)
	reload.size = Vector2(38, 46)
	add_child(reload)


func _build_counters() -> void:
	_hp = _counter(Vector2(992, 14), "TP")
	_ac = _counter(Vector2(992, 73), "AW")
	_clock = UiKit.label("", 21, UiKit.AMBER)
	_clock.position = Vector2(1120, 16)
	add_child(_clock)
	_combat_box = UiKit.row(6)
	_combat_box.position = Vector2(1116, 74)
	for entry: Array in [["Zug\nbeenden", "end_turn", "Zug beenden (Eingabe)"], ["Kampf\nbeenden", "end_combat", "Kampf verlassen, wenn niemand in der Nähe ist"]]:
		var id: String = entry[1]
		var button: Button = UiKit.button(entry[0], func() -> void: action.emit(id), entry[2])
		button.add_theme_font_size_override("font_size", 16)
		button.custom_minimum_size = Vector2(70, 54)
		_combat_box.add_child(button)
	add_child(_combat_box)


func _counter(at: Vector2, caption: String) -> Label:
	var plate: PanelContainer = UiKit.panel(UiKit.screen_box(4))
	plate.position = at
	plate.size = Vector2(112, 54)
	add_child(plate)
	var line: HBoxContainer = UiKit.row(6)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(UiKit.label(caption, 18, UiKit.GREEN_DIM))
	var number: Label = UiKit.label("", 40, UiKit.AMBER)
	line.add_child(number)
	plate.add_child(line)
	return number


func say(text: String, color: Color = UiKit.GREEN) -> void:
	if text == "":
		return
	_lines.append("[color=#%s]• %s[/color]" % [color.to_html(false), text])
	if _lines.size() > LOG_LINES:
		_lines.pop_front()
	_log.text = "\n".join(_lines)


func last_lines() -> Array[String]:
	return _lines


func refresh(hero: Unit, state: GameState, mode_text: String, combat: bool, hero_turn: bool, armed: bool) -> void:
	_hp.text = str(hero.hp)
	_hp.add_theme_color_override("font_color", UiKit.RED if hero.hp * 3 < hero.max_hp else UiKit.AMBER)
	_ac.text = str(hero.evasion)
	_clock.text = "%s\nWasser: %d Tage" % [state.clock_text(), state.water_days_left()]
	if state.flags.has("wasser_fliesst"):
		_clock.text = "%s\nWasser: fließt" % state.clock_text()
	var name: String = str(hero.weapon.get("name", ""))
	_weapon_name.text = name
	_weapon_icon.show_item(hero.weapon_id)
	var ammo: String = ""
	if hero.weapon.has("ammo"):
		ammo = "   %d/%d (%d)" % [hero.loaded, int(hero.weapon["magazine"]), state.ammo_for(hero.weapon_id)]
	_weapon_mode.text = mode_text + ammo
	_weapon_button.modulate = Color(1.25, 1.1, 0.85) if armed else Color.WHITE
	_ap = hero.ap
	_max_ap = hero.max_ap
	_in_combat = combat
	_hero_turn = hero_turn
	_combat_box.visible = combat
	queue_redraw()


func _draw() -> void:
	UiKit.draw_metal(self, Rect2(Vector2.ZERO, size))
	for i: int in 14:
		var at: Vector2 = Vector2(694 + i * 17.5, 17)
		draw_rect(Rect2(at - Vector2(6, 5), Vector2(12, 10)), UiKit.METAL_DARK)
		var color: Color = Color(0.10, 0.16, 0.10)
		if _in_combat and i < _max_ap:
			color = Color(0.35, 1.0, 0.35) if _hero_turn else Color(0.75, 0.15, 0.10)
			if _hero_turn and i >= _ap:
				color = Color(0.10, 0.28, 0.12)
		draw_rect(Rect2(at - Vector2(4, 3), Vector2(8, 6)), color)
