class_name Backpack
extends VBoxContainer

## What the hero wears, a list to filter and sort, and all values as tiles.
## Lies in a window with two halves, or as one tall column beside the game on wide screens.

signal used(item_id: String)
signal changed

var _state: GameState = null
var _tall: bool = false
## Fingerprint of what the lists show.
var _shown: int = 0
var _slots: HBoxContainer = UiKit.row(8)
var _shelf: ItemShelf = null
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


func _init(state: GameState, tall: bool) -> void:
	_state = state
	_tall = tall
	_shelf = ItemShelf.new(false, tall)
	_shelf.changed.connect(refresh)
	add_theme_constant_override("separation", 10)
	if tall:
		add_child(_slots)
		add_child(_life_line())
		add_child(_shelf)
		_list = GameWindow.add_monitor(self, 1.1)
		_detail = GameWindow.add_monitor(self)
	else:
		_build_halves()
	add_child(_footer())
	refresh()


func _build_halves() -> void:
	var halves: HBoxContainer = UiKit.row(12)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(halves)
	var left: VBoxContainer = UiKit.column(8)
	var right: VBoxContainer = UiKit.column(8)
	for half: VBoxContainer in [left, right]:
		half.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		halves.add_child(half)
	left.add_child(_shelf)
	_list = GameWindow.add_monitor(left)
	right.add_child(_slots)
	right.add_child(_life_line())
	_detail = GameWindow.add_monitor(right)


func _life_line() -> HBoxContainer:
	var life: HBoxContainer = UiKit.row(10)
	life.add_child(_life)
	_life_meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_life_meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	life.add_child(_life_meter)
	life.add_child(_life_note)
	return life


func _footer() -> HBoxContainer:
	var footer: HBoxContainer = UiKit.row(12)
	_load = UiKit.label("", 21, UiKit.PAPER)
	footer.add_child(_load)
	_load_meter = Meter.create(Vector2(60 if _tall else 220, 14), 0, 1, UiKit.GREEN)
	_load_meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(_load_meter)
	if _tall:
		_load_meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return footer
	var tip: Label = UiKit.label(Language.t("Doppelklick: anlegen oder benutzen"), 19, Color(0.70, 0.64, 0.50))
	tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_child(tip)
	return footer


## Rebuilds the lists only if something in them is different now.
func sync() -> void:
	var hero: Dictionary = _state.hero
	var content: int = hash([_state.items, hero["hp"], hero["weapon"], hero["second"], hero["armor"], _state.max_hp(), _state.carry_limit(), _state.skill("medicine")])
	if content != _shown:
		_shown = content
		refresh()


func refresh() -> void:
	_drop_asked = false
	_show_slots()
	UiKit.clear(_list)
	for id: String in _shelf.arrange(_state.items):
		_list.add_child(_line(id))
	if _list.get_child_count() == 0:
		_list.add_child(UiKit.wrapped(Language.t("Nichts davon dabei. Der Nächste, der umfällt, hat vielleicht was."), 22, UiKit.GREEN_DIM))
	_load.text = Language.t("Last %d von %d kg    Pfandbons %d") % [_state.weight(), _state.carry_limit(), _state.count("pfandbon")]
	_load_meter.set_value(_state.weight(), _state.carry_limit(), UiKit.RED if _state.overloaded() else UiKit.GREEN)
	_show_life()
	_show_detail()


## Life right now, and what the chosen remedy would make of it.
func _show_life() -> void:
	var life: int = int(_state.hero["hp"])
	var full: int = _state.max_hp()
	var color: Color = UiKit.GREEN if life * 2 > full else UiKit.AMBER if life * 4 > full else UiKit.RED
	_life.text = Language.t("Leben %d / %d") % [life, full]
	_life.add_theme_color_override("font_color", color)
	_life_meter.set_value(life, full, color)
	_life_meter.preview = 0.0
	var data: Dictionary = Content.item(_selected)
	if not data.has("heal") or _state.count(_selected) <= 0:
		_life_note.text = Language.t("unverletzt") if life >= full else ""
		return
	var gained: int = mini(full - life, _state.healing(_selected))
	_life_meter.preview = float(life + gained) / full
	_life_note.text = (Language.t("voll") if _tall else Language.t("voll, nichts zu heilen")) if gained <= 0 else ("+%d" % gained if _tall else Language.t("+%d, danach %d") % [gained, life + gained])


