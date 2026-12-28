class_name CharacterWindow
extends GameWindow

## Wanted poster: attributes, skills, perks and spending of points.

signal changed

var _state: GameState = null
var _left: VBoxContainer = null
var _middle: VBoxContainer = null
var _right: VBoxContainer = null
var _hint: Label = null


func _init(state: GameState) -> void:
	super(Language.t("Steckbrief: %s") % state.hero["name"], Vector2(1180, 700))
	_state = state
	var columns: HBoxContainer = UiKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_left = add_monitor(columns, 0.85)
	_middle = add_monitor(columns, 1.1)
	_right = add_monitor(columns, 1.1)
	_hint = UiKit.wrapped(Language.t("Fahr mit der Maus über einen Wert, um mehr zu erfahren."), 20, UiKit.PAPER)
	_hint.custom_minimum_size.y = 48
	content.add_child(_hint)
	refresh()


func refresh() -> void:
	for column: VBoxContainer in [_left, _middle, _right]:
		UiKit.clear(column)
	_fill_attributes()
	_fill_skills()
	_fill_perks()


func _with_hint(control: Control, text: String) -> Control:
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.mouse_entered.connect(func() -> void: _hint.text = text)
	return control


## What quirks and perks add, in green or red in front of the value.
func _add_bonus(line: HBoxContainer, kind: String) -> void:
	var total: int = _state.bonus(kind)
	if total == 0 or kind in ["food", "fast_reload"]:
		return
	# On the road a bonus shortens the value.
	line.add_child(UiKit.label("(%s)" % StatSheet.signed(-total if kind == "travel" else total), 18, ItemFacts.BETTER if total > 0 else ItemFacts.WORSE))


## A value from the sheet, with its bonus and where that comes from.
func _value(kind: String, indent: String = "", shown: String = "") -> Control:
	var hint: String = Language.t(StatSheet.KINDS[kind]["text"]) + StatSheet.source_text(_state, kind)
	return _pair(indent + StatSheet.name_of(kind), shown if shown != "" else StatSheet.shown(_state, kind), hint, UiKit.GREEN, kind)


func _pair(name: String, value: String, hint: String, color: Color = UiKit.GREEN, kind: String = "") -> Control:
	var line: HBoxContainer = UiKit.row()
	var caption: Label = UiKit.label(name, 22, color)
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(caption)
	if kind != "":
		_add_bonus(line, kind)
	line.add_child(UiKit.label(value, 22, UiKit.AMBER))
	line.add_child(UiKit.label("", 22)) # Keeps the scroll bar off the numbers.
	return _with_hint(line, hint)


func _fill_attributes() -> void:
	for id: String in Rules.ATTRIBUTES:
		var data: Dictionary = Language.translate(Rules.ATTRIBUTES[id])
		_left.add_child(_pair(data["name"], str(_state.attribute(id)), data["text"] + StatSheet.source_text(_state, "attribute:" + id), UiKit.GREEN, "attribute:" + id))
	_left.add_child(UiKit.label("", 10))
	var level: int = _state.level()
	_left.add_child(_pair(Language.t("Stufe"), str(level), Language.t("Alle zwei Stufen darfst du eine Eigenheit wählen. Man wird ja wunderlich.")))
	_left.add_child(_pair(Language.t("Erfahrung"), "%d / %d" % [int(_state.hero["xp"]), Rules.xp_for_level(level + 1)], Language.t("Erfahrung gibt es für Kämpfe, Missionen und kluge Sätze.")))
	_left.add_child(_value("hp", "", "%d / %d" % [int(_state.hero["hp"]), _state.max_hp()]))
	for kind: String in ["ap", "evasion", "crit", "absorb", "block", "sequence", "carry", "points"]:
		if StatSheet.is_listed(_state, kind):
			_left.add_child(_value(kind))
	_left.add_child(_pair(Language.t("Leumund"), _state.karma_title(), Language.t("Was die Stadt über dich sagt, wenn du nicht im Raum bist.")))


