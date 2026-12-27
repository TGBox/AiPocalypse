class_name HeroEditor
extends Control

## Choice between three prepared heroes and a freely built one.

signal hero_ready(choice: Dictionary)
signal cancelled

const COATS: Array[String] = ["#a86a2c", "#46566b", "#6b3a34", "#4d6242", "#6a5876", "#3f3f3c"]
const SKINS: Array[String] = ["#e2b896", "#d8a982", "#c08a66", "#9b6846", "#6e462e"]
const HAIRS: Array[String] = ["#1f1813", "#4a3826", "#6b2f1c", "#c99a4a", "#c9c6bd", "#7a4a8a"]

const HAIRDOS: Array[String] = ["", "long", "braid", "tail", "bun", "curls", "mohawk", "bald"]
const CLOTHES: Array[String] = ["suspenders", "coat", "skirt", "tie", "scarf", "uniform", "rags"]

var _choice: Dictionary = {}
var _page: Control = null
var _difficulty: String = Rules.DEFAULT_DIFFICULTY


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_show_prepared()


func _draw() -> void:
	UiKit.draw_metal(self, Rect2(Vector2.ZERO, size))


func _new_page() -> VBoxContainer:
	if _page != null:
		_page.queue_free()
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	add_child(margin)
	_page = margin
	var column: VBoxContainer = UiKit.column(12)
	margin.add_child(column)
	return column


func _show_prepared() -> void:
	var column: VBoxContainer = _new_page()
	column.add_child(UiKit.headline("Auf wen fiel das Los?", 38))
	var cards: HBoxContainer = UiKit.row(16)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(cards)
	for raw: Variant in Content.load_file("heroes")["heroes"]:
		cards.add_child(_card(raw as Dictionary))
	var footer: HBoxContainer = UiKit.row(12)
	footer.add_child(UiKit.button("Zurück", func() -> void: cancelled.emit()))
	footer.add_child(UiKit.button("Eigene Figur anlegen", _show_custom))
	column.add_child(_difficulty_row())
	column.add_child(footer)


func _difficulty_row() -> DifficultyPicker:
	return DifficultyPicker.new(_difficulty, func(id: String) -> void: _difficulty = id)


func _send(hero: Dictionary) -> void:
	var choice: Dictionary = hero.duplicate()
	choice["difficulty"] = _difficulty
	hero_ready.emit(choice)


func _card(hero: Dictionary) -> Control:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(14))
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = UiKit.column(5)
	screen.add_child(column)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(200, 190)
	portrait.show_look(hero["look"])
	column.add_child(portrait)
	column.add_child(UiKit.headline(str(hero["name"]), 28))
	column.add_child(UiKit.label(str(hero["title"]), 22, UiKit.GREEN_DIM))
	column.add_child(UiKit.wrapped(str(hero["text"]), 21))
	var values: PackedStringArray = PackedStringArray()
	for id: String in Rules.ATTRIBUTES:
		values.append("%s %d" % [Rules.ATTRIBUTES[id]["name"], int(hero["attributes"][id])])
	column.add_child(UiKit.wrapped(", ".join(values), 19, UiKit.AMBER))
	var tags: PackedStringArray = PackedStringArray()
	for id: Variant in hero["tags"]:
		tags.append(Rules.SKILLS[id]["name"])
	column.add_child(UiKit.wrapped("Hauptfächer: " + ", ".join(tags), 19))
	for id: Variant in hero["traits"]:
		column.add_child(UiKit.wrapped("Marotte: " + str(Content.load_file("perks")["traits"][id]["name"]), 19))
	var gap: Control = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(gap)
	column.add_child(UiKit.button("Losschicken", _send.bind(hero)))
	return screen


func _show_custom() -> void:
	if _choice.is_empty():
		_choice = {"name": "Alex Losfall", "attributes": {}, "tags": [], "traits": [], "look": {"kind": "person", "coat": COATS[0], "hat": "", "skin": SKINS[1], "hair": HAIRS[1], "hairdo": HAIRDOS[0], "wear": CLOTHES[0]}}
		for id: String in Rules.ATTRIBUTES:
			_choice["attributes"][id] = Rules.ATTRIBUTE_BASE
	var column: VBoxContainer = _new_page()
	column.add_child(UiKit.headline("Eigene Figur", 34))
	var columns: HBoxContainer = UiKit.row(14)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(columns)
	_fill_identity(GameWindow.add_monitor(columns, 1.05))
	_fill_tags(GameWindow.add_monitor(columns, 0.95))
	_fill_traits(GameWindow.add_monitor(columns, 1.15))
	column.add_child(_difficulty_row())
	var footer: HBoxContainer = UiKit.row(12)
	footer.add_child(UiKit.button("Zurück", _show_prepared))
	var start: Button = UiKit.button("Losschicken", _send.bind(_choice))
	start.disabled = _points_left() != 0 or (_choice["tags"] as Array).size() != Rules.TAG_COUNT
	footer.add_child(start)
	if start.disabled:
		footer.add_child(UiKit.label("Verteile alle Punkte und wähle genau drei Hauptfächer.", 21, UiKit.PAPER))
	column.add_child(footer)


