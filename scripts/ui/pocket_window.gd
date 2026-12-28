class_name PocketWindow
extends GameWindow

## What somebody carries, and how likely it is to get it out without shaking hands.

signal reached(item_id: String)

var _store: Dictionary = {}
var _chance: Callable
var _list: VBoxContainer = null


## The callable gives the chance in percent for the id of an item. The note names what helps.
func _init(victim: String, store: Dictionary, chance: Callable, note: String = "") -> void:
	super(Language.t("Taschen von %s") % victim, Vector2(720, 520))
	_store = store
	_chance = chance
	_list = add_monitor(content)
	content.add_child(UiKit.wrapped(Language.t("Ein Griff je Klick. Schleichen hilft, Zuschauer nicht. Schweres und Teures wird schneller vermisst."), 21, UiKit.PAPER))
	if note != "":
		content.add_child(UiKit.wrapped(note, 20, ItemFacts.BETTER))
	refresh()


func refresh() -> void:
	UiKit.clear(_list)
	for id: String in _store:
		var line: HBoxContainer = UiKit.row(8)
		line.add_child(ItemIcon.create(id, Vector2(46, 28)))
		var amount: int = int(_store[id])
		var button: Button = UiKit.screen_button(str(Content.item(id)["name"]) + ("" if amount == 1 else " × %d" % amount), func() -> void: reached.emit(id))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(button)
		var chance: int = int(_chance.call(id))
		line.add_child(UiKit.label("%d %%" % chance, 23, UiKit.GREEN if chance >= 60 else UiKit.AMBER if chance >= 30 else UiKit.RED.lightened(0.25)))
		_list.add_child(line)
	if _store.is_empty():
		_list.add_child(UiKit.label(Language.t("Nur noch Fussel und ein Zahn. Der Zahn gehört jemand anderem."), 22, UiKit.GREEN_DIM))
