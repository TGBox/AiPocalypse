class_name InventoryWindow
extends GameWindow

## Backpack: look at, equip and use what the hero carries.

signal used(item_id: String)
signal changed

var _state: GameState = null
var _list: VBoxContainer = null
var _detail: VBoxContainer = null
var _selected: String = ""


func _init(state: GameState) -> void:
	super("Rucksack", Vector2(1040, 600))
	_state = state
	var halves: HBoxContainer = UiKit.row(12)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(halves)
	_list = add_monitor(halves, 1.0)
	_detail = add_monitor(halves, 1.1)
	refresh()


func refresh() -> void:
	UiKit.clear(_list)
	for id: String in _state.items:
		var line: HBoxContainer = UiKit.row(8)
		line.add_child(ItemIcon.create(id, Vector2(52, 32)))
		var amount: String = "" if _state.count(id) == 1 else " × %d" % _state.count(id)
		var worn: String = _slot_note(id)
		var button: Button = UiKit.screen_button(str(Content.item(id)["name"]) + amount + worn, _select.bind(id), UiKit.AMBER if worn != "" else UiKit.GREEN, 21)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(button)
		_list.add_child(line)
	_show_detail()


func _slot_note(id: String) -> String:
	if _state.hero["weapon"] == id:
		return "  [Hand]"
	if _state.hero["second"] == id:
		return "  [Gürtel]"
	return "  [angelegt]" if _state.hero["armor"] == id else ""


func _select(id: String) -> void:
	_selected = id
	_show_detail()


func _show_detail() -> void:
	UiKit.clear(_detail)
	var load_color: Color = UiKit.RED if _state.overloaded() else UiKit.GREEN_DIM
	_detail.add_child(UiKit.label("Traglast %d von %d kg   Pfandbons %d" % [_state.weight(), _state.carry_limit(), _state.count("pfandbon")], 20, load_color))
	if _selected == "" or _state.count(_selected) <= 0:
		_detail.add_child(UiKit.wrapped("Wähle links etwas aus. Alles hat eine Geschichte. Manches sogar eine gute."))
		return
	var data: Dictionary = Content.item(_selected)
	_detail.add_child(ItemIcon.create(_selected, Vector2(300, 130)))
	_detail.add_child(UiKit.headline(str(data["name"]), 25))
	_detail.add_child(UiKit.wrapped(str(data.get("text", "")), 22))
	_detail.add_child(UiKit.wrapped(describe(data, _state), 20, UiKit.AMBER))
	var buttons: HBoxContainer = UiKit.row()
	match str(data["type"]):
		"weapon":
			buttons.add_child(UiKit.button("In die Hand", _equip))
		"armor":
			buttons.add_child(UiKit.button("Ablegen" if _state.hero["armor"] == _selected else "Anlegen", _equip))
		"aid":
			buttons.add_child(UiKit.button("Benutzen", func() -> void: used.emit(_selected)))
	if not data.get("keep", false) and data["type"] != "money":
		buttons.add_child(UiKit.button("Wegwerfen", _drop))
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


func _equip() -> void:
	_state.equip(_selected)
	AudioManager.play("bag")
	changed.emit()
	refresh()


func _drop() -> void:
	_state.add_item(_selected, -1)
	changed.emit()
	refresh()
