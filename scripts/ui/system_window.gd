class_name SystemWindow
extends GameWindow

## Game menu: save slots, volume, walls, difficulty, full screen, help and language.

signal save_requested(slot: int)
signal load_requested(slot: int)
signal quit_requested
signal language_changed
signal feedback_requested

var _can_save: bool = false
var _list: VBoxContainer = null
var _mute: Button = null


func _init(can_save: bool, in_game: bool, state: GameState = null) -> void:
	super(Language.t("Menü") if in_game else Language.t("Spielstand laden"), Vector2(960, 700))
	_can_save = can_save
	_list = add_monitor(content)
	refresh()
	content.add_child(_volume_row())
	content.add_child(WallPicker.new())
	if state != null:
		content.add_child(DifficultyPicker.new(state.difficulty, func(id: String) -> void: state.difficulty = id))
	content.add_child(_log_row())
	var footer: HBoxContainer = UiKit.row()
	content.add_child(footer)
	footer.add_child(_key_button(Language.t("Vollbild ({key:fullscreen})"), func() -> void: ScreenModeController.toggle_fullscreen()))
	footer.add_child(_key_button(Language.t("Steuerung ({key:help})"), func() -> void: get_parent().add_child(HelpWindow.new())))
	if in_game:
		footer.add_child(_key_button(Language.t("Feedback ({key:feedback})"), func() -> void: feedback_requested.emit(), Language.t("Packt Spielstand, Bild und deine Notiz in eine Datei")))
		footer.add_child(UiKit.button(Language.t("Zum Hauptmenü"), func() -> void: quit_requested.emit()))
		var picker: LanguagePicker = LanguagePicker.new(can_save)
		picker.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		picker.changed.connect(func() -> void: language_changed.emit())
		footer.add_child(picker)


## The key in its text may change while the menu is open.
func _key_button(text: String, action: Callable, tooltip: String = "") -> Button:
	var out: Button = UiKit.button("", action, tooltip)
	KeyMap.watch(out, func() -> void: out.text = KeyMap.fill(text))
	return out


func _volume_row() -> HBoxContainer:
	var line: HBoxContainer = UiKit.row(12)
	for entry: Array in [[Language.t("Geräusche"), "Effects"], [Language.t("Musik"), "Music"], [Language.t("Stimmen"), "Voices"]]:
		var bus: String = entry[1]
		line.add_child(UiKit.label(entry[0], 22, UiKit.PAPER))
		var slider: HSlider = HSlider.new()
		slider.custom_minimum_size = Vector2(150, 30)
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = AudioManager.volumes[bus]
		slider.focus_mode = Control.FOCUS_NONE
		slider.value_changed.connect(func(value: float) -> void: AudioManager.set_volume(bus, value))
		slider.drag_ended.connect(func(_changed: bool) -> void:
			AudioManager.save_settings()
			if bus == "Effects":
				AudioManager.play("punch")
			elif bus == "Voices":
				AudioManager.speech.speak("kind:webbi", Language.t("„Hallo! So klinge ich, und so laut.“")))
		line.add_child(slider)
	var mute: Button = UiKit.button(Language.t("Stumm"), Callable(self, "_toggle_mute"))
	UiKit.light_up(mute, AudioManager.muted)
	_mute = mute
	line.add_child(mute)
	return line


## Recording of the performance, for finding out what makes the game slow.
func _log_row() -> HBoxContainer:
	var line: HBoxContainer = UiKit.row(10)
	line.add_child(UiKit.label(Language.t("Leistung"), 22, UiKit.PAPER))
	var record: Button = UiKit.button("", PerfLog.toggle, KeyMap.fill(Language.t("Schreibt mit, wie schnell das Spiel läuft und was es aufhält ({key:log})")))
	var show: Callable = func() -> void:
		record.text = KeyMap.fill(Language.t("Protokoll beenden ({key:log})")) if PerfLog.recording() else KeyMap.fill(Language.t("Protokollieren ({key:log})"))
		UiKit.light_up(record, PerfLog.recording())
	show.call()
	PerfLog.changed.connect(show)
	tree_exiting.connect(func() -> void: PerfLog.changed.disconnect(show))
	line.add_child(record)
	line.add_child(UiKit.button(Language.t("Protokolle öffnen"), PerfLog.open_folder))
	var note: Label = UiKit.wrapped(Language.t("Schreibt vier Dateien. Am besten bericht.txt zuerst lesen."), 19, UiKit.PAPER)
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(note)
	return line


func _toggle_mute() -> void:
	UiKit.light_up(_mute, AudioManager.toggle_mute())


func refresh() -> void:
	UiKit.clear(_list)
	for slot: int in SaveStore.SLOTS:
		var line: HBoxContainer = UiKit.row()
		var text: String = SaveStore.describe(slot)
		var name: String = Language.t("Automatisch") if slot == 0 else Language.t("Platz %d") % slot
		var caption: Label = UiKit.wrapped("%s: %s" % [name, text if text != "" else Language.t("leer")], 21, UiKit.GREEN if text != "" else UiKit.GREEN_DIM)
		line.add_child(caption)
		if slot > 0 and _can_save:
			line.add_child(UiKit.button(Language.t("Speichern"), func() -> void: save_requested.emit(slot)))
		var load_button: Button = UiKit.button(Language.t("Laden"), func() -> void: load_requested.emit(slot))
		load_button.disabled = text == ""
		line.add_child(load_button)
		_list.add_child(line)
