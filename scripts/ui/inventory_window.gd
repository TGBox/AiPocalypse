class_name InventoryWindow
extends GameWindow

## The backpack as a window above the map.

signal used(item_id: String)
signal changed

var _backpack: Backpack = null


func _init(state: GameState) -> void:
	super(Language.t("Rucksack"), Vector2(1140, 660))
	_backpack = Backpack.new(state, false)
	_backpack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_backpack.used.connect(func(id: String) -> void: used.emit(id))
	_backpack.changed.connect(func() -> void: changed.emit())
	content.add_child(_backpack)


func refresh() -> void:
	_backpack.refresh()
