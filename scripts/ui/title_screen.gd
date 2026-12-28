class_name TitleScreen
extends Control

## Main menu.

signal new_game
signal continue_game
signal load_game
signal quit_game

var _time: float = 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var column: VBoxContainer = UiKit.column(10)
	column.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	column.offset_left = -400
	column.offset_right = -120
	column.offset_top = 330
	add_child(column)
	var latest: int = SaveStore.latest()
	for entry: Array in [["Weiterspielen", continue_game, latest >= 0], ["Neues Spiel", new_game, true], ["Laden", load_game, latest >= 0], ["Beenden", quit_game, true]]:
		var target: Signal = entry[1]
		var button: Button = UiKit.button(entry[0], func() -> void: target.emit())
		button.custom_minimum_size = Vector2(280, 56)
		button.add_theme_font_size_override("font_size", 28)
		button.disabled = not entry[2]
		column.add_child(button)
	AudioManager.play_music("titel")


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	SlideArt.draw(self, Rect2(Vector2.ZERO, size), "ruin", _time)
	draw_rect(Rect2(0, 0, size.x, size.y), Color(0.05, 0.02, 0.0, 0.25))
	var flicker: float = 0.55 if fmod(_time, 5.3) < 0.09 else 1.0
	draw_string_outline(UiKit.head_font(), Vector2(60, 150), "A(I)POCALYPSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 120, 18, Color(0.08, 0.05, 0.03))
	draw_string(UiKit.head_font(), Vector2(60, 150), "A(I)POCALYPSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 120, Color(0.95, 0.72, 0.30) * flicker)
	draw_string(UiKit.head_font(), Vector2(66, 200), "Ein Rollenspiel für Hinterbliebene", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.88, 0.78, 0.58))
	draw_string(UiKit.body_font(), Vector2(66, 690), "Version %s. In Ulm, um Ulm und unter Ulm herum." % ProjectSettings.get_setting("application/config/version"), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.80, 0.68, 0.48))