func _fill_skills() -> void:
	var points: int = int(_state.hero["points"])
	if points > 0:
		_middle.add_child(UiKit.headline(Language.t("▲ %d Punkte zu verteilen") % points, 25))
	else:
		_middle.add_child(UiKit.label(Language.t("Fertigkeiten, keine freien Punkte"), 22, UiKit.GREEN_DIM))
	for id: String in Rules.SKILLS:
		var data: Dictionary = Language.translate(Rules.SKILLS[id])
		var tagged: bool = id in _state.hero["tags"]
		var line: HBoxContainer = UiKit.row()
		var name: Label = UiKit.label(("• " if tagged else "  ") + str(data["name"]), 23, Color.WHITE if tagged else UiKit.GREEN)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(name)
		_add_bonus(line, "skill:" + id)
		line.add_child(UiKit.label("%d %%" % _state.skill(id), 23, UiKit.AMBER))
		if points > 0:
			line.add_child(_train_button("+1", id, 1))
			line.add_child(_train_button("+5", id, 5))
		_middle.add_child(_with_hint(line, str(data["text"]) + (Language.t(" Hauptfach: Jeder Punkt zählt doppelt.") if tagged else "") + StatSheet.source_text(_state, "skill:" + id)))
		for kind: String in StatSheet.BELOW.get(id, []):
			if StatSheet.is_listed(_state, kind):
				_middle.add_child(_value(kind, "     "))


func _train_button(text: String, id: String, times: int) -> Button:
	var button: Button = UiKit.button(text, func() -> void:
		for i: int in times:
			_state.train(id)
		changed.emit()
		refresh())
	button.add_theme_font_size_override("font_size", 15)
	return button


func _fill_perks() -> void:
	var catalog: Dictionary = Content.load_file("perks")
	if int(_state.hero["perk_picks"]) > 0:
		_offer_perks(catalog["perks"])
	for id: Variant in _state.hero["traits"]:
		var data: Dictionary = catalog["traits"][id]
		var line: HBoxContainer = UiKit.row(10)
		line.add_child(TraitPicture.create(str(id), Vector2(120, 65)))
		var words: VBoxContainer = UiKit.column(0)
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(UiKit.label(Language.t("Marotte"), 18, UiKit.GREEN_DIM.lightened(0.2)))
		words.add_child(UiKit.wrapped(str(data["name"]), 21))
		_add_effects(words, data["effects"])
		line.add_child(words)
		_right.add_child(_with_hint(line, "%s. %s" % [Rules.effect_text(data["effects"]), data["text"]]))
	for id: Variant in _state.hero["perks"]:
		var data: Dictionary = catalog["perks"][id]
		var words: VBoxContainer = UiKit.column(0)
		words.add_child(UiKit.wrapped(Language.t("Eigenheit: %s") % data["name"], 21))
		_add_effects(words, data["effects"])
		_right.add_child(_with_hint(words, data["text"]))
	if int(_state.hero["perk_picks"]) <= 0:
		_right.add_child(UiKit.wrapped(Language.t("Eigenheiten wählst du auf den Stufen 2, 4, 6 und so weiter."), 20, UiKit.GREEN_DIM))


## One coloured line per effect, so nobody has to look for what a choice did.
func _add_effects(column: VBoxContainer, effects: Dictionary) -> void:
	for line: Dictionary in Rules.effect_lines(effects):
		column.add_child(UiKit.label(str(line["text"]), 18, ItemFacts.BETTER if line["good"] else ItemFacts.WORSE))
	for part: Control in column.get_children():
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE


## One card per perk with the values before and after. A click takes it.
func _offer_perks(perks: Dictionary) -> void:
	_right.add_child(UiKit.headline(Language.t("▲ Wähle eine neue Eigenheit"), 25))
	for id: String in _state.available_perks():
		var data: Dictionary = perks[id]
		var card: PanelContainer = UiKit.panel(UiKit.box(Color(0.15, 0.12, 0.04), UiKit.AMBER, 1, 6))
		var column: VBoxContainer = UiKit.column(0)
		card.add_child(column)
		var title: Label = UiKit.headline(str(data["name"]), 21)
		column.add_child(title)
		column.add_child(UiKit.wrapped(str(data["text"]), 20, UiKit.PAPER))
		for change: Dictionary in StatSheet.preview(_state, id):
			column.add_child(UiKit.label("%s: %s ▶ %s" % [change["name"], change["before"], change["after"]], 20, ItemFacts.BETTER if change["good"] else ItemFacts.WORSE))
		for part: Control in [column] + column.get_children():
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.mouse_entered.connect(func() -> void: card.modulate = Color(1.4, 1.3, 1.1))
		card.mouse_exited.connect(func() -> void: card.modulate = Color.WHITE)
		card.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				_take(id))
		_right.add_child(card)
	_right.add_child(UiKit.label("", 10))


func _take(id: String) -> void:
	_state.take_perk(id)
	AudioManager.play("level")
	changed.emit()
	refresh.call_deferred()
