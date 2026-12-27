extends RefCounted

## Daylight, weather and what both do to a fight.


func _new_state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func test_the_sun_rises_and_sets_slowly() -> bool:
	return Atmosphere.daylight(12 * 60) == 1.0 and Atmosphere.daylight(2 * 60) == 0.0 \
		and Atmosphere.twilight(20 * 60) > 0.5 and Atmosphere.is_dark(23 * 60) and not Atmosphere.is_dark(9 * 60)


func test_the_first_hours_are_calm() -> bool:
	var state: GameState = _new_state()
	for minutes: int in range(GameState.START_MINUTE, GameState.START_MINUTE + 6 * 60, 30):
		state.minutes = minutes
		if Atmosphere.weather(state) != "wolken":
			return false
	return true


func test_every_weather_happens_and_stays_after_loading() -> bool:
	var state: GameState = _new_state()
	state.weather_seed = 4711
	var seen: Dictionary = {}
	for day: int in range(1, 60):
		for hour: int in 24:
			state.minutes = day * GameState.MINUTES_PER_DAY + hour * 60
			seen[Atmosphere.weather(state)] = true
			if Atmosphere.describe(state) == "" or Atmosphere.weather(GameState.from_dict(state.to_dict())) != Atmosphere.weather(state):
				return false
	return seen.size() == Content.load_file("weather").size()


func _fight() -> Battle:
	var map: HexMap = HexMap.new("arena", {"rows": ["..........", "..........", "........L.", ".........."]})
	var hero: Unit = Unit.new()
	hero.is_hero = true
	hero.side = Unit.Team.PARTY
	hero.max_hp = 40
	hero.hp = 40
	hero.guns = 80
	hero.equip("dienstpistole")
	var foe: Unit = Unit.new()
	foe.side = Unit.Team.HOSTILE
	foe.max_hp = 30
	foe.hp = 30
	foe.is_machine = true
	return Battle.new(map, hero, [hero, foe] as Array[Unit], [] as Array[Unit])


func test_darkness_and_fog_spoil_far_shots_only() -> bool:
	var battle: Battle = _fight()
	var foe: Unit = battle.fighters[1]
	battle.haze = 10
	battle.darkness = 15
	foe.cell = Vector2i(2, 0)
	var near: int = battle.gloom(battle.hero, foe)
	battle.hero.cell = Vector2i(9, 0)
	foe.cell = Vector2i(0, 3)
	var dark: int = battle.gloom(battle.hero, foe)
	battle.hero.cell = Vector2i(0, 0)
	foe.cell = Vector2i(8, 1)
	return near == 0 and dark == 25 and battle.gloom(battle.hero, foe) == 10


func test_lightning_looks_for_metal() -> bool:
	var battle: Battle = _fight()
	battle.start(battle.hero)
	battle.lightning = 100
	battle.end_turn()
	battle.end_turn()
	return battle.hero.hp == 40 and battle.fighters[1].hp < 30 and battle.events[0]["kind"] == "lightning"


func test_nobody_sees_far_at_night() -> bool:
	return Rules.spot_distance(6, false, 20, Atmosphere.NIGHT_SIGHT) == Rules.spot_distance(6, false, 20) - Atmosphere.NIGHT_SIGHT
