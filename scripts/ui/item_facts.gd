class_name ItemFacts
extends VBoxContainer

## All values of an item as tiles, readable at a glance. Green and red numbers compare
## it to what is in the hand or worn at the moment.

const BETTER: Color = Color(0.45, 1.0, 0.45)
const WORSE: Color = Color(1.0, 0.45, 0.32)

var _state: GameState = null
var _current: Dictionary = {}


static func create(id: String, state: GameState) -> ItemFacts:
	var facts: ItemFacts = ItemFacts.new()
	facts._state = state
	facts.add_theme_constant_override("separation", 6)
	facts._build(id)
	return facts


func _build(id: String) -> void:
	var data: Dictionary = Content.item(id)
	var type: String = str(data["type"])
	var worn: String = str(_state.hero[type]) if type in ["weapon", "armor"] else ""
	if worn != "" and worn != id:
		_current = Content.item(worn)
	var tiles: HFlowContainer = HFlowContainer.new()
	tiles.add_theme_constant_override("h_separation", 6)
	tiles.add_theme_constant_override("v_separation", 6)
	add_child(tiles)
	match type:
		"weapon":
			tiles.add_child(_tile(Language.t("Schaden"), "%d–%d" % [int(data["min"]), int(data["max"])], _change(data, ["min", "max"], 0.5), UiKit.AMBER))
			tiles.add_child(_tile(Language.t("Kosten"), Language.t("%d AP") % int(data["ap"]), _change(data, ["ap"], -1.0)))
			tiles.add_child(_tile(Language.t("Reichweite"), str(int(data["range"])), _change(data, ["range"], 1.0)))
			if data.has("magazine") and not data.get("natural", false):
				tiles.add_child(_tile(Language.t("Magazin"), str(int(data["magazine"])), 0.0))
			if data.has("ammo"):
				add_child(_ammo_line(data["ammo"]))
			if data.has("burst"):
				add_child(_note(Language.t("Dauerfeuer"), Language.t("%d Schuss für %d AP") % [int(data["burst"]["shots"]), int(data["burst"]["ap"])]))
			if data.get("ignores_armor", false):
				add_child(_note(Language.t("Besonders"), Language.t("geht durch die Panzerung von Maschinen")))
			elif int(data.get("crit", 0)) > 0:
				add_child(_note(Language.t("Besonders"), Language.t("+%d %% kritische Treffer") % int(data["crit"])))
		"armor":
			tiles.add_child(_tile(Language.t("Schutz"), str(int(data["block"])), _change(data, ["block"], 1.0), UiKit.AMBER))
			tiles.add_child(_tile(Language.t("Schluckt"), "%d %%" % int(data["absorb"]), _change(data, ["absorb"], 1.0)))
			tiles.add_child(_tile(Language.t("Ausweichen"), "+%d" % int(data["evasion"]), _change(data, ["evasion"], 1.0)))
		"aid":
			if data.has("heal"):
				tiles.add_child(_tile(Language.t("Heilt"), Language.t("%d TP") % _state.healing(id), 0.0, UiKit.AMBER))
		"ammo":
			tiles.add_child(_tile(Language.t("Dabei"), str(_state.count(id)), 0.0, UiKit.AMBER))
			add_child(_note(Language.t("Passt in"), ", ".join(_weapons_for(id))))
	tiles.add_child(_tile(Language.t("Gewicht"), _weight_text(int(data["grams"])), _change(data, ["grams"], -0.001) if not _current.is_empty() else 0.0, UiKit.GREEN))
	tiles.add_child(_tile(Language.t("Wert"), str(int(data["value"])), 0.0, UiKit.GREEN))
	if not _current.is_empty():
		add_child(UiKit.label(Language.t("Kleine Zahlen: Unterschied zu %s") % _current["name"], 18, UiKit.GREEN_DIM))


static func _weight_text(grams: int) -> String:
	return "%d g" % grams if grams < 1000 else Language.decimal("%.1f kg" % (grams / 1000.0))


static func _weapons_for(ammo: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for data: Dictionary in Content.load_file("items").values():
		if data.get("ammo", "") == ammo:
			out.append(str(data["name"]))
	return out


## Sum of the differences to the current equipment. Positive is always good.
func _change(data: Dictionary, keys: Array, factor: float) -> float:
	var sum: float = 0.0
	if not _current.is_empty():
		for key: String in keys:
			sum += float(data.get(key, 0)) - float(_current.get(key, 0))
	return sum * factor


func _tile(caption: String, value: String, change: float, color: Color = UiKit.PAPER) -> Control:
	var frame: PanelContainer = UiKit.panel(UiKit.box(Color(0.05, 0.13, 0.07), UiKit.GREEN_DIM, 1, 6))
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = UiKit.column(0)
	frame.add_child(column)
	column.add_child(UiKit.label(caption, 18, UiKit.GREEN))
	var line: HBoxContainer = UiKit.row(5)
	column.add_child(line)
	var number: Label = UiKit.label(value, 27, color)
	number.add_theme_font_override("font", UiKit.head_font())
	line.add_child(number)
	if absf(change) >= 0.05:
		var text: String = Language.decimal(("%+.1f" % change).trim_suffix(".0"))
		var note: Label = UiKit.label(("▲ " if change > 0.0 else "▼ ") + text.trim_prefix("+").trim_prefix("-"), 18, BETTER if change > 0.0 else WORSE)
		line.add_child(note)
	return frame


func _ammo_line(ammo: String) -> Control:
	var amount: int = _state.count(ammo)
	var line: HBoxContainer = _note(Language.t("Munition"), str(Content.item(ammo)["name"]), UiKit.AMBER)
	line.add_child(ItemIcon.create(ammo, Vector2(44, 28)))
	line.add_child(UiKit.label(Language.t("%d dabei") % amount if amount > 0 else Language.t("keine dabei"), 22, BETTER if amount > 0 else WORSE))
	return line


func _note(caption: String, text: String, color: Color = UiKit.PAPER) -> HBoxContainer:
	var line: HBoxContainer = UiKit.row(8)
	var left: Label = UiKit.label(caption, 20, UiKit.GREEN)
	left.custom_minimum_size.x = 92
	line.add_child(left)
	line.add_child(UiKit.wrapped(text, 22, color))
	return line
