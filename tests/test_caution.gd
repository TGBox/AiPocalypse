extends RefCounted

## What cannot be taken back is asked twice, and the story goes on for as long as the player likes.

## Effects that end something for good, whoever reads them.
const GRAVE: Array[String] = ["leave", "ending", "slides"]


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


## Calls the check with every option of every conversation, as (where, option, dialog).
func _each_option(check: Callable) -> bool:
	var well: bool = true
	for file: String in DirAccess.get_files_at("res://data/dialogs"):
		var dialog: Dictionary = Content.dialog(file.get_basename())
		for id: String in dialog:
			if id == "_start":
				continue
			for option: Dictionary in dialog[id]["options"]:
				if not check.call(option, dialog):
					print("  ", file, "#", id, ": ", option["text"])
					well = false
	return well


func _effects(option: Dictionary, dialog: Dictionary) -> Array:
	return (option.get("do", []) as Array) + ((dialog.get(option.get("to", ""), {}) as Dictionary).get("do", []) as Array)


func test_nothing_grave_happens_without_a_second_question() -> bool:
	var state: GameState = _state()
	return _each_option(func(option: Dictionary, dialog: Dictionary) -> bool:
		var grave: bool = _effects(option, dialog).any(func(effect: String) -> bool: return effect.get_slice(":", 0) in GRAVE)
		return not grave or Caution.warning(state, option, dialog) != "")


## A game that asks all the time is not read any more.
func test_most_answers_are_not_questioned() -> bool:
	var state: GameState = _state()
	var count: Dictionary = {"all": 0, "asked": 0}
	_each_option(func(option: Dictionary, dialog: Dictionary) -> bool:
		count["all"] += 1
		count["asked"] += int(Caution.warning(state, option, dialog) != "")
		return true)
	return count["asked"] > 30 and count["asked"] * 10 < count["all"]


func test_a_fight_that_is_already_on_needs_no_question() -> bool:
	var state: GameState = _state()
	var angry: Dictionary = Content.dialog("kehrwart")
	return Caution.warning(state, angry["streit"]["options"][0], angry) == "" and Caution.warning(state, {"text": "", "do": ["fight:keiler"]}, {}) != ""


## Gary moves in with his wife, and the question knows it.
func test_the_question_names_the_place_to_meet_again() -> bool:
	var state: GameState = _state()
	var before: String = Caution.parting(state, "gary")
	state.flags["gary_frau"] = true
	var after: String = Caution.parting(state, "gary")
	return Content.map("platz")["name"].get_slice(" ", 0) in before and "Data-AL" in after and before != after


## Whoever was sent away must have a place on some map, or a thing to be found in.
func test_every_companion_has_a_home() -> bool:
	for id: String in Content.load_file("companions"):
		if Company.home(_state(), id) == "":
			return false
	return true


func test_after_every_ending_the_hero_may_go_on() -> bool:
	var home: Dictionary = Content.dialog("schaeuffele")
	for slide: Dictionary in Content.texts()["endings"]:
		for condition: String in slide["if"]:
			if not condition.begins_with("ende_"):
				continue
			var state: GameState = _state()
			for effect: String in ["quest:wasser:active", "flag:finale", "flag:" + condition]:
				state.apply(effect)
			if state.start_node(home) != "heimkehr":
				return false
			for effect: String in home["noch_was"]["do"]:
				state.apply(effect)
			if state.quest_state("wasser") != "done" or state.finished or state.start_node(home) != "danach":
				return false
	return true


## There is always a way to finish later: at the director's desk, or in bed if she is dead.
func test_the_story_can_still_be_finished_later() -> bool:
	for place: Array in [["schaeuffele", "danach"], ["schaeuffele", "abend"], ["bett", "start"]]:
		var options: Array = Content.dialog(place[0])[place[1]]["options"]
		if not options.any(func(option: Dictionary) -> bool: return "slides:ende" in option.get("do", [])):
			return false
	var alone: Array = Content.texts()["homecoming"]["options"]
	return alone.any(func(option: Dictionary) -> bool: return "flag:weiter" in option["do"]) and alone.any(func(option: Dictionary) -> bool: return "slides:ende" in option["do"])


func test_another_quest_is_followed_when_the_main_quest_is_over() -> bool:
	var state: GameState = _state()
	state.set_quest("wasser", "active")
	state.set_quest("hand", "active")
	state.tracked = "wasser"
	state.set_quest("wasser", "done")
	return state.tracked == "hand"


## Nobody can show SPATZ a paper any more once he has been dealt with.
func test_the_vote_of_the_board_is_settled_with_the_ending() -> bool:
	for has_paper: bool in [true, false]:
		var state: GameState = _state()
		state.set_quest("null", "active")
		if has_paper:
			state.add_item("beschluss", 1)
		state.flags["finale"] = true
		Fate.settle(state)
		if state.quest_state("null") != ("done" if has_paper else "failed"):
			return false
	return true


func test_the_funeral_takes_place_even_if_the_guests_are_dead() -> bool:
	for dead: bool in [false, true]:
		var state: GameState = _state()
		for effect: String in ["flag:finale", "flag:weiter", "quest:feier:active"]:
			state.apply(effect)
		if dead:
			state.flags["adele_tot"] = true
			state.flags["gustl_tot"] = true
			var office: Dictionary = Content.dialog("schaeuffele")["danach"]
			for option: Dictionary in office["options"]:
				if state.option_visible(option) and option.get("to", "") == "danach":
					for effect: String in option["do"]:
						state.apply(effect)
		else:
			for id: String in ["adele", "gustl"]:
				var dialog: Dictionary = Content.dialog(id)
				if state.start_node(dialog) != "feier":
					return false
				for effect: String in dialog["feier"]["options"][0]["do"]:
					state.apply(effect)
		if QuestGuide.next_step(state, "feier")["at"]["unit"] != "schaeuffele" or not (state.flags.has("rede_da") and state.flags.has("grab_da")):
			return false
	return true


## News do not wait for the pause between two surprises and do not use it up either.
func test_everybody_brings_up_the_ending_once() -> bool:
	var state: GameState = _state()
	state.lore.append("p_paule")
	state.flags["finale"] = true
	state.counters[Interlude.LAST] = state.minutes
	var news: Dictionary = Interlude.next(state, "paule")
	if news.get("id", "") != "nachher_paule":
		return false
	Interlude.remember(state, news)
	return Interlude.next(state, "paule").is_empty()


## Whoever walks straight up to SPATZ has not woken anybody or phoned anywhere on the way.
func test_the_log_does_not_praise_what_was_skipped() -> bool:
	var state: GameState = _state()
	for effect: String in ["quest:wasser:active", "flag:auftrag", "flag:stollen_frei", "flag:heidrun_tot", "flag:knoten_da", "flag:spatz_tot", "flag:finale", "quest:wasser:done"]:
		state.apply(effect)
	var texts: Array = QuestGuide.steps(state, "wasser").map(func(step: Dictionary) -> String: return step["text"])
	var titles: Array = QuestGuide.chapters(state, "wasser").map(func(entry: Dictionary) -> String: return entry["title"])
	return texts.size() < 8 and "Knoten 12" in titles and not "Der Vierzehnte" in titles and not texts.any(func(text: String) -> bool: return "Schuhe" in text)
