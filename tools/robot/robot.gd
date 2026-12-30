extends Node

## Plays the whole game on its own, from the first conversation to Stuttgart, with the same clicks a player has.
## It knows no solutions. RobotPlanner looks up in the data what brings the next step of a mission about.
##
##   godot --headless --fixed-fps 60 --path . res://tools/robot/robot.tscn -- hero=0 seed=1 lead=dienst ending=anruf difficulty=normal
##
## The last line says how far it got. Saved games of the player are left alone.

const FOLDER: String = "user://roboter/"
## Missions in the order in which they are played, with what has to be true at the end.
const TOUR: Array[Array] = [["wasser", "finale"], ["wasser", "weiter"], ["feier", "quest:feier:done"], ["nachfolge", "ulm_neu"], ["zug", "quest:zug:done"], ["stuttgart", "frieda_ende"]]
## Side missions come first up to this level.
const COMFORTABLE: int = 7
const MOST_DEATHS: int = 60
const MOST_TRIES: int = 5
const PATIENCE: int = 60 * 60 * 6
## Played on the way when nothing else goes on or the hero is too weak.
const SPARE_TIME: Array[String] = ["kehrwoche", "hand", "turm", "innung", "rosi", "flug", "zug", "eberhard", "schicht", "brot", "theater", "spiel", "zoll", "wels", "ersatzteile"]

var _main: Control = null
var _planner: RobotPlanner = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _goal: String = ""
var _ending: String = "finale"
var _taken: Dictionary = {}
var _tries: Dictionary = {}
var _second_chances: int = 6
var _graves: Dictionary = {}
var _deaths: int = 0
var _fights: int = 0
var _frames: int = 0
var _last: String = ""
var _said: String = ""
var _limit: int = 0
var _lost: int = 0
## Part of the game: milliseconds, frames, the most expensive frame and its map. Only with "probe=1".
var _costs: Dictionary = {}
var _stuck: Array[String] = []
var _side: Array[String] = []


func _ready() -> void:
	SaveStore.folder = FOLDER
	Ancestry.file = FOLDER + "ahnen.json"
	DirAccess.make_dir_recursive_absolute(FOLDER)
	PerfProbe.on = _argument("probe", "") != ""
	_planner = RobotPlanner.new()
	_rng.seed = int(_argument("seed", "1"))
	_limit = int(_argument("minutes", "0")) * 60 * 60
	_side.assign(SPARE_TIME)
	_run.call_deferred()


func _argument(key: String, otherwise: String) -> String:
	for text: String in OS.get_cmdline_user_args():
		if text.begins_with(key + "="):
			return text.get_slice("=", 1)
	return otherwise


func _process(_delta: float) -> void:
	_frames += 1
	if PerfProbe.on:
		for part: String in PerfProbe.spent:
			var cost: float = PerfProbe.spent[part] / 1000.0
			var sum: Array = _costs.get(part, [0.0, 0, 0.0, ""])
			_costs[part] = [sum[0] + cost, sum[1] + 1, maxf(sum[2], cost), GameManager.state.map_id if cost > sum[2] else sum[3]]
		PerfProbe.clear()


func _log(text: String) -> void:
	var state: GameState = GameManager.state
	print("[%s | %s | %d XP, Stufe %d, %d Leben] %s" % [state.clock_text(), state.map_id, int(state.hero["xp"]), state.level(), int(state.hero["hp"]), text])


# --- The tour -----------------------------------------------------------------

func _run() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(_main)
	Language.choose(_argument("language", "de"))
	_planner.avoid("probe_nein") # First the practice yard, like everybody who plays for the first time.
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][int(_argument("hero", "0"))])
	state.cell = HexMap.to_cell(Content.map(GameState.START_MAP)["entries"]["start"])
	if _argument("load", "") != "": # Goes on with an older game.
		state = GameState.from_dict(JSON.parse_string(FileAccess.get_file_as_string(_argument("load", ""))))
	state.difficulty = _argument("difficulty", "normal")
	state.lead = _argument("lead", "")
	SaveStore.write(0, state) # To go on from here after an early death.
	GameManager.start(state)
	_main.call("play")
	await _wait(10)
	_ending = "ende_" + _argument("ending", "") if _argument("ending", "") != "" else "finale"
	if _ending != "finale":
		_planner.only_ending(_ending)
	for stage: Array in TOUR:
		if not await _reach(stage[0], stage[1]):
			_finish(false, "%s: %s" % [stage[0], stage[1]])
			return
		_log("ERREICHT %s (%s)" % [stage[0], stage[1]])
	_finish(true, "Stuttgart")


