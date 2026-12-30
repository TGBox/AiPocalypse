class_name RobotPlanner
extends RefCounted

## Works out how to make a condition of the game come true, from the same data the game reads.
## Every answer, object, fight and way that brings something about is known under a short name:
## "flag", "item:id", "quest:id:state", "num:counter", "place:id", "map:id", "open:map:object", "dead:map:unit".
## A plan is the first thing that can be done right now, as {"cost", "map", "unit" or "object", "how", "goal"}.

const HOPELESS: float = 1000.0
const DEEPEST: int = 14
## What it is worth to avoid: training for a skill, waiting, and a conversation that has to go differently.
const SKILL_COST: float = 25.0
const WAIT_COST: float = 3.0
const DETOUR_COST: float = 4.0

## Conditions looked at before the planner stops being thorough.
const MOST_STEPS: int = 4000

## Things that led nowhere although they looked right.
var banned: Dictionary = {}

var _forbidden: Dictionary = {}
var _thorough: bool = true
var _steps: int = 0
var _makers: Dictionary = {}
var _homes: Dictionary = {}
var _state: GameState = null
var _here: String = ""
var _memo: Dictionary = {}
var _routes: Dictionary = {}
var _legs: Dictionary = {}


func _init() -> void:
	for id: String in _files("maps"):
		_study_map(id, Content.map(id))
	for id: String in _files("dialogs"):
		_study_dialog(id, Content.dialog(id))
	for quest: String in Content.load_file("quests"):
		for outcome: Dictionary in Content.quest(quest).get("outcomes", []):
			var maker: Dictionary = {"kind": "follows", "if": outcome.get("if", []), "id": "outcome:%s:%s" % [quest, outcome["state"]]}
			_add("quest:%s:%s" % [quest, outcome["state"]], maker)
			for effect: Variant in outcome.get("do", []):
				_add(made_by(str(effect)), maker)
	for plan: String in QuestGuide.PLANS:
		for place: String in Content.load_file(plan)["places"]:
			var data: Dictionary = Content.place(place)
			if data.has("map"):
				_add("map:" + str(data["map"]), {"kind": "follows", "if": ["plan:" + plan, "place:" + place], "id": "place:" + place})


static func _files(folder: String) -> Array:
	return Array(DirAccess.get_files_at("res://data/" + folder)).filter(func(name: String) -> bool: return name.ends_with(".json")).map(func(name: String) -> String: return name.get_basename())


## The short name of what an effect brings about, or an empty text.
static func made_by(effect: String) -> String:
	var part: PackedStringArray = effect.split(":")
	match part[0]:
		"flag":
			return part[1]
		"item":
			return "" if part.size() > 2 and int(part[2]) <= 0 else "item:" + part[1]
		"quest":
			return effect
		"add":
			return "num:" + part[1]
		"place":
			return effect
		"lore":
			return "known:" + part[1]
		"join":
			return "with:" + part[1]
		"ending":
			return "ende_" + part[1]
		"goto":
			return "" if part[1] in QuestGuide.PLANS else "map:" + part[1]
	return ""


## The short name a condition asks for.
static func wanted_by(condition: String) -> String:
	var part: PackedStringArray = condition.split(":")
	return "%s:%s" % [part[0], part[1]] if part[0] in ["item", "num"] else condition


# --- Learning the data --------------------------------------------------------

func _add(token: String, maker: Dictionary) -> void:
	if token == "":
		return
	if not _makers.has(token):
		_makers[token] = []
	(_makers[token] as Array).append(maker)
	if token.begins_with("ende_"):
		_add("finale", maker)


