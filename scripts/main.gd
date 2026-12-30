extends Control

## Switches between title, hero selection, slides and the running game.

const WORLD_SCENE: PackedScene = preload("res://scenes/world.tscn")

var _screen: Control = null


func _ready() -> void:
	Language.load_choice()
	WallSight.load_choice()
	Lessons.load_choice()
	theme = UiKit.theme()
	get_window().files_dropped.connect(_on_files_dropped)
	show_title()


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F8:
		get_viewport().set_input_as_handled()
		open_feedback()


# --- Words from testers -------------------------------------------------------

## The picture is taken first, or it would only show the window that asks for the words.
func open_feedback() -> void:
	if get_children().any(func(node: Node) -> bool: return node is FeedbackWindow and not node.is_queued_for_deletion()):
		return
	var picture: Image = get_viewport().get_texture().get_image()
	var report: Dictionary = (_screen as World).report() if _screen is World else {}
	var state: GameState = GameManager.state if _screen is World else null
	add_child(FeedbackWindow.new(picture, state, report))


## A file from a tester continues where it was written.
func _on_files_dropped(files: PackedStringArray) -> void:
	var state: GameState = Feedback.unpack(files[0]) if files.size() == 1 and files[0].get_extension().to_lower() == "zip" else null
	if state == null:
		return
	var question: ConfirmWindow = ConfirmWindow.new(Language.t("Danach überschreibt das automatische Speichern deinen Platz „Automatisch“."), Language.t("Den Spielstand aus %s laden") % files[0].get_file())
	question.agreed.connect(func() -> void:
		GameManager.start(state)
		play())
	add_child(question)


# --- Screens ------------------------------------------------------------------


func _switch(screen: Control) -> void:
	if _screen != null:
		_screen.queue_free()
	_screen = screen
	add_child(screen)


func show_title() -> void:
	AudioManager.speech.forget()
	var title: TitleScreen = TitleScreen.new()
	title.new_game.connect(show_editor)
	title.continue_game.connect(func() -> void: load_slot(SaveStore.latest()))
	title.load_game.connect(_show_load_window)
	title.help_requested.connect(func() -> void: add_child(HelpWindow.new()))
	title.language_changed.connect(show_title)
	title.quit_game.connect(func() -> void: get_tree().quit())
	_switch(title)


func _show_load_window() -> void:
	var window: SystemWindow = SystemWindow.new(false, false)
	window.load_requested.connect(func(slot: int) -> void:
		window.queue_free()
		load_slot(slot))
	add_child(window)


func show_editor() -> void:
	var editor: HeroEditor = HeroEditor.new()
	editor.cancelled.connect(show_title)
	editor.hero_ready.connect(func(choice: Dictionary) -> void:
		var state: GameState = GameState.create(choice)
		state.cell = HexMap.to_cell(Content.map(GameState.START_MAP)["entries"]["start"])
		GameManager.start(state)
		var intro: SlideShow = SlideShow.new(_opening(state))
		intro.finished.connect(play)
		_switch(intro))
	_switch(editor)


## A descendant hears first what became of the family.
func _opening(state: GameState) -> Array:
	if state.ancestor.is_empty():
		return Content.texts()["intro"]
	HeirScenes.ancestor = state.ancestor["look"]
	return (Ancestry.words()["intro"] as Array).map(func(slide: Dictionary) -> Dictionary:
		return {"art": slide["art"], "text": str(slide["text"]).replace("{ahn}", str(state.ancestor["name"]))})


func load_slot(slot: int) -> void:
	if GameManager.load_slot(slot):
		play()


func play() -> void:
	var world: World = WORLD_SCENE.instantiate() as World
	_switch(world)
	world.menu_requested.connect(show_title)
	world.reload_requested.connect(play)
	world.feedback_requested.connect(func() -> void:
		await RenderingServer.frame_post_draw # The menu has to be gone from the picture.
		await RenderingServer.frame_post_draw
		open_feedback())
	world.died.connect(_show_death)
	world.ended.connect(func(slides: Array) -> void:
		var outro: SlideShow = SlideShow.new(slides)
		outro.finished.connect(show_title)
		_switch(outro))
	world.begin(GameManager.state)


func _show_death(title: String, text: String) -> void:
	var slides: SlideShow = SlideShow.new([{"art": "ruin", "text": "%s\n%s" % [title, text]}])
	slides.finished.connect(show_title)
	_switch(slides)
