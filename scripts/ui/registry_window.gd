class_name RegistryWindow
extends GameWindow

## Portable registry device: quests, statistics, waiting and resting.

signal rest(hours: int)


func _init(state: GameState, may_rest: bool) -> void:
	super("Taschenregistratur TR-7", Vector2(1060, 620))
	var columns: HBoxContainer = UiKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	var quests: VBoxContainer = add_monitor(columns, 1.7)
	var side: VBoxContainer = add_monitor(columns, 1.0)
	for wanted: String in ["active", "done", "failed"]:
		for id: String in state.quests:
			if state.quest_state(id) == wanted:
				_add_quest(quests, state, id, wanted)
	side.add_child(UiKit.label(state.clock_text(), 28, UiKit.AMBER))
	var water: String = "Wasser: %d Tage" % state.water_days_left()
	side.add_child(UiKit.label("Wasser: fließt" if state.flags.has("wasser_fliesst") else water, 24))
	side.add_child(UiKit.label("Lebende auf der Burg: %d" % state.residents, 22, UiKit.GREEN if state.residents == GameState.RESIDENTS else UiKit.RED))
	side.add_child(UiKit.label("Leumund: %s" % state.karma_title(), 20))
	var total: int = 0
	for type: String in state.kills:
		total += int(state.kills[type])
	side.add_child(UiKit.label("Besiegte Gegner: %d" % total, 20))
	side.add_child(UiKit.label("", 8))
	side.add_child(UiKit.label("Warten und rasten", 22, UiKit.AMBER))
	if not may_rest:
		side.add_child(UiKit.wrapped("Hier ist es zu gefährlich zum Rasten.", 20, UiKit.GREEN_DIM))
		return
	for entry: Array in [["Eine Stunde warten", 1], ["Vier Stunden rasten", 4], ["Bis zum nächsten Morgen", 0]]:
		var hours: int = entry[1]
		if hours == 0:
			hours = posmod(8 - state.hour(), 24)
			hours = 24 if hours == 0 else hours
		side.add_child(UiKit.screen_button("> " + str(entry[0]), func() -> void:
			close()
			rest.emit(hours)))
	side.add_child(UiKit.wrapped("Rasten heilt. Das Wasser läuft weiter weg.", 19, UiKit.GREEN_DIM))


func _add_quest(parent: VBoxContainer, state: GameState, id: String, wanted: String) -> void:
	var color: Color = {"active": UiKit.AMBER, "done": UiKit.GREEN_DIM, "failed": UiKit.RED}[wanted]
	var suffix: String = {"active": "", "done": "  [erledigt]", "failed": "  [gescheitert]"}[wanted]
	parent.add_child(UiKit.headline(str(Content.quest(id).get("title", id)) + suffix, 23, color))
	if wanted == "active":
		parent.add_child(UiKit.wrapped(state.quest_note(id), 21))
	parent.add_child(UiKit.label("", 6))
