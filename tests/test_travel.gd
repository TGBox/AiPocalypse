extends RefCounted

## The two plans, their encounters and the fog over the country.


func _new_state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func test_every_place_leads_somewhere() -> bool:
	for plan: String in QuestGuide.PLANS:
		var places: Dictionary = Content.load_file(plan)["places"]
		for id: String in places:
			var place: Dictionary = places[id]
			if place.has("to"):
				if not (Content.load_file(place["to"])["places"] as Dictionary).has(place["at_place"]):
					return false
			elif not (Content.map(place["map"])["entries"] as Dictionary).has(place["entry"]):
				return false
	return true


func test_encounters_have_people_and_a_scene() -> bool:
	for plan: String in QuestGuide.PLANS:
		var data: Dictionary = Content.load_file(plan)
		for scene: String in data["scenes"].values():
			if not Content.map(scene).get("encounter", false):
				return false
		for entry: Dictionary in data["encounters"]:
			if entry["kind"] == "talk":
				if not Content.exists("dialogs/" + str(entry["dialog"])):
					return false
				continue
			for type: String in (entry["units"] as Array) + (entry.get("friends", []) as Array):
				if Content.unit(type).is_empty():
					print("  ", entry["id"], ": ", type)
					return false
	return true


func test_walking_lifts_the_fog() -> bool:
	var state: GameState = _new_state()
	var plan: RegionMap = RegionMap.new(state, TravelMap.place_position("ulm"))
	var here: Vector2i = RegionMap.square_at(TravelMap.place_position("ulm"))
	var good: bool = plan.knowledge(here) == 2 and plan.knowledge(here + Vector2i(1, 1)) == 1 and plan.knowledge(here + Vector2i(3, 0)) == 0
	plan.free()
	return good


func test_encounters_depend_on_the_ground() -> bool:
	var state: GameState = _new_state()
	var plan: RegionMap = RegionMap.new(state, Vector2(210, 170))
	var in_wood: bool = plan.terrain() == "wald" and plan.possible_encounters().all(func(entry: Dictionary) -> bool: return entry.get("terrain", "wald") == "wald")
	plan.free()
	return in_wood


func test_the_plans_are_connected() -> bool:
	var state: GameState = _new_state()
	return QuestGuide.next_place(state, "burg", "region") == "ulm" and QuestGuide.next_place(state, "platz") == "platz"


func test_position_and_fog_survive_saving() -> bool:
	var state: GameState = _new_state()
	state.explored["3,4"] = true
	state.region_position = Vector2(100, 120)
	var copy: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return copy.explored.has("3,4") and copy.region_position == Vector2(100, 120)