func _finish(worked: bool, where: String) -> void:
	_log("%s %s | %d Kämpfe, %d Tode, %.0f Spielminuten, Umwege: %s" % ["DURCHGESPIELT bis" if worked else "FESTGEFAHREN bei", where, _fights, _deaths, _frames / 3600.0, ", ".join(_stuck)])
	PerfProbe.on = false
	for part: String in _costs:
		print("%-10s %7d Bilder, im Schnitt %6.2f ms, höchstens %7.2f ms (%s)" % [part, _costs[part][1], _costs[part][0] / _costs[part][1], _costs[part][2], _costs[part][3]])
	get_tree().quit(0 if worked else 1)


## Works on a mission until a condition holds. Side missions fill the gaps.
func _reach(quest: String, end: String) -> bool:
	var idle: int = 0
	while not GameManager.state.check(end):
		if _deaths > MOST_DEATHS or _limit > 0 and _frames > _limit:
			return false
		await _settle()
		_look_after_hero()
		var state: GameState = GameManager.state
		var wish: String = _next_wish(quest, end)
		_trace("plane %s" % wish)
		var plan: Dictionary = _planner.plan(state, state.map_id, wish)
		if not plan.has("how") or plan["how"] == "learn" or state.level() < COMFORTABLE and state.flags.has("stollen_frei"):
			plan = _pastime(plan)
		if not plan.has("how") and not _planner.banned.is_empty() and _second_chances > 0:
			_second_chances -= 1
			_log("Noch einmal von vorn, vielleicht geht es jetzt")
			_planner.forget_bans()
			continue
		if not plan.has("how"):
			_log("KEIN WEG zu %s" % wish)
			return false
		if not await _do(plan):
			idle += 1
			if idle > 40:
				return false
		else:
			idle = 0
	return true


## What the mission log asks for next.
func _next_wish(quest: String, end: String) -> String:
	var state: GameState = GameManager.state
	if state.quest_state(quest) == "unknown":
		return "quest:%s:active" % quest
	var step: Dictionary = QuestGuide.next_step(state, quest)
	if step.is_empty():
		return _ending if end == "finale" else end
	for name: String in [quest] + Content.load_file("quests").keys():
		for entry: Dictionary in Content.quest(name).get("steps", []):
			if QuestGuide._fill(state, Fate.version(state, entry)["text"]) == step["text"] and not state.check(entry["done"]):
				return end if entry["done"] == "nie" else _ending if entry["done"] == "finale" else entry["done"]
	return end


## Another mission, because the one at hand needs something the hero cannot do yet.
func _pastime(otherwise: Dictionary) -> Dictionary:
	var state: GameState = GameManager.state
	while not _side.is_empty():
		var quest: String = _side[0]
		if not state.quest_state(quest) in ["done", "failed"]:
			var plan: Dictionary = _planner.plan(state, state.map_id, _next_wish(quest, "quest:%s:done" % quest))
			if plan.has("how") and plan["how"] != "learn":
				return plan
		_side.pop_front()
	return otherwise


func _do(plan: Dictionary) -> bool:
	_trace("tun %s" % plan)
	var state: GameState = GameManager.state
	var what: String = "%s %s%s auf %s für %s" % [plan["how"], plan.get("unit", ""), plan.get("object", ""), plan.get("map", "?"), plan["goal"]]
	if what != _last:
		_last = what
		_log(what)
	match plan["how"]:
		"wait":
			_world().advance_time(60)
			await _wait(2)
			return true
		"learn":
			_log("ZU SCHWACH für %s" % plan["goal"])
			_stuck.append(plan["goal"])
			_teach(plan["goal"])
			return true
	_goal = plan["goal"]
	if state.map_id != plan["map"]:
		if not await _travel(plan["map"]):
			_lost += 1
			if _lost > 5:
				_give_up(plan, "kein Weg")
				_lost = 0
			return false
		_lost = 0
		return true
	if plan["how"] == "leave":
		var next: Array[Dictionary] = QuestGuide._legs(state, state.map_id)
		if next.is_empty():
			return false
		await _walk_into(next[_rng.randi_range(0, next.size() - 1)]["rect"])
		await _settle()
		if _world()._city != null: # A few steps outside and back in.
			_world()._city.go_to(_world()._place_of(state.map_id))
			await _settle()
		return true
	if plan["how"] == "cross":
		await _go_to_exit(_goal.get_slice(":", 1))
		return true
	var fights: int = _fights + _deaths
	await _approach(plan)
	await _settle()
	if _has(_goal):
		_tries.clear()
		return true
	if _fights + _deaths > fights: # Somebody came between.
		return true
	var key: String = plan["id"]
	_tries[key] = int(_tries.get(key, 0)) + 1
	if _tries[key] >= MOST_TRIES:
		_give_up(plan, "ohne Wirkung")
	return false


