extends RefCounted

## Sorting and filtering of item lists, and the reminder about unspent points.

const ITEMS: Dictionary = {"vesper": 2, "fristlose": 1, "muni_schrot": 5, "besen": 1, "warnweste": 1, "most": 0}


func test_filter_keeps_only_the_wanted_kind() -> bool:
	return ItemShelf.arranged(ITEMS, ["weapon"], "name") == (["besen", "fristlose"] as Array[String])


func test_sorting_by_value_starts_with_the_most_expensive() -> bool:
	var order: Array[String] = ItemShelf.arranged(ITEMS, [], "value")
	return order[0] == "fristlose" and order[order.size() - 1] == "muni_schrot"


func test_empty_stacks_are_not_listed() -> bool:
	return not "most" in ItemShelf.arranged(ITEMS, [], "type")


func test_new_level_leaves_something_to_choose() -> bool:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.hero["points"] = 0
	var quiet: bool = LevelNotice.open_choices(state).is_empty()
	state.gain_xp(Rules.xp_for_level(2))
	return quiet and LevelNotice.open_choices(state).size() == 2
