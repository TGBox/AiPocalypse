extends RefCounted

## The fortress as a home: rooms, people who move in, the pot, and the second goulash winter.


func _state() -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	for effect: String in Content.dialog("schaeuffele")["wohnen"]["do"]:
		state.apply(effect)
	Home.pass_days(state)
	return state


func _wait(state: GameState, days: int) -> void:
	state.minutes += days * GameState.MINUTES_PER_DAY
	Home.pass_days(state)


func test_nothing_changes_before_the_hero_agrees() -> bool:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	_wait(state, 9)
	return Home.food(state) == 0 and state.residents == GameState.RESIDENTS and Home.free_beds(state) == 0


func test_the_pot_empties_and_then_people_die() -> bool:
	var state: GameState = _state()
	_wait(state, 5)
	if Home.food(state) != 9:
		return false
	_wait(state, 12)
	return Home.food(state) == 0 and state.residents == GameState.RESIDENTS - 3


## Three days at once are the same as one day three times.
func test_no_day_is_lost_or_counted_twice() -> bool:
	var once: GameState = _state()
	var often: GameState = _state()
	_wait(once, 3)
	for i: int in 3:
		_wait(often, 1)
		Home.pass_days(often)
	return Home.food(once) == Home.food(often) and once.counters[Home.DAYS] == 3 and often.counters[Home.DAYS] == 3


func test_gardeners_feed_the_house() -> bool:
	var state: GameState = _state()
	var before: int = Home.per_day(state)
	state.apply("add:raum_garten:1")
	state.apply("flag:einzug_naegele")
	if Home.per_day(state) != before + 3:
		return false
	state.apply("flag:naegele_tot")
	return Home.per_day(state) == before + 2 and Home.people(state).is_empty()


func test_every_bed_is_used_only_once() -> bool:
	var state: GameState = _state()
	state.flags["einzug_emil"] = true
	state.flags["einzug_halm"] = true
	if state.check("beds"):
		return false
	state.apply("add:raum_kammer:1")
	return state.check("beds")


func test_whoever_moves_in_has_a_place_and_something_to_say() -> bool:
	for id: String in Home.data()["people"]:
		var state: GameState = _state()
		var dialog: Dictionary = Content.dialog(id)
		for effect: String in dialog["burg_ein"]["do"]:
			state.apply(effect)
		var there: bool = (Content.map("burg")["units"] as Array).any(func(spec: Dictionary) -> bool: return spec["type"] == id and state.check_all(spec["if"]))
		if not there or not id in Home.people(state) or state.start_node(dialog) != "burg_da":
			return false
	return true


func test_goods_pile_up_in_the_chest() -> bool:
	var state: GameState = _state()
	state.flags["einzug_agathe"] = true
	_wait(state, 6)
	return int(state.map_state("burg")["loot"]["burgkiste"].get("wundspray", 0)) == 4


func test_building_takes_what_it_says() -> bool:
	var state: GameState = _state()
	var option: Dictionary = Content.dialog("bau_garten")["start"]["options"][0]
	state.items.erase("schrott")
	if state.option_allowed(option):
		return false
	for item: String in option["needs"]:
		state.add_item(item, int(option["needs"][item]))
	return state.option_allowed(option)


func test_the_council_has_something_new_every_other_day() -> bool:
	var state: GameState = _state()
	var seen: Array[String] = []
	for i: int in 10:
		_wait(state, 1)
		var page: String = state.start_node(Content.dialog("burgrat"))
		if (page == "ruhe") == Home.pending(state):
			return false
		if page != "ruhe":
			seen.append(page)
			state.flags["rat_" + page.right(1)] = true
	return seen == ["r1", "r2", "r3", "r4", "r5"]


## Nobody has to eat anybody: whoever has filled the larder gets a way without a victim.
func test_the_winter_comes_and_can_be_survived_by_everyone() -> bool:
	var state: GameState = _state()
	for effect: String in ["add:raum_garten:2", "add:raum_kammer:1", "add:vorrat:20", "flag:rat_3"]:
		state.apply(effect)
	_wait(state, 8)
	if state.quest_state("winter") != "active" or state.start_node(Content.dialog("burgrat")) != "winter":
		return false
	var before: int = Home.per_day(state)
	var feast: Dictionary = Content.dialog("burgrat")["winter"]["options"][0]
	if not state.option_visible(feast):
		return false
	for effect: String in feast["do"]:
		state.apply(effect)
	return state.quest_state("winter") == "done" and Home.per_day(state) > before and state.residents == GameState.RESIDENTS


func test_the_grindstone_and_the_second_heart_count() -> bool:
	var state: GameState = _state()
	var life: int = state.max_hp()
	var plain: int = state.make_hero_unit().edge
	state.flags["op_herz"] = true
	state.flags["waffe_geschliffen"] = true
	return state.max_hp() == life + 15 and state.make_hero_unit().edge == plain + 3


func test_rooms_have_words_and_pictures_for_every_stage() -> bool:
	for id: String in Home.data()["rooms"]:
		var room: Dictionary = Home.data()["rooms"][id]
		if (room["text"] as Array).size() != 3 or not SceneBook.has(room["scene"]) or not SceneBook.has("bau_" + id):
			return false
	return true
