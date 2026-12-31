extends RefCounted


func _state(hero: int = 0) -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][hero])


func test_tools_help_the_mechanic() -> bool:
	var state: GameState = _state()
	var before: int = state.skill("mechanics")
	state.add_item("werkzeug", 1)
	return state.skill("mechanics") == before + 15


func test_level_up_grants_points_and_perks() -> bool:
	var state: GameState = _state()
	state.gain_xp(100)
	return state.level() == 2 and int(state.hero["points"]) > 0 and int(state.hero["perk_picks"]) == 1


func test_tagged_skills_grow_twice_as_fast() -> bool:
	var state: GameState = _state()
	state.gain_xp(100)
	var tagged: int = state.skill("mechanics")
	var other: int = state.skill("speech")
	state.train("mechanics")
	state.train("speech")
	return state.skill("mechanics") == tagged + 2 and state.skill("speech") == other + 1


func test_conditions_can_be_negated() -> bool:
	var state: GameState = _state()
	state.apply("flag:probe")
	return state.check("probe") and not state.check("!probe") and state.check("!item:antrag")


func test_finished_quests_stay_finished() -> bool:
	var state: GameState = _state()
	state.apply("quest:turm:done")
	state.apply("quest:turm:active")
	return state.quest_state("turm") == "done"


func test_people_only_die_after_the_water_is_gone() -> bool:
	var state: GameState = _state()
	state.pass_time(5 * 24 * 60)
	var early: int = state.residents
	state.pass_time(6 * 24 * 60)
	return early == GameState.RESIDENTS and state.residents < GameState.RESIDENTS


func test_flowing_water_ends_the_dying() -> bool:
	var state: GameState = _state()
	state.apply("flag:wasser_fliesst")
	state.pass_time(40 * 24 * 60)
	return state.residents == GameState.RESIDENTS


func test_saves_survive_json() -> bool:
	var state: GameState = _state(1)
	state.apply("item:antrag:1")
	state.apply("quest:turm:active")
	state.gain_xp(250)
	state.companions["kerstin"] = 31
	state.map_id = "platz"
	state.cell = Vector2i(12, 30)
	var parsed: Variant = JSON.parse_string(JSON.stringify(state.to_dict()))
	var loaded: GameState = GameState.from_dict(parsed)
	if loaded == null:
		return false
	# JSON knows only floats, so both sides take the same way through it.
	return str(JSON.parse_string(JSON.stringify(loaded.to_dict()))) == str(parsed) and loaded.cell == state.cell


func test_foreign_saves_are_refused() -> bool:
	return GameState.from_dict({"version": 1}) == null


func test_broken_games_are_refused() -> bool:
	return SaveStore.parse("") == null and SaveStore.parse("{\"version\": 2") == null and SaveStore.parse("{\"version\": 2, \"hero\": {}}") == null and SaveStore.parse("[1]") == null


## The new file replaces the old one only when it is complete.
func test_writing_leaves_no_half_a_game() -> bool:
	SaveStore.folder = "user://probe_"
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	var worked: bool = SaveStore.write(1, state)
	state.minutes = 7777
	worked = SaveStore.write(1, state) and worked
	var again: GameState = SaveStore.read(1)
	var rest: bool = FileAccess.file_exists(SaveStore.path(1) + ".neu")
	DirAccess.remove_absolute(SaveStore.path(1))
	SaveStore.folder = "user://"
	return worked and not rest and again != null and again.minutes == 7777
