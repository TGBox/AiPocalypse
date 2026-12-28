extends RefCounted

## The player must always know what to do next and where.


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func test_every_quest_has_a_first_step() -> bool:
	for id: String in Content.load_file("quests"):
		var state: GameState = _state()
		state.set_quest(id, "active")
		if QuestGuide.next_step(state, id).is_empty():
			print("  no step: ", id)
			return false
	return true


func test_all_targets_exist() -> bool:
	for id: String in Content.load_file("quests"):
		for step: Dictionary in Content.quest(id)["steps"]:
			var at: Dictionary = step.get("at", {})
			if at.is_empty():
				continue
			var def: Dictionary = Content.map(at["map"])
			var found: bool = false
			if at.has("unit"):
				found = (def["units"] as Array).any(func(spec: Dictionary) -> bool: return spec["type"] == at["unit"])
			else:
				found = (def["objects"] as Array).any(func(object: Dictionary) -> bool: return object["id"] == at["object"])
			if not found:
				print("  missing target: ", id, " ", at)
				return false
	return true


func test_main_quest_moves_on_with_the_story() -> bool:
	var state: GameState = _state()
	if QuestGuide.next_step(state, "wasser")["at"]["unit"] != "schaeuffele":
		return false
	state.flags["auftrag"] = true
	if QuestGuide.next_step(state, "wasser")["at"]["map"] != "stollen":
		return false
	state.flags["stollen_frei"] = true
	state.set_quest("nummer", "active")
	if QuestGuide.next_step(state, "wasser")["at"]["unit"] != "naegele":
		return false
	state.add_item("antrag", 1)
	state.set_quest("nummer", "done")
	return QuestGuide.next_step(state, "wasser")["at"]["unit"] == "ohm"


func test_way_leads_through_tunnel_until_the_gate_opens() -> bool:
	var state: GameState = _state()
	state.known_places = ["burg", "platz", "rathaus"]
	if QuestGuide.next_leg(state, "burg", "rathaus")["to"] != "stollen":
		return false
	state.flags["kerstin_tor"] = true
	return QuestGuide.next_leg(state, "burg", "rathaus")["to"] == "city" and QuestGuide.next_place(state, "knoten") == "platz"


func test_every_map_can_be_reached_from_the_square() -> bool:
	var state: GameState = _state()
	state.known_places = ["burg", "platz", "rathaus", "fischer", "bahnhof"]
	for map: String in ["burg", "stollen", "muenster", "rathaus", "stadthaus", "knoten", "fischer", "bahnhof"]:
		if QuestGuide.next_leg(state, "platz", map).is_empty():
			print("  no way to ", map)
			return false
	return true


func test_tracking_falls_back_to_the_main_quest() -> bool:
	var state: GameState = _state()
	state.set_quest("hand", "active")
	state.track_next_quest()
	var followed: bool = state.tracked == "hand"
	state.set_quest("hand", "done")
	return followed and state.tracked == "wasser"


func test_notebook_counts_documents_but_not_people() -> bool:
	var state: GameState = _state()
	state.learn("burg")
	state.learn("p_kurt")
	var twice: bool = state.learn("burg")
	return not twice and state.documents_known() == 1 and state.check("lore:1") and state.check("known:burg|nie") and not state.check("lore:2")


func test_old_saves_without_notebook_still_load() -> bool:
	var data: Dictionary = _state().to_dict()
	data.erase("lore")
	data.erase("tracked")
	var state: GameState = GameState.from_dict(data)
	return state.tracked == "wasser" and state.lore.is_empty()


func test_chapters_of_the_main_quest_follow_the_story() -> bool:
	var state: GameState = _state()
	var first: Dictionary = QuestGuide.chapter(state, GameState.MAIN_QUEST)
	state.flags["finale"] = true
	var last: Dictionary = QuestGuide.chapter(state, GameState.MAIN_QUEST)
	return first["number"] == 1 and last["number"] == last["count"] and QuestGuide.chapter(state, "hand").is_empty()