func _has(token: String) -> bool:
	if token.begins_with("map:"):
		return GameManager.state.map_id == token.substr(4)
	if token.begins_with("place:"):
		return token.substr(6) in GameManager.state.known_places
	return GameManager.state.check(token + ":1" if token.begins_with("num:") else token)


func _give_up(plan: Dictionary, why: String) -> void:
	var cell: Vector2i = _cell_of(plan)
	_log("AUFGEGEBEN (%s): %s für %s. Held bei %s, Ziel bei %s, zuletzt: %s" % [why, plan["id"], plan["goal"], _world().hero.cell, cell, _said])
	_stuck.append(plan["id"])
	_planner.banned[plan["id"]] = true


## The robot plays only part of the game, so it may not have learned enough. Every use is reported.
func _teach(condition: String) -> void:
	var state: GameState = GameManager.state
	var part: PackedStringArray = condition.split(":")
	match part[0]:
		"skill":
			state.hero["trained"][part[1]] = int(state.hero["trained"].get(part[1], 0)) + int(part[2]) - state.skill(part[1])
		"attribute":
			state.hero["attributes"][part[1]] = int(state.hero["attributes"][part[1]]) + int(part[2]) - state.attribute(part[1])
		"level":
			state.gain_xp(Rules.xp_for_level(int(part[1])) - int(state.hero["xp"]))


# --- Looking after the hero ---------------------------------------------------

## The last thing done before everything stood still, for finding out why.
func _trace(text: String) -> void:
	if _argument("trace", "") != "":
		var file: FileAccess = FileAccess.open(FOLDER + "spur.txt", FileAccess.WRITE)
		file.store_string("%d %s\n" % [_frames, text])


func _look_after_hero() -> void:
	_trace("pflege")
	var state: GameState = GameManager.state
	var world: World = _world()
	if world == null or world.battle != null:
		return
	while int(state.hero["points"]) > 0:
		var best: String = ""
		for id: String in ["guns", "speech", "locks", "guns", "mechanics", "medicine", "office", "survival", "barter"]:
			if state.skill(id) < 95 and (best == "" or state.skill(id) < state.skill(best) - 15):
				best = id
		if best == "" or not state.train(best):
			break
	while int(state.hero["perk_picks"]) > 0 and not state.available_perks().is_empty():
		if not state.take_perk(state.available_perks()[0]):
			break
	_dress(state)
	for i: int in 20:
		if state.hero["hp"] >= state.max_hp() * 0.7:
			break
		var cure: String = _cure(state)
		if cure == "":
			world.rest(8)
			break
		state.consume(cure)
	for i: int in 40:
		if not state.overloaded():
			break
		var heaviest: String = ""
		for id: String in state.items:
			if not id in [state.hero.get("weapon", ""), state.hero.get("armor", "")] and Content.item(id).get("type", "") in ["weapon", "armor", "junk"]:
				if heaviest == "" or int(Content.item(id)["grams"]) > int(Content.item(heaviest)["grams"]):
					heaviest = id
		if heaviest == "":
			break
		state.add_item(heaviest, -state.count(heaviest))
	world._state_changed()


func _cure(state: GameState) -> String:
	for id: String in state.items:
		if Content.item(id).get("type", "") == "aid" and Content.item(id).has("heal"):
			return id
	return ""


## The strongest weapon there is ammunition for and the thickest clothes.
func _dress(state: GameState) -> void:
	var gun: String = ""
	var coat: String = ""
	var best: float = -1.0
	var thickest: int = -1
	for id: String in state.items:
		var item: Dictionary = Content.item(id)
		if item.get("type", "") == "weapon":
			if item.get("needs", {}).has("strength") and state.attribute("strength") < int(item["needs"]["strength"]) or item.has("ammo") and state.ammo_for(id) <= 0 and id != state.hero.get("weapon", ""):
				continue
			var worth: float = (float(item["min"]) + float(item["max"])) / float(item["ap"]) * state.skill(item["kind"] if item["kind"] == "melee" else "guns")
			if worth > best:
				best = worth
				gun = id
		elif item.get("type", "") == "armor" and int(item["block"]) * 10 + int(item["absorb"]) > thickest:
			thickest = int(item["block"]) * 10 + int(item["absorb"])
			coat = id
	for id: String in [gun, coat]:
		if id != "" and not id in [state.hero.get("weapon", ""), state.hero.get("armor", "")] and not id in state.hero.get("weapons", []):
			state.equip(id)


