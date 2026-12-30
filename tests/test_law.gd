extends RefCounted

## Theft, witnesses and what it costs to be forgiven.


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func test_every_owner_exists() -> bool:
	for file: String in DirAccess.get_files_at("res://data/maps"):
		for object: Dictionary in Content.map(file.get_basename())["objects"]:
			var owner: String = str(object.get("owner", ""))
			if owner != "" and Content.unit(owner).is_empty():
				print("  nobody owns ", object["id"], " in ", file)
				return false
	return true


func test_every_map_of_an_area_exists() -> bool:
	var areas: Dictionary = Law.words()["areas"]
	for id: String in areas:
		for map_id: String in areas[id]["maps"]:
			if not Content.exists("maps/" + map_id) or Law.area_of(map_id) != id:
				return false
	return Law.area_of("stollen") == ""


func test_the_dead_own_nothing() -> bool:
	var state: GameState = _state()
	var chest: Dictionary = {"owner": "schorsch"}
	if Law.owner_of(state, chest) != "schorsch":
		return false
	state.flags["schorsch_tot"] = true
	return Law.owner_of(state, chest) == ""


func test_only_what_was_taken_is_missing() -> bool:
	return Law.missing({"most": 3, "vesper": 1}, {"most": 1, "vesper": 1, "kaffee": 2}) == {"most": 2}


func test_a_fine_grows_with_the_crime() -> bool:
	var state: GameState = _state()
	Law.report(state, "burg", "theft", 10)
	var small: int = Law.fine(state, "burg")
	Law.report(state, "burg", "murder", 1)
	if small != 15 or Law.fine(state, "burg") != small + Law.MURDER_FINE or Law.worst(state, "burg") != "murder":
		return false
	if Law.is_wanted(state, "fischer"):
		return false
	Law.forgive(state, "burg")
	return not Law.is_wanted(state, "burg") and Law.fine(state, "burg") == 0


func test_nobody_is_wanted_in_the_middle_of_nowhere() -> bool:
	var state: GameState = _state()
	Law.report(state, "", "murder", 2)
	return state.wanted.is_empty()


func test_animals_and_outlaws_tell_no_tales() -> bool:
	var witness: Unit = Unit.from_type("hedwig")
	if not Law.can_tell(witness) or Law.can_tell(Unit.from_type("rosi")) or Law.can_tell(Unit.from_type("alligator")):
		return false
	witness.hp = 0
	return not Law.can_tell(witness)


func test_guards_step_in_and_others_run() -> bool:
	var victim: Unit = Unit.from_type("hedwig")
	return Law.steps_in(Unit.from_type("kerstin"), victim) and not Law.steps_in(Unit.from_type("vroni"), victim)


func test_onlookers_and_precious_things_make_it_harder() -> bool:
	var state: GameState = _state()
	var victim: Unit = Unit.from_type("hedwig")
	var alone: int = Law.pocket_chance(state, victim, "vesper", false, 0)
	return Law.pocket_chance(state, victim, "vesper", true, 0) > alone and Law.pocket_chance(state, victim, "vesper", false, 1) < alone and Law.pocket_chance(state, victim, "nagelgewehr", false, 0) < alone


func test_wanted_and_unsolved_are_saved() -> bool:
	var state: GameState = _state()
	Law.report(state, "burg", "assault", 2)
	state.unsolved["burg"] = ["Kurt Abele"]
	var copy: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return Law.fine(copy, "burg") == Law.fine(state, "burg") and copy.unsolved == state.unsolved


func test_old_games_get_picks() -> bool:
	var state: GameState = _state()
	state.items.erase("dietrich")
	var data: Dictionary = JSON.parse_string(JSON.stringify(state.to_dict()))
	data.erase("wanted")
	data.erase("unsolved")
	var copy: GameState = GameState.from_dict(data)
	return copy.count("dietrich") == GameState.OLD_GAME_PICKS and copy.wanted.is_empty()


func test_working_it_off_is_always_possible() -> bool:
	var state: GameState = _state()
	state.items.clear()
	Law.report(state, "burg", "murder", 3)
	var options: Array = Law.wanted_dialog(state, "burg", "Kerstin", false)["start"]["options"]
	return options.any(func(option: Dictionary) -> bool: return state.option_allowed(option) and "law:serve" in option["do"])


## Fights also end where no area is around that could be told.
func test_nobody_is_told_where_nobody_lives() -> bool:
	return Law.area_of("knoten") == "" and Law.place_text("") == ""
