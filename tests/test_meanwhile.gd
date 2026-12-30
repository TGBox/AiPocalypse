extends RefCounted

## Ulm goes on without the hero, but never without a warning. The newspaper has read it first.


func _state(day: int = 1) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.minutes = (day - 1) * 1440 + 600
	return state


func _wait(state: GameState, days: int) -> Array[Dictionary]:
	state.minutes += days * 1440
	return Meanwhile.pass_days(state).filter(func(story: Dictionary) -> bool: return story["known"])


func test_every_story_belongs_to_a_quest_or_the_city() -> bool:
	var seen: Dictionary = {}
	for id: String in Content.load_file("meanwhile"):
		var story: Dictionary = Content.load_file("meanwhile")[id]
		if not Content.quest(id).is_empty() and not "quest:%s:active" % id in story["from"]:
			return false
		for stage: Dictionary in story["stages"]:
			if seen.has(stage["flag"]) or stage["headline"] == "" or stage["text"] == "":
				return false
			seen[stage["flag"]] = true
	return seen.size() > 25


func test_nothing_happens_before_the_hero_knows() -> bool:
	var state: GameState = _state()
	return _wait(state, 30).is_empty() and Meanwhile.latest_of(state, "hand") == ""


func test_a_story_moves_one_step_at_a_time() -> bool:
	var state: GameState = _state()
	state.set_quest("bauer", "active")
	Meanwhile.pass_days(state)
	var first: Array[Dictionary] = _wait(state, 60)
	if first.size() != 1 or state.flags.has("frieder_zwei") or not Meanwhile.pass_days(state).is_empty():
		return false
	_wait(state, 3)
	if not state.flags.has("frieder_zwei") or state.flags.has("frieder_tot"):
		return false
	_wait(state, 4)
	return state.flags.has("frieder_tot")


func test_whoever_acts_in_time_saves_frieder() -> bool:
	var state: GameState = _state()
	state.set_quest("bauer", "active")
	Meanwhile.pass_days(state)
	_wait(state, 3)
	_wait(state, 3)
	state.flags["muensterbauer_tot"] = true
	_wait(state, 10)
	return not state.flags.has("frieder_tot")


func test_a_finished_quest_stands_still() -> bool:
	var state: GameState = _state()
	state.set_quest("hand", "active")
	Meanwhile.pass_days(state)
	state.set_quest("hand", "done")
	return _wait(state, 20).is_empty()


func test_the_sweeper_takes_a_pile_away() -> bool:
	var state: GameState = _state()
	state.set_quest("kehrwoche", "active")
	Meanwhile.pass_days(state)
	_wait(state, 3)
	return state.flags.has("laub4") and "laub4" in state.map_state("platz")["gone"]


func test_the_paper_is_new_every_day_and_costs_once() -> bool:
	var state: GameState = _state(2)
	var today: Dictionary = Gazette.edition(state)
	if int(today["start"]["options"][0]["price"]) != Gazette.PRICE:
		return false
	for effect: String in today["start"]["options"][0]["do"]:
		state.apply(effect)
	if Gazette.edition(state)["start"]["options"][0].has("price"):
		return false
	state.minutes += 1440
	return Gazette.edition(state)["start"]["options"][0].has("price") and Gazette.edition(state)["tot"]["text"] != today["tot"]["text"]


func test_the_paper_prints_what_happened() -> bool:
	var state: GameState = _state()
	state.set_quest("hand", "active")
	Meanwhile.pass_days(state)
	_wait(state, 3)
	state.flags["rosi_tot"] = true
	return (Gazette.edition(state)["titel"]["text"] as String).contains(Meanwhile.latest_of(state, "hand")) and (Gazette.edition(state)["stadt"]["text"] as String).length() > 80
