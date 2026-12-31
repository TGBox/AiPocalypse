extends RefCounted

const PISTOL: Dictionary = {"kind": "gun", "range": 10}


func test_levels_follow_the_curve() -> bool:
	return Rules.level_for_xp(0) == 1 and Rules.level_for_xp(99) == 1 \
		and Rules.level_for_xp(100) == 2 and Rules.level_for_xp(300) == 3


func test_distance_and_cover_lower_the_chance() -> bool:
	var close: int = Rules.hit_chance(70, PISTOL, 2, 0, 0, 0)
	return close > Rules.hit_chance(70, PISTOL, 9, 0, 0, 0) and close > Rules.hit_chance(70, PISTOL, 2, 0, Rules.HALF_COVER, 0)


func test_chance_never_becomes_certain() -> bool:
	return Rules.hit_chance(500, PISTOL, 1, 0, 0, 0) == Rules.MAX_CHANCE \
		and Rules.hit_chance(0, PISTOL, 20, 50, 40, 30) == Rules.MIN_CHANCE


func test_armor_reduces_but_never_heals() -> bool:
	var armor: Dictionary = {"block": 3, "absorb": 50}
	return Rules.damage_after_armor(13, armor) == 5 and Rules.damage_after_armor(1, armor) == 0


func test_traders_earn_money() -> bool:
	for barter: int in [0, 50, 100, 200]:
		if Rules.buy_price(100, barter, 20) <= Rules.sell_price(100, barter):
			return false
	return true


func test_sneaking_shortens_sight() -> bool:
	return Rules.spot_distance(6, true, 60) < Rules.spot_distance(6, false, 60)


func test_a_known_fault_makes_spatz_weaker() -> bool:
	var whole: Unit = Unit.from_type("spatz")
	var patched: Unit = Unit.from_type("spatz")
	Rules.weaken(patched)
	return patched.max_hp < whole.max_hp and patched.hp == patched.max_hp and int(patched.armor["absorb"]) < int(whole.armor["absorb"]) and int(Unit.from_type("spatz").armor["absorb"]) == int(whole.armor["absorb"])


## Points end at ten. A quirk does not have to care.
func test_a_quirk_lifts_an_attribute_above_ten() -> bool:
	var attributes: Dictionary = {}
	for id: String in Rules.ATTRIBUTES:
		attributes[id] = Rules.ATTRIBUTE_BASE
	attributes["luck"] = Rules.ATTRIBUTE_MAX
	attributes["perception"] = Rules.ATTRIBUTE_MIN
	var state: GameState = GameState.create({"name": "Test", "attributes": attributes, "tags": ["guns"], "traits": ["gluecklos"]})
	return state.attribute("luck") == 12 and state.make_hero_unit().luck == 12 and state.attribute("perception") == Rules.ATTRIBUTE_MIN
