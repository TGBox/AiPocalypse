class_name Fate
extends RefCounted

## What it means for the rest of the story when somebody dies. Almost everybody can die, and the
## quests, the steps and the conversations take that into account. The words are with the quests,
## the conversations and the people themselves.


## People without whom the main quest cannot go on are protected until their part is over.
static func is_needed(state: GameState, type: String) -> bool:
	var needed: Array = Content.unit(type).get("needed", [])
	return not needed.is_empty() and state.check_all(needed)


static func is_protected(state: GameState, type: String) -> bool:
	return Content.unit(type).get("spared", false) or is_needed(state, type)


## The text of a page, or the first of its other versions that fits what has happened.
static func line(state: GameState, page: Dictionary) -> String:
	return str(version(state, page, "alt")["text"])


## A copy of an entry with everything the first fitting version of it changes.
static func version(state: GameState, entry: Dictionary, key: String = "variants") -> Dictionary:
	for other: Dictionary in entry.get(key, []):
		if state.check_all(other["if"]):
			return entry.merged(other, true)
	return entry


## Ends every open quest that has lost its point. Returns what there is to say about it.
static func settle(state: GameState) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for id: String in state.active_quests():
		var outcomes: Array = Content.quest(id).get("outcomes", [])
		for index: int in outcomes.size():
			var outcome: Dictionary = outcomes[index]
			if not state.check_all(outcome["if"]):
				continue
			state.counters[_key(id)] = index + 1
			out.append("%s %s" % [state.set_quest(id, outcome["state"]), outcome["text"]])
			for effect: String in outcome.get("do", []):
				var said: String = state.apply(effect)
				if said != "":
					out.append(said)
			break
	return out


## How a quest ended without being solved in the usual way, or an empty text.
static func epilogue(state: GameState, quest: String) -> String:
	var index: int = int(state.counters.get(_key(quest), 0))
	var outcomes: Array = Content.quest(quest).get("outcomes", [])
	return str(outcomes[index - 1]["text"]) if index > 0 and index <= outcomes.size() else ""


static func _key(quest: String) -> String:
	return "schicksal_" + quest
