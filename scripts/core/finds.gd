class_name Finds
extends RefCounted

## What is in cupboards, chests and pockets besides the things that always lie there.
## The first ones are never a waste of time, later ones may be. Every now and then something
## turns up that nobody expected, see data/finds.json. One game always gives the same answer,
## so loading it again changes nothing.

const OPENED: String = "geoeffnet"
const DULL: String = "ohne_ueberraschung"
## So many of the first containers are worth at least that much.
const GOOD_START: int = 6
const LEAST_VALUE: int = 24
const LEAST_VALUE_OF_A_BODY: int = 14
const SURPRISE_CHANCE: int = 20
const LUCK_CHANCE: int = 3
const DULL_CHANCE: int = 9
## The first surprise comes with this container at the latest.
const FIRST_SURPRISE: int = 3
const EXTRA_CHANCE: int = 40
const ROUNDS: Dictionary = {"muni_klammern": 10, "muni_naegel": 12, "muni_schrot": 4, "akku": 4}
## Small things somebody may have left behind.
const EXTRAS: Array[Array] = [
	["pfandbon", 6], ["pfandbon", 11], ["vesper", 1], ["wundspray", 1], ["dietrich", 2], ["kaffee", 1], ["pflaster", 1],
	["muni_klammern", 8], ["muni_naegel", 10], ["muni_schrot", 3], ["akku", 2], ["schrott", 2], ["most", 1], ["maultasche", 1],
]


## The contents under "loot" and the surprise under "find", which is empty most of the time.
static func fill(state: GameState, map_id: String, object: Dictionary, owned: bool) -> Dictionary:
	var place: String = "%s/%s" % [map_id, object["id"]]
	var loot: Dictionary = (object["loot"] as Dictionary).duplicate()
	var number: int = int(state.counters.get(OPENED, 0)) + 1
	state.counters[OPENED] = number
	var find: Dictionary = _find(state, place, object, number)
	if find.is_empty():
		state.counters[DULL] = int(state.counters.get(DULL, 0)) + 1
		if Chance.hits(state, place + "/mehr", EXTRA_CHANCE):
			var extra: Array = EXTRAS[Chance.roll(state, place + "/was") % EXTRAS.size()]
			_add(loot, extra[0], extra[1])
	else:
		state.flags["fund_" + str(find["id"])] = true
		state.counters[DULL] = 0
		for item: String in find.get("loot", {}):
			_add(loot, item, int(find["loot"][item]))
	if number <= GOOD_START and not owned:
		_top_up(state, place, object, loot)
	return {"loot": loot, "find": find}


## The surprise as a page of a conversation. Every answer ends with a look inside.
static func page(find: Dictionary, object_id: String) -> Dictionary:
	var node: Dictionary = {"text": find["text"], "do": find.get("do", []), "options": []}
	for raw: Dictionary in find.get("options", [{"text": Language.t("Und was ist sonst noch drin?")}]):
		var option: Dictionary = raw.duplicate(true)
		option["do"] = (option.get("do", []) as Array) + ["search:" + object_id]
		for twist: Dictionary in option.get("twists", []):
			twist["do"] = (twist.get("do", []) as Array) + ["search:" + object_id]
		node["options"].append(option)
	return node


static func value(loot: Dictionary) -> int:
	var sum: int = 0
	for item: String in loot:
		sum += int(Content.item(item).get("value", 0)) * int(loot[item])
	return sum


static func _find(state: GameState, place: String, object: Dictionary, number: int) -> Dictionary:
	var fitting: Array[Dictionary] = []
	for find: Dictionary in Content.load_file("finds")["finds"]:
		if find.get("object", "") == object["id"]:
			return find
		if object["prop"] in find.get("for", []) and not state.flags.has("fund_" + str(find["id"])) and state.check_all(find.get("if", [])):
			fitting.append(find)
	if fitting.is_empty() or not _is_surprise(state, place, number):
		return {}
	return fitting[Chance.roll(state, place + "/fund") % fitting.size()]


static func _is_surprise(state: GameState, place: String, number: int) -> bool:
	var dull: int = int(state.counters.get(DULL, 0))
	if number == FIRST_SURPRISE and dull == number - 1:
		return true
	return Chance.hits(state, place, SURPRISE_CHANCE + LUCK_CHANCE * (state.attribute("luck") - 5) + DULL_CHANCE * dull)


## Something to survive with, and enough of it to be glad about.
static func _top_up(state: GameState, place: String, object: Dictionary, loot: Dictionary) -> void:
	var ammo: String = str(Content.item(str(state.hero.get("weapon", ""))).get("ammo", ""))
	var useful: Array[String] = ["wundspray", "vesper", "dietrich"]
	if ROUNDS.has(ammo):
		useful.append_array([ammo, ammo])
	if not useful.any(func(item: String) -> bool: return loot.has(item)):
		var item: String = useful[Chance.roll(state, place + "/start") % useful.size()]
		_add(loot, item, int(ROUNDS.get(item, 2)))
	var missing: int = (LEAST_VALUE_OF_A_BODY if object["prop"] == "corpse" else LEAST_VALUE) - value(loot)
	if missing > 0:
		_add(loot, "pfandbon", missing)


static func _add(loot: Dictionary, item: String, amount: int) -> void:
	loot[item] = int(loot.get(item, 0)) + amount
