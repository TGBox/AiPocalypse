extends RefCounted

## Almost everybody can die, and the story has to know about it.


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


## Whether a list of conditions reacts to the death of somebody.
func _knows(conditions: Array, type: String) -> bool:
	return conditions.any(func(condition: String) -> bool: return type + "_tot" in condition)


func test_only_the_needed_are_protected() -> bool:
	var state: GameState = _state()
	if not Fate.is_protected(state, "schaeuffele") or Fate.is_protected(state, "hedwig"):
		return false
	state.flags["auftrag"] = true
	if Fate.is_protected(state, "schaeuffele") or not Fate.is_protected(state, "webbi") or not Fate.is_protected(state, "halm"):
		return false
	state.flags["webbi_frei"] = true
	state.flags["leitung_frei"] = true
	return not Fate.is_protected(state, "webbi") and not Fate.is_protected(state, "halm")


## Gary may die, his wife never does.
func test_gary_can_die_and_his_wife_cannot() -> bool:
	var state: GameState = _state()
	state.flags["gary_frau"] = true
	return not Fate.is_protected(state, "gary") and Fate.is_protected(state, "garys_frau")


func test_everybody_mentioned_in_a_fate_exists() -> bool:
	var pattern: RegEx = RegEx.create_from_string("\"!?([a-z_]+)_tot[\"|]")
	for folder: String in ["res://data", "res://data/dialogs", "res://data/maps"]:
		for file: String in DirAccess.get_files_at(folder):
			for found: RegExMatch in pattern.search_all(FileAccess.get_file_as_string(folder.path_join(file))):
				if Content.unit(found.get_string(1)).is_empty() and found.get_string(1) != "anschluss":
					print("  nobody is called ", found.get_string(1), " in ", file)
					return false
	return true


## A step that sends the hero to somebody must have an answer to the question what happens if they are dead.
func test_every_step_survives_the_death_of_its_target() -> bool:
	var well: bool = true
	for id: String in Content.load_file("quests"):
		var quest: Dictionary = Content.quest(id)
		for step: Dictionary in quest["steps"]:
			var type: String = str((step.get("at", {}) as Dictionary).get("unit", ""))
			var person: Dictionary = Content.unit(type)
			if type == "" or person.get("outlaw", false) or person.has("needed") or person.get("spared", false):
				continue
			var known: bool = _knows([step["done"]], type) or _knows(step.get("if", []), type)
			for entry: Dictionary in (step.get("variants", []) as Array) + (quest.get("outcomes", []) as Array):
				known = known or _knows(entry["if"], type)
			if not known:
				print("  ", id, ": nobody has thought of the death of ", type)
				well = false
	return well


func test_no_conversation_ends_in_silence() -> bool:
	var dead: GameState = _state()
	for type: String in Content.load_file("units"):
		dead.flags[type + "_tot"] = true
	var fresh: GameState = _state()
	for file: String in DirAccess.get_files_at("res://data/dialogs"):
		var dialog: Dictionary = Content.dialog(file.get_basename())
		for id: String in dialog:
			if id == "_start":
				continue
			var options: Array = dialog[id]["options"]
			if options.any(fresh.option_visible) and not options.any(dead.option_visible):
				print("  no way out: ", file, " ", id)
				return false
	return true


func test_a_quest_ends_when_its_person_is_dead() -> bool:
	var state: GameState = _state()
	state.set_quest("hand", "active")
	if not Fate.settle(state).is_empty():
		return false
	state.flags["hedwig_tot"] = true
	var said: PackedStringArray = Fate.settle(state)
	return said.size() == 1 and state.quest_state("hand") == "failed" and state.quest_note("hand") in said[0] and Fate.settle(state).is_empty()


func test_the_main_quest_goes_on_without_its_people() -> bool:
	var state: GameState = _state()
	for flag: String in ["auftrag", "stollen_frei", "broesele_tot", "ohm_tot", "schachtel_tot", "naegele_tot"]:
		state.flags[flag] = true
	var order: Array[String] = ["antrag", "siegel_muenster", "siegel_zunft"]
	var people: Array[String] = ["broesele", "ohm", "schachtel"]
	for index: int in order.size():
		var step: Dictionary = QuestGuide.next_step(state, GameState.MAIN_QUEST)
		if step["at"].get("unit", "") != people[index]:
			print("  wrong step: ", step)
			return false
		if not Law.belongings(state, Unit.from_type(people[index])).has(order[index]):
			print("  nothing to find on ", people[index])
			return false
		state.add_item(order[index], 1)
	return QuestGuide.next_step(state, GameState.MAIN_QUEST)["at"].get("object", "") == "stempelkissen"


func test_garys_wife_finishes_his_work() -> bool:
	var state: GameState = _state()
	state.set_quest("gary_alligator", "active")
	state.flags["gary_tot"] = true
	Fate.settle(state)
	if state.quest_state("gary_alligator") != "active" or QuestGuide.next_step(state, "gary_alligator")["at"]["unit"] != "alligator":
		return false
	state.add_item("garys_laptop", 1)
	Fate.settle(state)
	if state.quest_state("gary_alligator") != "done" or state.quest_state("gary_ticket") != "active":
		return false
	if state.start_node(Content.dialog("kuehlkammer")) != "allein":
		return false
	state.flags["gary_frau"] = true
	return state.start_node(Content.dialog("garys_platz")) == "witwe" and state.start_node(Content.dialog("garys_frau")) == "trauer"


func test_conversations_mention_the_dead_as_dead() -> bool:
	var state: GameState = _state()
	var page: Dictionary = Content.dialog("vroni")["danke"]
	var before: String = Fate.line(state, page)
	state.flags["schaeuffele_tot"] = true
	return Fate.line(state, page) != before
