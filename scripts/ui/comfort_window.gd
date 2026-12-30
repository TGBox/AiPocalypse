class_name ComfortWindow
extends GameWindow

## How the game is handled: the size of the texts, and one line per action with its key. A click on the key waits for a new one.

const HINT: String = "Klick auf eine Taste und drück dann die neue. Esc und die Ziffern 1 bis 9 bleiben, wie sie sind."

var _keys: Dictionary = {}
var _waiting: String = ""
var _note: Label = UiKit.wrapped("", 21, UiKit.AMBER)
var _reset: Button = null
var _sizes: Dictionary = {}


func _init() -> void:
	super(Language.t("Bedienung"), Vector2(1080, 660))
	content.add_child(_size_row())
	var columns: HBoxContainer = UiKit.row(24)
	var monitor: VBoxContainer = add_monitor(content)
	monitor.add_child(columns)
	for group: String in KeyMap.GROUPS:
		var column: VBoxContainer = UiKit.column(4)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_child(UiKit.headline(Language.t(group), 24))
		for action: String in KeyMap.GROUPS[group]:
			column.add_child(_line(action))
		columns.add_child(column)
	columns.add_child(Control.new()) # Keeps the last keys away from the scroll bar.
	var footer: HBoxContainer = UiKit.row(12)
	content.add_child(footer)
	_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(_note)
	_reset = UiKit.button(Language.t("Alle Tasten zurücksetzen"), _start_over)
	footer.add_child(_reset)
	_show(Language.t(HINT))


func _size_row() -> Control:
	var line: HBoxContainer = UiKit.row(10)
	line.add_child(UiKit.label(Language.t("Schrift"), 22, UiKit.PAPER))
	for id: String in TextSize.STEPS:
		var button: Button = UiKit.button(Language.t(TextSize.STEPS[id]["name"]), choose_size.bind(id))
		_sizes[id] = button
		line.add_child(button)
	line.add_child(UiKit.wrapped(Language.t("So groß sind Gespräche, Hinweise und Meldungen."), 21, UiKit.PAPER))
	_light_size()
	return line


func choose_size(id: String) -> void:
	TextSize.choose(id)
	TextSize.save_choice()
	_light_size()
	if is_inside_tree():
		UiKit.resize_texts(get_tree().root)


func _light_size() -> void:
	for id: String in _sizes:
		UiKit.light_up(_sizes[id], id == TextSize.step)


func _line(action: String) -> Control:
	var line: HBoxContainer = UiKit.row(8)
	line.add_child(UiKit.wrapped(Language.t(KeyMap.NAMES[action]), 20))
	var key: Button = UiKit.button("", ask.bind(action))
	key.custom_minimum_size.x = 104
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_keys[action] = key
	line.add_child(key)
	return line


## The next key belongs to this action.
func ask(action: String) -> void:
	_waiting = action
	_show(Language.t("Neue Taste für „%s“. Esc lässt alles beim Alten.") % Language.t(KeyMap.NAMES[action]))


func is_waiting() -> bool:
	return _waiting != ""


func choose(code: Key) -> void:
	var action: String = _waiting
	_waiting = ""
	if code == KEY_ESCAPE:
		_show(Language.t(HINT))
		return
	if KeyMap.RESERVED.has(code):
		_show(Language.t("%s ist vergeben und bleibt es.") % KeyMap.label(code))
		return
	var other: String = KeyMap.assign(action, code)
	_store(Language.t("Erledigt.") if other == "" else Language.t("Getauscht: „%s“ liegt jetzt auf %s.") % [Language.t(KeyMap.NAMES[other]), KeyMap.name_of(other)])


func _start_over() -> void:
	_waiting = ""
	KeyMap.reset()
	_store(Language.t("Alles wieder wie ab Werk. Das Werk gibt es nicht mehr."))


func _store(note: String) -> void:
	KeyMap.save_choice()
	if is_inside_tree():
		KeyMap.show_again(get_tree())
	_show(note)


func _show(note: String) -> void:
	_note.text = note
	_reset.disabled = not KeyMap.is_changed()
	for action: String in _keys:
		_keys[action].text = "…" if action == _waiting else KeyMap.name_of(action)
		UiKit.light_up(_keys[action], action == _waiting)


## While a key is asked for, no key does what it usually does.
func _input(event: InputEvent) -> void:
	if not is_waiting() or not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo():
		choose((event as InputEventKey).keycode)
