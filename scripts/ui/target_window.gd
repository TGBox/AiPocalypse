class_name TargetWindow
extends GameWindow

## Aimed shot: a wire frame of the target with one button per body part.
## Several opponents can be looked at one after the other before anything is paid.

signal part_chosen(target: Unit, part: String)

const PARTS: Array[String] = ["head", "torso", "arms", "groin", "legs"]
const SPOTS: Dictionary = {
	"head": Vector2(0, -118), "arms": Vector2(58, -52), "torso": Vector2(0, -50),
	"groin": Vector2(0, 2), "legs": Vector2(22, 70),
}
const EFFECTS: Dictionary = {
	"head": "blind oder ab", "torso": "Loch, tropft", "arms": "Waffe weg", "groin": "singt", "legs": "liegt",
}
const REACH: float = 26.0

var _battle: Battle = null
var _attacker: Unit = null
var _targets: Array[Unit] = []
var _target: Unit = null
var _hot: String = ""
var _figure: Control = Control.new()
var _name: Label = UiKit.headline("", 26)
var _note: Label = UiKit.wrapped("", 21, UiKit.PAPER)
var _life: Meter = Meter.create(Vector2(0, 14), 1, 1, UiKit.RED)
var _buttons: Dictionary = {}


func _init(battle: Battle, attacker: Unit, targets: Array[Unit], target: Unit) -> void:
	super(Language.t("Körperteil anvisieren"), Vector2(820, 560))
	_battle = battle
	_attacker = attacker
	_targets = targets
	_target = target
	content.add_child(_target_row())
	content.add_child(_life)
	var line: HBoxContainer = UiKit.row(14)
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(line)
	var left: VBoxContainer = UiKit.column(16)
	var right: VBoxContainer = UiKit.column(16)
	for column: VBoxContainer in [left, right]:
		column.custom_minimum_size.x = 236
		column.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(left)
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(8))
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_figure.draw.connect(_draw_figure)
	_figure.gui_input.connect(_figure_input)
	screen.add_child(_figure)
	line.add_child(screen)
	line.add_child(right)
	for index: int in PARTS.size():
		var part: String = PARTS[index]
		var button: Button = UiKit.button("", choose.bind(part))
		button.custom_minimum_size.y = 66
		button.mouse_entered.connect(func() -> void: _hot = part)
		button.mouse_exited.connect(func() -> void: _hot = "")
		_buttons[part] = button
		(left if index % 2 == 0 else right).add_child(button)
	content.add_child(_note)
	_show_target()


func _target_row() -> HBoxContainer:
	var line: HBoxContainer = UiKit.row(10)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.clip_text = true
	line.add_child(_name)
	if _targets.size() > 1:
		line.add_child(UiKit.button(KeyMap.fill(Language.t("Nächstes Ziel ({key:next_enemy})")), next_target))
	return line


func next_target() -> void:
	_target = _targets[(_targets.find(_target) + 1) % _targets.size()]
	_show_target()


func choose(part: String) -> void:
	if _battle.why_not(_attacker, _target, part) != "":
		return
	close()
	part_chosen.emit(_target, part)


func _show_target() -> void:
	_name.text = Language.t("%s, %d von %d TP") % [_target.name, _target.hp, _target.max_hp]
	_life.set_value(_target.hp, _target.max_hp, UiKit.RED)
	for index: int in PARTS.size():
		var part: String = PARTS[index]
		var button: Button = _buttons[part]
		button.text = "%d  %s  %d %%\n%s" % [index + 1, part_name(part), _battle.chance(_attacker, _target, part), Language.t(EFFECTS[part])]
		button.disabled = _battle.why_not(_attacker, _target, part) != ""
	var reason: String = _battle.why_not(_attacker, _target, "torso")
	var cost: int = Battle.attack_cost(_attacker, "torso", false)
	_note.text = Language.t("Kostet %d von deinen %d AP. Klick auf den Körperteil oder drück die Zahl.") % [cost, _attacker.ap] if reason == "" else Language.t("Geht gerade nicht: %s. Ein gezielter Angriff kostet %d AP, du hast %d.") % [reason, cost, _attacker.ap]
	_note.add_theme_color_override("font_color", UiKit.PAPER if reason == "" else UiKit.RED.lightened(0.2))


