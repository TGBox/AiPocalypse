extends RefCounted

## Fate is fixed for one game and different for the next.


func _state(fate: int) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.weather_seed = fate
	return state


func test_one_game_always_gives_the_same_answer() -> bool:
	var state: GameState = _state(4711)
	var again: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return Chance.roll(state, "seil") == Chance.roll(again, "seil") and state.check("chance:seil:100") and not state.check("chance:seil:0")


func test_games_and_questions_differ() -> bool:
	var hits: int = 0
	var both: int = 0
	for fate: int in 1000:
		var state: GameState = _state(fate)
		hits += int(state.check("chance:eins:40"))
		both += int(state.check("chance:eins:40") and state.check("chance:zwei:40"))
	return hits > 330 and hits < 470 and both > 100 and both < 220


## The same choice may turn out differently, but the hero always gets somewhere.
func test_an_option_can_turn_out_differently() -> bool:
	var option: Dictionary = {"to": "haelt", "twists": [{"if": ["pech"], "to": "reisst"}]}
	var state: GameState = _state(1)
	var before: String = Fate.version(state, option, "twists")["to"]
	state.flags["pech"] = true
	return before == "haelt" and Fate.version(state, option, "twists")["to"] == "reisst"