func _study_map(id: String, def: Dictionary) -> void:
	for spec: Dictionary in def.get("units", []):
		var type: String = spec["type"]
		var needs: Array = spec.get("if", [])
		var at: Dictionary = {"map": id, "unit": type, "if": needs}
		var data: Dictionary = Content.unit(type)
		if data.get("dialog", "") != "":
			_live(data["dialog"], at)
		var death: Dictionary = {"kind": "fight", "at": at, "if": needs, "id": "fight:%s:%s" % [id, spec["id"]], "crime": data.get("dialog", "") != ""}
		_add("dead:%s:%s" % [id, spec["id"]], death)
		_add(type + "_tot", death)
		for item: String in data.get("loot", {}):
			_add("item:" + item, death)
		for goal: Dictionary in def.get("goals", []):
			if goal["group"] == spec.get("group", ""):
				for effect: Variant in goal["do"]:
					_add(made_by(str(effect)), death.merged({"if": needs + goal.get("if", [])}, true))
	for object: Dictionary in def.get("objects", []):
		var at: Dictionary = {"map": id, "object": object["id"], "if": object.get("if", [])}
		var use: Dictionary = {"kind": "use", "at": at, "if": at["if"], "id": "use:%s:%s" % [id, object["id"]]}
		if object.has("lock"):
			_add("open:%s:%s" % [id, object["id"]], use)
		if object.has("dialog"):
			_live(object["dialog"], at)
		if object.has("lore"):
			_add("known:" + str(object["lore"]), use)
		for item: String in object.get("loot", {}):
			_add("item:" + item, use)
		for effect: Variant in object.get("once", []):
			_add(made_by(str(effect)), use)
		var way: Dictionary = object.get("exit", object.get("way", {}))
		if not way.is_empty():
			var pass_through: Dictionary = use.merged({"if": at["if"] + way.get("if", [])}, true)
			_add(str(way.get("flag", "")), pass_through)
			if way.has("map"):
				_add("map:" + str(way["map"]), pass_through)
			elif way.has("to"):
				_add("plan:" + str(way["to"]), pass_through)
			if way.has("place"):
				_add("place:" + str(way["place"]), pass_through)
	for greeting: Dictionary in def.get("arrivals", []):
		for effect: Variant in greeting["do"]:
			_add(made_by(str(effect)), {"kind": "arrive", "at": {"map": id, "if": []}, "if": greeting.get("if", []), "id": "arrive:%s:%s" % [id, greeting["id"]]})
	for zone: Dictionary in def.get("exits", []):
		var cross: Dictionary = {"kind": "cross", "at": {"map": id, "if": []}, "if": zone.get("if", []), "id": "cross:%s:%s" % [id, zone.get("map", zone.get("to", ""))]}
		if zone.has("map"):
			_add("map:" + str(zone["map"]), cross)
		if zone.has("place"):
			_add("place:" + str(zone["place"]), cross)


func _live(dialog: String, at: Dictionary) -> void:
	if not _homes.has(dialog):
		_homes[dialog] = []
	(_homes[dialog] as Array).append(at)


func _study_dialog(id: String, dialog: Dictionary) -> void:
	for node: String in dialog:
		if node == "_start":
			continue
		for effect: Variant in dialog[node].get("do", []):
			_add(made_by(str(effect)), {"kind": "talk", "dialog": id, "node": node, "option": -1, "id": "talk:%s:%s" % [id, node]})
		var options: Array = dialog[node].get("options", [])
		for index: int in options.size():
			for effect: Variant in options[index].get("do", []):
				_add(made_by(str(effect)), {"kind": "talk", "dialog": id, "node": node, "option": index, "id": "talk:%s:%s:%d" % [id, node, index]})


## Never does what brings something about.
func avoid(token: String) -> void:
	for maker: Dictionary in _makers.get(token, []):
		banned[maker["id"]] = true


## Every other ending is out of the question, for good.
func only_ending(token: String) -> void:
	for other: String in _makers.keys().filter(func(name: String) -> bool: return name.begins_with("ende_") and name != token):
		for maker: Dictionary in _makers[other]:
			_forbidden[maker["id"]] = true
	for maker: Dictionary in _makers.get("spatz_tot", []): # Nobody can be talked to after that.
		_forbidden[maker["id"]] = true
	forget_bans()


func forget_bans() -> void:
	banned = _forbidden.duplicate()


# --- Planning -----------------------------------------------------------------

func plan(state: GameState, here: String, condition: String) -> Dictionary:
	_state = state
	_here = here
	_memo.clear()
	_routes.clear()
	_legs.clear()
	_thorough = true
	_steps = 0
	var way: Dictionary = _achieve(condition, [])
	if _steps > MOST_STEPS: # Too many ways lead in circles. Every condition is now looked at only once.
		_thorough = false
		_steps = 0
		_memo.clear()
		way = _achieve(condition, [])
	return way


