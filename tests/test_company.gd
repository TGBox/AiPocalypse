extends RefCounted

## Companions with opinions: trust, warnings, leaving and getting patched up.


func _state_with(id: String) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.companions[id] = 999
	return state


func test_every_companion_can_say_everything() -> bool:
	for id: String in Content.load_file("companions"):
		var words: Dictionary = Company.data(id)
		if Content.unit(id).is_empty():
			return false
		for key: String in ["home", "about", "likes", "hates", "warn", "leave", "close", "wounded"]:
			if str(words.get(key, "")) == "":
				return false
	return true


func test_good_and_bad_deeds_change_trust() -> bool:
	var state: GameState = _state_with("kerstin")
	var start: int = Company.trust(state, "kerstin")
	Company.react(state, "karma:3")
	var better: int = Company.trust(state, "kerstin")
	Company.react(state, "karma:-3")
	return better > start and Company.trust(state, "kerstin") < better


func test_companions_warn_before_they_leave() -> bool:
	var state: GameState = _state_with("kerstin")
	var moods: Array = []
	for i: int in 20:
		for opinion: Dictionary in Company.react(state, "karma:-1"):
			if opinion["mood"] != "":
				moods.append(opinion["mood"])
		if "leave" in moods:
			break
	return moods == ["warn", "leave"]


func test_the_offended_come_back_after_a_day() -> bool:
	var state: GameState = _state_with("hilde")
	state.bonds["hilde"] = 0
	Company.offend(state, "hilde")
	var today: bool = Company.will_come(state, "hilde")
	state.minutes += GameState.MINUTES_PER_DAY
	return not today and Company.will_come(state, "hilde") and Company.trust(state, "hilde") == Company.FORGIVEN


func test_trust_makes_companions_better() -> bool:
	var state: GameState = _state_with("linus")
	var unit: Unit = Unit.from_type("linus")
	Company.prepare(state, unit)
	var before: int = unit.guns
	state.apply("bond:linus:50")
	Company.prepare(state, unit)
	return unit.guns == before + Company.CLOSE_SKILL and state.check("bond:linus:60")


func test_machines_need_scrap_and_people_need_spray() -> bool:
	var state: GameState = _state_with("sieben")
	var robot: Unit = Unit.from_type("sieben")
	robot.hp = 5
	state.add_item("schrott", 1)
	var amount: int = Company.treat(state, robot)
	return amount > 0 and state.count("schrott") == 0 and Company.remedy(Unit.from_type("hilde")) == "wundspray"


func test_careful_companions_run_when_wounded() -> bool:
	var state: GameState = _state_with("hilde")
	Company.toggle_order(state, "hilde")
	var unit: Unit = Unit.from_type("hilde")
	Company.prepare(state, unit)
	return unit.flees and is_equal_approx(unit.flee_share, Company.WOUNDED_SHARE)


func test_company_survives_saving() -> bool:
	var state: GameState = _state_with("hilde")
	state.apply("bond:hilde:7")
	Company.toggle_order(state, "hilde")
	var loaded: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return Company.trust(loaded, "hilde") == 47 and Company.careful(loaded, "hilde")


func test_webbi_helps_without_taking_a_place() -> bool:
	var state: GameState = _state_with("kerstin")
	var before: int = state.skill("medicine")
	state.companions["webbi"] = 999
	return Company.party_size(state) == 1 and state.skill("medicine") > before and Company.has_room(state, "webbi")


func test_only_software_has_a_backup() -> bool:
	return Company.has_backup("webbi") and not Company.has_backup("hilde")


## Gary and his wife stand for real people. Whatever happens, they live.
func test_gary_and_his_wife_cannot_die() -> bool:
	for id: String in ["gary", "garys_frau"]:
		var unit: Unit = Unit.from_type(id)
		if not unit.is_spared:
			return false
		unit.hp = 0
		unit.down = true
		unit.come_round()
		if not unit.alive() or unit.down or unit.hp >= unit.max_hp:
			return false
	return not Unit.from_type("kerstin").is_spared


func test_gary_comes_along_without_taking_a_place() -> bool:
	var state: GameState = _state_with("kerstin")
	var before: int = state.skill("electronics")
	state.companions["gary"] = 999
	return Company.party_size(state) == 1 and state.skill("electronics") > before
