class_name Jobs
extends RefCounted

## Work from the notice board on the Minster square: funerals, bounties and missing pieces of people.
## Everything about a job is in its id, "auftrag_<kind>_<note>_<place>_<number>", so a saved game only
## has to remember ids. The words are in data/notices.json. For the quest log a job is a quest like any other.

const PREFIX: String = "auftrag_"
const BOARD_MAP: String = "platz"
const BOARD: String = "schwarzes_brett"
const DIALOG: String = "brett"
const KINDS: Array[String] = ["grab", "kopf", "teil"]
## Notes that fit into a pocket.
const MOST_AT_ONCE: int = 3
const DAYS_EACH: int = 2


static func words() -> Dictionary:
	return Content.load_file("notices")


static func is_job(id: String) -> bool:
	return id.begins_with(PREFIX)


## The parts of an id as {"kind", "index", "note", "place", "number"}.
static func read(id: String) -> Dictionary:
	var part: PackedStringArray = id.split("_")
	var index: int = int(part[2])
	var note: Dictionary = words()[part[1]][index]
	return {"kind": part[1], "index": index, "note": note, "place": note["places"][int(part[3])], "number": int(part[4])}


## The job as an entry for the quest log.
static func quest(id: String) -> Dictionary:
	var job: Dictionary = read(id)
	var note: Dictionary = job["note"]
	var target: Dictionary = {"map": job["place"][0]}
	target["unit" if job["kind"] == "kopf" else "object"] = id
	return {
		"title": str(words()["titles"][job["kind"]]) % note["title"],
		"notes": [{"text": note["note"]}],
		"steps": [
			{"text": note["step"], "done": id + "_da", "at": target},
			{"text": words()["board"]["done"], "done": id + "_lohn", "at": {"map": BOARD_MAP, "object": BOARD}},
		],
		"outcomes": [],
	}


static func active(state: GameState) -> Array[String]:
	var out: Array[String] = []
	out.assign(state.active_quests().filter(is_job))
	return out


static func is_done(state: GameState, id: String) -> bool:
	return state.flags.has(id + "_da")


# --- The board ----------------------------------------------------------------

## New notes go up every other day and whenever the board is empty.
static func refresh(state: GameState) -> void:
	var offers: Array = state.jobs.get("offers", [])
	if not offers.is_empty() and state.day() < int(state.jobs["day"]) + DAYS_EACH:
		return
	state.jobs["day"] = state.day()
	offers = []
	for kind: String in KINDS:
		var id: String = _next(state, kind)
		if id != "":
			offers.append(id)
	state.jobs["offers"] = offers


## Funerals and pieces come up once in a game, in an order of their own. There is always somebody left to kill.
static func _next(state: GameState, kind: String) -> String:
	var number: int = int(state.jobs.get("number", 0)) + 1
	var notes: Array = words()[kind]
	var used: Array = state.jobs.get("used", [])
	var free: Array = range(notes.size()).filter(func(index: int) -> bool: return not "%s_%d" % [kind, index] in used)
	if free.is_empty():
		if kind != "kopf":
			return ""
		free = range(notes.size()).filter(func(index: int) -> bool: return not active(state).any(func(id: String) -> bool: return id.begins_with("%skopf_%d_" % [PREFIX, index])))
	state.jobs["number"] = number
	var index: int = free[Chance.roll(state, "brett/%d" % number) % free.size()]
	var place: int = Chance.roll(state, "ort/%d" % number) % (notes[index]["places"] as Array).size()
	return "%s%s_%d_%d_%d" % [PREFIX, kind, index, place, number]


static func take(state: GameState, id: String) -> String:
	var job: Dictionary = read(id)
	(state.jobs["offers"] as Array).erase(id)
	state.jobs["used"] = (state.jobs.get("used", []) as Array) + ["%s_%d" % [job["kind"], job["index"]]]
	var place: String = str(Content.map(job["place"][0]).get("place", job["place"][0]))
	if not place in state.known_places and not Content.place(place).is_empty():
		state.known_places.append(place)
	return state.set_quest(id, "active")


## What the hero gets for a job, as {"xp", "bons", "item"}. Whoever has seen more is paid better.
static func pay(state: GameState, id: String) -> Dictionary:
	var job: Dictionary = read(id)
	var share: float = float(job["note"]["reward"])
	var extras: Array = words()["extras"]
	var lucky: int = Chance.roll(state, "umschlag/" + id)
	return {
		"xp": roundi((90 + 35 * state.level()) * share),
		"bons": roundi((35 + 9 * state.level()) * share),
		"item": extras[lucky % extras.size()] if lucky < 45 else "",
	}