func _leads_to(target: String) -> bool:
	if not _legs.has(target):
		_legs[target] = not QuestGuide.next_leg(_state, _here, target).is_empty()
	return _legs[target]


## All conditions together. The result carries the first thing to do.
func _all(conditions: Array, above: Array) -> Dictionary:
	var out: Dictionary = {"cost": 0.0}
	for condition: Variant in conditions:
		var part: Dictionary = _achieve(str(condition), above)
		if part["cost"] > 0.0 and out["cost"] <= 0.0:
			out = part.duplicate()
		elif part["cost"] > 0.0:
			out["cost"] += part["cost"]
		if out["cost"] >= HOPELESS:
			return {"cost": HOPELESS}
	return out


func _achieve(condition: String, above: Array) -> Dictionary:
	if "|" in condition:
		var best: Dictionary = {"cost": HOPELESS}
		for part: String in condition.split("|"):
			var way: Dictionary = _achieve(part, above)
			if way["cost"] < best["cost"]:
				best = way
		return best
	if condition.begins_with("map:"):
		if _here == condition.substr(4) or _leads_to(condition.substr(4)):
			return {"cost": 0.0}
	elif condition.begins_with("plan:"):
		if _leads_to(condition.substr(5)):
			return {"cost": 0.0}
	elif condition.begins_with("place:"):
		if condition.substr(6) in _state.known_places or Content.place(condition.substr(6)).get("open", false):
			return {"cost": 0.0}
	elif _state.check(condition):
		return {"cost": 0.0}
	if condition.begins_with("!") or above.size() >= DEEPEST:
		return {"cost": WAIT_COST, "how": "wait", "goal": condition} if condition == "!night" else {"cost": HOPELESS}
	match condition.get_slice(":", 0):
		"skill", "attribute", "level":
			return {"cost": SKILL_COST, "how": "learn", "goal": condition}
		"night", "day":
			return {"cost": WAIT_COST, "how": "wait", "goal": condition}
	var token: String = wanted_by(condition)
	_steps += 1
	if token in above or _thorough and _steps > MOST_STEPS:
		return {"cost": HOPELESS}
	if _memo.has(token):
		return _memo[token]
	var best: Dictionary = {"cost": HOPELESS}
	for maker: Dictionary in _makers.get(token, []):
		if banned.has(maker["id"]):
			continue
		var way: Dictionary = _through(maker, token, above + [token])
		if way["cost"] < best["cost"]:
			best = way
	if not _thorough or above.is_empty() or best["cost"] < HOPELESS: # A dead end may only be one because of what is above.
		_memo[token] = best
	return best


func _through(maker: Dictionary, token: String, above: Array) -> Dictionary:
	if maker["kind"] == "follows":
		return _all(maker["if"], above)
	if maker["kind"] != "talk":
		var fight: float = (60.0 if maker.get("crime", false) else 6.0) if maker["kind"] == "fight" else 1.0
		return _at(maker["at"], maker["if"], fight, maker, token, above)
	var route: Dictionary = _route(maker["dialog"], maker["node"], maker["option"])
	if route.is_empty():
		return {"cost": HOPELESS}
	var best: Dictionary = {"cost": HOPELESS}
	for home: Dictionary in _homes.get(maker["dialog"], []):
		var way: Dictionary = _at(home, home["if"] + route["needs"], route["cost"], maker, token, above)
		if way["cost"] < best["cost"]:
			best = way
	return best


func _at(at: Dictionary, needs: Array, effort: float, maker: Dictionary, token: String, above: Array) -> Dictionary:
	if at.has("unit") and maker["kind"] != "fight" and _state.flags.has(str(at["unit"]) + "_tot"):
		return {"cost": HOPELESS}
	var where: Dictionary = Routine.where(_state, at)
	var before: Dictionary = _all(needs + ["map:" + str(where["map"])], above)
	if maker["kind"] == "arrive" and _here == at["map"]: # Somebody has to leave before arriving again.
		return {"cost": effort + 1.0, "how": "leave", "map": _here, "unit": "", "object": "", "goal": token, "id": maker["id"]}
	if before["cost"] > 0.0:
		return before.merged({"cost": minf(HOPELESS, before["cost"] + effort)}, true)
	return {"cost": effort, "map": where["map"], "unit": at.get("unit", ""), "object": at.get("object", ""), "how": maker["kind"], "goal": token, "id": maker["id"], "maker": maker}


