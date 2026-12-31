class_name CombatHud
extends Control

## Shown above the map during fights: whose turn it is, all opponents with life and
## chance to hit, and arrows towards those outside the picture.

signal focused(unit: Unit)
## Somebody is to be hit in a certain spot. Without a unit the best target is meant.
signal aimed(unit: Unit)

const CHIP: Vector2 = Vector2(236, 46)
const MARGIN: float = 26.0

var _view: WorldView = null
var _column: VBoxContainer = UiKit.column(4)
var _enemies: Array[Unit] = []
var _hero_turn: bool = false
var _active_name: String = ""
var _aim: Button = UiKit.key_button("", "aim", func() -> void: aimed.emit(null), Language.t("Zeigt die Trefferchance für Kopf, Rumpf, Arme, Weichteile und Beine"))


func _init(world_view: WorldView) -> void:
	_view = world_view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.position = Vector2(12, 12)
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_column)
	_aim.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_aim.offset_left = -150
	_aim.offset_right = 150
	_aim.offset_top = 56
	_aim.offset_bottom = 96
	add_child(_aim)
	hide()


func refresh(battle: Battle, hero: Unit, hero_turn: bool, burst: bool) -> void:
	visible = battle != null and not battle.finished()
	if not visible:
		return
	_hero_turn = battle.active().is_hero
	_active_name = battle.active().name
	_enemies = battle.enemies_of(hero)
	_enemies.sort_custom(func(a: Unit, b: Unit) -> bool: return HexGrid.distance(a.cell, hero.cell) < HexGrid.distance(b.cell, hero.cell))
	UiKit.clear(_column)
	for unit: Unit in _enemies.slice(0, 7):
		var line: HBoxContainer = UiKit.row(3)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(_chip(battle, hero, unit, hero_turn, burst))
		line.add_child(_aim_button(battle, hero, unit, hero_turn))
		_column.add_child(line)
	var cost: int = Battle.attack_cost(hero, "torso", false)
	_aim.visible = hero_turn
	_aim.text = Language.t("Körperteil anvisieren  %d AP") % cost
	_aim.disabled = hero.ap < cost


## Crosshair next to every opponent.
func _aim_button(battle: Battle, hero: Unit, unit: Unit, hero_turn: bool) -> Button:
	var reason: String = battle.why_not(hero, unit, "torso")
	var button: Button = UiKit.button("", func() -> void: aimed.emit(unit), KeyMap.fill(Language.t("Körperteil anvisieren ({key:aim})")) if reason == "" else reason)
	button.custom_minimum_size = Vector2(CHIP.y, CHIP.y)
	button.disabled = not hero_turn or reason != ""
	button.draw.connect(func() -> void:
		var middle: Vector2 = button.size / 2.0
		var color: Color = UiKit.METAL_LIGHT if button.disabled else UiKit.RED
		button.draw_arc(middle, 11.0, 0.0, TAU, 24, color, 2.0)
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			button.draw_line(middle + way * 5.0, middle + way * 16.0, color, 2.0))
	return button


func _chip(battle: Battle, hero: Unit, unit: Unit, hero_turn: bool, burst: bool) -> Button:
	var chip: Button = UiKit.button("", func() -> void: focused.emit(unit), KeyMap.fill(Language.t("Klick: hinschauen ({key:next_enemy}: der Nächste)")))
	chip.custom_minimum_size = CHIP
	chip.add_theme_stylebox_override("normal", UiKit.box(Color(0.05, 0.06, 0.05, 0.82), UiKit.AMBER if battle.active() == unit else UiKit.METAL_LIGHT, 2, 6))
	chip.add_theme_stylebox_override("hover", UiKit.box(Color(0.16, 0.13, 0.08, 0.92), UiKit.AMBER, 2, 6))
	var name: Label = UiKit.label(unit.name, 19, UiKit.PAPER)
	name.position = Vector2(8, 3)
	name.clip_text = true
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	chip.add_child(name)
	var reason: String = battle.why_not(hero, unit, "", burst)
	name.set_deferred("size", Vector2(172 if reason == "" else 138, 22)) # Before that it is as wide as its text.
	var note: Label = UiKit.label("%d %%" % battle.chance(hero, unit, "", burst) if reason == "" else _short(reason), 19, UiKit.AMBER if reason == "" and hero_turn else Color(0.62, 0.58, 0.48))
	note.position = Vector2(150, 3)
	note.size = Vector2(78, 22)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	chip.add_child(note)
	var life: Meter = Meter.create(Vector2(220, 10), unit.hp, unit.max_hp, UiKit.RED)
	life.position = Vector2(8, 29)
	life.size = Vector2(220, 10)
	chip.add_child(life)
	return chip


func _short(reason: String) -> String:
	return {Language.t("Außer Reichweite"): Language.t("zu weit"), Language.t("Zu weit weg"): Language.t("zu weit"), Language.t("Magazin leer"): Language.t("leer"), Language.t("Zu wenig Aktionspunkte"): Language.t("AP fehlen")}.get(reason, Language.t("verdeckt"))


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var text: String = Language.t("Du bist dran") if _hero_turn else Language.t("%s ist dran") % _active_name
	var font: Font = UiKit.head_font()
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 44.0
	var plate: Rect2 = Rect2((size.x - width) / 2.0, 10, width, 40)
	draw_rect(plate, Color(0.05, 0.05, 0.04, 0.82))
	draw_rect(plate, UiKit.AMBER if _hero_turn else UiKit.RED.darkened(0.2), false, 2.0)
	draw_string(font, plate.position + Vector2(22, 30), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, UiKit.AMBER if _hero_turn else UiKit.RED)
	for unit: Unit in _enemies:
		if unit.alive():
			_draw_arrow(unit)


func _draw_arrow(unit: Unit) -> void:
	var unit_view: UnitView = _view.view_of(unit)
	if unit_view == null:
		return
	var at: Vector2 = _view.to_screen(unit_view.position + Vector2(0, -20))
	var area: Rect2 = Rect2(Vector2.ZERO, _view.size)
	if area.has_point(at):
		return
	var edge: Vector2 = at.clamp(Vector2(MARGIN, MARGIN), _view.size - Vector2(MARGIN, MARGIN))
	var way: Vector2 = (at - _view.size / 2.0).normalized()
	var side: Vector2 = way.orthogonal() * 11.0
	var beat: float = 3.0 * sin(Time.get_ticks_msec() / 150.0)
	var tip: Vector2 = edge + way * (12.0 + beat)
	draw_colored_polygon(PackedVector2Array([tip, edge - way * 10.0 + side, edge - way * 10.0 - side]), UiKit.RED)
	draw_polyline(PackedVector2Array([tip, edge - way * 10.0 + side, edge - way * 10.0 - side, tip]), Color.BLACK, 2.0)
