extends SceneTree

## Plays the fights of the whole game in the order in which most people meet them, several times with
## different heroes, and prints how each one went. Nobody has to watch:
##
##   godot --headless --path . -s tools/balance.gd -- runs=20 difficulty=normal alone=1 only=Redner
##
## Everything between the fights is an estimate: what missions pay, what is bought and when to rest.

## Stages in order. "story" is the experience of the missions up to there, "bons" what they paid.
## "groups" are fought one after the other on their own map, "gang" stands around the hero in an alley.
const STAGES: Array[Dictionary] = [
	{"name": "Fluchtstollen", "map": "stollen", "groups": ["sauger1", "sauger2", "sauger3"], "story": 85, "bons": 10},
	{"name": "Gasse, Plünderer", "gang": ["pluenderer", "pluenderin"], "story": 120, "bons": 10},
	{"name": "Kaufhaus, Rosi", "map": "bahnhof", "groups": ["rabatt"], "story": 200, "bons": 25},
	{"name": "Metzgerturm", "map": "fischer", "groups": ["metzger"], "story": 350, "bons": 40},
	{"name": "Umland, Abholdienst", "gang": ["aussendienst", "drohne", "aussendienst"], "story": 300, "bons": 40},
	{"name": "Keiler Eberhard", "map": "blautal", "groups": ["keiler"], "story": 350, "bons": 40},
	{"name": "Klinik", "map": "klinik", "groups": ["puls", "puls2"], "story": 350, "bons": 20},
	{"name": "Krokodil", "map": "tiergarten", "groups": ["kroko"], "story": 250, "bons": 30},
	{"name": "Sender, Wache", "map": "sender", "groups": ["wiese", "wache"], "story": 500, "bons": 30},
	{"name": "Donauwels", "map": "fischer", "groups": ["donauwels"], "story": 260, "bons": 30},
	{"name": "Weststadt", "map": "weststadt", "groups": ["block2", "keller", "rad"], "story": 400, "bons": 20},
	{"name": "Ersatzteillager", "map": "ersatzteillager", "groups": ["station", "lager"], "story": 400, "bons": 20},
	{"name": "Gruft", "map": "gruft", "groups": ["g1", "g2", "g3"], "story": 300, "bons": 10},
	{"name": "Altheim", "map": "altheim", "groups": ["tankstelle", "ratswache"], "story": 500, "bons": 80},
	{"name": "Festung, Olm", "map": "festung", "groups": ["fische", "olm"], "story": 400, "bons": 20},
	{"name": "Universität", "map": "uni", "groups": ["anatomie", "archiv"], "story": 400, "bons": 10},
	{"name": "Stadion, Titan", "gang": ["titan", "verteidiger", "stuermer"], "story": 500, "bons": 90},
	{"name": "Münsterbauer", "map": "platz", "groups": ["bauhuette"], "story": 600, "bons": 40},
	{"name": "Knoten 12", "map": "knoten", "groups": ["k1", "k2", "k3", "k4"], "story": 700, "bons": 20},
	{"name": "SPATZ", "map": "knoten", "groups": ["spatz"], "story": 100, "bons": 0},
	{"name": "Betriebshof", "map": "betriebshof", "groups": ["hof", "halle", "sort"], "story": 1500, "bons": 80},
	{"name": "Stuttgart, Bahnhof", "map": "tiefbahnhof", "groups": ["tief", "halle"], "story": 700, "bons": 60},
	{"name": "Stuttgart, Schlossplatz", "map": "schlossplatz", "groups": ["saeule", "recht", "kehr"], "story": 700, "bons": 60},
	{"name": "Fernsehturm", "map": "fernsehturm", "groups": ["turm"], "story": 500, "bons": 20},
	{"name": "FRIEDA", "map": "turmkorb", "groups": ["frieda"], "story": 200, "bons": 0},
]
## What a hero spends points on, the first one until it is good enough, and how much of them.
const BUILDS: Dictionary = {
	"Schütze": {"skill": "guns", "share": 0.8, "perks": ["scharf", "auge", "zaeh", "schwarte", "flott", "wendig"], "attributes": {"strength": 5, "agility": 7, "perception": 7, "intellect": 5, "presence": 4, "luck": 6}},
	"Schläger": {"skill": "melee", "share": 0.8, "perks": ["besenrein", "zaeh", "schwarte", "auge", "flott", "wendig"], "attributes": {"strength": 8, "agility": 7, "perception": 4, "intellect": 4, "presence": 4, "luck": 7}},
	"Redner": {"skill": "guns", "share": 0.35, "perks": ["zunge", "zaeh", "scharf", "schwarte", "bastler", "auge"], "attributes": {"strength": 4, "agility": 5, "perception": 6, "intellect": 7, "presence": 8, "luck": 4}},
}
## Goods that can be bought from a stage on. Prices come from the game.
const GEAR: Array[Array] = [
	[1, "lodenmantel"], [1, "nagelgewehr"], [1, "spaetzlepresse"], [3, "langhefter"], [3, "stromabnehmer"], [3, "aussendienstweste"],
	[4, "zollgewehr"], [8, "laserpointer"], [13, "zapfpistole"], [14, "festungssaebel"], [14, "kutte"], [16, "blutgraetsche"], [21, "defi"], [21, "bohrkopf"], [21, "prellbock"], [21, "baustellenmantel"],
]
const TARGET_SKILL: int = 110
const WIDTHS: Array[int] = [25, 6, 6, 7, 7, 7, 7, 7]

