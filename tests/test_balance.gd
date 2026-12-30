extends RefCounted

## The city learns along with the hero, so that nobody gets bored and nobody gets stuck.
## How a whole game plays out is measured by tools/balance.gd.


func _state(level: int, companions: int = 2) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.gain_xp(Rules.xp_for_level(level))
	for id: String in ["kerstin", "linus"].slice(0, companions):
		state.companions[id] = 999
	return state


func _enemy(type: String) -> Unit:
	var unit: Unit = Unit.from_type(type)
	unit.side = Unit.Team.HOSTILE
	return unit


func _life(type: String, state: GameState) -> int:
	var unit: Unit = _enemy(type)
	Elite.season(state, unit)
	return unit.max_hp


func test_the_first_levels_are_left_alone() -> bool:
	var unit: Unit = _enemy("aussendienst")
	return _life("aussendienst", _state(6)) == unit.max_hp


func test_enemies_get_tougher_and_worth_more() -> bool:
	var unit: Unit = _enemy("aussendienst")
	var before: Array[int] = [unit.max_hp, unit.guns, unit.xp]
	Elite.season(_state(16), unit)
	return unit.max_hp > before[0] and unit.max_hp < before[0] * 2 and unit.guns > before[1] and unit.xp > before[2]


func test_growth_comes_to_an_end() -> bool:
	return _life("mahner", _state(25)) == _life("mahner", _state(30))


func test_loners_meet_weaker_enemies() -> bool:
	return _life("mahner", _state(15, 0)) < _life("mahner", _state(15, 1)) and _life("mahner", _state(15, 1)) < _life("mahner", _state(15, 2))


func test_spatz_has_read_the_file_of_the_hero() -> bool:
	return _life("spatz", _state(6)) == 89 and _life("spatz", _state(15)) > 120


func test_people_who_only_talk_stay_as_they_are() -> bool:
	var unit: Unit = Unit.from_type("gerda")
	var before: int = unit.max_hp
	Elite.season(_state(20), unit)
	return unit.max_hp == before


## Savings have a purpose until the end.
func test_stuttgart_sells_better_things_than_ulm() -> bool:
	var there: Array = (Content.load_file("shops")["jakob"]["stock"] as Dictionary).keys()
	var best: Callable = func(kind: String, key: String) -> int:
		return there.filter(func(id: String) -> bool: return Content.item(id).get("type", "") == kind).map(func(id: String) -> int: return int(Content.item(id)[key])).max()
	return best.call("weapon", "max") > int(Content.item("langhefter")["max"]) and best.call("armor", "block") > int(Content.item("roentgenschuerze")["block"])