func part_name(part: String) -> String:
	return Language.t(Rules.BODY_PARTS[part]["machine" if _target.is_machine else "person"])


func _unhandled_key_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key.pressed and not key.echo:
		var index: int = key.keycode - KEY_1
		if index >= 0 and index < PARTS.size():
			get_viewport().set_input_as_handled()
			choose(PARTS[index])
			return
		if KeyMap.pressed(key, "next_enemy"):
			get_viewport().set_input_as_handled()
			next_target()
			return
	super(event)


func _process(_delta: float) -> void:
	_figure.queue_redraw()


func _center() -> Vector2:
	return _figure.size / 2.0 + Vector2(0, 14)


## The figure itself can be clicked too.
func _figure_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var best: String = ""
	var nearest: float = REACH
	for part: String in SPOTS:
		var away: float = (_center() + SPOTS[part]).distance_to((event as InputEventMouse).position)
		if away < nearest:
			nearest = away
			best = part
	_hot = best
	if best != "" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		choose(best)


func _draw_figure() -> void:
	var center: Vector2 = _center()
	var time: float = Time.get_ticks_msec() / 1000.0
	var line: Color = UiKit.GREEN
	for i: int in 9:
		var y: float = i * _figure.size.y / 8.0
		_figure.draw_line(Vector2(0, y), Vector2(_figure.size.x, y), Color(0.1, 0.3, 0.14), 1.0)
	if _target.is_machine:
		_figure.draw_rect(Rect2(center + Vector2(-42, -90), Vector2(84, 100)), line, false, 2.0)
		_figure.draw_rect(Rect2(center + Vector2(-22, -140), Vector2(44, 40)), line, false, 2.0)
		_figure.draw_rect(Rect2(center + Vector2(-20, -10), Vector2(40, 24)), line, false, 2.0)
		for side: float in [-1.0, 1.0]:
			_figure.draw_polyline(PackedVector2Array([center + Vector2(42 * side, -76), center + Vector2(72 * side, -52), center + Vector2(64 * side, -10)]), line, 2.0)
			_figure.draw_circle(center + Vector2(28 * side, 60), 24, Color(line, 0.15))
			_figure.draw_arc(center + Vector2(28 * side, 60), 24, 0, TAU, 20, line, 2.0)
			_figure.draw_circle(center + Vector2(9 * side, -122), 4, line)
	else:
		_figure.draw_arc(center + Vector2(0, -118), 20, 0, TAU, 24, line, 2.0)
		_figure.draw_polyline(PackedVector2Array([center + Vector2(-32, -90), center + Vector2(32, -90), center + Vector2(22, 0), center + Vector2(-22, 0), center + Vector2(-32, -90)]), line, 2.0)
		for side: float in [-1.0, 1.0]:
			_figure.draw_polyline(PackedVector2Array([center + Vector2(32 * side, -88), center + Vector2(56 * side, -44), center + Vector2(50 * side, 4)]), line, 2.0)
			_figure.draw_polyline(PackedVector2Array([center + Vector2(12 * side, 0), center + Vector2(20 * side, 54), center + Vector2(18 * side, 108)]), line, 2.0)
	for part: String in SPOTS:
		var spot: Vector2 = center + SPOTS[part]
		if part == _hot:
			_figure.draw_circle(spot, 17.0, Color(UiKit.AMBER, 0.35))
		_figure.draw_arc(spot, (15.0 if part == _hot else 7.0) + sin(time * 4.0) * 2.0, 0, TAU, 16, UiKit.AMBER if part == _hot else UiKit.RED, 2.0)