var _runs: int = 12
var _difficulty: String = "normal"
var _alone: bool = false
var _only: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		var pair: PackedStringArray = argument.split("=")
		match pair[0]:
			"runs":
				_runs = int(pair[1])
			"difficulty":
				_difficulty = pair[1]
			"only":
				_only = pair[1]
			"alone":
				_alone = pair[1] == "1"
	print("%d Durchgänge je Figur, Schwierigkeit %s, %s" % [_runs, _difficulty, "allein" if _alone else "mit Begleitung"])
	for build: String in BUILDS:
		if _only in ["", build]:
			_play(build)
	quit()


func _play(build: String) -> void:
	var sums: Array[Dictionary] = []
	for stage: Dictionary in STAGES:
		sums.append({"level": 0, "wins": 0, "fights": 0, "life": 0.0, "rounds": 0, "sprays": 0, "bons": 0, "worst": 1.0})
	for run: int in _runs:
		var state: GameState = _new_hero(build)
		for index: int in STAGES.size():
			_live(state, build, index)
			var sum: Dictionary = sums[index]
			sum["level"] += state.level()
			sum["bons"] += state.count("pfandbon")
			var before: int = state.count("wundspray")
			for enemies: Dictionary in _fights(state, index):
				var result: Dictionary = _fight(state, index, enemies)
				sum["fights"] += 1
				sum["wins"] += int(result["won"])
				sum["life"] += result["life"]
				sum["worst"] = minf(sum["worst"], result["life"])
				sum["rounds"] += result["rounds"]
				if not result["won"]: # Tried again from a save, and it went better.
					state.hero["hp"] = state.max_hp() / 2
				_patch_up(state)
			sum["sprays"] += before - state.count("wundspray")
			state.injuries.clear()
			state.heal(999)
	print("\n%s\n%s" % [build, _row(["Station", "Stufe", "Sieg%", "Leben%", "Tief%", "Runden", "Spray", "Bons"])])
	for index: int in STAGES.size():
		var sum: Dictionary = sums[index]
		var fights: float = maxf(1.0, sum["fights"])
		print(_row([STAGES[index]["name"], "%.1f" % (float(sum["level"]) / _runs), "%d" % roundi(sum["wins"] * 100.0 / fights), "%d" % roundi(sum["life"] * 100.0 / fights),
			"%d" % roundi(sum["worst"] * 100.0), "%.1f" % (sum["rounds"] / fights), "%.1f" % (float(sum["sprays"]) / _runs), "%d" % (sum["bons"] / _runs)]))


