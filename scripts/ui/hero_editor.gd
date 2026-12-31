class_name HeroEditor
extends Control

## Choice between three prepared heroes, a freely built one and the descendant of an earlier hero.

signal hero_ready(choice: Dictionary)
signal cancelled

const TRAIT_HINT: String = "Bis zu zwei Marotten, gern auch keine. Jede hilft und schadet zugleich."
const VALUE_HINT: String = "Fahr mit der Maus über einen Wert, um mehr zu erfahren. Punkte gehen bis 10, Marotten auch darüber."
## Wider than this the page only gets margins.
const WIDEST: float = 1500.0

var _choice: Dictionary = {}
var _page: Control = null
var _difficulty: String = Rules.DEFAULT_DIFFICULTY
## Called after every change. Each one brings a single control up to date.
var _watchers: Array[Callable] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_rng.randomize()
	resized.connect(_fit_margins)
	_show_prepared()


func _draw() -> void:
	UiKit.draw_metal(self, Rect2(Vector2.ZERO, size))


func _new_page() -> VBoxContainer:
	if _page != null:
		_page.queue_free()
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	_page = margin
	_fit_margins()
	var column: VBoxContainer = UiKit.column(12)
	margin.add_child(column)
	return column


func _fit_margins() -> void:
	var side: int = maxi(28, roundi((size.x - WIDEST) / 2.0))
	for edge: String in ["left", "right"]:
		_page.add_theme_constant_override("margin_" + edge, side)
	for edge: String in ["top", "bottom"]:
		_page.add_theme_constant_override("margin_" + edge, 24)


func _show_prepared() -> void:
	var column: VBoxContainer = _new_page()
	column.add_child(UiKit.headline(Language.t("Auf wen fiel das Los?"), 38))
	var cards: HBoxContainer = UiKit.row(16)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(cards)
	for raw: Variant in Content.load_file("heroes")["heroes"]:
		cards.add_child(_card(raw as Dictionary))
	var footer: HBoxContainer = UiKit.row(12)
	footer.add_child(UiKit.button(Language.t("Zurück"), func() -> void: cancelled.emit()))
	footer.add_child(UiKit.button(Language.t("Eigene Figur anlegen"), func() -> void:
		if _is_heir():
			_choice = {}
		_show_custom()))
	var ancestors: Array = Ancestry.all()
	var heir: Button = UiKit.button(Language.t("Als Nachfahre beginnen"), _show_ancestors.bind(ancestors))
	heir.disabled = ancestors.is_empty()
	if heir.disabled:
		heir.tooltip_text = Language.t("Erst muss jemand sterben. Bring eine Geschichte zu Ende.")
	footer.add_child(heir)
	column.add_child(_difficulty_row())
	column.add_child(footer)


func _difficulty_row() -> DifficultyPicker:
	return DifficultyPicker.new(_difficulty, func(id: String) -> void: _difficulty = id)


func _send(hero: Dictionary) -> void:
	var choice: Dictionary = hero.duplicate()
	choice["difficulty"] = _difficulty
	hero_ready.emit(choice)


# --- Descendants --------------------------------------------------------------

func _is_heir() -> bool:
	return _choice.has("ancestor")


