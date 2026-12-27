class_name ExchangeWindow
extends GameWindow

## Two lists side by side. Used for looting and for trading.

signal changed

var _state: GameState = null
var _other: Dictionary = {}
var _trading: bool = false
var _other_name: String = ""
var _mine: VBoxContainer = null
var _theirs: VBoxContainer = null
var _footer: Label = null


func _init(title: String, state: GameState, other: Dictionary, trading: bool) -> void:
	super(title, Vector2(1100, 620))
	_state = state
	_other = other
	_other_name = title
	_trading = trading
	var columns: HBoxContainer = UiKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_mine = add_monitor(columns)
	_theirs = add_monitor(columns)
	var footer: HBoxContainer = UiKit.row()
	_footer = UiKit.wrapped("", 20, UiKit.PAPER)
	footer.add_child(_footer)
	if not trading:
		footer.add_child(UiKit.button("Alles nehmen", _take_all))
	content.add_child(footer)
	refresh()


func refresh() -> void:
	_fill(_mine, "Dein Rucksack", _state.items, true)
	_fill(_theirs, _other_name, _other, false)
	var text: String = "Traglast %d von %d kg." % [_state.weight(), _state.carry_limit()]
	if _trading:
		text = "Du hast %d Bons, dein Gegenüber %d. Klick verkauft oder kauft ein Stück, mit Umschalt zehn. " % [_state.count("pfandbon"), int(_other.get("pfandbon", 0))] + text
	_footer.text = text


func _fill(column: VBoxContainer, title: String, items: Dictionary, mine: bool) -> void:
	UiKit.clear(column)
	column.add_child(UiKit.headline(title, 22))
	if items.is_empty():
		column.add_child(UiKit.label("Leer. Wie das meiste.", 21, UiKit.GREEN_DIM))
	for id: String in items:
		if _trading and id == "pfandbon":
			continue
		var data: Dictionary = Content.item(id)
		var line: HBoxContainer = UiKit.row(6)
		line.add_child(ItemIcon.create(id, Vector2(46, 28)))
		var text: String = str(data["name"])
		if int(items[id]) > 1:
			text += " × %d" % int(items[id])
		var allowed: bool = true
		if _trading:
			allowed = not data.get("keep", false) or not mine
			var price: int = _state.sell_price(id) if mine else _state.buy_price(id)
			text += "  (%d)" % price if allowed else "  (unverkäuflich)"
		elif mine:
			allowed = not data.get("keep", false)
		var button: Button = UiKit.screen_button(text, _move.bind(id, mine), UiKit.GREEN, 21)
		button.tooltip_text = "%s\n%s" % [data.get("text", ""), InventoryWindow.describe(data, _state)]
		button.disabled = not allowed
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(button)
		column.add_child(line)


func _move(id: String, from_me: bool) -> void:
	for i: int in 10 if Input.is_key_pressed(KEY_SHIFT) else 1:
		if not _move_one(id, from_me):
			break
	AudioManager.play("bons" if _trading else "bag")
	changed.emit()
	refresh()


func _move_one(id: String, from_me: bool) -> bool:
	if from_me:
		if _state.count(id) <= 0:
			return false
		if _trading:
			var income: int = _state.sell_price(id)
			if int(_other.get("pfandbon", 0)) < income:
				return false
			_other["pfandbon"] = int(_other["pfandbon"]) - income
			_state.add_item("pfandbon", income)
		_state.add_item(id, -1)
		_other[id] = int(_other.get(id, 0)) + 1
		return true
	if int(_other.get(id, 0)) <= 0:
		return false
	if _trading:
		var price: int = _state.buy_price(id)
		if _state.count("pfandbon") < price:
			return false
		_state.add_item("pfandbon", -price)
		_other["pfandbon"] = int(_other.get("pfandbon", 0)) + price
	_take(id, 1)
	return true


func _take(id: String, amount: int) -> void:
	_other[id] = int(_other[id]) - amount
	if int(_other[id]) <= 0:
		_other.erase(id)
	_state.add_item(id, amount)


func _take_all() -> void:
	for id: String in _other.keys():
		_take(id, int(_other[id]))
	changed.emit()
	close()
