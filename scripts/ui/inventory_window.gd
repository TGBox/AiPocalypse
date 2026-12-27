class_name InventoryWindow
extends GameWindow

## Backpack: what the hero wears, a list sorted by kind, and details with a comparison.

signal used(item_id: String)
signal changed

const FILTERS: Array[Array] = [
	["Alles", []], ["Waffen", ["weapon", "ammo"]], ["Kleidung", ["armor"]], ["Vorräte", ["aid"]], ["Anderes", ["misc", "scrap", "money"]],
]
const ORDER: Array[String] = ["weapon", "ammo", "armor", "aid", "money", "misc"]

var _state: GameState = null
var _slots: HBoxContainer = UiKit.row(8)
var _tabs: HBoxContainer = UiKit.row(5)
var _list: VBoxContainer = null
var _detail: VBoxContainer = null
var _load: Label = null
var _load_meter: Meter = null
var _selected: String = ""
var _filter: int = 0
var _drop_asked: bool = false
var _drop_button: Button = null


func _init(state: GameState) -> void:
	super("Rucksack", Vector2(1140, 660))
	_state = state
	var halves: HBoxContainer = UiKit.row(12)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(halves)
	var left: VBoxContainer = UiKit.column(8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	halves.add_child(left)
	left.add_child(_tabs)
	_list = add_monitor(left)
	var right: VBoxContainer = UiKit.column(8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	halves.add_child(right)
	right.add_child(_slots)
	_detail = add_monitor(right)
	var footer: HBoxContainer = UiKit.row(12)
	_load = UiKit.label("", 21, UiKit.PAPER)
	footer.add_child(_load)
	_load_meter = Meter.create(Vector2(220, 14), 0, 1, UiKit.GREEN)
	_load_meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(_load_meter)
	var tip: Label = UiKit.label("Doppelklick: anlegen oder benutzen", 19, Color(0.70, 0.64, 0.50))
	tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_child(tip)
	content.add_child(footer)
	refresh()


func refresh() -> void:
	_drop_asked = false
	_show_tabs()
	_show_slots()
	UiKit.clear(_list)
	for id: String in _sorted_items():
		_list.add_child(_line(id))
	if _list.get_child_count() == 0:
		_list.add_child(UiKit.wrapped("Nichts davon dabei. Der Nächste, der umfällt, hat vielleicht was.", 22, UiKit.GREEN_DIM))
	_load.text = "Last %d von %d kg    Pfandbons %d" % [_state.weight(), _state.carry_limit(), _state.count("pfandbon")]
	_load_meter.set_value(_state.weight(), _state.carry_limit(), UiKit.RED if _state.overloaded() else UiKit.GREEN)
	_show_detail()


func _show_tabs() -> void:
	UiKit.clear(_tabs)
	for i: int in FILTERS.size():
		var tab: Button = UiKit.button(FILTERS[i][0], func() -> void:
			_filter = i
			refresh())
		tab.add_theme_font_size_override("font_size", 18)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiKit.light_up(tab, i == _filter)
		_tabs.add_child(tab)


func _show_slots() -> void:
	UiKit.clear(_slots)
	for entry: Array in [["In der Hand", "weapon"], ["Im Gürtel", "second"], ["Am Leib", "armor"]]:
		var id: String = str(_state.hero[entry[1]])
		var button: Button = UiKit.button("", func() -> void:
			if id != "" and _state.count(id) > 0:
				_select(id), str(Content.item(id).get("name", "")) if id != "" else "Leer")
		button.custom_minimum_size = Vector2(0, 92)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var caption: Label = UiKit.label(entry[0], 18, UiKit.PAPER)
		caption.position = Vector2(8, 3)
		button.add_child(caption)
		if id != "":
			var icon: ItemIcon = ItemIcon.create(id, Vector2(120, 60))
			icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			icon.offset_top = 24
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(icon)
		_slots.add_child(button)


func _sorted_items() -> Array[String]:
	var out: Array[String] = []
	var wanted: Array = FILTERS[_filter][1]
	for id: String in _state.items:
		if wanted.is_empty() or str(Content.item(id)["type"]) in wanted:
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool:
		var first: int = ORDER.find(str(Content.item(a)["type"]))
		var second: int = ORDER.find(str(Content.item(b)["type"]))
		return first < second if first != second else str(Content.item(a)["name"]) < str(Content.item(b)["name"]))
	return out


func _line(id: String) -> Control:
	var line: HBoxContainer = UiKit.row(8)
	line.add_child(ItemIcon.create(id, Vector2(52, 32)))
	var amount: String = "" if _state.count(id) == 1 else " × %d" % _state.count(id)
	var worn: String = _slot_note(id)
	var button: Button = UiKit.screen_button(str(Content.item(id)["name"]) + amount + worn, _select.bind(id), UiKit.AMBER if worn != "" else UiKit.GREEN, 22)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if id == _selected:
		button.add_theme_stylebox_override("normal", UiKit.box(Color(0.08, 0.20, 0.10), UiKit.GREEN_DIM, 1, 3))
	button.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
			_quick_use.call_deferred(id))
	line.add_child(button)
	return line