## A gallery of everybody who has something to leave.
func _show_ancestors(ancestors: Array) -> void:
	var column: VBoxContainer = _new_page()
	column.add_child(UiKit.headline(str(Ancestry.words()["title"]), 38))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var cards: HBoxContainer = UiKit.row(16)
	cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(cards)
	column.add_child(scroll)
	for ancestor: Dictionary in ancestors:
		cards.add_child(_ancestor_card(ancestor, ancestors))
	column.add_child(UiKit.button(Language.t("Zurück"), _show_prepared))
	(column.get_child(-1) as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func _ancestor_card(ancestor: Dictionary, ancestors: Array) -> Control:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(14))
	screen.custom_minimum_size.x = 330
	var column: VBoxContainer = UiKit.column(6)
	screen.add_child(column)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(300, 190)
	portrait.show_look(ancestor["look"])
	column.add_child(portrait)
	column.add_child(UiKit.headline(str(ancestor["name"]), 28))
	var words: VBoxContainer = UiKit.column(5)
	column.add_child(UiKit.scroll(words)) # Large letters need more room than there is.
	words.add_child(UiKit.label(Language.t("Stufe %d, %d. Generation") % [int(ancestor.get("level", 1)), int(ancestor.get("generation", 1))], 21, UiKit.GREEN_DIM))
	words.add_child(UiKit.wrapped(str(Ancestry.words()["graves"][ancestor["end"]]["fate"]), 21))
	if ancestor.get("alive", false):
		words.add_child(UiKit.wrapped(Language.t("Lebt in einem Spielstand noch. Das hat in dieser Familie nie jemanden am Erben gehindert."), 19, UiKit.AMBER))
	_add_quirk(words, str(ancestor["quirk"]))
	column.add_child(UiKit.button(Language.t("Beerben"), func() -> void:
		_choice = Ancestry.child_of(ancestor, _rng)
		_show_heirlooms(ancestors)))
	return screen


## The quirk nobody chose.
func _add_quirk(column: VBoxContainer, id: String) -> void:
	var data: Dictionary = Content.load_file("perks")["traits"][id]
	var line: HBoxContainer = UiKit.row(8)
	line.add_child(TraitPicture.create(id, Vector2(110, 60)))
	var words: VBoxContainer = UiKit.column(0)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(UiKit.wrapped(Language.t("Vererbt: %s") % data["name"], 19, UiKit.PAPER))
	words.add_child(UiKit.wrapped(Rules.effect_text(data["effects"]), 17, UiKit.AMBER))
	line.add_child(words)
	line.tooltip_text = str(data["text"])
	column.add_child(line)


func _show_heirlooms(ancestors: Array) -> void:
	var ancestor: Dictionary = _choice["ancestor"]
	var column: VBoxContainer = _new_page()
	column.add_child(UiKit.headline(Language.t("Was hat dir %s hinterlassen?") % ancestor["name"], 38))
	column.add_child(UiKit.wrapped(Language.t("Die Marotte bekommst du auf jeden Fall. Von den Sachen darfst du dir eine aussuchen, den Rest hat die Verwandtschaft."), 22, UiKit.PAPER))
	var cards: HBoxContainer = UiKit.row(16)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(cards)
	for entry: Dictionary in Ancestry.heirlooms(ancestor):
		var screen: PanelContainer = UiKit.panel(UiKit.screen_box(14))
		screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lines: VBoxContainer = UiKit.column(8)
		screen.add_child(lines)
		lines.add_child(ItemIcon.create(entry["item"], Vector2(200, 150)))
		var name: Label = UiKit.wrapped(str(entry["name"]), 28, UiKit.AMBER)
		name.add_theme_font_override("font", UiKit.head_font())
		lines.add_child(name)
		lines.add_child(UiKit.scroll(UiKit.wrapped(str(entry["text"]), 21)))
		lines.add_child(UiKit.button(Language.t("Das nehme ich"), func() -> void:
			_choice["heirloom"] = entry["id"]
			_show_custom()))
		cards.add_child(screen)
	column.add_child(UiKit.button(Language.t("Zurück"), _show_ancestors.bind(ancestors)))
	(column.get_child(-1) as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


# --- Heroes -------------------------------------------------------------------

func _card(hero: Dictionary) -> Control:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(14))
	screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column: VBoxContainer = UiKit.column(5)
	screen.add_child(column)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(200, 112)
	portrait.show_look(hero["look"])
	column.add_child(portrait)
	column.add_child(UiKit.headline(str(hero["name"]), 28))
	var words: VBoxContainer = UiKit.column(5)
	column.add_child(UiKit.scroll(words)) # Large letters need more room than there is.
	words.add_child(UiKit.label(str(hero["title"]), 22, UiKit.GREEN_DIM))
	words.add_child(UiKit.wrapped(str(hero["text"]), 21))
	var values: PackedStringArray = PackedStringArray()
	for id: String in Rules.ATTRIBUTES:
		values.append("%s %d" % [Language.t(Rules.ATTRIBUTES[id]["name"]), int(hero["attributes"][id])])
	words.add_child(UiKit.wrapped(", ".join(values), 19, UiKit.AMBER))
	var tags: PackedStringArray = PackedStringArray()
	for id: Variant in hero["tags"]:
		tags.append(Language.t(Rules.SKILLS[id]["name"]))
	words.add_child(UiKit.wrapped(Language.t("Hauptfächer: ") + ", ".join(tags), 19))
	for id: Variant in hero["traits"]:
		var data: Dictionary = Content.load_file("perks")["traits"][id]
		var line: HBoxContainer = UiKit.row(8)
		line.add_child(TraitPicture.create(str(id), Vector2(78, 42)))
		line.add_child(UiKit.wrapped(str(data["name"]), 19, UiKit.PAPER))
		line.tooltip_text = "%s. %s" % [Rules.effect_text(data["effects"]), data["text"]]
		words.add_child(line)
	column.add_child(UiKit.button(Language.t("Losschicken"), _send.bind(hero)))
	return screen


