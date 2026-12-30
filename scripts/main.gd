extends Control

## Switches between title, hero selection, slides and the running game.

const WORLD_SCENE: PackedScene = preload("res://scenes/world.tscn")

var _screen: Control = null


func _ready() -> void:
	Language.load_choice()
	WallSight.load_choice()
	Lessons.load_choice()
	theme = UiKit.theme()
	show_title()


func _switch(screen: Control) -> void:
	if _screen != null:
		_screen.queue_free()
	_screen = screen
	add_child(screen)


func show_title() -> void:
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
