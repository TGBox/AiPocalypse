class_name WallPicker
extends HBoxContainer

## One button per way to treat high walls and a line about what it means.

var _buttons: Dictionary = {}
var _note: Label = UiKit.wrapped("", 19, UiKit.PAPER)


func _init() -> void:
	add_theme_constant_override("separation", 10)
	add_child(UiKit.label(Language.t("Hohe Wände"), 22, UiKit.PAPER))
	for id: String in WallSight.MODES:
		var button: Button = UiKit.button("", _choose.bind(id))
		_buttons[id] = button
		add_child(button)
	_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_note)
	KeyMap.watch(self, _show)


func _choose(id: String) -> void:
	WallSight.choose(id)
	WallSight.save_choice()
	_show()


func _show() -> void:
	_note.text = KeyMap.fill(Language.t(WallSight.MODES[WallSight.mode]["text"]))
	for id: String in _buttons:
		_buttons[id].text = KeyMap.fill(Language.t(WallSight.MODES[id]["name"]))
		UiKit.light_up(_buttons[id], id == WallSight.mode)
