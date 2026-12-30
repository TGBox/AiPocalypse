extends RefCounted

## People have a day of their own: work, a drink, a prayer, a bed.


func _at(hour: int) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.minutes = 24 * 60 + hour * 60
	return state


func _people() -> Dictionary:
	return Content.load_file("routines")["people"]


## Every stop is a free cell from which one can get to the door, and no two people share it.
func test_every_stop_can_be_reached() -> bool:
	var fine: bool = true
	for hour: int in 24:
		var state: GameState = _at(hour)
		var taken: Dictionary = {}
		for type: String in _people():
			var stop: Dictionary = Routine.now(state, type)
			var cell: Vector2i = HexMap.to_cell(stop["at"])
			var key: String = "%s %s" % [stop["map"], cell]
			if taken.has(key):
				print("  %02d: %s and %s share %s" % [hour, type, taken[key], key])
				fine = false
			taken[key] = type
	for type: String in _people():
		for stop: Dictionary in _people()[type]["stops"]:
			if not stop.has("map"):
				continue
			var map: HexMap = HexMap.new(stop["map"])
			var cell: Vector2i = HexMap.to_cell(stop["at"])
			var others: bool = (map.def["units"] as Array).any(func(spec: Dictionary) -> bool: return HexMap.to_cell(spec["at"]) == cell and not Routine.has(spec["type"]) and not spec.has("if"))
			var reachable: bool = (map.def["entries"] as Dictionary).values().any(func(entry: Variant) -> bool:
				return HexMap.to_cell(entry) == cell or not map.path_beside(HexMap.to_cell(entry), cell, [] as Array[Vector2i]).is_empty())
			if map.blocked(cell) or others or not reachable:
				print("  bad stop: %s %s %s blocked %s others %s reachable %s" % [type, stop["map"], cell, map.blocked(cell), others, reachable])
				fine = false
	return fine


func test_everybody_works_in_the_morning_and_nobody_at_three() -> bool:
	for type: String in _people():
		if not Routine.now(_at(11), type)["usual"] and type != "vroni":
			return false
	return Routine.now(_at(3), "gerda")["asleep"] and Routine.now(_at(2), "paule")["asleep"]


func test_people_are_on_one_map_at_a_time() -> bool:
	for hour: int in [8, 14, 21, 3]:
		var state: GameState = _at(hour)
		for type: String in _people():
			var seen: int = 0
			for id: String in ["platz", "fischer", "muenster", "bahnhof", "burg", "rathaus"]:
				var plan: Dictionary = Content.map(id).duplicate(true)
				Routine.arrange(state, id, plan)
				seen += (plan["units"] as Array).filter(func(spec: Dictionary) -> bool: return spec["type"] == type and not spec.has("if")).size()
			if seen > 1 or seen == 0 and Routine.home_of(type) in ["platz", "burg", "fischer"]:
				print("  %d: %s %d times" % [hour, type, seen])
				return false
	return true


func test_the_guide_follows_a_person_to_the_pub() -> bool:
	var at: Dictionary = {"map": "platz", "unit": "paule"}
	var evening: GameState = _at(21)
	if Routine.where(evening, at)["map"] != "fischer" or Routine.note(evening, at) == "" or Routine.back_at(evening, "paule") != 7:
		return false
	evening.flags["paule_tot"] = true
	return Routine.where(evening, at)["map"] == "platz" and Routine.where(_at(10), at)["map"] == "platz" and Routine.note(_at(10), at) == ""


func test_sleepers_are_easier_to_rob() -> bool:
	var unit: Unit = Unit.from_type("gerda")
	var awake: int = Law.pocket_chance(_at(3), unit, "pfandbon", false, 0)
	unit.is_asleep = true
	return Law.pocket_chance(_at(3), unit, "pfandbon", false, 0) > awake