func _show_slots() -> void:
	UiKit.clear(_slots)
	for entry: Array in [[Language.t("In der Hand"), "weapon"], [Language.t("Im Gürtel"), "second"], [Language.t("Am Leib"), "armor"]]:
		var id: String = str(_state.hero[entry[1]])
		var button: Button = UiKit.button("", func() -> void:
			if id != "" and _state.count(id) > 0:
				_select(id), str(Content.item(id).get("name", "")) if id != "" else Language.t("Leer"))
		button.custom_minimum_size = Vector2(0, 92)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var caption: Label = UiKit.label(entry[0], 18, UiKit.PAPER)
		caption.position = Vector2(8, 3)
		button.add_child(caption)
		if id != "":
			var icon: ItemIcon = ItemIcon.create(id, Vector2(80, 50) if _tall else Vector2(120, 60))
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
		return Language.t("  [Hand]")
	if _state.hero["second"] == id:
		return Language.t("  [Gürtel]")
	return Language.t("  [angelegt]") if _state.hero["armor"] == id else ""


func _select(id: String) -> void:
	_selected = id
	refresh()


func _show_detail() -> void:
	UiKit.clear(_detail)
	if _selected == "" or _state.count(_selected) <= 0:
		_detail.add_child(UiKit.wrapped(Language.t("Wähle %s etwas aus. Alles hier hat jemandem gehört, der es nicht mehr braucht.") % (Language.t("oben") if _tall else Language.t("links")), 23))
		return
	var data: Dictionary = Content.item(_selected)
	var top: HBoxContainer = UiKit.row(12)
	top.add_child(ItemIcon.create(_selected, Vector2(96, 50) if _tall else Vector2(170, 90)))
	var title: Label = UiKit.wrapped(str(data["name"]), 22 if _tall else 28, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.head_font())
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	_detail.add_child(top)
	_detail.add_child(ItemFacts.create(_selected, _state))
	_detail.add_child(UiKit.wrapped(str(data.get("text", "")), 21, UiKit.GREEN_DIM.lightened(0.25)))
	var buttons: HBoxContainer = UiKit.row()
	match str(data["type"]):
		"weapon":
			var hand: Button = UiKit.button(Language.t("In die Hand"), _equip)
			hand.disabled = _state.hero["weapon"] == _selected
			buttons.add_child(hand)
		"armor":
			buttons.add_child(UiKit.button(Language.t("Ablegen") if _state.hero["armor"] == _selected else Language.t("Anlegen"), _equip))
		"aid":
			buttons.add_child(UiKit.button(Language.t("Benutzen"), func() -> void: used.emit(_selected)))
	if not data.get("keep", false) and data["type"] != "money":
		var drop: Button = UiKit.button(Language.t("Wegwerfen"), func() -> void: _drop())
		buttons.add_child(drop)
		_drop_button = drop
	_detail.add_child(buttons)
	if _tall:
		_detail.move_child(buttons, 1)


func _equip() -> void:
	_state.equip(_selected)
	AudioManager.play("bag")
	changed.emit()
	refresh()


## Thrown away is gone, so the button asks once.
func _drop() -> void:
	if not _drop_asked:
		_drop_asked = true
		_drop_button.text = Language.t("Wirklich?")
		UiKit.light_up(_drop_button, true)
		return
	_state.add_item(_selected, -1)
	changed.emit()
	refresh()
