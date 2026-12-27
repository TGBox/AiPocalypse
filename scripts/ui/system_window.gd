class_name SystemWindow
extends GameWindow

## Game menu with save slots.

signal save_requested(slot: int)
signal load_requested(slot: int)
signal quit_requested

var _can_save: bool = false
var _list: VBoxContainer = null


func _init(can_save: bool, in_game: bool) -> void:
	super("Ablage" if in_game else "Spielstand laden", Vector2(900, 520))
	_can_save = can_save
	_list = add_monitor(content)
	refresh()
	var footer: HBoxContainer = UiKit.row()
	content.add_child(footer)
	footer.add_child(UiKit.button("Vollbild (F11)", func() -> void: ScreenModeController.toggle_fullscreen()))
	footer.add_child(UiKit.button("Ton an oder aus", func() -> void: AudioManager.toggle_mute()))
	if in_game:
		footer.add_child(UiKit.button("Zum Hauptmenü", func() -> void: quit_requested.emit()))


func refresh() -> void:
	UiKit.clear(_list)
	for slot: int in SaveStore.SLOTS:
		var line: HBoxContainer = UiKit.row()
		var text: String = SaveStore.describe(slot)
		var name: String = "Automatisch" if slot == 0 else "Platz %d" % slot
		var caption: Label = UiKit.wrapped("%s: %s" % [name, text if text != "" else "leer"], 21, UiKit.GREEN if text != "" else UiKit.GREEN_DIM)
		line.add_child(caption)
		if slot > 0 and _can_save:
			line.add_child(UiKit.button("Speichern", func() -> void: save_requested.emit(slot)))
		var load_button: Button = UiKit.button("Laden", func() -> void: load_requested.emit(slot))
		load_button.disabled = text == ""
		line.add_child(load_button)
		_list.add_child(line)
