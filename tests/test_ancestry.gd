extends RefCounted

## Heroes who are gone, what they leave behind and where they lie.

const FILE: String = "user://ahnen_probe.json"


func _fail(why: String) -> bool:
	print("  ", why)
	return false


func _state(ending: String = "anruf") -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.flags["finale"] = true
	state.flags["ende_" + ending] = true
	return state


## A new game of a child of that hero.
func _heir(before: GameState, heirloom: String = "gebiss") -> GameState:
	var choice: Dictionary = Ancestry.child_of(Ancestry.record(before), RandomNumberGenerator.new())
	choice["tags"] = ["speech", "guns", "sneak"]
	choice["heirloom"] = heirloom
	return GameState.create(choice)


func test_heroes_are_remembered_outside_of_the_saved_games() -> bool:
	var kept: String = Ancestry.file
	Ancestry.file = FILE
	DirAccess.remove_absolute(FILE)
	var state: GameState = _state()
	Ancestry.remember(state)
	Ancestry.remember(state) # The same life does not count twice.
	for i: int in Ancestry.MOST + 3:
		var other: GameState = _state("afa")
		other.weather_seed = 1000 + i
		Ancestry.remember(other)
	var known: Array = Ancestry._read()
	var well: bool = known.size() == Ancestry.MOST and known[0]["id"].begins_with(str(1000 + Ancestry.MOST + 2))
	FileAccess.open(FILE, FileAccess.WRITE).store_string("[]")
	well = well and Ancestry._read().is_empty()
	DirAccess.remove_absolute(FILE)
	Ancestry.file = kept
	return well


func test_every_ending_has_a_grave_that_can_be_reached() -> bool:
	for ending: String in HeirScenes.ENDS:
		var state: GameState = _heir(_state(ending))
		if state.ancestor["end"] != ending or state.active_quests().size() != 2:
			return _fail("%s wird nicht vererbt" % ending)
		var step: Dictionary = QuestGuide.next_step(state, Ancestry.PREFIX + ending)
		var map_id: String = step["at"]["map"]
		var plan: Dictionary = Content.map(map_id).duplicate(true)
		Ancestry.furnish(state, map_id, plan)
		var grave: Dictionary = (plan["objects"] as Array).back()
		if grave["id"] != Ancestry.GRAVE or not SceneBook.has(grave["look"]["scene"]):
			return _fail("%s hat kein Grab mit Bild" % ending)
		if not _reachable(HexMap.new(map_id, plan), HexMap.to_cell((plan["entries"] as Dictionary).values()[0]), HexMap.to_cell(grave["at"])):
			return _fail("Das Grab auf %s ist nicht erreichbar" % map_id)
		if "{" in str(step["text"]) + str(grave["name"]) or not str(state.ancestor["name"]) in str(step["text"]):
			return _fail("Name fehlt: %s" % step["text"])
	return true


func _reachable(map: HexMap, from: Vector2i, to: Vector2i) -> bool:
	var seen: Dictionary = {from: true}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		for x: int in range(-1, 2):
			for y: int in range(-1, 2):
				var next: Vector2i = cell + Vector2i(x, y)
				if HexGrid.distance(cell, next) != 1 or seen.has(next):
					continue
				if next == to:
					return true
				if map.contains(next) and (not map.blocked(next) or map.is_door(map.object_at(next))):
					seen[next] = true
					open.append(next)
	return false


func test_the_grave_can_be_visited_and_robbed() -> bool:
	for way: String in ["blumen", "graben"]:
		var state: GameState = _heir(_state("afa"))
		var pages: Dictionary = Ancestry.grave(state)
		for id: String in pages:
			if id != "_start" and "{ahn}" in str(pages[id]):
				return _fail("%s: %s" % [id, pages[id]["text"]])
		for effect: String in (pages["start"]["do"] as Array) + (pages[way]["do"] as Array):
			state.apply(effect)
		if state.quest_state("erbe_afa") != "done":
			return _fail("%s beendet die Suche nicht" % way)
		if way == "graben" and state.count(Ancestry.gear(state.ancestor)) < 1:
			return _fail("Im Grab lag nichts")
		if state.start_node(pages) != ("wieder" if way == "blumen" else "offen"):
			return _fail("Nach %s geht es falsch weiter" % way)
	return true


func test_every_heirloom_arrives() -> bool:
	var before: GameState = _state()
	before.hero["weapon"] = "langgewehr" if not Content.item("langgewehr").is_empty() else "dienstpistole"
	before.known_places.append("uni")
	var weapon: GameState = _heir(before, "waffe")
	var map: GameState = _heir(before, "karte")
	var sock: GameState = _heir(before, "strumpf")
	var teeth: GameState = _heir(before)
	return weapon.count(before.hero["weapon"]) >= 1 and "uni" in map.known_places and sock.count("pfandbon") >= 250 \
		and teeth.skill("speech") >= sock.skill("speech") + 15 and Ancestry.heirlooms(weapon.ancestor).size() == 4


func test_the_quirk_depends_on_the_life() -> bool:
	var quiet: GameState = _state("gewalt")
	if Ancestry.quirk_of(quiet) != Ancestry.DEFAULT_QUIRK:
		return _fail("Ohne Taten bleibt nur das Knie")
	quiet.kills = {"taube": 50}
	var heir: GameState = _heir(quiet)
	if not "erb_finger" in heir.hero["traits"] or heir.bonus("crit") != 7:
		return _fail("Der Finger zuckt nicht")
	var child: Dictionary = Ancestry.child_of(Ancestry.record(heir), RandomNumberGenerator.new())
	return int(child["ancestor"]["generation"]) == 2 and (child["traits"] as Array).size() == 1


func test_a_saved_game_keeps_the_family() -> bool:
	var state: GameState = _heir(_state())
	var again: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	var slides: Array = World.ending_slides(again)
	return again.ancestor["name"] == state.ancestor["name"] and again.flags.has(Ancestry.FLAG) \
		and slides.any(func(slide: Dictionary) -> bool: return slide["art"] == "grave" and str(state.ancestor["name"]) in slide["text"])
