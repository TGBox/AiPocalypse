extends RefCounted

## Standing with the groups and what follows from it.


func _new_state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func test_rivals_hate_each_other() -> bool:
	var groups: Dictionary = Content.load_file("factions")["factions"]
	return groups.keys().all(func(id: String) -> bool: return groups[groups[id]["rival"]]["rival"] == id)


func test_helping_one_side_annoys_the_other() -> bool:
	var state: GameState = _new_state()
	state.apply("rep:zunft:20")
	return state.standing("zunft") == 20 and state.standing("freistaat") == -10 and state.check("rep:zunft:15") and not state.check("rep:freistaat:0")


func test_friends_pay_less_than_enemies() -> bool:
	var state: GameState = _new_state()
	state.trading_with = "zunft"
	var normal: int = state.buy_price("langhefter")
	state.reputation["zunft"] = GameState.FRIEND
	var friendly: int = state.buy_price("langhefter")
	state.reputation["zunft"] = GameState.DISLIKED
	return friendly < normal and state.buy_price("langhefter") > normal


func test_found_water_delays_the_drought() -> bool:
	var state: GameState = _new_state()
	state.apply("water:4")
	state.pass_time(GameState.MINUTES_PER_DAY * (GameState.REAL_WATER_DAYS + 3))
	return state.dry_days == 0 and state.pass_time(GameState.MINUTES_PER_DAY * 2) > 0


func test_standing_survives_saving() -> bool:
	var state: GameState = _new_state()
	state.apply("rep:stecker:-40")
	state.apply("add:lachen:2")
	var copy: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return copy.hated_by("stecker") and copy.check("num:lachen:2") and not copy.check("num:lachen:3")