# --- Moving about -------------------------------------------------------------

func _world() -> World:
	return _main.get("_screen") as World


func _wait(frames: int) -> void:
	for i: int in frames:
		await get_tree().process_frame


func _cell_of(plan: Dictionary) -> Vector2i:
	if plan.get("unit", "") != "":
		var unit: Unit = _world().find_unit(plan["unit"])
		return unit.cell if unit != null else Vector2i(-1, -1)
	for object: Dictionary in _world().map.objects:
		if object["id"] == plan.get("object", ""):
			return HexMap.to_cell(object["at"])
	return Vector2i(-1, -1)


func _approach(plan: Dictionary) -> void:
	var world: World = _world()
	var cell: Vector2i = _cell_of(plan)
	_said = "nichts"
	if plan["unit"] != "":
		var unit: Unit = world.find_unit(plan["unit"])
		if unit == null:
			_log("NICHT DA: %s" % plan["unit"])
			return
		if plan["how"] == "fight" and unit.alive():
			if unit.side == Unit.Team.HOSTILE:
				world.start_battle(unit.group, world.hero)
			else:
				world.attack_peaceful(unit, world.hero)
			return
	if cell.x < 0:
		_log("NICHT DA: %s" % plan["object"])
		return
	if HexGrid.distance(world.hero.cell, cell) > 1 and world.map.path_beside(world.hero.cell, cell, world.in_the_way()).is_empty():
		cell = _door_towards(cell)
	world.click(cell, true)
	await _wait(3)


## The locked door within reach that is closest to a cell nobody can get to.
func _door_towards(cell: Vector2i) -> Vector2i:
	var world: World = _world()
	var best: Vector2i = cell
	var nearest: int = 10000
	for object: Dictionary in world.map.objects:
		var at: Vector2i = HexMap.to_cell(object["at"])
		if world.map.is_door(object) and world._is_locked(object) and HexGrid.distance(at, cell) < nearest:
			if HexGrid.distance(world.hero.cell, at) <= 1 or not world.map.path_beside(world.hero.cell, at, world.in_the_way()).is_empty():
				nearest = HexGrid.distance(at, cell)
				best = at
	return best


func _travel(target: String) -> bool:
	var state: GameState = GameManager.state
	var leg: Dictionary = QuestGuide.next_leg(state, state.map_id, target)
	if leg.is_empty():
		return false
	var before: String = state.map_id
	await _walk_into(leg["rect"])
	await _settle()
	var rounds: int = 0
	while _world() != null and _world()._city != null and rounds < 12:
		rounds += 1
		var plan: String = _world()._city.area
		var next: Dictionary = QuestGuide.next_leg(state, plan, target)
		if next.is_empty():
			_log("KEIN WEG auf %s nach %s" % [plan, target])
			return false
		_world()._city.go_to(next["place"])
		await _settle()
	return GameManager.state.map_id != before


func _go_to_exit(target: String) -> void:
	for zone: Dictionary in _world().map.def.get("exits", []):
		if zone.get("map", zone.get("place", "")) == target:
			await _walk_into(QuestGuide._legs(GameManager.state, GameManager.state.map_id).filter(func(leg: Dictionary) -> bool: return leg["to"] == zone.get("map", zone.get("to", QuestGuide.CITY)))[0]["rect"])
			await _settle()
			return


func _walk_into(area: Rect2i) -> void:
	var world: World = _world()
	var best: Vector2i = area.position
	var shortest: int = 10000
	for x: int in range(area.position.x, area.end.x):
		for y: int in range(area.position.y, area.end.y):
			var route: Array[Vector2i] = world.map.path(world.hero.cell, Vector2i(x, y), world.in_the_way())
			if not route.is_empty() and route.size() < shortest:
				shortest = route.size()
				best = Vector2i(x, y)
	if shortest == 10000 and world.map.exit_at(world.hero.cell).is_empty() and world.map.path_beside(world.hero.cell, best, world.in_the_way()).is_empty():
		best = _door_towards(best)
	world.click(best, true)
	await _wait(3)


