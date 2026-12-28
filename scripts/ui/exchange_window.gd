class_name ExchangeWindow
extends GameWindow

## Two lists side by side with a common filter and order. Used for looting and for trading.
## Several bodies on one spot are listed below each other, each with its own belongings.

signal changed

var _state: GameState = null
var _other: Dictionary = {}
var _trading: bool = false
## [{"name": "Konrad", "items": {…}}], the first one is _other.
var _piles: Array[Dictionary] = []
var _mine: VBoxContainer = null
var _theirs: VBoxContainer = null
var _footer: Label = null
var _shown: String = ""
var _info: HBoxContainer = UiKit.row(14)
var _shelf: ItemShelf = ItemShelf.new(true)


func _init(title: String, state: GameState, other: Dictionary, trading: bool, more: Array[Dictionary] = []) -> void:
	super(title, Vector2(1200, 690))
	_state = state
	_other = other
	_piles.assign([{"name": title, "items": other}] if more.is_empty() else more)
	_trading = trading
	_shelf.changed.connect(refresh)
	content.add_child(_shelf)
	var columns: HBoxContainer = UiKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_mine = add_monitor(columns)
	_theirs = add_monitor(columns)
	_info.custom_minimum_size.y = 150
	content.add_child(_info)
	var footer: HBoxContainer = UiKit.row()
	_footer = UiKit.wrapped("", 20, UiKit.PAPER)
	footer.add_child(_footer)
	if not trading:
		footer.add_child(UiKit.button(Language.t("Alles nehmen"), _take_all))
	content.add_child(footer)
	refresh()


func refresh() -> void:
	_explain(_shown)
	UiKit.clear(_mine)
	UiKit.clear(_theirs)
	_fill(_mine, Language.t("Dein Rucksack"), _state.items, true, _other)
	for pile: Dictionary in _piles:
		_fill(_theirs, pile["name"], pile["items"], false, pile["items"])
	var text: String = Language.t("Traglast %d von %d kg.") % [_state.weight(), _state.carry_limit()]
	if _trading:
		text = Language.t("Du hast %d Bons, dein Gegenüber %d. Klick verkauft oder kauft ein Stück, mit Umschalt zehn. ") % [_state.count("pfandbon"), int(_other.get("pfandbon", 0))] + text
	_footer.text = text


func _fill(column: VBoxContainer, title: String, items: Dictionary, mine: bool, other: Dictionary) -> void:
	column.add_child(UiKit.headline(title, 22))
	var above: int = column.get_child_count()
	for id: String in _shelf.arrange(items):
		if _trading and id == "pfandbon":
			continue
		var data: Dictionary = Content.item(id)
		var line: HBoxContainer = UiKit.row(6)
		line.add_child(ItemIcon.create(id, Vector2(46, 28)))
		var text: String = str(data["name"])
		if int(items[id]) > 1:
			text += " × %d" % int(items[id])
		var allowed: bool = true
		var poor: bool = false
		var price_text: String = ""
		if _trading:
			allowed = not data.get("keep", false) or not mine
			var price: int = _state.sell_price(id) if mine else _state.buy_price(id)
			price_text = "%d" % price if allowed else Language.t("nie")
			poor = allowed and price > (int(_other.get("pfandbon", 0)) if mine else _state.count("pfandbon"))
		elif mine:
			allowed = not data.get("keep", false)
		var button: Button = UiKit.screen_button(text, _move.bind(id, mine, other), Color(0.80, 0.42, 0.30) if poor else UiKit.GREEN, 22)
		button.mouse_entered.connect(_explain.bind(id))
		button.disabled = not allowed
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(button)
		line.add_child(UiKit.label(ItemShelf.headline_value(id, _state), 20, UiKit.GREEN))
		if _trading:
			line.add_child(_price_label(price_text, poor))
		line.add_child(UiKit.label(" ", 20))
		column.add_child(line)
	if column.get_child_count() == above:
		column.add_child(UiKit.label(Language.t("Nichts davon da."), 21, UiKit.GREEN_DIM))


func _price_label(text: String, poor: bool) -> Label:
	var label: Label = UiKit.label(text, 23, UiKit.RED.lightened(0.25) if poor else UiKit.AMBER)
	label.custom_minimum_size.x = 48
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return label


## Picture, values and story of the thing below the mouse.
func _explain(id: String) -> void:
	_shown = id
	UiKit.clear(_info)
	if id == "":
		_info.add_child(UiKit.wrapped(Language.t("Fahr mit der Maus über etwas, um zu erfahren, was es kann und wem es fehlt."), 22, UiKit.AMBER))
		return
	var data: Dictionary = Content.item(id)
	var left: VBoxContainer = UiKit.column(2)
	left.custom_minimum_size.x = 400
	var top: HBoxContainer = UiKit.row(10)
	top.add_child(ItemIcon.create(id, Vector2(110, 58)))
	var title: Label = UiKit.wrapped(str(data["name"]), 23, UiKit.AMBER)
	title.add_theme_font_override("font", UiKit.head_font())
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(title)
	left.add_child(top)
	var story: Label = UiKit.wrapped(str(data.get("text", "")), 19, UiKit.PAPER)
	story.max_lines_visible = 4
	left.add_child(story)
	_info.add_child(left)
	var facts: ItemFacts = ItemFacts.create(id, _state)
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.add_child(facts)


func _move(id: String, from_me: bool, other: Dictionary) -> void:
	for i: int in 10 if Input.is_key_pressed(KEY_SHIFT) else 1:
		if not _move_one(id, from_me, other):
			break
	AudioManager.play("bons" if _trading else "bag")
	changed.emit()
	refresh()


func _move_one(id: String, from_me: bool, other: Dictionary) -> bool:
	if from_me:
		if _state.count(id) <= 0:
			return false
		if _trading:
			var income: int = _state.sell_price(id)
			if int(other.get("pfandbon", 0)) < income:
				return false
			other["pfandbon"] = int(other["pfandbon"]) - income
			_state.add_item("pfandbon", income)
		_state.add_item(id, -1)
		other[id] = int(other.get(id, 0)) + 1
		return true
	if int(other.get(id, 0)) <= 0:
		return false
	if _trading:
		var price: int = _state.buy_price(id)
		if _state.count("pfandbon") < price:
			return false
		_state.add_item("pfandbon", -price)
		other["pfandbon"] = int(other.get("pfandbon", 0)) + price
	_take(id, 1, other)
	return true


func _take(id: String, amount: int, other: Dictionary) -> void:
	other[id] = int(other[id]) - amount
	if int(other[id]) <= 0:
		other.erase(id)
	_state.add_item(id, amount)


func _take_all() -> void:
	for pile: Dictionary in _piles:
		var items: Dictionary = pile["items"]
		for id: String in items.keys():
			_take(id, int(items[id]), items)
	changed.emit()
	close()