func _row(cells: Array) -> String:
	var out: String = ""
	for index: int in cells.size():
		out += str(cells[index]).rpad(WIDTHS[index]) if index == 0 else str(cells[index]).lpad(WIDTHS[index])
	return out


# --- Between the fights ---------------------------------------------------------

func _new_hero(build: String) -> GameState:
	var plan: Dictionary = BUILDS[build]
	var state: GameState = GameState.create({"name": build, "attributes": plan["attributes"], "tags": [plan["skill"], "medicine", "speech"], "traits": []})
	state.difficulty = _difficulty
	state.flags["auftrag"] = true
	return state


## Missions, points, perks, shopping and a good night's sleep.
func _live(state: GameState, build: String, index: int) -> void:
	var stage: Dictionary = STAGES[index]
	var plan: Dictionary = BUILDS[build]
	state.gain_xp(int(stage["story"]))
	state.add_item("pfandbon", int(stage["bons"]))
	state.minutes += 1440
	var saved: int = int(state.hero.get("points", 0))
	var spend: int = ceili(saved * float(plan["share"]))
	while spend > 0 and state.skill(plan["skill"]) < TARGET_SKILL and int(state.hero.get("points", 0)) > 0:
		var before: int = int(state.hero["points"])
		if not state.train(plan["skill"]):
			break
		spend -= before - int(state.hero["points"])
	state.hero["points"] = 0 # The rest goes into things that do not hurt anybody.
	for perk: String in plan["perks"]:
		if perk in state.available_perks():
			state.take_perk(perk)
	_shop(state, build, index)
	if not _alone and index == 1 and not state.companions.has("kerstin"):
		state.companions["kerstin"] = 999
	if not _alone and index == 7 and Rules.companion_limit(state.attribute("presence")) > 1:
		state.companions["linus"] = 999
	state.heal(999)


func _shop(state: GameState, build: String, index: int) -> void:
	var kind: String = "melee" if BUILDS[build]["skill"] == "melee" else "gun"
	for entry: Array in GEAR:
		var id: String = entry[1]
		if int(entry[0]) > index or state.count(id) > 0 or state.count("pfandbon") < state.buy_price(id) + 20:
			continue
		var item: Dictionary = Content.item(id)
		var better: bool = item["type"] == "armor" and _shield(item) > _shield(state.armor()) or item["type"] == "weapon" and item["kind"] == kind and _force(item) > _force(state.weapon()) * 1.1
		if better:
			state.add_item("pfandbon", -state.buy_price(id))
			state.add_item(id, 1)
	while state.count("wundspray") < 6 and state.count("pfandbon") >= state.buy_price("wundspray"):
		state.add_item("pfandbon", -state.buy_price("wundspray"))
		state.add_item("wundspray", 1)
	for id: String in state.items.keys():
		var item: Dictionary = Content.item(id)
		if item["type"] == "armor" and _shield(item) > _shield(state.armor()):
			state.equip(id)
		elif item["type"] == "weapon" and item.get("kind", "") == kind and (_force(item) > _force(state.weapon()) or state.weapon().get("kind", "") != kind):
			state.equip(id)
	if state.weapon().has("ammo"): # Bullets are cheap and lie around everywhere.
		state.add_item(state.weapon()["ammo"], maxi(0, 60 - state.count(state.weapon()["ammo"])))


func _shield(item: Dictionary) -> int:
	return int(item.get("block", 0)) * 4 + int(item.get("absorb", 0))


## Damage of a turn of eight points.
func _force(item: Dictionary) -> float:
	var hit: float = (int(item.get("min", 1)) + int(item.get("max", 2))) / 2.0
	var single: float = hit * floorf(8.0 / int(item.get("ap", 4)))
	return maxf(single, hit * int(item["burst"]["shots"]) * 0.6) if item.has("burst") else single