func _show_custom() -> void:
	if _choice.is_empty():
		_choice = {"name": Language.t("Alex Losfall"), "attributes": {}, "tags": [], "traits": [], "look": Appearance.default_look()}
		for id: String in Rules.ATTRIBUTES:
			_choice["attributes"][id] = Rules.ATTRIBUTE_BASE
	_watchers.clear()
	var column: VBoxContainer = _new_page()
	var header: HBoxContainer = UiKit.row(8)
	var title: Label = UiKit.headline(Language.t("Nachfahre von %s") % _choice["ancestor"]["name"] if _is_heir() else Language.t("Eigene Figur"), 34)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	column.add_child(header)
	var halves: HBoxContainer = UiKit.row(14)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(halves)
	halves.add_child(_mirror())
	var stage: Control = _add_tabs(header, halves, [[Language.t("1  Aussehen"), _looks_page()], [Language.t("2  Werte und Fächer"), _values_page()], [Language.t("3  Marotten"), _traits_page()]], 20)
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(_difficulty_row())
	column.add_child(_footer())
	_refresh()


## One button per page. All pages stay alive, so nothing jumps back when something changes.
func _add_tabs(bar: Container, parent: Container, pages: Array[Array], font_size: int) -> Control:
	var stage: PanelContainer = UiKit.panel(StyleBoxEmpty.new())
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(stage)
	var buttons: Array[Button] = []
	var turn_to: Callable = func(index: int) -> void:
		for i: int in pages.size():
			(pages[i][1] as Control).visible = i == index
			UiKit.light_up(buttons[i], i == index)
	for i: int in pages.size():
		var button: Button = UiKit.button(str(pages[i][0]), turn_to.bind(i))
		UiKit.size_text(button, font_size)
		buttons.append(button)
		bar.add_child(button)
		stage.add_child(pages[i][1])
	turn_to.call(0)
	return stage


func _footer() -> HBoxContainer:
	var footer: HBoxContainer = UiKit.row(12)
	footer.add_child(UiKit.button(Language.t("Zurück"), _show_heirlooms.bind(Ancestry.all()) if _is_heir() else _show_prepared))
	var start: Button = UiKit.button(Language.t("Losschicken"), func() -> void: _send(_choice))
	footer.add_child(start)
	var note: Label = UiKit.label("", 21, UiKit.PAPER)
	footer.add_child(note)
	_watchers.append(func() -> void:
		var open: PackedStringArray = PackedStringArray()
		var points: int = _points_left()
		var tags: int = Rules.TAG_COUNT - (_choice["tags"] as Array).size()
		if points > 0:
			open.append(Language.t("%d %s verteilen") % [points, Language.t("Punkt") if points == 1 else Language.t("Punkte")])
		if tags > 0:
			open.append(Language.t("%d %s wählen") % [tags, Language.t("Hauptfach") if tags == 1 else Language.t("Hauptfächer")])
		start.disabled = not open.is_empty()
		note.text = "" if open.is_empty() else Language.t("Noch offen auf Seite 2: %s.") % Language.t(" und ").join(open))
	return footer


