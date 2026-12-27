class_name RegistryWindow
extends GameWindow

## Notebook: quests, statistics, waiting and resting.

signal rest(hours: int)


func _init(state: GameState, may_rest: bool) -> void:
	super("Notizbuch", Vector2(1120, 650))
	var columns: HBoxContainer = UiKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	var quests: VBoxContainer = add_monitor(columns, 1.7)
	var side: VBoxContainer = add_monitor(columns, 1.0)
	for wanted: String in ["active", "done", "failed"]:
		var found: Array = state.quests.keys().filter(func(id: String) -> bool: return state.quest_state(id) == wanted)
		if found.is_empty():
			continue
		quests.add_child(UiKit.label({"active": "Noch zu tun", "done": "Erledigt", "failed": "Zu spät"}[wanted], 20, UiKit.PAPER))
		for id: String in found:
			_add_quest(quests, state, id, wanted)
	side.add_child(UiKit.label(state.clock_text(), 28, UiKit.AMBER))
	var water: String = "Wasser: %d Tage" % state.water_days_left()
	var flowing: bool = state.flags.has("wasser_fliesst")
	side.add_child(UiKit.label("Wasser: fließt" if flowing else water, 24))
	side.add_child(Meter.create(Vector2(0, 14), 1.0 if flowing else float(state.water_days_left()), 1.0 if flowing else 20.0, UiKit.WATER))
	side.add_child(UiKit.label("Lebende auf der Burg: %d" % state.residents, 22, UiKit.GREEN if state.residents == GameState.RESIDENTS else UiKit.RED))
	side.add_child(UiKit.label("Leumund: %s" % state.karma_title(), 21))
	var total: int = 0
	for type: String in state.kills:
		total += int(state.kills[type])
	side.add_child(UiKit.label("Auf dem Gewissen: %d" % total, 21))
	side.add_child(UiKit.label("", 8))
	side.add_child(UiKit.label("Warten und rasten", 22, UiKit.AMBER))
	if not may_rest:
		side.add_child(UiKit.wrapped("Hier rastet man nur einmal.", 20, UiKit.GREEN_DIM))
		return
	for entry: Array in [["Eine Stunde warten", 1], ["Vier Stunden rasten", 4], ["Bis zum nächsten Morgen", 0]]:
		var hours: int = entry[1]
		if hours == 0:
			hours = posmod(8 - state.hour(), 24)
			hours = 24 if hours == 0 else hours
		side.add_child(UiKit.screen_button("> " + str(entry[0]), func() -> void:
			close()
			rest.emit(hours)))
	side.add_child(UiKit.wrapped("Rasten heilt. Auf der Burg trinken sie solange weiter.", 19, UiKit.GREEN_DIM))


func _add_quest(parent: VBoxContainer, state: GameState, id: String, wanted: String) -> void:
	var color: Color = {"active": UiKit.AMBER, "done": UiKit.GREEN_DIM, "failed": UiKit.RED}[wanted]
	parent.add_child(UiKit.headline(str(Content.quest(id).get("title", id)), 25 if wanted == "active" else 21, color))
	if wanted == "active":
		parent.add_child(UiKit.wrapped(state.quest_note(id), 23))
		parent.add_child(UiKit.label("", 6))
