extends RefCounted

## Ulm after SPATZ: who counts as dead, how the dead vote, and what the oath decides.

const OUTCOMES: Array[String] = ["zunft", "stecker", "freistaat", "belegschaft", "alle", "tote", "konrad", "ich", "keiner"]


func _state() -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.apply("quest:nachfolge:active")
	Succession.pass_days(state)
	return state


func test_the_word_grows_every_other_day_and_stops() -> bool:
	var state: GameState = _state()
	for rule: int in [1, 2, 2, 3, 3, 4, 4, 5, 5, 5]:
		var before: int = state.residents
		state.minutes += GameState.MINUTES_PER_DAY
		var had: int = int(state.counters[Succession.RULE])
		var news: bool = not Succession.pass_days(state).is_empty()
		if int(state.counters[Succession.RULE]) != rule or news != (had != rule) or before - state.residents != int(news):
			return false
	return true


func test_a_new_tape_ends_it() -> bool:
	for node: String in ["selbst", "keiner", "ich", "kaputt"]:
		var state: GameState = _state()
		for effect: String in Content.dialog("tonband")[node]["do"]:
			state.apply(effect)
		state.minutes += 9 * GameState.MINUTES_PER_DAY
		if not Succession.pass_days(state).is_empty() or state.start_node(Content.dialog("tonband")) != "fertig":
			return false
	return true


## Without any skill, item or money there has to be a way to a new tape and to a result.
func test_nobody_needs_a_skill_for_the_oath() -> bool:
	var plain: Array = (Content.dialog("tonband")["knopf"]["options"] as Array).filter(func(option: Dictionary) -> bool: return not option.has("skill") and option.get("to", "") == "neu")
	return not plain.is_empty() and Content.dialog("schwoerglocke")["start"]["options"].any(func(option: Dictionary) -> bool: return option["to"] == "keiner" and not option.has("if"))


func test_four_urns_are_enough_for_every_result() -> bool:
	var state: GameState = _state()
	state.apply("flag:wahl_da")
	state.apply("flag:band_geloest")
	for place: String in ["muenster", "fischer", "neu_ulm", "donautal"]:
		if state.start_node(Content.dialog("schwoerglocke")) != "warten":
			return false
		var dialog: Dictionary = Content.dialog("urne_" + place)
		for effect: String in dialog["ehrlich"]["do"]:
			state.apply(effect)
		if state.start_node(dialog) != "leer":
			return false
	if state.start_node(Content.dialog("schwoerglocke")) != "start":
		return false
	var dead: Array = (Content.dialog("schwoerglocke")["start"]["options"] as Array).filter(func(option: Dictionary) -> bool: return option.get("to", "") == "tote")
	return state.option_visible(dead[0])


func test_every_result_closes_the_quest_and_has_a_slide() -> bool:
	for id: String in OUTCOMES:
		var state: GameState = _state()
		for effect: String in Content.dialog("schwoerglocke")[id]["do"]:
			state.apply(effect)
		var told: bool = (Content.texts()["endings"] as Array).any(func(entry: Dictionary) -> bool: return entry["if"] == ["ulm_" + id])
		if state.quest_state("nachfolge") != "done" or not told or state.start_node(Content.dialog("schwoerglocke")) != "danach":
			return false
	return true


## All four can be won over without any skill.
func test_everybody_can_be_given_what_they_lack() -> bool:
	for id: String in ["steuermann", "schwester", "sekretaerin", "betriebsrat"]:
		var easy: bool = (Content.dialog(id)["wunsch"]["options"] as Array).any(func(option: Dictionary) -> bool:
			return not option.has("skill") and not option.has("if") and option.has("to") and "flag:ja_" in " ".join(PackedStringArray(Content.dialog(id)[option["to"]].get("do", []))))
		if not easy:
			return false
	return true
