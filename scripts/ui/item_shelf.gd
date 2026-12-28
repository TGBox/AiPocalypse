class_name ItemShelf
extends VBoxContainer

## Toolbar to filter and sort item lists, shared by the backpack, trading and looting.

signal changed

const FILTERS: Array[Array] = [
	["Alles", []], ["Waffen", ["weapon"]], ["Munition", ["ammo"]], ["Kleidung", ["armor"]], ["Vorräte", ["aid"]], ["Anderes", ["misc", "scrap", "money"]],
]
const SORTS: Array[Array] = [["Art", "type"], ["Name", "name"], ["Wert", "value"], ["Gewicht", "grams"]]
const TYPE_ORDER: Array[String] = ["weapon", "ammo", "armor", "aid", "money", "misc"]

var filter: int = 0
var sorting: int = 0

var _narrow: bool = false
var _tabs: HBoxContainer = UiKit.row(4)
var _sorts: HBoxContainer = UiKit.row(4)


func _init(one_row: bool, narrow: bool = false) -> void:
	_narrow = narrow
	add_theme_constant_override("separation", 5)
	if one_row:
		var line: HBoxContainer = UiKit.row(16)
		_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tabs.size_flags_stretch_ratio = 1.5
		_sorts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(_tabs)
		line.add_child(_sorts)
		add_child(line)
	else:
		add_child(_tabs)
		add_child(_sorts)
	_show()


func _show() -> void:
	UiKit.clear(_tabs)
	UiKit.clear(_sorts)
	for i: int in FILTERS.size():
		_add_tab(_tabs, Language.t(FILTERS[i][0]), i == filter, func() -> void: filter = i)
	_sorts.add_child(UiKit.label(Language.t("Nach") if _narrow else Language.t("Sortiert nach"), 19, UiKit.PAPER))
	for i: int in SORTS.size():
		_add_tab(_sorts, Language.t(SORTS[i][0]), i == sorting, func() -> void: sorting = i)


func _add_tab(row: HBoxContainer, text: String, chosen: bool, choose: Callable) -> void:
	var tab: Button = UiKit.button(text, func() -> void:
		choose.call()
		_show()
		changed.emit())
	tab.add_theme_font_size_override("font_size", 14 if _narrow else 16)
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.light_up(tab, chosen)
	if _narrow:
		tab.clip_text = true
	row.add_child(tab)


## Ids of all items that pass the filter, in the chosen order.
func arrange(items: Dictionary) -> Array[String]:
	return arranged(items, FILTERS[filter][1], SORTS[sorting][1])


static func arranged(items: Dictionary, types: Array, key: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in items:
		if int(items[id]) > 0 and (types.is_empty() or str(Content.item(id)["type"]) in types):
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool:
		var first: Dictionary = Content.item(a)
		var second: Dictionary = Content.item(b)
		var difference: int = 0
		match key:
			"type":
				difference = TYPE_ORDER.find(str(first["type"])) - TYPE_ORDER.find(str(second["type"]))
			"value", "grams":
				difference = int(second[key]) - int(first[key])
		return difference < 0 if difference != 0 else str(first["name"]).naturalnocasecmp_to(str(second["name"])) < 0)
	return out


## The one number that matters, for the right edge of a list line.
static func headline_value(id: String, state: GameState) -> String:
	var data: Dictionary = Content.item(id)
	match str(data["type"]):
		"weapon":
			return "%d–%d" % [int(data["min"]), int(data["max"])]
		"armor":
			return Language.t("Schutz %d") % int(data["block"])
		"aid":
			return Language.t("+%d TP") % state.healing(id) if data.has("heal") else ""
	return ""
