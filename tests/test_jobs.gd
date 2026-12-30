extends RefCounted

## The notice board on the Minster square and the stronger kinds of enemies.


func _fail(why: String) -> bool:
	print("  ", why)
	return false


func _state(xp: int = 0) -> GameState:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.hero["xp"] = xp
	return state


func test_every_note_can_be_played() -> bool:
	var state: GameState = _state()
	for kind: String in Jobs.KINDS:
		var notes: Array = Jobs.words()[kind]
		for index: int in notes.size():
			var note: Dictionary = notes[index]
			for place: int in (note["places"] as Array).size():
				var id: String = "auftrag_%s_%d_%d_7" % [kind, index, place]
				var map_id: String = note["places"][place][0]
				state.quests = {id: "active"}
				var plan: Dictionary = Content.map(map_id).duplicate(true)
				var units: int = (plan.get("units", []) as Array).size()
				Jobs.furnish(state, map_id, plan)
				var added: Array = (plan["units"] as Array).slice(units) if kind == "kopf" else [(plan["objects"] as Array).back()]
				if added.is_empty() or added[0]["id"] != id:
					return _fail("%s stellt auf %s nichts hin" % [id, map_id])
				if kind == "kopf" and added.size() != 1 + int(note["unit"]["helpers"]):
					return _fail("%s: Helfer fehlen" % id)
				var map: HexMap = HexMap.new(map_id, plan)
				var entry: Vector2i = HexMap.to_cell((plan["entries"] as Dictionary).values()[0])
				for spec: Dictionary in added:
					if not _reachable(map, entry, HexMap.to_cell(spec["at"])):
						return _fail("%s auf %s ist bei %s nicht erreichbar" % [id, map_id, spec["at"]])
	return true


func _reachable(map: HexMap, from: Vector2i, to: Vector2i) -> bool:
	var seen: Dictionary = {from: true}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		if cell == to:
			return true
		for next: Vector2i in _around(cell):
			if next == to:
				return true
			if not seen.has(next) and map.contains(next) and (not map.blocked(next) or map.is_door(map.object_at(next))):
				seen[next] = true
				open.append(next)
	return false


func _around(cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x: int in range(-1, 2):
		for y: int in range(-1, 2):
			var next: Vector2i = cell + Vector2i(x, y)
			if HexGrid.distance(cell, next) == 1:
				out.append(next)
	return out


func test_a_job_from_the_nail_to_the_wage() -> bool:
	var state: GameState = _state()
	var pages: Dictionary = Jobs.board(state)
	var offers: Array = (state.jobs["offers"] as Array).duplicate()
	if offers.size() != 3:
		return _fail("Es sollten drei Zettel hängen: %s" % [offers])
	var id: String = offers[0]
	if not pages.has(id):
		return _fail("Der Zettel hat keine Seite")
	state.apply("job:take:" + id)
	if state.quest_state(id) != "active" or id in state.jobs["offers"]:
		return _fail("Der Zettel wurde nicht abgerissen")
	if Jobs.claim(state, id) != "":
		return _fail("Lohn ohne Arbeit")
	var part: Dictionary = Jobs.read(id)
	state.apply("job:da:%s:%d" % [part["kind"], part["index"]])
	pages = Jobs.board(state)
	if not pages.has(id) or not (pages[id]["do"] as Array).has("job:claim:" + id):
		return _fail("Am Brett gibt es keinen Lohn")
	for effect: String in pages[id]["do"]:
		state.apply(effect)
	if state.quest_state(id) != "done" or int(state.items.get("pfandbon", 0)) <= 0 or int(state.hero["xp"]) <= 0:
		return _fail("Der Lohn fehlt")
	return true if not Jobs.board(state).has(id) else _fail("Der Auftrag lässt sich zweimal abrechnen")


func test_every_game_has_other_notes() -> bool:
	var seen: Dictionary = {}
	for number: int in 12:
		var state: GameState = _state()
		state.weather_seed = number * 7919 + 3
		Jobs.refresh(state)
		seen[str(state.jobs["offers"])] = true
	return true if seen.size() >= 6 else _fail("Nur %d verschiedene Bretter in zwölf Spielen" % seen.size())


func test_a_funeral_never_comes_twice() -> bool:
	var state: GameState = _state()
	var seen: Array = []
	var last: int = 0
	for round_: int in 14:
		state.jobs.erase("offers")
		Jobs.refresh(state)
		var offers: Array = (state.jobs["offers"] as Array).duplicate()
		last = offers.size()
		for id: String in offers:
			var name: String = id.get_slice("_", 1) + id.get_slice("_", 2)
			if not id.contains("_kopf_") and name in seen:
				return _fail("%s kommt zweimal" % name)
			seen.append(name)
			Jobs.take(state, id)
			state.quests[id] = "done"
	return true if last == 1 else _fail("Kopfgelder dürfen nie ausgehen")


func test_jobs_survive_saving() -> bool:
	var state: GameState = _state()
	Jobs.refresh(state)
	var again: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return true if again.jobs["offers"] == state.jobs["offers"] else _fail("Das Brett ist nach dem Laden leer")


func test_stronger_enemies_only_for_strong_heroes() -> bool:
	var rookie: GameState = _state()
	var veteran: GameState = _state(Rules.xp_for_level(14))
	var changed: int = 0
	for number: int in 200:
		for state: GameState in [rookie, veteran]:
			var unit: Unit = Unit.from_type("taube")
			unit.side = Unit.Team.HOSTILE
			var life: int = unit.max_hp
			var worth: int = unit.xp
			Elite.meet(state, unit, "probe%d" % number)
			if unit.max_hp == life:
				continue
			if state == rookie:
				return _fail("Anfänger treffen schon starke Gegner")
			if unit.xp <= worth:
				return _fail("Ein starker Gegner bringt nicht mehr Erfahrung")
			changed += 1
	return true if changed > 20 and changed < 140 else _fail("%d von 200 Gegnern sind stark" % changed)
