class_name Meanwhile
extends RefCounted

## What goes on in Ulm while the hero is somewhere else. Each story in data/meanwhile.json starts
## under its conditions, moves on after some days and ends when somebody does something about it.
## There is never more than one step at a time, so that nothing bad comes without a warning.

const SINCE: String = "seit_"
const TOLD: String = "erzaehlt_"
## Days for which a story counts as news.
const FRESH: int = 4


static func _stories() -> Dictionary:
	return Content.load_file("meanwhile")


## Moves every story on and returns the news as {"id", "headline", "text", "known"}.
static func pass_days(state: GameState) -> Array[Dictionary]:
	var news: Array[Dictionary] = []
	for id: String in _stories():
		var story: Dictionary = _stories()[id]
		if not state.counters.has(SINCE + id):
			if state.check_all(story["from"]):
				state.counters[SINCE + id] = state.day()
			else:
				continue
		if (story["until"] as Array).any(func(condition: Variant) -> bool: return state.check(str(condition))):
			continue
		var stage: Dictionary = _next(state, story)
		if stage.is_empty() or state.day() < int(state.counters[SINCE + id]) + int(stage["after"]) or not state.check_all(stage.get("if", [])):
			continue
		state.flags[stage["flag"]] = true
		state.counters[SINCE + id] = state.day()
		state.counters[TOLD + stage["flag"]] = state.day()
		for effect: Variant in stage.get("do", []):
			state.apply(str(effect))
		news.append({"id": id, "headline": stage["headline"], "text": stage["text"], "known": state.quests.has(id)})
	return news


static func _next(state: GameState, story: Dictionary) -> Dictionary:
	for stage: Dictionary in story["stages"]:
		if not state.flags.has(stage["flag"]):
			return stage
	return {}


## The last thing that happened in a quest without the hero, or an empty text.
static func latest_of(state: GameState, quest: String) -> String:
	var text: String = ""
	for stage: Dictionary in _stories().get(quest, {}).get("stages", []):
		if state.flags.has(stage["flag"]):
			text = stage["text"]
	return text


## Everything that has happened lately, the newest first.
static func fresh(state: GameState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in _stories():
		for stage: Dictionary in _stories()[id]["stages"]:
			var day: int = int(state.counters.get(TOLD + stage["flag"], -99))
			if day + FRESH > state.day():
				out.append(stage.merged({"day": day}))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["day"] > b["day"])
	return out


static func rumors(state: GameState) -> Array:
	var out: Array = []
	for stage: Dictionary in fresh(state):
		out.append_array(stage.get("rumor", []))
	return out