func _patch_up(state: GameState) -> void:
	while int(state.hero["hp"]) < state.max_hp() * 0.7 and state.count("wundspray") > 0:
		state.consume("wundspray")


# --- Fights ---------------------------------------------------------------------

## The fights of a stage as {"map", "units"} with everybody in place.
func _fights(state: GameState, index: int) -> Array[Dictionary]:
	var stage: Dictionary = STAGES[index]
	var out: Array[Dictionary] = []
	if stage.has("gang"):
		var alley: HexMap = HexMap.new("gasse")
		var units: Array[Unit] = []
		for type: String in stage["gang"]:
			var unit: Unit = _enemy(state, type, "%s%d/%d" % [type, units.size(), state.minutes])
			unit.cell = alley.free_cell_near(Vector2i(16 + _rng.randi_range(0, 3), 13 + _rng.randi_range(0, 5)), _cells(units))
			units.append(unit)
		return [{"map": alley, "units": units, "from": Vector2i(3, 16)}]
	for group: String in stage["groups"]:
		var map: HexMap = HexMap.new(stage["map"])
		var units: Array[Unit] = []
		for spec: Dictionary in map.def["units"]:
			if spec.get("group", spec["type"]) == group and not (spec.has("if") and "wohnraum_vier" in spec["if"]):
				var unit: Unit = _enemy(state, spec["type"], str(spec["id"]))
				unit.cell = HexMap.to_cell(spec["at"])
				units.append(unit)
		if not units.is_empty():
			out.append({"map": map, "units": units, "from": _approach(map, units[0].cell)})
	return out


func _enemy(state: GameState, type: String, key: String) -> Unit:
	var unit: Unit = Unit.from_type(type)
	unit.id = key
	unit.side = Unit.Team.HOSTILE
	Elite.season(state, unit)
	Elite.meet(state, unit, key)
	Rules.toughen(unit, _difficulty)
	return unit


