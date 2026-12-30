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
	if QuestGuide.next_step(state, "wasser")["at"]["unit"] != "kerstin":
		return false
	state.flags["probe_nein"] = true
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
	state.flags["probe_nein"] = true
	if QuestGuide.next_leg(state, "burg", "rathaus")["to"] != "stollen":
		return false
	state.flags["kerstin_tor"] = true
	return QuestGuide.next_leg(state, "burg", "rathaus")["to"] == "city" and QuestGuide.next_place(state, "stadthaus") == "platz"


func test_every_map_can_be_reached_from_the_square() -> bool:
	var state: GameState = _state()
	state.known_places = ["burg", "platz", "rathaus", "fischer", "bahnhof", "neu_ulm", "wiblingen", "sender", "klinik", "tiergarten"]
	if not QuestGuide.next_leg(state, "platz", "knoten").is_empty():
		return false
	state.flags["leitung_frei"] = true
	for map: String in ["burg", "stollen", "muenster", "rathaus", "stadthaus", "knoten", "fischer", "bahnhof", "data_al", "wiblingen", "gruft", "sender", "klinik", "tiergarten"]:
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


## From the reception to the phone call: every discovery leads to the next place.
func test_long_way_to_the_phone_call() -> bool:
	var state: GameState = _state()
	for flag: String in ["auftrag", "stollen_frei", "heidrun_ok"]:
		state.flags[flag] = true
	var way: Array = [
		["flag:anschluss_tot", "stadthaus", 2], ["flag:webbi_frei", "data_al", 2], ["item:durchwahl:1", "wiblingen", 3],
		["flag:sender_frei", "sender", 3], ["flag:klinik_ruf", "sender", 3], ["flag:halm_wach", "klinik", 4],
		["flag:leitung_frei", "sender", 5], ["flag:finale", "knoten", 6],
	]
	for leg: Array in way:
		var step: Dictionary = QuestGuide.next_step(state, GameState.MAIN_QUEST)
		if step["at"]["map"] != leg[1] or QuestGuide.chapter(state, GameState.MAIN_QUEST)["number"] != leg[2]:
			print("  before ", leg[0], ": ", step)
			return false
		state.apply(leg[0])
	return QuestGuide.next_step(state, GameState.MAIN_QUEST)["at"]["map"] == "burg"


func test_chapters_of_the_main_quest_follow_the_story() -> bool:
	var state: GameState = _state()
	var first: Dictionary = QuestGuide.chapter(state, GameState.MAIN_QUEST)
	state.flags["finale"] = true
	var last: Dictionary = QuestGuide.chapter(state, GameState.MAIN_QUEST)
	return first["number"] == 1 and last["number"] == last["count"] and QuestGuide.chapter(state, "hand").is_empty()


func test_progress_grows_from_nothing_to_everything() -> bool:
	for id: String in Content.load_file("quests"):
		var state: GameState = _state()
		state.set_quest(id, "active")
		var early: Vector2i = QuestGuide.progress(state, id)
		if early.x >= early.y:
			print("  finished too early: ", id, " ", early)
			return false
		state.quests[id] = "done"
		var late: Vector2i = QuestGuide.progress(state, id)
		if late.x != late.y:
			print("  never finished: ", id, " ", late)
			return false
	return true


func test_place_names_where_the_quest_goes_on() -> bool:
	var state: GameState = _state()
	return QuestGuide.place_of(state, "wasser") == Content.map("burg")["name"] and QuestGuide.place_of(state, "dackel") == ""


# --- Leads --------------------------------------------------------------------

func _on_the_road() -> GameState:
	var state: GameState = _state()
	state.flags["auftrag"] = true
	state.flags["stollen_frei"] = true
	return state


func _lead_ids(state: GameState, closed: bool = false) -> Array:
	return QuestGuide.leads(state, "wasser").filter(func(entry: Dictionary) -> bool: return entry["closed"] == closed).map(func(entry: Dictionary) -> String: return entry["id"])


func test_leads_appear_when_somebody_talks_about_them() -> bool:
	var state: GameState = _on_the_road()
	var before: Array = _lead_ids(state)
	state.flags["spur_sarg"] = true
	return before == ["dienst"] and _lead_ids(state) == ["dienst", "sarg"] and QuestGuide.lead_of(state, "wasser") == "dienst"


## Every way can be chosen at any time, and the next step turns with it.
func test_every_lead_goes_somewhere_else() -> bool:
	var state: GameState = _on_the_road()
	for raw: Dictionary in Content.quest("wasser")["leads"]:
		state.flags["spur_" + str(raw["id"])] = true
	var targets: Dictionary = {}
	for id: String in _lead_ids(state):
		state.lead = id
		var step: Dictionary = QuestGuide.next_step(state, "wasser")
		if step.is_empty() or QuestGuide.lead_of(state, "wasser") != id:
			print("  no step on the way ", id)
			return false
		targets[step["at"]] = true
	return targets.size() == 6 and state.lead == "raeumung"


func test_helping_one_group_closes_the_way_of_the_other() -> bool:
	for pair: Array in [["sicherung_zurueck", "gruft"], ["zoll_verraten", "fluss"], ["zoll_stempel", "raeumung"]]:
		var state: GameState = _on_the_road()
		state.flags["spur_" + str(pair[1])] = true
		state.lead = pair[1]
		state.flags[pair[0]] = true
		if not pair[1] in _lead_ids(state, true) or QuestGuide.lead_of(state, "wasser") != "dienst":
			print("  still open: ", pair)
			return false
	return true


## Whoever has arrived only has the rest of the story in front of them, whichever way it was.
func test_arriving_ends_the_search_for_a_way() -> bool:
	var state: GameState = _on_the_road()
	state.flags["spur_sarg"] = true
	state.lead = "sarg"
	var alone: Dictionary = QuestGuide.chapter(state, "wasser")
	state.flags["geliefert"] = true
	state.flags["knoten_da"] = true
	var below: Dictionary = QuestGuide.chapter(state, "wasser")
	var step: Dictionary = QuestGuide.next_step(state, "wasser")
	return alone["number"] == 1 and step["at"]["unit"] == "spatz" and below["number"] < below["count"] and below["page"] == 7


func test_a_followed_lead_survives_saving() -> bool:
	var state: GameState = _on_the_road()
	state.lead = "gruft"
	return GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict()))).lead == "gruft"
