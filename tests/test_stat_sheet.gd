extends RefCounted

## Every bonus has to arrive somewhere the player can see it.


func _state(perks: Array = [], traits: Array = []) -> GameState:
	var hero: Dictionary = (Content.load_file("heroes")["heroes"][0] as Dictionary).duplicate(true)
	hero["traits"] = traits
	var state: GameState = GameState.create(hero)
	state.hero["perks"] = perks
	return state


func test_every_perk_changes_a_value_on_the_sheet() -> bool:
	for id: String in Content.load_file("perks")["perks"]:
		var changes: Array[Dictionary] = StatSheet.preview(_state(), id)
		if changes.is_empty() or changes.any(func(change: Dictionary) -> bool: return not change["good"]):
			print("  ", id, " ", changes)
			return false
	return true


func test_every_effect_can_be_read() -> bool:
	var catalog: Dictionary = Content.load_file("perks")
	for group: String in catalog:
		for id: String in catalog[group]:
			for kind: String in catalog[group][id]["effects"]:
				var known: bool = ":" in kind or StatSheet.KINDS.has(kind) or Rules.EFFECT_SWITCHES.has(kind)
				var words: bool = ":" in kind or Rules.EFFECT_NAMES.has(kind) or Rules.EFFECT_SWITCHES.has(kind)
				if not known or not words:
					print("  ", id, " ", kind)
					return false
	return true


func test_every_value_has_its_place_in_the_window() -> bool:
	var placed: Array = ["crit", "hp", "ap", "evasion", "absorb", "block", "sequence", "carry", "points"]
	for skill: String in StatSheet.BELOW:
		placed.append_array(StatSheet.BELOW[skill])
	return StatSheet.KINDS.keys().all(func(kind: String) -> bool: return kind in placed)


func test_light_fingers_really_help_and_say_so() -> bool:
	var before: GameState = _state()
	var after: GameState = _state(["langfinger"])
	var victim: Unit = Unit.new()
	victim.perception = 5
	var gain: int = Law.pocket_chance(after, victim, "wundspray", false, 0) - Law.pocket_chance(before, victim, "wundspray", false, 0)
	var shown: int = StatSheet.number(after, "pocket") - StatSheet.number(before, "pocket")
	return gain == 20 and shown == 20 and "Langfinger +20" in StatSheet.source_text(after, "pocket") and after.skill("locks") == before.skill("locks")


func test_a_preview_leaves_the_hero_alone() -> bool:
	var state: GameState = _state()
	StatSheet.preview(state, "zunge")
	return state.hero["perks"].is_empty()


func test_the_sheet_agrees_with_the_fight() -> bool:
	var state: GameState = _state(["schwarte", "wendig", "nachladen", "auge", "zaeh"], ["vereinsmeier", "flink"])
	var unit: Unit = state.make_hero_unit()
	return [unit.max_hp, unit.max_ap, unit.evasion, unit.sequence, unit.reload_cost, unit.armor["absorb"], unit.armor["block"]] == ["hp", "ap", "evasion", "sequence", "fast_reload", "absorb", "block"].map(func(kind: String) -> int: return StatSheet.number(state, kind))