func _cells(units: Array[Unit]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for unit: Unit in units:
		out.append(unit.cell)
	return out


## Where somebody who comes in through the door is seen for the first time.
func _approach(map: HexMap, goal: Vector2i) -> Vector2i:
	var best: Array[Vector2i] = []
	for entry: Variant in (map.def["entries"] as Dictionary).values():
		var route: Array[Vector2i] = map.path_beside(HexMap.to_cell(entry), goal, [] as Array[Vector2i])
		if not route.is_empty() and (best.is_empty() or route.size() < best.size()):
			best = route
	for cell: Vector2i in best:
		if HexGrid.distance(cell, goal) <= 8 and map.sees(cell, goal):
			return cell
	return _shore(map, goal) if map.is_water(goal) else map.free_cell_near(_in_sight(map, goal), [goal] as Array[Vector2i])


## Behind a door that nobody has opened for this: some way off, but with a view.
func _in_sight(map: HexMap, goal: Vector2i) -> Vector2i:
	var best: Vector2i = goal
	for x: int in range(goal.x - 7, goal.x + 8):
		for y: int in range(goal.y - 7, goal.y + 8):
			var cell: Vector2i = Vector2i(x, y)
			if map.contains(cell) and not map.blocked(cell) and map.sees(cell, goal) and HexGrid.distance(cell, goal) > HexGrid.distance(best, goal) and HexGrid.distance(cell, goal) <= 7:
				best = cell
	return best


## The cell on dry land closest to something that swims.
func _shore(map: HexMap, goal: Vector2i) -> Vector2i:
	var entry: Vector2i = HexMap.to_cell((map.def["entries"] as Dictionary).values()[0])
	for radius: int in range(1, 12):
		for x: int in range(goal.x - radius, goal.x + radius + 1):
			for y: int in range(goal.y - radius, goal.y + radius + 1):
				var cell: Vector2i = Vector2i(x, y)
				if map.contains(cell) and not map.blocked(cell) and not map.path_beside(entry, cell, [] as Array[Vector2i]).is_empty():
					return cell
	return entry


func _fight(state: GameState, _index: int, enemies: Dictionary) -> Dictionary:
	var map: HexMap = enemies["map"]
	var hero: Unit = state.make_hero_unit()
	hero.cell = map.free_cell_near(enemies["from"], _cells(enemies["units"]))
	hero.loaded = int(hero.weapon.get("magazine", 0))
	var fighting: Array[Unit] = [hero]
	fighting.append_array(enemies["units"])
	for id: String in state.companions:
		var friend: Unit = Unit.from_type(id)
		friend.side = Unit.Team.PARTY
		Company.prepare(state, friend)
		friend.hp = friend.max_hp
		friend.cell = map.free_cell_near(hero.cell, _cells(fighting))
		fighting.append(friend)
	var battle: Battle = Battle.new(map, hero, fighting, [] as Array[Unit])
	battle.difficulty = _difficulty
	battle.start(hero)
	var guard: int = 0
	var turns: int = 0
	var last: Unit = null
	while not battle.finished() and guard < 4000:
		guard += 1
		var unit: Unit = battle.active()
		if unit == hero and last != hero:
			turns += 1
		last = unit
		if unit == hero and hero.hp < hero.max_hp * 0.45 and state.count("wundspray") > 0 and hero.ap >= Rules.ITEM_COST:
			hero.ap -= Rules.ITEM_COST
			state.add_item("wundspray", -1)
			hero.hp = mini(hero.max_hp, hero.hp + state.healing("wundspray"))
			continue
		_act(battle, unit)
	var won: bool = hero.alive() and battle.enemies_of(hero).is_empty()
	for enemy: Unit in enemies["units"]:
		if won or not enemy.alive():
			_take(state, enemy)
	state.hero["hp"] = maxi(1, hero.hp)
	return {"won": won, "life": float(maxi(0, hero.hp)) / hero.max_hp, "rounds": turns}


func _act(battle: Battle, unit: Unit) -> void:
	var plan: Dictionary = battle.decide(unit)
	if unit.is_hero and plan["do"] == "attack" and not plan["burst"]:
		plan["part"] = _weak_spot(battle, unit, plan["target"])
	match plan["do"]:
		"move":
			if not battle.step(unit, plan["to"]):
				battle.end_turn()
		"attack":
			var target: Unit = plan["target"]
			battle.attack(unit, target, plan["part"], plan["burst"])
			if not target.alive() and target.explodes > 0:
				battle.blast(target)
		"reload":
			battle.reload(unit, 99)
		"dive":
			unit.is_under = true
			battle.end_turn()
		"nest":
			Monster.nest(battle, unit, plan["body"])
		"build":
			Monster.build(unit, plan["body"])
		_:
			battle.end_turn()


## Anybody who has looked at an enemy once knows where it hurts.
func _weak_spot(battle: Battle, unit: Unit, target: Unit) -> String:
	var best: String = ""
	var worth: float = battle.chance(unit, target) * Monster.softness(target, "")
	for part: String in ["head", "legs"]:
		if battle.why_not(unit, target, part) == "" and battle.chance(unit, target, part) * Monster.softness(target, part) * 1.15 > worth:
			best = part
			worth = battle.chance(unit, target, part) * Monster.softness(target, part) * 1.15
	return best


## Experience and everything in the pockets. What is of no use is sold.
func _take(state: GameState, enemy: Unit) -> void:
	state.gain_xp(enemy.xp)
	for id: String in enemy.loot:
		var amount: int = int(enemy.loot[id])
		var item: Dictionary = Content.item(id)
		if id in ["pfandbon", "wundspray"] or item["type"] in ["weapon", "armor"] and state.count(id) == 0:
			state.add_item(id, amount)
		else:
			state.add_item("pfandbon", state.sell_price(id) * amount / 2)