# --- Whatever comes up --------------------------------------------------------

## Goes on until the hero stands around with nothing to do or a plan of the city is open.
func _settle() -> void:
	var since: int = _frames
	var quiet: int = 0
	while quiet < 4:
		await _wait(1)
		if _frames - since > PATIENCE:
			_log("HÄNGT, Modus %s" % ("%d, %s" % [_world().mode, _world()._city.target() if _world()._city != null else ""] if _world() != null else "ohne Welt"))
			_stuck.append("hängt auf %s" % GameManager.state.map_id)
			_finish(false, "Stillstand")
			await _wait(100000)
		var world: World = _world()
		if world == null:
			await _after_the_end()
			continue
		if not world.is_node_ready() or world.hero == null:
			continue
		if _fight_seen != null and world.battle == null and world.mode == World.Mode.EXPLORE:
			_fight_seen = null
			_search_the_dead(world)
		var question: Node = _first(world, func(node: Node) -> bool: return node is ConfirmWindow)
		if question != null:
			(question as ConfirmWindow).agree()
		elif world.dialog_panel.visible:
			_reply(world)
		elif world.windows.get_children().any(func(node: Node) -> bool: return node is GameWindow and not node.is_queued_for_deletion()):
			_close(world)
		elif world.mode == World.Mode.COMBAT:
			_fight(world)
		elif world._city != null and world._city.target() != "":
			pass
		elif world.mode == World.Mode.EXPLORE or world._city != null:
			quiet += 1
			continue
		quiet = 0


func _search_the_dead(world: World) -> void:
	for unit: Unit in world.units:
		if not unit.alive() and not unit.is_hero:
			var pockets: Dictionary = world.store_of_body(unit)
			for id: String in pockets.keys():
				world.state.add_item(id, int(pockets[id]))
				pockets.erase(id)


func _first(parent: Node, fits: Callable) -> Node:
	for node: Node in parent.get_children():
		if not node.is_queued_for_deletion() and fits.call(node):
			return node
	return null


func _after_the_end() -> void:
	var screen: Control = _main.get("_screen")
	if screen is SlideShow:
		(screen as SlideShow).finished.emit()
		await _wait(5)
		return
	if screen is TitleScreen: # Dead, or the story is over. Go on from the last autosave.
		_deaths += 1
		_log("GESTORBEN, weiter ab dem letzten Speicherstand")
		_main.call("load_slot", 0)
		var place: String = GameManager.state.map_id
		_graves[place] = int(_graves.get(place, 0)) + 1
		if _graves[place] % 2 == 0: # Whoever dies twice in the same place needs private lessons.
			_teach("level:%d" % (GameManager.state.level() + 1))
			_stuck.append("Nachhilfe auf %s" % place)
		GameManager.state.heal(1000)
		GameManager.state.add_item("wundspray", 2)
		await _wait(5)


func _close(world: World) -> void:
	for window: Node in world.windows.get_children():
		if window is LockWindow:
			var lock: LockWindow = window as LockWindow
			lock.close()
			lock.opened.emit()
			return
		if window is ExchangeWindow and not (window as ExchangeWindow)._trading:
			(window as ExchangeWindow)._take_all()
			return
		if window is GameWindow and not window.is_queued_for_deletion():
			(window as GameWindow).close()
			return


## Answers with what leads to the goal, otherwise with what has been said least often.
func _reply(world: World) -> void:
	var panel: DialogPanel = world.dialog_panel
	var node: String = ""
	for id: String in world._dialog:
		if id != "_start" and world._dialog[id].has("options") and not panel._visible_options.is_empty() and (world._dialog[id]["options"] as Array).any(func(option: Dictionary) -> bool: return is_same(option, panel._visible_options[0])):
			node = id
			break
	var state: GameState = world.state
	if panel._visible_options.is_empty():
		_log("SACKGASSE im Gespräch %s" % panel._name.text)
		_finish(false, "Gespräch ohne Antwort")
		return
	var chosen: Dictionary = {}
	var index: int = RobotPlanner.answer(state, world._dialog, node, _goal) if node != "" and _goal != "" and not _has(_goal) else -1
	if index >= 0:
		chosen = world._dialog[node]["options"][index]
	else:
		var least: float = INF
		for option: Dictionary in panel._visible_options:
			if not state.option_allowed(option):
				continue
			var used: float = float(_taken.get(option["text"], 0)) + _rng.randf() * 0.5 + _reluctance(state, option)
			if used < least:
				least = used
				chosen = option
	if chosen.is_empty():
		_log("SACKGASSE im Gespräch %s bei %s" % [panel._name.text, node])
		_finish(false, "Gespräch ohne erlaubte Antwort")
		return
	_taken[chosen["text"]] = int(_taken.get(chosen["text"], 0)) + 1
	_said = "%s/%s: %s" % [panel._name.text, node, chosen["text"]]
	_trace(_said)
	panel.chosen.emit(chosen)


