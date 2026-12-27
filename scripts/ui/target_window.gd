class_name TargetWindow
extends GameWindow

## Aimed shot: a wire frame of the target with one button per body part.

signal part_chosen(part: String)

const SPOTS: Dictionary = {
	"head": Vector2(0, -118), "arms": Vector2(58, -52), "torso": Vector2(0, -50),
	"groin": Vector2(0, 2), "legs": Vector2(22, 70),
}

var _target: Unit = null
var _figure: Control = Control.new()


func _init(battle: Battle, attacker: Unit, target: Unit) -> void:
	super("Gezielter Angriff: %s" % target.name, Vector2(760, 470))
	_target = target
	var line: HBoxContainer = UiKit.row(14)
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(line)
	var left: VBoxContainer = UiKit.column(16)
	var right: VBoxContainer = UiKit.column(16)
	for column: VBoxContainer in [left, right]:
		column.custom_minimum_size.x = 215
		column.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(left)
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(8))
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_figure.draw.connect(_draw_figure)
	screen.add_child(_figure)
	line.add_child(screen)
	line.add_child(right)
	var index: int = 0
	for part: String in ["head", "torso", "arms", "groin", "legs"]:
		var data: Dictionary = Rules.BODY_PARTS[part]
		var name: String = data["machine"] if target.is_machine else data["person"]
		var button: Button = UiKit.button("%s  %d %%" % [name, battle.chance(attacker, target, part)], func() -> void:
			close()
			part_chosen.emit(part))
		button.custom_minimum_size.y = 54
		button.disabled = battle.why_not(attacker, target, part) != ""
		(left if index % 2 == 0 else right).add_child(button)
		index += 1
	content.add_child(UiKit.label("%d von %d TP. Kosten: %d AP. Kopf: blind oder ab. Arme: Waffe weg. Beine: liegt. Weichteile: singt." % [target.hp, target.max_hp, Battle.attack_cost(attacker, "torso", false)], 20, UiKit.PAPER))


func _process(_delta: float) -> void:
	_figure.queue_redraw()


func _draw_figure() -> void:
	var center: Vector2 = _figure.size / 2.0 + Vector2(0, 14)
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
		_figure.draw_arc(center + SPOTS[part], 7 + sin(time * 4.0) * 2.0, 0, TAU, 12, UiKit.RED, 2.0)
