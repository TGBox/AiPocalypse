extends RefCounted

## What comes up before a conversation has to lead back into it.


func _state() -> GameState:
	return GameState.create(Content.load_file("heroes")["heroes"][0])


func _all() -> Array:
	return Content.load_file("interludes")["interludes"]


func test_every_link_leads_somewhere_and_nobody_gets_trapped() -> bool:
	var well: bool = true
	for entry: Dictionary in _all():
		var nodes: Dictionary = entry["nodes"]
		if Content.dialog(entry["dialog"]).is_empty() or not nodes.has("start"):
			print("  ", entry["id"], ": no conversation or no start")
			well = false
		for id: String in nodes:
			var free: int = 0
			for option: Dictionary in nodes[id]["options"]:
				free += int(not option.has("skill") and not option.has("price"))
				for link: Dictionary in [option] + (option.get("twists", []) as Array):
					if link.has("to") and link["to"] != Interlude.BACK and not nodes.has(link["to"]):
						print("  ", entry["id"], "#", id, ": link ", link["to"])
						well = false
				if option.has("skill") and not Rules.SKILLS.has(option["skill"]):
					print("  ", entry["id"], "#", id, ": skill ", option["skill"])
					well = false
			if free == 0:
				print("  ", entry["id"], "#", id, ": no way out")
				well = false
	return well


func test_an_interlude_leads_back_and_happens_once() -> bool:
	var state: GameState = _state()
	state.lore.append("p_egon")
	state.flags["wette_selbst"] = true
	state.flags["knoten_da"] = true
	var entry: Dictionary = Interlude.next(state, "egon")
	var dialog: Dictionary = Interlude.merged(state, Content.dialog("egon"), entry)
	var back: String = dialog[Interlude.page(entry, "start")]["options"][0]["to"]
	if entry["id"] != "egon_zahlt" or back != state.start_node(Content.dialog("egon")) or not dialog.has(back):
		return false
	Interlude.remember(state, entry)
	state.minutes += 10000
	return Interlude.next(state, "egon").is_empty() and not Content.dialog("egon").has(Interlude.page(entry, "start"))


## Two surprises right after each other are none.
func test_there_is_a_pause_between_two() -> bool:
	var state: GameState = _state()
	state.flags["wette_selbst"] = true
	state.flags["knoten_da"] = true
	state.counters[Interlude.LAST] = state.minutes
	var early: Dictionary = Interlude.next(state, "egon")
	state.minutes += Interlude.PAUSE_MINUTES
	return early.is_empty() and not Interlude.next(state, "egon").is_empty()


## Nobody gets all of them, and nobody gets none.
func test_games_differ_in_what_comes_up() -> bool:
	var seen: Dictionary = {}
	for fate: int in 40:
		var state: GameState = _state()
		state.weather_seed = fate
		var own: Array = _all().filter(func(entry: Dictionary) -> bool:
			return (entry["if"] as Array).all(func(condition: String) -> bool: return not condition.begins_with("chance:") or state.check(condition)))
		if own.size() < 7:
			return false
		seen[own.map(func(entry: Dictionary) -> String: return entry["id"])] = true
	return seen.size() > 30