## Nobody starts a fight or sends friends away without a reason.
func _reluctance(state: GameState, option: Dictionary) -> float:
	var out: float = 0.0
	for effect: Variant in option.get("do", []):
		var kind: String = str(effect).get_slice(":", 0)
		out += {"fight": 6.0, "leave": 9.0, "slides": 20.0, "ambush": 6.0, "ending": 20.0, "wave": 3.0, "hurt": 2.0, "trade": 1.0, "remove": 3.0}.get(kind, 0.0)
		if kind == "item" and str(effect).get_slice(":", 2).begins_with("-"):
			out += 2.0
	if option.has("sure"):
		out += 5.0
	if not option.has("to"):
		out += 0.7
	return out + state.option_price(option) * 0.2


# --- Fighting -----------------------------------------------------------------

var _fight_seen: Battle = null
var _turns: int = 0


func _fight(world: World) -> void:
	_trace("kampf %d ap %d %s" % [world.battle.round_number, world.hero.ap, world.hero.weapon_id])
	var battle: Battle = world.battle
	var hero: Unit = world.hero
	if battle != _fight_seen:
		_fight_seen = battle
		_fights += 1
		_turns = 0
		_log("KAMPF gegen %s" % ", ".join(battle.enemies_of(hero).map(func(unit: Unit) -> String: return unit.name)))
	if hero.hp < hero.max_hp * 0.45 and hero.ap >= 2 and _cure(world.state) != "":
		world._use_item(_cure(world.state))
		hero.ap -= 2 if hero.ap >= 2 else 0
		return
	if hero.uses_gun() and hero.loaded <= 0:
		if world.state.ammo_for(hero.weapon_id) > 0 and hero.ap >= hero.reload_cost:
			world._on_action("reload")
			return
		if world.state.ammo_for(hero.weapon_id) <= 0:
			_dress(world.state)
			world._swap_weapons()
			if hero.uses_gun() and hero.loaded <= 0:
				if world.state.ammo_for(hero.weapon_id) > 0:
					return
				_take_blade(world)
	var target: Unit = null
	var part: String = ""
	var best: float = 0.0
	for enemy: Unit in battle.enemies_of(hero):
		for aim: String in ["", "head", "torso"]:
			if battle.why_not(hero, enemy, aim) == "":
				var worth: float = battle.chance(hero, enemy, aim) * Monster.softness(enemy, aim if aim != "" else "torso") * (1.6 if aim == "head" else 1.0) / float(battle.attack_cost(hero, aim, false))
				if worth > best:
					best = worth
					target = enemy
					part = aim
	if target != null:
		world._hero_strike(target, part, false)
		return
	var route: Array[Vector2i] = []
	for enemy: Unit in battle.enemies_of(hero):
		var way: Array[Vector2i] = world.map.path_beside(hero.cell, enemy.cell, battle.occupied())
		if not way.is_empty() and (route.is_empty() or way.size() < route.size()):
			route = way
	if not route.is_empty() and hero.ap >= hero.step_cost():
		world.click(route[0])
		return
	_next(world)


## Something without ammunition for when there is none left.
func _take_blade(world: World) -> void:
	for id: String in world.state.items:
		if Content.item(id).get("type", "") == "weapon" and Content.item(id)["kind"] == "melee":
			world.state.equip(id)
			world._state_changed()
			return
	world.state.add_item("besen", 1)
	_stuck.append("Besen geschenkt")


func _next(world: World) -> void:
	_turns += 1
	if _turns > 60 and world.battle.can_disengage():
		_log("ABGEBROCHEN nach %d Zügen" % _turns)
		_stuck.append("Kampf ohne Ende auf %s" % world.map.id)
		world._on_action("end_combat")
		return
	if _turns > 200:
		_log("KAMPF OHNE ENDE")
		_finish(false, "Kampf ohne Ende")
		return
	world._on_action("end_turn")
