class_name Monster
extends RefCounted

## What the creatures do that SPATZ made by taking requests too literally. Every habit is an entry
## of "nature" in data/units.json, so that any unit can have it:
## "heads"    list of {"weapon"}. When one head gives up, the next one takes over.
## "soft"     {part: factor} for places where hits hurt more or less.
## "painless" wounds change nothing, only arms, legs and head still count.
## "late"     goes on for one more turn after dying, unless the head was hit.
## "swims"    lives in water and dives when nobody is close. "wakes" is how close that is.
## "drags"    pulls whoever it hits one step closer, and under once there is no step left.
## "nests"    crawls into a body and gets up as this type of unit.
## "builds"   life it gains from a body next to it.
## "sheds"    share of life below which the shell falls off.
## "far"      weapon for those who keep their distance.

const NEST_COST: int = 3
const BUILD_COST: int = 3
## How far he walks for material.
const BUILD_DETOUR: int = 8
const BUILDS_BELOW: float = 0.75
const QUARREL_CHANCE: int = 22
const UNDER_LOSS: int = 3
const BARE_AP: int = 2
## A body has to be this much closer than the enemy to be the better idea.
const BODY_DETOUR: int = 3


static func can_enter(map: HexMap, unit: Unit, cell: Vector2i) -> bool:
	return map.is_water(cell) if unit.nature.get("swims", false) else not map.blocked(cell)


static func heads_left(unit: Unit) -> int:
	return (unit.nature.get("heads", []) as Array).size() - unit.heads_lost


static func softness(unit: Unit, part: String) -> float:
	return float((unit.nature.get("soft", {}) as Dictionary).get(part if part != "" else "torso", 1.0))


## Whether a wound still means something to somebody whose pain has been switched off.
static func feels(unit: Unit, _wound: Dictionary, part: String) -> bool:
	return not unit.nature.get("painless", false) or part in ["head", "arms", "legs"]


## Every loss of life in a fight comes through here.
static func hurt(battle: Battle, unit: Unit, damage: int, part: String = "") -> void:
	unit.hp = maxi(0, unit.hp - damage)
	if unit.hp > 0:
		if unit.nature.has("sheds") and not unit.is_bare and unit.hp <= unit.max_hp * float(unit.nature["sheds"]):
			_shed(battle, unit)
		return
	if heads_left(unit) > 1:
		_next_head(battle, unit)
	elif unit.nature.get("late", false) and part != "head" and not unit.is_late:
		unit.is_late = true
		unit.hp = 1
		battle.events.append({"unit": unit, "kind": "late", "amount": 0})


static func _next_head(battle: Battle, unit: Unit) -> void:
	unit.heads_lost += 1
	unit.hp = unit.max_hp
	unit.reset_conditions()
	unit.look = unit.look.duplicate()
	unit.look["lost"] = unit.heads_lost
	unit.equip(str(unit.nature["heads"][unit.heads_lost]["weapon"]))
	battle.events.append({"unit": unit, "kind": "head", "amount": heads_left(unit)})


static func _shed(battle: Battle, unit: Unit) -> void:
	unit.is_bare = true
	unit.armor = {}
	unit.max_ap += BARE_AP
	unit.look = unit.look.duplicate()
	unit.look["bare"] = true
	battle.events.append({"unit": unit, "kind": "shed", "amount": 0})


static func begin_turn(battle: Battle, unit: Unit) -> void:
	unit.is_under = false
	if heads_left(unit) > 1 and battle.rng.randi_range(1, 100) <= QUARREL_CHANCE:
		unit.ap = floori(unit.ap / 2.0)
		battle.events.append({"unit": unit, "kind": "quarrel", "amount": 0})


static func end_turn(battle: Battle, unit: Unit) -> void:
	if unit.is_late and unit.alive():
		unit.hp = 0
		battle.events.append({"unit": unit, "kind": "notices", "amount": 0})


## The victim comes closer, whether it wants to or not.
static func after_hit(battle: Battle, attacker: Unit, target: Unit, result: Dictionary) -> void:
	if not attacker.nature.get("drags", false) or not target.alive():
		return
	var distance: int = HexGrid.distance(attacker.cell, target.cell)
	var at_the_edge: bool = distance <= 1
	for cell: Vector2i in HexGrid.neighbors(target.cell):
		if HexGrid.distance(cell, attacker.cell) >= distance:
			continue
		at_the_edge = at_the_edge or battle.map.is_water(cell)
		if not battle.map.blocked(cell) and not cell in battle.occupied():
			target.cell = cell
			result["pulled"] = true
			battle.events.append({"unit": target, "kind": "pulled", "amount": 0})
			return
	if at_the_edge:
		target.stunned_ap = maxi(target.stunned_ap, UNDER_LOSS)
		battle.events.append({"unit": target, "kind": "under", "amount": 0})