func _refresh() -> void:
	for watcher: Callable in _watchers:
		watcher.call()


## An attribute as the game will start with it.
func _starting_attribute(id: String) -> int:
	return Rules.attribute_with(int(_choice["attributes"][id]), _quirk_bonus("attribute:" + id))


## What the chosen quirks add to one value.
func _quirk_bonus(kind: String) -> int:
	var total: int = 0
	for id: Variant in _choice["traits"]:
		total += int(Content.load_file("perks")["traits"][id]["effects"].get(kind, 0))
	return total


## The skill as the game will start with it: main subject and quirks included.
func _starting_skill(id: String) -> int:
	var attributes: Dictionary = {}
	for key: String in Rules.ATTRIBUTES:
		attributes[key] = _starting_attribute(key)
	var value: int = Rules.base_skill(attributes, id) + _quirk_bonus("skill:" + id)
	return clampi(value + (Rules.TAG_BONUS if id in _choice["tags"] else 0), 0, Rules.SKILL_MAX)


## " (+15)" behind a value that quirks change.
func _quirk_note(kind: String) -> String:
	var amount: int = _quirk_bonus(kind)
	return "" if amount == 0 else "  (%s %s)" % [Language.t("Marotte"), StatSheet.signed(amount)]


func _points_left() -> int:
	var used: int = 0
	for id: String in Rules.ATTRIBUTES:
		used += int(_choice["attributes"][id]) - Rules.ATTRIBUTE_BASE
	return Rules.ATTRIBUTE_POINTS - used


# --- The figure on the left ---------------------------------------------------

func _mirror() -> Control:
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(12))
	screen.custom_minimum_size.x = 316
	var column: VBoxContainer = UiKit.column(8)
	screen.add_child(column)
	var name: LineEdit = LineEdit.new()
	name.text = str(_choice["name"])
	name.max_length = 24
	name.text_changed.connect(func(text: String) -> void: _choice["name"] = text.strip_edges() if text.strip_edges() != "" else Language.t("Niemand"))
	column.add_child(name)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(286, 210)
	column.add_child(portrait)
	var line: HBoxContainer = UiKit.row(8)
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(line)
	var figure: FigurePreview = FigurePreview.new()
	figure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(figure)
	var buttons: VBoxContainer = UiKit.column(6)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_child(UiKit.button(Language.t("Drehen"), figure.turn))
	buttons.add_child(UiKit.button(Language.t("Laufen"), figure.toggle_walk))
	buttons.add_child(UiKit.button(Language.t("Würfeln"), func() -> void:
		_choice["look"] = Appearance.random_look(_rng)
		_refresh(), Language.t("Ein zufälliges Aussehen")))
	line.add_child(buttons)
	_watchers.append(func() -> void:
		portrait.show_look(_choice["look"])
		figure.show_look(_choice["look"]))
	return screen


# --- Page 1: looks ------------------------------------------------------------

func _looks_page() -> Control:
	var column: VBoxContainer = UiKit.column(8)
	var bar: HBoxContainer = UiKit.row(6)
	column.add_child(bar)
	var pages: Array[Array] = []
	for page: Dictionary in Appearance.PAGES:
		var frame: VBoxContainer = VBoxContainer.new()
		var rows: VBoxContainer = GameWindow.add_monitor(frame)
		rows.add_theme_constant_override("separation", 10)
		for row: Dictionary in page["rows"]:
			rows.add_child(_look_row(row))
		pages.append([Language.t(page["name"]), frame])
	_add_tabs(bar, column, pages, 18)
	return column