# --- Conversations ------------------------------------------------------------

## The cheapest way through a conversation to an answer: {"cost", "needs"}.
func _route(id: String, node: String, option: int) -> Dictionary:
	var key: String = "%s:%s:%d" % [id, node, option]
	if _routes.has(key):
		return _routes[key]
	if not _routes.has(id):
		_routes[id] = _explore(id)
	var known: Dictionary = _routes[id]
	var out: Dictionary = {}
	if known.has(node):
		var needs: Array = known[node]["needs"]
		var extra: Array = [] if option < 0 else needs_of(Content.dialog(id)[node]["options"][option])
		out = {"cost": known[node]["cost"] + 0.2, "needs": needs + extra}
	_routes[key] = out
	return out


## What an answer asks for, written as conditions.
static func needs_of(option: Dictionary) -> Array:
	var out: Array = option.get("if", []).duplicate()
	if option.has("skill"):
		out.append("skill:%s:%d" % [option["skill"], int(option["min"])])
	if option.has("price"):
		out.append("item:pfandbon:%d" % int(option["price"]))
	for item: String in option.get("needs", {}):
		out.append("item:%s:%d" % [item, int(option["needs"][item])])
	return out


func _explore(id: String) -> Dictionary:
	var dialog: Dictionary = Content.dialog(id)
	var best: Dictionary = {}
	var open: Array[String] = []
	var now: String = _state.start_node(dialog)
	var over: bool = false # Whatever comes after the current beginning has to wait until that is over.
	for entry: Dictionary in dialog.get("_start", []) + [{"to": "start"}]:
		if over:
			break
		over = entry["to"] == now and not entry.get("if", []).any(func(condition: Variant) -> bool: return str(condition).begins_with("!") or str(condition).begins_with("item:"))
		if not dialog.has(entry["to"]):
			continue
		var cost: float = 0.0 if entry["to"] == now else DETOUR_COST
		if not best.has(entry["to"]) or best[entry["to"]]["cost"] > cost:
			best[entry["to"]] = {"cost": cost, "needs": [] if cost == 0.0 else entry.get("if", [])}
			open.append(entry["to"])
	while not open.is_empty():
		var node: String = open.pop_front()
		for option: Dictionary in dialog[node].get("options", []):
			if not option.has("to"):
				continue
			var needs: Array = needs_of(option)
			var missing: int = needs.filter(func(condition: Variant) -> bool: return not _state.check(str(condition))).size()
			var cost: float = best[node]["cost"] + 0.2 + missing * DETOUR_COST
			if not best.has(option["to"]) or best[option["to"]]["cost"] > cost + 0.01:
				best[option["to"]] = {"cost": cost, "needs": best[node]["needs"] + needs}
				open.append(option["to"])
	return best


## The next answer towards the goal in a running conversation, as an index into the options, or -1.
static func answer(state: GameState, dialog: Dictionary, node: String, goal: String, shunned: Dictionary = {}) -> int:
	var seen: Dictionary = {node: true}
	var queue: Array[Array] = [[node, -1]]
	while not queue.is_empty():
		var entry: Array = queue.pop_front()
		var options: Array = dialog[entry[0]].get("options", [])
		for index: int in options.size():
			var option: Dictionary = options[index]
			if not state.option_visible(option) or not state.option_allowed(option) or shunned.has("%s:%d" % [entry[0], index]):
				continue
			var first: int = index if entry[1] < 0 else entry[1]
			var next: String = option.get("to", "")
			var effects: Array = option.get("do", []) + (dialog[next].get("do", []) if next != "" else [])
			if effects.any(func(effect: Variant) -> bool: return made_by(str(effect)) == goal):
				return first
			if next != "" and not seen.has(next):
				seen[next] = true
				queue.append([next, first])
	return -1
