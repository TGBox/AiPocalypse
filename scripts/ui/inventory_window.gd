class_name InventoryWindow
extends GameWindow

## Backpack: what the hero wears, a list to filter and sort, and all values as tiles.

signal used(item_id: String)
signal changed

var _state: GameState = null
var _slots: HBoxContainer = UiKit.row(8)
var _shelf: ItemShelf = ItemShelf.new(false)
var _list: VBoxContainer = null
var _detail: VBoxContainer = null
var _life: Label = UiKit.headline("", 26, UiKit.GREEN)
var _life_meter: Meter = Meter.create(Vector2(150, 18), 1, 1, UiKit.GREEN)
var _life_note: Label = UiKit.label("", 21, UiKit.PAPER)
var _load: Label = null
var _load_meter: Meter = null
var _selected: String = ""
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
	_shelf.changed.connect(refresh)
	left.add_child(_shelf)
	_list = add_monitor(left)
	var right: VBoxContainer = UiKit.column(8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	halves.add_child(right)
	right.add_child(_slots)
	var life: HBoxContainer = UiKit.row(10)
	life.add_child(_life)
	_life_meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_life_meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	life.add_child(_life_meter)
	life.add_child(_life_note)
	right.add_child(life)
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
	_show_slots()
	UiKit.clear(_list)
	for id: String in _shelf.arrange(_state.items):
		_list.add_child(_line(id))
	if _list.get_child_count() == 0:
		_list.add_child(UiKit.wrapped("Nichts davon dabei. Der Nächste, der umfällt, hat vielleicht was.", 22, UiKit.GREEN_DIM))
	_load.text = "Last %d von %d kg    Pfandbons %d" % [_state.weight(), _state.carry_limit(), _state.count("pfandbon")]
	_load_meter.set_value(_state.weight(), _state.carry_limit(), UiKit.RED if _state.overloaded() else UiKit.GREEN)
	_show_life()
	_show_detail()


## Life right now, and what the chosen remedy would make of it.
func _show_life() -> void:
	var life: int = int(_state.hero["hp"])
	var full: int = _state.max_hp()
	var color: Color = UiKit.GREEN if life * 2 > full else UiKit.AMBER if life * 4 > full else UiKit.RED
	_life.text = "Leben %d / %d" % [life, full]
	_life.add_theme_color_override("font_color", color)
	_life_meter.set_value(life, full, color)
	_life_meter.preview = 0.0
	var data: Dictionary = Content.item(_selected)
	if not data.has("heal") or _state.count(_selected) <= 0:
		_life_note.text = "unverletzt" if life >= full else ""
		return
	var gained: int = mini(full - life, _state.healing(_selected))
	_life_meter.preview = float(life + gained) / full
	_life_note.text = "voll, nichts zu heilen" if gained <= 0 else "+%d, danach %d" % [gained, life + gained]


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
	var data: Dictionary = Content.item(id)
	line.add_child(UiKit.label(ItemShelf.headline_value(id, _state), 21, UiKit.AMBER))
	if data.has("ammo"):
		line.add_child(ItemIcon.create(data["ammo"], Vector2(34, 24)))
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
	_detail.add_child(ItemFacts.create(_selected, _state))
	_detail.add_child(UiKit.wrapped(str(data.get("text", "")), 21, UiKit.GREEN_DIM.lightened(0.25)))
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