func _look_row(row: Dictionary) -> Control:
	var line: HBoxContainer = UiKit.row(10)
	var caption: Label = UiKit.label(Language.t(row["name"]), 22, UiKit.AMBER)
	caption.custom_minimum_size.x = 128
	line.add_child(caption)
	var choices: HFlowContainer = HFlowContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("h_separation", 5)
	choices.add_theme_constant_override("v_separation", 5)
	line.add_child(choices)
	var key: String = row["key"]
	if row.has("colors"):
		for color: String in row["colors"]:
			choices.add_child(_swatch(key, color))
	else:
		for option: Array in row["options"]:
			choices.add_child(_look_button(key, Language.t(option[0]), option[1]))
	return line


func _look_button(key: String, text: String, value: Variant) -> Button:
	var button: Button = UiKit.button(text, _wear.bind(key, value))
	UiKit.size_text(button, 17)
	_watchers.append(func() -> void: UiKit.light_up(button, Appearance.same(_choice["look"][key], value)))
	return button


func _swatch(key: String, color: String) -> Button:
	var button: Button = UiKit.button("", _wear.bind(key, color))
	button.custom_minimum_size = Vector2(38, 32)
	button.add_theme_stylebox_override("hover", UiKit.box(Color(color).lightened(0.12), UiKit.AMBER, 3, 4))
	button.add_theme_stylebox_override("pressed", UiKit.box(Color(color), UiKit.AMBER, 3, 4))
	_watchers.append(func() -> void:
		var chosen: bool = _choice["look"][key] == color
		button.add_theme_stylebox_override("normal", UiKit.box(Color(color), Color.WHITE if chosen else UiKit.METAL_DARK, 4 if chosen else 2, 4)))
	return button


func _wear(key: String, value: Variant) -> void:
	_choice["look"][key] = value
	_refresh()


# --- Page 2: attributes and skills --------------------------------------------

func _values_page() -> Control:
	var column: VBoxContainer = UiKit.column(8)
	var halves: HBoxContainer = UiKit.row(14)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(halves)
	var note: Label = UiKit.wrapped(Language.t(VALUE_HINT), 21, UiKit.PAPER)
	note.custom_minimum_size.y = 50
	column.add_child(note)
	_fill_attributes(GameWindow.add_monitor(halves), note)
	_fill_tags(GameWindow.add_monitor(halves), note)
	return column


## Shows the text while the mouse is on the control.
func _explain(control: Control, note: Label, text: String, otherwise: String) -> void:
	control.mouse_entered.connect(func() -> void: note.text = text)
	control.mouse_exited.connect(func() -> void: note.text = otherwise)


func _fill_attributes(column: VBoxContainer, note: Label) -> void:
	column.add_theme_constant_override("separation", 14)
	var free: Label = UiKit.label("", 24, UiKit.AMBER)
	column.add_child(free)
	_watchers.append(func() -> void: free.text = Language.t("Freie Punkte: %d") % _points_left())
	for id: String in Rules.ATTRIBUTES:
		var row: HBoxContainer = UiKit.row(6)
		var label: Label = UiKit.label(str(Language.t(Rules.ATTRIBUTES[id]["name"])), 24)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		row.add_child(_step_button("−", id, -1))
		var value: Label = UiKit.label("", 26, UiKit.AMBER)
		value.custom_minimum_size.x = 30
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		row.add_child(value)
		row.add_child(_step_button("+", id, 1))
		_watchers.append(func() -> void:
			value.text = str(_starting_attribute(id))
			label.text = Language.t(Rules.ATTRIBUTES[id]["name"]) + _quirk_note("attribute:" + id))
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		_explain(row, note, "%s: %s" % [Language.t(Rules.ATTRIBUTES[id]["name"]), Language.t(Rules.ATTRIBUTES[id]["text"])], Language.t(VALUE_HINT))
		column.add_child(row)