static func claim(state: GameState, id: String) -> String:
	if not is_done(state, id) or state.flags.has(id + "_lohn"):
		return ""
	state.flags[id + "_lohn"] = true
	state.counters["auftraege"] = int(state.counters.get("auftraege", 0)) + 1
	return state.set_quest(id, "done")


## Marks the open job with this note as done. The conversations do not know the number of the job.
static func finish(state: GameState, kind: String, index: String) -> void:
	for id: String in active(state):
		if id.begins_with("%s%s_%s_" % [PREFIX, kind, index]):
			state.flags[id + "_da"] = true


## The board as a conversation, with everything that hangs there today.
static func board(state: GameState) -> Dictionary:
	refresh(state)
	var text: Dictionary = words()["board"]
	var offers: Array = state.jobs["offers"]
	var options: Array = []
	var pages: Dictionary = {}
	for id: String in active(state):
		if not is_done(state, id):
			continue
		var note: Dictionary = read(id)["note"]
		var wage: Dictionary = pay(state, id)
		var effects: Array = ["job:claim:" + id, "xp:%d" % wage["xp"], "item:pfandbon:%d" % wage["bons"]]
		var words_there: String = note["claim"]
		if wage["item"] != "":
			effects.append("item:" + str(wage["item"]))
			words_there += "\n\n" + str(text["extra"]) % Content.item(wage["item"])["name"]
		options.append({"text": str(text["hand"]) % note["title"], "to": id})
		pages[id] = {"text": words_there, "do": effects, "options": [{"text": text["good"]}]}
	var full: bool = active(state).size() >= MOST_AT_ONCE
	for id: String in offers:
		var job: Dictionary = read(id)
		options.append({"text": str(text["read"]) % str(words()["titles"][job["kind"]]) % job["note"]["title"], "to": id})
		var place: String = str(Content.map(job["place"][0])["name"])
		var answers: Array = [{"text": text["back"], "to": "start"}]
		if not full:
			answers.push_front({"text": text["take"], "do": ["job:take:" + id]})
		pages[id] = {"text": "%s\n\n%s (%s)%s" % [job["note"]["note"], job["note"]["step"], place, "\n\n" + str(text["busy"]) if full else ""], "options": answers}
	options.append({"text": text["go"]})
	pages["start"] = {"text": text["text"] if not offers.is_empty() else text["empty"], "options": options}
	return pages


# --- Places -------------------------------------------------------------------

## Adds what the open jobs need to a copy of a map. "taken" are cells nobody can use.
static func furnish(state: GameState, map_id: String, plan: Dictionary) -> void:
	for id: String in active(state):
		var job: Dictionary = read(id)
		if job["place"][0] != map_id:
			continue
		if job["kind"] == "kopf":
			_add_enemies(plan, map_id, id, job)
		elif not is_done(state, id):
			var object: Dictionary = (job["note"]["object"] as Dictionary).duplicate(true)
			object["id"] = id
			object["at"] = _free_cells(plan, map_id, HexMap.to_cell(job["place"][1]), 1)[0]
			object["if"] = ["!%s_da" % id]
			(plan["objects"] as Array).append(object)


static func _add_enemies(plan: Dictionary, map_id: String, id: String, job: Dictionary) -> void:
	var wanted: Dictionary = job["note"]["unit"]
	var cells: Array = _free_cells(plan, map_id, HexMap.to_cell(job["place"][1]), 1 + int(wanted["helpers"]))
	for index: int in cells.size():
		var spec: Dictionary = {"id": id if index == 0 else "%s_h%d" % [id, index], "type": wanted["type"], "at": cells[index], "side": "hostile", "group": id, "facing": index}
		if index == 0:
			spec["elite"] = wanted["elite"]
			spec["title"] = wanted["name"]
			spec["wanted"] = true
		(plan["units"] as Array).append(spec)


## The nearest cells around a point where something fits, as [x, y].
static func _free_cells(plan: Dictionary, map_id: String, middle: Vector2i, count: int) -> Array:
	var map: HexMap = HexMap.new(map_id, plan)
	var taken: Array[Vector2i] = []
	for spec: Dictionary in plan.get("units", []):
		taken.append(HexMap.to_cell(spec["at"]))
	for at: Array in (plan["entries"] as Dictionary).values():
		taken.append(HexMap.to_cell(at))
	var out: Array = []
	while out.size() < count:
		var cell: Vector2i = map.free_cell_near(middle, taken)
		taken.append(cell)
		out.append([cell.x, cell.y])
	return out
