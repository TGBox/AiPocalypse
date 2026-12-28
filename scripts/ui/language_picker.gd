class_name LanguagePicker
extends HBoxContainer

## One button for each language. Whoever shows it has to build the screen again afterwards.

signal changed


func _init(allowed: bool = true) -> void:
	add_theme_constant_override("separation", 6)
	for id: String in Language.NAMES:
		var button: Button = UiKit.button(str(Language.NAMES[id]), _choose.bind(id), "" if allowed else Language.t("Geht erst wieder, wenn hier niemand mehr kämpft."))
		button.disabled = not allowed
		UiKit.light_up(button, id == Language.current)
		add_child(button)


func _choose(id: String) -> void:
	if id == Language.current:
		return
	Language.choose(id)
	Language.save_choice()
	changed.emit()