func _step_button(text: String, id: String, step: int) -> Button:
	var button: Button = UiKit.button(text, func() -> void:
		_choice["attributes"][id] = int(_choice["attributes"][id]) + step
		_refresh())
	button.custom_minimum_size.x = 40
	UiKit.size_text(button, 16)
	_watchers.append(func() -> void:
		var value: int = int(_choice["attributes"][id]) + step
		button.disabled = value < Rules.ATTRIBUTE_MIN or value > Rules.ATTRIBUTE_MAX or (step > 0 and _points_left() <= 0))
	return button


func _toggle(list: Array, id: String, limit: int) -> void:
	if id in list:
		list.erase(id)
	elif list.size() < limit:
		list.append(id)
	_refresh()


func _fill_tags(column: VBoxContainer, note: Label) -> void:
	column.add_theme_constant_override("separation", 5)
	column.add_child(UiKit.label(Language.t("Drei Hauptfächer (+%d)") % Rules.TAG_BONUS, 24, UiKit.AMBER))
	for id: String in Rules.SKILLS:
		var button: Button = UiKit.screen_button("", func() -> void: _toggle(_choice["tags"], id, Rules.TAG_COUNT))
		_explain(button, note, "%s: %s" % [Language.t(Rules.SKILLS[id]["name"]), Language.t(Rules.SKILLS[id]["text"])], Language.t(VALUE_HINT))
		_watchers.append(func() -> void:
			var chosen: bool = id in _choice["tags"]
			button.text = "%s %s  %d %%%s" % ["[x]" if chosen else "[ ]", Language.t(Rules.SKILLS[id]["name"]), _starting_skill(id), _quirk_note("skill:" + id)]
			button.add_theme_color_override("font_color", Color.WHITE if chosen else UiKit.GREEN))
		column.add_child(button)


# --- Page 3: quirks -----------------------------------------------------------

func _traits_page() -> Control:
	var column: VBoxContainer = UiKit.column(8)
	var note: Label = UiKit.wrapped(Language.t(TRAIT_HINT), 21, UiKit.PAPER)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 5
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var catalog: Dictionary = Content.load_file("perks")["traits"]
	for id: String in catalog:
		if not Ancestry.is_heir_quirk(id) or id in _choice["traits"]:
			grid.add_child(_trait_card(id, catalog[id], note))
	column.add_child(UiKit.scroll(grid))
	note.custom_minimum_size.y = 50
	column.add_child(note)
	return column


## The inherited quirk does not use up a choice.
func _most_traits() -> int:
	return Rules.TRAIT_MAX + (1 if _is_heir() else 0)


## Picture, name and effects. The story behind it appears below while the mouse is on the card.
func _trait_card(id: String, data: Dictionary, note: Label) -> Button:
	var card: Button = UiKit.button("", func() -> void:
		if not Ancestry.is_heir_quirk(id): # Family cannot be chosen.
			_toggle(_choice["traits"], id, _most_traits()))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(170, 196)
	_explain(card, note, "%s: %s" % [data["name"], data["text"]], Language.t(TRAIT_HINT))
	var column: VBoxContainer = UiKit.column(2)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	var picture: TraitPicture = TraitPicture.create(id, Vector2(0, 88))
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(picture)
	var name: Label = UiKit.wrapped(Language.t("Vererbt: %s") % data["name"] if Ancestry.is_heir_quirk(id) else str(data["name"]), 19, UiKit.AMBER)
	name.add_theme_font_override("font", UiKit.head_font())
	name.add_theme_constant_override("line_spacing", -2)
	column.add_child(name)
	for line: Dictionary in Rules.effect_lines(data["effects"]):
		column.add_child(UiKit.label(str(line["text"]), 17, ItemFacts.BETTER if line["good"] else ItemFacts.WORSE))
	for part: Node in column.get_children():
		(part as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.keep_size(column) # The cards are full.
	_watchers.append(func() -> void:
		var chosen: bool = id in _choice["traits"]
		UiKit.light_up(card, chosen)
		card.disabled = not chosen and (_choice["traits"] as Array).size() >= _most_traits()
		column.modulate = Color(1, 1, 1, 0.45) if card.disabled else Color.WHITE)
	return card
