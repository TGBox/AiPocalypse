class_name DifficultyPicker
extends HBoxContainer

## One button per degree of difficulty and a line about what it means.

var _chosen: String = ""
var _picked: Callable = Callable()
var _buttons: Dictionary = {}
var _note: Label = null


func _init(current: String, picked: Callable) -> void:
	_picked = picked
	add_theme_constant_override("separation", 10)
	add_child(UiKit.label(Language.t("Gegner"), 22, UiKit.PAPER))
	for id: String in Rules.DIFFICULTIES:
		var button: Button = UiKit.button(Language.t(Rules.DIFFICULTIES[id]["name"]), _choose.bind(id))
		_buttons[id] = button
		add_child(button)
	_note = UiKit.wrapped("", 19, UiKit.PAPER)
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_note)
	_show(current)


func _choose(id: String) -> void:
	_show(id)
	_picked.call(id)


func _show(id: String) -> void:
	_chosen = id
	_note.text = Language.t(Rules.DIFFICULTIES[id]["text"])
	for key: String in _buttons:
		UiKit.light_up(_buttons[key], key == id)