func _points_left() -> int:
	var used: int = 0
	for id: String in Rules.ATTRIBUTES:
		used += int(_choice["attributes"][id]) - Rules.ATTRIBUTE_BASE
	return Rules.ATTRIBUTE_POINTS - used


func _fill_identity(column: VBoxContainer) -> void:
	var name: LineEdit = LineEdit.new()
	name.text = str(_choice["name"])
	name.max_length = 24
	name.text_changed.connect(func(text: String) -> void: _choice["name"] = text.strip_edges() if text.strip_edges() != "" else "Niemand")
	column.add_child(name)
	var line: HBoxContainer = UiKit.row()
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(150, 150)
	portrait.show_look(_choice["look"])
	line.add_child(portrait)
	var looks: VBoxContainer = UiKit.column(4)
	for entry: Array in [["Kleidung", "wear", CLOTHES], ["Farbe", "coat", COATS], ["Haut", "skin", SKINS], ["Frisur", "hairdo", HAIRDOS], ["Haarfarbe", "hair", HAIRS]]:
		var key: String = entry[1]
		var values: Array = entry[2]
		looks.add_child(UiKit.button(entry[0], func() -> void:
			var next: int = (values.find(_choice["look"][key]) + 1) % values.size()
			_choice["look"][key] = values[next]
			portrait.show_look(_choice["look"])))
	for entry: Array in [["Brille", "glasses"], ["Bart", "beard"]]:
		var key: String = entry[1]
		looks.add_child(UiKit.button(entry[0], func() -> void:
			_choice["look"][key] = not _choice["look"].get(key, false)
			portrait.show_look(_choice["look"])))
	line.add_child(looks)
	column.add_child(line)
	column.add_child(UiKit.label("Freie Punkte: %d" % _points_left(), 23, UiKit.AMBER))
	for id: String in Rules.ATTRIBUTES:
		var row: HBoxContainer = UiKit.row(6)
		var label: Label = UiKit.label(str(Rules.ATTRIBUTES[id]["name"]), 22)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.tooltip_text = str(Rules.ATTRIBUTES[id]["text"])
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		row.add_child(label)
		row.add_child(_step_button("−", id, -1))
		row.add_child(UiKit.label("%2d" % int(_choice["attributes"][id]), 24, UiKit.AMBER))
		row.add_child(_step_button("+", id, 1))
		column.add_child(row)


func _step_button(text: String, id: String, step: int) -> Button:
	var button: Button = UiKit.button(text, func() -> void:
		_choice["attributes"][id] = int(_choice["attributes"][id]) + step
		_show_custom())
	var value: int = int(_choice["attributes"][id]) + step
	button.disabled = value < Rules.ATTRIBUTE_MIN or value > Rules.ATTRIBUTE_MAX or (step > 0 and _points_left() <= 0)
	button.custom_minimum_size.x = 36
	button.add_theme_font_size_override("font_size", 16)
	return button


func _toggle(list: Array, id: String, limit: int) -> void:
	if id in list:
		list.erase(id)
	elif list.size() < limit:
		list.append(id)
	_show_custom()


func _fill_tags(column: VBoxContainer) -> void:
	column.add_child(UiKit.label("Drei Hauptfächer (+%d)" % Rules.TAG_BONUS, 23, UiKit.AMBER))
	for id: String in Rules.SKILLS:
		var chosen: bool = id in _choice["tags"]
		var button: Button = UiKit.screen_button("%s %s  %d %%" % ["[x]" if chosen else "[ ]", Rules.SKILLS[id]["name"], Rules.base_skill(_choice["attributes"], id) + (Rules.TAG_BONUS if chosen else 0)], func() -> void: _toggle(_choice["tags"], id, Rules.TAG_COUNT), Color.WHITE if chosen else UiKit.GREEN)
		button.tooltip_text = str(Rules.SKILLS[id]["text"])
		column.add_child(button)


func _fill_traits(column: VBoxContainer) -> void:
	column.add_child(UiKit.label("Bis zu zwei Marotten", 23, UiKit.AMBER))
	var catalog: Dictionary = Content.load_file("perks")["traits"]
	for id: String in catalog:
		var chosen: bool = id in _choice["traits"]
		column.add_child(UiKit.screen_button("%s %s: %s" % ["[x]" if chosen else "[ ]", catalog[id]["name"], catalog[id]["text"]], func() -> void: _toggle(_choice["traits"], id, Rules.TRAIT_MAX), Color.WHITE if chosen else UiKit.GREEN, 19))
