extends RefCounted

## The first cupboards are worth the walk, and nobody can tell what is in the next one.


func _state(fate: int = 1) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.weather_seed = fate
	return state


func _poor(id: String, prop: String = "chest") -> Dictionary:
	return {"id": id, "prop": prop, "loot": {"schrott": 1}}


func test_every_find_can_be_drawn_and_carried() -> bool:
	var well: bool = true
	var ids: Dictionary = {}
	for find: Dictionary in Content.load_file("finds")["finds"]:
		if ids.has(find["id"]) or not find["art"] in SurpriseScenes.ARTS or not find.has("for") and not find.has("object"):
			print("  ", find["id"])
			well = false
		ids[find["id"]] = true
		for item: String in find.get("loot", {}):
			if Content.item(item).is_empty():
				print("  ", find["id"], ": ", item)
				well = false
		var free: Array = (Finds.page(find, "x")["options"] as Array).filter(func(option: Dictionary) -> bool:
			return not option.has("skill") and not option.has("price") and not option.has("if") and option["do"].back() == "search:x")
		if free.is_empty():
			print("  ", find["id"], ": no way out")
			well = false
	return well


func test_the_first_containers_are_never_a_waste_of_time() -> bool:
	for fate: int in 60:
		var state: GameState = _state(fate)
		for number: int in Finds.GOOD_START:
			var loot: Dictionary = Finds.fill(state, "platz", _poor("kiste%d" % number), false)["loot"]
			if Finds.value(loot) < Finds.LEAST_VALUE or not loot.has("schrott"):
				return false
	return true


func test_the_first_surprise_comes_soon_and_later_ones_keep_coming() -> bool:
	var sum: int = 0
	for fate: int in 60:
		var state: GameState = _state(fate)
		var seen: Dictionary = {}
		for number: int in 30:
			var find: Dictionary = Finds.fill(state, "platz", _poor("kiste%d" % number, ["chest", "locker", "corpse"][number % 3]), false)["find"]
			if find.is_empty():
				continue
			if seen.has(find["id"]):
				return false
			seen[find["id"]] = true
			if seen.size() == 1 and number >= Finds.FIRST_SURPRISE:
				return false
		sum += seen.size()
	return sum > 60 * 6 and sum < 60 * 15


func test_one_game_always_finds_the_same() -> bool:
	return Finds.fill(_state(7), "platz", _poor("a"), false) == Finds.fill(_state(7), "platz", _poor("a"), false)


func test_things_of_the_quests_stay_where_they_are() -> bool:
	for file: String in DirAccess.get_files_at("res://data/maps"):
		var map: String = file.get_basename()
		for object: Dictionary in Content.map(map).get("objects", []):
			if not object.has("loot"):
				continue
			var loot: Dictionary = Finds.fill(_state(), map, object, false)["loot"]
			for item: String in object["loot"]:
				if int(loot.get(item, 0)) < int(object["loot"][item]):
					return false
	return true


## A treasure is only there for those who have read about it, and it ends its quest.
func test_treasures_are_hidden_until_the_note_is_found() -> bool:
	var found: int = 0
	for file: String in DirAccess.get_files_at("res://data/maps"):
		for object: Dictionary in Content.map(file.get_basename()).get("objects", []):
			if not str(object["id"]).begins_with("schatz"):
				continue
			var state: GameState = _state()
			var before: bool = state.check_all(object["if"])
			var quest: String = str(object["if"][0]).get_slice(":", 1)
			state.set_quest(quest, "active")
			var find: Dictionary = Finds.fill(state, file.get_basename(), object, false)["find"]
			if before or not state.check_all(object["if"]) or not ("quest:%s:done" % quest) in find["do"]:
				return false
			found += 1
	return found == 3
