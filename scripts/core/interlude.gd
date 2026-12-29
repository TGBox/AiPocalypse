class_name Interlude
extends RefCounted

## Something that comes up before a conversation starts as usual: a cousin with a knife, a pot that
## stirs itself. Which of them a game gets is up to Chance, and every one happens only once.
## The scenes are in data/interludes.json. A link to "@" goes on with the normal conversation.
## Those with "always" are news that everybody brings up, no matter how long the last one is ago.

const BACK: String = "@"
## Two of them in a row would no longer be a surprise.
const PAUSE_MINUTES: int = 60
const LAST: String = "zwischenfall_zeit"


## The interlude for this conversation, or an empty dictionary. Call it before the talk is learned.
static func next(state: GameState, dialog_id: String) -> Dictionary:
	var too_early: bool = state.counters.has(LAST) and state.minutes - int(state.counters[LAST]) < PAUSE_MINUTES
	for entry: Dictionary in Content.load_file("interludes")["interludes"]:
		if too_early and not entry.get("always", false):
			continue
		if entry["dialog"] == dialog_id and not state.flags.has(_flag(entry)) and state.check_all(entry["if"]):
			return entry
	return {}


static func remember(state: GameState, entry: Dictionary) -> void:
	state.flags[_flag(entry)] = true
	if not entry.get("always", false):
		state.counters[LAST] = state.minutes


## A copy of the conversation that also holds the pages of the interlude.
static func merged(state: GameState, dialog: Dictionary, entry: Dictionary) -> Dictionary:
	var out: Dictionary = dialog.duplicate()
	var normal: String = state.start_node(dialog)
	for id: String in entry["nodes"]:
		var node: Dictionary = (entry["nodes"][id] as Dictionary).duplicate(true)
		for option: Dictionary in node["options"]:
			_relink(option, entry, normal)
			for twist: Dictionary in option.get("twists", []):
				_relink(twist, entry, normal)
		out[page(entry, id)] = node
	return out


## The id of a page of the interlude within the merged conversation.
static func page(entry: Dictionary, id: String) -> String:
	return "%s/%s" % [entry["id"], id]


static func _relink(option: Dictionary, entry: Dictionary, normal: String) -> void:
	if option.has("to"):
		option["to"] = normal if option["to"] == BACK else page(entry, option["to"])


static func _flag(entry: Dictionary) -> String:
	return "zwischenfall_" + str(entry["id"])