func _quick_use(id: String) -> void:
	_selected = id
	match str(Content.item(id)["type"]):
		"weapon", "armor":
			_equip()
		"aid":
			used.emit(id)


func _slot_note(id: String) -> String:
	if _state.hero["weapon"] == id:
		return "  [Hand]"
	if _state.hero["second"] == id:
		return "  [Gürtel]"
	return "  [angelegt]" if _state.hero["armor"] == id else ""


func _select(id: String) -> void:
	_selected = id
	refresh()


func _show_detail() -> void:
	UiKit.clear(_detail)
	if _selected == "" or _state.count(_selected) <= 0:
		_detail.add_child(UiKit.wrapped("Wähle links etwas aus. Alles hier hat jemandem gehört, der es nicht mehr braucht.", 23))
		return
	var data: Dictionary = Content.item(_selected)
	var top: HBoxContainer = UiKit.row(12)
	top.add_child(ItemIcon.create(_selected, Vector2(170, 90)))
	var title: Label = UiKit.wrapped(str(data["name"]), 28, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.head_font())
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	_detail.add_child(top)
	_detail.add_child(UiKit.wrapped(str(data.get("text", "")), 23, Color(0.74, 1.0, 0.76)))
	_detail.add_child(UiKit.wrapped(describe(data, _state), 21, UiKit.AMBER))
	var difference: String = compare(_selected, _state)
	if difference != "":
		_detail.add_child(UiKit.wrapped(difference, 21, UiKit.WATER))
	var buttons: HBoxContainer = UiKit.row()
	match str(data["type"]):
		"weapon":
			var hand: Button = UiKit.button("In die Hand", _equip)
			hand.disabled = _state.hero["weapon"] == _selected
			buttons.add_child(hand)
		"armor":
			buttons.add_child(UiKit.button("Ablegen" if _state.hero["armor"] == _selected else "Anlegen", _equip))
		"aid":
			buttons.add_child(UiKit.button("Benutzen", func() -> void: used.emit(_selected)))
	if not data.get("keep", false) and data["type"] != "money":
		var drop: Button = UiKit.button("Wegwerfen", func() -> void: _drop())
		buttons.add_child(drop)
		_drop_button = drop
	_detail.add_child(buttons)


static func describe(data: Dictionary, state: GameState) -> String:
	var parts: PackedStringArray = PackedStringArray()
	match str(data["type"]):
		"weapon":
			parts.append("Schaden %d bis %d, %d AP, Reichweite %d" % [int(data["min"]), int(data["max"]), int(data["ap"]), int(data["range"])])
			if data.has("burst"):
				parts.append("Dauerfeuer: %d Schuss für %d AP" % [int(data["burst"]["shots"]), int(data["burst"]["ap"])])
			if data.has("ammo"):
				parts.append("Munition: %s (%d dabei)" % [Content.item(data["ammo"])["name"], state.count(data["ammo"])])
			if data.get("ignores_armor", false):
				parts.append("Durchschlägt die Panzerung von Maschinen")
		"armor":
			parts.append("Hält %d Schaden ab und schluckt %d %%, Ausweichen +%d" % [int(data["block"]), int(data["absorb"]), int(data["evasion"])])
		"aid":
			if data.has("heal"):
				parts.append("Heilt etwa %d TP" % Rules.heal_amount(int(data["heal"]), state.skill("medicine")))
	parts.append("Gewicht %.1f kg, Wert %d" % [int(data["grams"]) / 1000.0, int(data["value"])])
	return "\n".join(parts)


## Difference to what is in the hand or worn at the moment. Empty if there is nothing to compare.
static func compare(id: String, state: GameState) -> String:
	var data: Dictionary = Content.item(id)
	var slot: String = {"weapon": "weapon", "armor": "armor"}.get(str(data["type"]), "")
	var current: String = str(state.hero[slot]) if slot != "" else ""
	if current == "" or current == id:
		return ""
	var other: Dictionary = Content.item(current)
	var parts: PackedStringArray = PackedStringArray()
	for entry: Array in ([["min", "Schaden mindestens"], ["max", "höchstens"], ["ap", "AP"], ["range", "Reichweite"]] if slot == "weapon" else [["block", "Schutz"], ["absorb", "Prozent"], ["evasion", "Ausweichen"]]):
		var change: int = int(data.get(entry[0], 0)) - int(other.get(entry[0], 0))
		if change != 0:
			parts.append("%s %+d" % [entry[1], change])
	return "Gegenüber %s: %s" % [other["name"], ", ".join(parts) if not parts.is_empty() else "kein Unterschied"]


func _equip() -> void:
	_state.equip(_selected)
	AudioManager.play("bag")
	changed.emit()
	refresh()


## Thrown away is gone, so the button asks once.
func _drop() -> void:
	if not _drop_asked:
		_drop_asked = true
		_drop_button.text = "Wirklich?"
		UiKit.light_up(_drop_button, true)
		return
	_state.add_item(_selected, -1)
	changed.emit()
	refresh()