## What a creature would rather do than fight like everybody else. Empty if nothing comes to its mind.
## {"do": "move"|"nest"|"build"|"dive"|"wait", ...}
static func decide(battle: Battle, unit: Unit, target: Unit) -> Dictionary:
	if unit.nature.has("far"):
		_choose_weapon(battle, unit, target)
	if unit.nature.get("swims", false):
		return _swim(battle, unit, target)
	if unit.nature.has("nests"):
		return _look_for_body(battle, unit, target)
	if unit.nature.has("builds") and unit.ap >= BUILD_COST and unit.hp < unit.max_hp * BUILDS_BELOW:
		var body: Unit = closest_body(battle, unit)
		var distance: int = HexGrid.distance(unit.cell, body.cell) if body != null else 99
		if distance <= 1:
			return {"do": "build", "body": body}
		if distance <= BUILD_DETOUR and unit.ap >= unit.step_cost() + BUILD_COST:
			var route: Array[Vector2i] = battle.map.path_beside(unit.cell, body.cell, battle.occupied())
			if not route.is_empty():
				return {"do": "move", "to": route[0]}
	return {}


static func _choose_weapon(battle: Battle, unit: Unit, target: Unit) -> void:
	var near: String = str(Content.unit(unit.type).get("weapon", "fists"))
	var is_far: bool = HexGrid.distance(unit.cell, target.cell) > 2 and battle.map.sees(unit.cell, target.cell)
	var wanted: String = str(unit.nature["far"]) if is_far else near
	if unit.weapon_id != wanted and unit.lost_weapon == "":
		unit.equip(wanted)
		unit.loaded = int(unit.weapon.get("magazine", 0))


static func _swim(battle: Battle, unit: Unit, target: Unit) -> Dictionary:
	if battle.why_not(unit, target) == "":
		return {}
	var distance: int = HexGrid.distance(unit.cell, target.cell)
	if distance > unit.reach() and unit.ap >= unit.step_cost():
		for cell: Vector2i in HexGrid.neighbors(unit.cell):
			if HexGrid.distance(cell, target.cell) < distance and can_enter(battle.map, unit, cell) and not cell in battle.occupied():
				return {"do": "move", "to": cell}
	return {"do": "dive"} if distance > unit.reach() else {"do": "wait"}


static func _look_for_body(battle: Battle, unit: Unit, target: Unit) -> Dictionary:
	var body: Unit = closest_body(battle, unit)
	if body == null:
		return {}
	var distance: int = HexGrid.distance(unit.cell, body.cell)
	if distance <= 1:
		return {"do": "nest", "body": body} if unit.ap >= NEST_COST else {"do": "wait"}
	if distance > HexGrid.distance(unit.cell, target.cell) + BODY_DETOUR or unit.ap < unit.step_cost():
		return {}
	var route: Array[Vector2i] = battle.map.path_beside(unit.cell, body.cell, battle.occupied())
	return {} if route.is_empty() else {"do": "move", "to": route[0]}


## Machines are of no use, and neither is a body that somebody else has been in.
static func closest_body(battle: Battle, unit: Unit) -> Unit:
	var best: Unit = null
	for body: Unit in battle.fighters + battle.bystanders + battle.fallen:
		if body.alive() or body.is_used or body.is_machine or body.is_spared or body.is_hero or str(body.look.get("kind", "person")) != "person":
			continue
		if best == null or HexGrid.distance(unit.cell, body.cell) < HexGrid.distance(unit.cell, best.cell):
			best = body
	return best


## The guest moves in and the body gets up. Returns whoever is standing there now.
static func nest(battle: Battle, unit: Unit, body: Unit) -> Unit:
	var host: Unit = Unit.from_type(str(unit.nature["nests"]))
	host.id = unit.id + "_wirt"
	host.group = unit.group
	host.side = unit.side
	host.name = host.name % body.name
	host.look = body.look.duplicate()
	host.look["rider"] = true
	host.cell = body.cell if not body.cell in battle.occupied() else battle.map.free_cell_near(body.cell, battle.occupied())
	host.home = host.cell
	host.turns_lost = 1
	host.is_used = true # Once it falls, the body lies there again, and nobody moves in twice.
	body.is_used = true
	unit.is_used = true
	unit.xp = 0
	unit.hp = 0
	battle.fighters.append(host)
	battle.order.append(host)
	return host


static func build(unit: Unit, body: Unit) -> int:
	var before: int = unit.hp
	unit.ap -= BUILD_COST
	body.is_used = true
	unit.hp = mini(unit.max_hp, unit.hp + int(unit.nature["builds"]))
	return unit.hp - before
