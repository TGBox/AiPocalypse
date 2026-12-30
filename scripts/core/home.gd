class_name Home
extends RefCounted

## The fortress as a place to live: rooms that are built up step by step, people from the missions
## who move in, and a pot that has to be filled every day. All of it starts when the hero accepts
## the quest and is described in data/home.json. The numbers are counters of the game state.

const STARTED: String = "zuhause"
const FOOD: String = "vorrat"
const DAYS: String = "burg_tage"
const LAST_DAY: String = "burg_letzter_tag"
const WINTER: String = "winter_da"
const WINTER_OVER: String = "winter_vorbei"
## More does not fit into the larder.
const LARDER: int = 60
## Goods the people of the house make are put here, in the fortress.
const CHEST: String = "burgkiste"
const MAP: String = "burg"


static func data() -> Dictionary:
	return Content.load_file("home")


static func started(state: GameState) -> bool:
	return state.flags.has(STARTED)


## How far a room has been built, from 0 for a heap of rubble to 2.
static func stage(state: GameState, room: String) -> int:
	return clampi(int(state.counters.get("raum_" + room, 0)), 0, 2)


static func food(state: GameState) -> int:
	return int(state.counters.get(FOOD, 0))


## Everybody who has moved in and is still alive.
static func people(state: GameState) -> Array[String]:
	var out: Array[String] = []
	for id: String in data()["people"]:
		if state.flags.has("einzug_" + id) and not state.flags.has(id + "_tot"):
			out.append(id)
	return out


static func beds(state: GameState) -> int:
	return int(data()["beds"][stage(state, "kammer")])


static func free_beds(state: GameState) -> int:
	return beds(state) - people(state).size() if started(state) else 0


## Pots gained or lost from one day to the next.
static func per_day(state: GameState) -> int:
	var sum: int = int(data()["kitchen"]) + int(data()["garden"][stage(state, "garten")])
	if state.flags.has(WINTER) and not state.flags.has(WINTER_OVER):
		sum -= int(data()["winter"])
	for entry: Dictionary in data()["habits"]:
		if state.check_all(entry["if"]):
			sum += int(entry["pots"])
	for id: String in people(state):
		sum += int(data()["people"][id].get("pots", 0))
	return sum


## Added to the damage of every weapon once the workshop has a grindstone.
static func edge(state: GameState) -> int:
	return 3 if state.flags.has("waffe_geschliffen") else 0


## Gained from a second heart, for those who had one put in.
static func extra_life(state: GameState) -> int:
	return 15 if state.flags.has("op_herz") else 0


## Lets the days go by that have passed since the last call. Returns the news as {"text", "bad"}.
static func pass_days(state: GameState) -> Array[Dictionary]:
	var news: Array[Dictionary] = []
	if not started(state):
		return news
	var last: int = int(state.counters.get(LAST_DAY, state.day()))
	var dead: int = 0
	for day: int in range(last + 1, state.day() + 1):
		state.counters[DAYS] = int(state.counters.get(DAYS, 0)) + 1
		var pots: int = food(state) + per_day(state)
		if pots < 0 and state.residents > GameState.MIN_RESIDENTS:
			state.residents -= 1
			dead += 1
		state.counters[FOOD] = clampi(pots, 0, LARDER)
		_collect(state)
	state.counters[LAST_DAY] = state.day()
	news.append_array(_events(state))
	if last < state.day() and pending(state) and int(state.counters[DAYS]) % int(data()["council_every"]) == 1:
		news.append({"text": Language.t("Auf der Wilhelmsburg läutet die Ratsglocke. Jemand soll etwas entscheiden, und alle anderen haben schon nein gesagt."), "bad": false})
	if dead > 0:
		news.append({"text": Language.t("Auf der Burg ist der Topf leer. Verhungert: %d. Die Portionen sind dadurch auch nicht größer geworden.") % dead, "bad": true})
	elif last < state.day() and food(state) + per_day(state) * 2 < 0:
		news.append({"text": Language.t("Auf der Burg reicht das Essen noch für %d Tage. Hedwig schaut die Leute schon anders an.") % floori(food(state) / float(-per_day(state))), "bad": true})
	return news


## Whether the council is waiting for an answer.
static func pending(state: GameState) -> bool:
	var councils: Array = data()["councils"]
	for index: int in councils.size():
		if not state.flags.has(councils[index]) and int(state.counters.get(DAYS, 0)) > index * int(data()["council_every"]):
			return true
	return false


## Things that happen once as soon as their conditions are met.
static func _events(state: GameState) -> Array[Dictionary]:
	var news: Array[Dictionary] = []
	for event: Dictionary in data()["events"]:
		if state.flags.has(event["flag"]) or not state.check_all(event["if"]):
			continue
		state.flags[event["flag"]] = true
		for effect: String in event["do"]:
			state.apply(effect)
		if event["text"] != "":
			news.append({"text": event["text"], "bad": true})
	return news


## What the people of the house have made since yesterday goes into the chest.
static func _collect(state: GameState) -> void:
	var stores: Dictionary = state.map_state(MAP)["loot"]
	var chest: Dictionary = stores.get(CHEST, {})
	for id: String in people(state):
		var gives: Dictionary = data()["people"][id].get("gives", {})
		if not gives.is_empty() and int(state.counters[DAYS]) % int(data()["people"][id]["every"]) == 0:
			for item: String in gives:
				chest[item] = int(chest.get(item, 0)) + int(gives[item])
	stores[CHEST] = chest
