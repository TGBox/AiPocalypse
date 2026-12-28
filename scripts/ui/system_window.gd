class_name SystemWindow
extends GameWindow

## Game menu: save slots, volume, walls, difficulty, full screen and help.

signal save_requested(slot: int)
signal load_requested(slot: int)
signal quit_requested

var _can_save: bool = false
var _list: VBoxContainer = null
var _mute: Button = null


func _init(can_save: bool, in_game: bool, state: GameState = null) -> void:
	super("Menü" if in_game else "Spielstand laden", Vector2(960, 690))
	_can_save = can_save
	_list = add_monitor(content)
	refresh()
	content.add_child(_volume_row())
	content.add_child(WallPicker.new())
	if state != null:
		content.add_child(DifficultyPicker.new(state.difficulty, func(id: String) -> void: state.difficulty = id))
	var footer: HBoxContainer = UiKit.row()
	content.add_child(footer)
	footer.add_child(UiKit.button("Vollbild (F11)", func() -> void: ScreenModeController.toggle_fullscreen()))
	footer.add_child(UiKit.button("Steuerung (F1)", func() -> void: get_parent().add_child(HelpWindow.new())))
	if in_game:
		footer.add_child(UiKit.button("Zum Hauptmenü", func() -> void: quit_requested.emit()))


func _volume_row() -> HBoxContainer:
	var line: HBoxContainer = UiKit.row(12)
	for entry: Array in [["Geräusche", "Effects"], ["Musik", "Music"]]:
		var bus: String = entry[1]
		line.add_child(UiKit.label(entry[0], 22, UiKit.PAPER))
		var slider: HSlider = HSlider.new()
		slider.custom_minimum_size = Vector2(210, 30)
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = AudioManager.volumes[bus]
		slider.focus_mode = Control.FOCUS_NONE
		slider.value_changed.connect(func(value: float) -> void: AudioManager.set_volume(bus, value))
		slider.drag_ended.connect(func(_changed: bool) -> void:
			AudioManager.save_settings()
			if bus == "Effects":
				AudioManager.play("punch"))
		line.add_child(slider)
	var mute: Button = UiKit.button("Stumm", Callable(self, "_toggle_mute"))
	UiKit.light_up(mute, AudioManager.muted)
	_mute = mute
	line.add_child(mute)
	return line


func _toggle_mute() -> void:
	UiKit.light_up(_mute, AudioManager.toggle_mute())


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
