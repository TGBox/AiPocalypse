extends RefCounted

## The train to Stuttgart, the city without an argument and the five ways to end the mediation.

const MAPS: Array[String] = ["tiefbahnhof", "schlossplatz", "fernsehturm", "turmkorb", "ringbahn"]
const ENDS: Dictionary = {"lernt": "frieda_lernt", "selbst": "frieda_selbst", "dreh": "frieda_dreh", "ulm": "frieda_ulm"}


func _fail(why: String) -> bool:
	print("  ", why)
	return false


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func _around(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			if HexGrid.distance(cell, cell + Vector2i(x, y)) == 1:
				out.append(cell + Vector2i(x, y))
	return out


## Every cell the hero can walk to. Doors can be opened, so they do not count as walls.
func _walk(map: HexMap, from: Vector2i) -> Dictionary:
	var seen: Dictionary = {from: true}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		for next: Vector2i in _around(open.pop_back()):
			if not seen.has(next) and map.contains(next) and (not map.blocked(next) or map.is_door(map.object_at(next))):
				seen[next] = true
				open.append(next)
	return seen


func test_everybody_and_everything_can_be_reached() -> bool:
	for id: String in MAPS:
		var map: HexMap = HexMap.new(id, Content.map(id).duplicate(true))
		var reached: Dictionary = {}
		for entry: Array in (map.def["entries"] as Dictionary).values():
			reached.merge(_walk(map, HexMap.to_cell(entry)))
		for spec: Dictionary in (map.def["units"] as Array) + (map.def["objects"] as Array):
			var cell: Vector2i = HexMap.to_cell(spec["at"])
			if not reached.has(cell) and not _around(cell).any(func(next: Vector2i) -> bool: return reached.has(next)):
				return _fail("%s auf %s ist nicht erreichbar" % [spec["id"], id])
	return true


func test_every_journey_arrives_somewhere() -> bool:
	for id: String in ["zug_stuttgart", "zug_ulm", "gleis8", "notbremse", "aufzug_stg", "frieda", "saeule"]:
		var talk: Dictionary = Content.dialog(id)
		for node: String in talk:
			if node == "_start":
				continue
			var effects: Array = (talk[node].get("do", []) as Array).duplicate()
			for option: Dictionary in talk[node]["options"]:
				effects.append_array(option.get("do", []))
			for effect: String in effects:
				var part: PackedStringArray = effect.split(":")
				if part[0] == "goto" and not (Content.map(part[1])["entries"] as Dictionary).has(part[2]):
					return _fail("%s/%s fährt nach %s" % [id, node, effect])
	return true


func test_every_verdict_closes_the_case_with_one_slide() -> bool:
	var slides: Array = Content.load_file("texts")["endings"]
	for node: String in ENDS:
		var state: GameState = _state()
		state.apply("quest:stuttgart:active")
		for effect: String in Content.dialog("frieda")[node]["do"]:
			state.apply(effect)
		if state.quest_state("stuttgart") != "done" or not state.flags.has("frieda_ende") or not state.flags.has(ENDS[node]):
			return _fail("Ausgang %s beendet die Mission nicht" % node)
		if slides.filter(func(slide: Dictionary) -> bool: return ENDS[node] in slide["if"]).size() != 1:
			return _fail("Ausgang %s hat nicht genau ein Bild im Abspann" % node)
	return true


func test_a_broken_mediator_frees_the_city_too() -> bool:
	var state: GameState = _state()
	state.apply("quest:stuttgart:active")
	state.flags["frieda_tot"] = true
	Fate.settle(state)
	return state.quest_state("stuttgart") == "done" and state.flags.has("frieda_ende") and state.flags.has("stg_frei")


func test_the_apology_needs_the_sign_and_teaches_the_machine() -> bool:
	var state: GameState = _state()
	for effect: String in Content.dialog("mack")["schild"]["do"]:
		state.apply(effect)
	var reads: Array = (Content.dialog("frieda")["start"]["options"] as Array).filter(func(option: Dictionary) -> bool: return option.get("to", "") == "lernt")
	return int(state.items.get("entschuldigung", 0)) == 1 and state.flags.has("stg_frieden") and state.check_all(reads[0]["if"])


func test_nobody_goes_to_augsburg_any_more() -> bool:
	for id: String in ["lotte", "zugchef"]:
		if JSON.stringify(Content.dialog(id)).contains("Augsburg"):
			return _fail("%s schickt Leute nach Augsburg" % id)
	return not JSON.stringify(Content.load_file("lore")).contains("Augsburg")
