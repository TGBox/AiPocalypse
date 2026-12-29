class_name ConfirmWindow
extends GameWindow

## A second question before something that cannot be taken back. "No" is always the easy way out.

signal agreed


func _init(warning: String, choice: String) -> void:
	super(Language.t("Bist du sicher?"), Vector2(720, 290), false)
	var screen: PanelContainer = UiKit.panel(UiKit.screen_box(16))
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(screen)
	var words: VBoxContainer = UiKit.column(10)
	screen.add_child(words)
	words.add_child(UiKit.wrapped(choice, 23, UiKit.GREEN))
	words.add_child(UiKit.wrapped(warning, 23, UiKit.AMBER))
	var footer: HBoxContainer = UiKit.row(12)
	content.add_child(footer)
	for button: Button in [UiKit.button(Language.t("Ja, genau das (J)"), agree), UiKit.button(Language.t("Nein, zurück (Esc)"), close)]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		footer.add_child(button)


func agree() -> void:
	close()
	agreed.emit()


## No key reaches the conversation below, or a number would answer something else.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.is_pressed():
		return
	get_viewport().set_input_as_handled()
	if event.is_echo():
		return
	match (event as InputEventKey).keycode:
		KEY_ESCAPE, KEY_N:
			close()
		KEY_J, KEY_Y:
			agree()
