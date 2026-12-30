class_name Gazette
extends RefCounted

## The newspaper of Ulm. Every day has one edition made from what has happened without the hero,
## what the hero has done and who is dead, was dead or will be shortly. The words are in data/gazette.json.

const DIALOG: String = "kurier"
const BOUGHT: String = "kurier_tag"
const PRICE: int = 1
const XP: int = 5


static func _words() -> Dictionary:
	return Content.load_file("gazette")


## The conversation with the box, put together for today.
static func edition(state: GameState) -> Dictionary:
	var words: Dictionary = _words()
	var today: int = state.day()
	var options: Array = [{"text": words["go"]}]
	if int(state.counters.get(BOUGHT, 0)) == today:
		options.push_front({"text": words["again"], "to": "titel"})
	else:
		options.push_front({"text": words["buy"], "price": PRICE, "do": ["add:%s:%d" % [BOUGHT, today - int(state.counters.get(BOUGHT, 0))], "xp:%d" % XP], "to": "titel"})
	return {
		"start": {"text": words["box"], "options": options},
		"titel": {"text": _front_page(state), "options": [{"text": words["city"], "to": "stadt"}, {"text": words["dead"], "to": "tot"}, {"text": words["fold"]}]},
		"stadt": {"text": _city_page(state), "options": [{"text": words["dead"], "to": "tot"}, {"text": words["fold"]}]},
		"tot": {"text": _death_page(state), "options": [{"text": words["city"], "to": "stadt"}, {"text": words["fold"]}]},
	}


## Takes an entry of a list that is another one every day.
static func _of_the_day(state: GameState, list: Array, shift: int = 0) -> Variant:
	return list[posmod(state.weather_seed + state.day() * 5 + shift, list.size())]


static func _front_page(state: GameState) -> String:
	var words: Dictionary = _words()
	var stories: Array = Meanwhile.fresh(state)
	if stories.is_empty():
		stories = [_of_the_day(state, words["calm"])]
	var lead: Dictionary = stories[0]
	var out: PackedStringArray = [str(words["title"]) % state.day(), "%s\n%s" % [str(lead["headline"]).to_upper(), lead["text"]]]
	for index: int in range(1, mini(3, stories.size())):
		out.append(str(words["yesterday"]) % [stories[index]["headline"], stories[index]["text"]])
	return "\n\n".join(out)


## The first deed that applies is the biggest one, and two more are picked for the day.
static func _city_page(state: GameState) -> String:
	var words: Dictionary = _words()
	var deeds: Array = (words["deeds"] as Array).filter(func(deed: Dictionary) -> bool: return state.check_all(deed["if"]))
	var out: PackedStringArray = [str(deeds[0]["text"] if not deeds.is_empty() else words["no_deeds"])]
	if deeds.size() > 1:
		out.append(_of_the_day(state, deeds.slice(1))["text"])
	var gossip: Array = words["gossip"]
	for index: int in 3:
		out.append("• " + str(_of_the_day(state, gossip, index)))
	return "\n\n".join(out)


static func _death_page(state: GameState) -> String:
	var words: Dictionary = _words()
	var out: PackedStringArray = PackedStringArray()
	for index: int in 3:
		out.append("† " + str(_of_the_day(state, words["obituaries"], index)))
	out.append(str(_of_the_day(state, words["draft"])).format({"name": state.hero["name"], "level": state.level()}))
	return "\n\n".join(out)
