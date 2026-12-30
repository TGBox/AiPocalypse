class_name Battle
extends RefCounted

## Turn-based combat without any presentation. The world calls single actions
## and animates what they return.

const ACCEPTABLE_CHANCE: int = 30
const DISENGAGE_DISTANCE: int = 14
## Easier to hit from close up when somebody lies on the ground, harder from far away.
const DOWN_CLOSE_BONUS: int = 25
const DOWN_FAR_PENALTY: int = 10
const BLAST_REACH: int = 1
const METAL_ICONS: Array[String] = ["sword", "prod", "cleaver", "press"]
const LIGHTNING_DAMAGE: Vector2i = Vector2i(8, 16)
const CLEAR_DISTANCE: int = 3
const LAMP_REACH: int = 4
const AIMED_CHANCE: int = 55
const AIMED_SHARE: float = 0.3

var map: HexMap
var hero: Unit
var fighters: Array[Unit] = []
var bystanders: Array[Unit] = []
## Bodies that already lay here. Some monsters have plans for them.
var fallen: Array[Unit] = []
var order: Array[Unit] = []
var round_number: int = 1
## What happened between two turns: {unit, kind, amount}. Kinds: "bleed", "stand", "lightning"
## and those of Monster.
var events: Array[Dictionary] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

## One of Rules.DIFFICULTIES.
var difficulty: String = Rules.DEFAULT_DIFFICULTY

## Penalties for far shots. Lamps help against the dark, but not against fog.
var haze: int = 0
var darkness: int = 0
## Chance per round that lightning looks for somebody made of metal.
var lightning: int = 0

var _turn: int = 0
var _lamps: Array[Vector2i] = []


func _init(battle_map: HexMap, hero_unit: Unit, fighting: Array[Unit], watching: Array[Unit]) -> void:
	map = battle_map
	hero = hero_unit
	fighters = fighting
	bystanders = watching
	_lamps = battle_map.lamps()
	rng.randomize()


## Whoever attacks first also acts first, everyone else follows by sequence.
func start(first: Unit) -> void:
	order = fighters.duplicate()
	order.sort_custom(func(a: Unit, b: Unit) -> bool:
		if a == first or b == first:
			return a == first
		return a.sequence > b.sequence)
	_turn = 0
	_begin_turn()


func active() -> Unit:
	return order[_turn]


func enemies_of(unit: Unit) -> Array[Unit]:
	var out: Array[Unit] = []
	for other: Unit in fighters:
		if other.alive() and other.side != unit.side:
			out.append(other)
	return out


func occupied() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for unit: Unit in fighters + bystanders:
		if unit.alive():
			out.append(unit.cell)
	return out


func finished() -> bool:
	return not hero.alive() or enemies_of(hero).is_empty()


## The hero may leave combat as soon as nobody hostile is close or in sight.
func can_disengage() -> bool:
	for enemy: Unit in enemies_of(hero):
		if enemy.is_under:
			continue
		if HexGrid.distance(enemy.cell, hero.cell) < DISENGAGE_DISTANCE and map.sees(enemy.cell, hero.cell):
			return false
	return true


## A bystander who gets hurt takes sides.
func provoke(unit: Unit) -> void:
	if unit in bystanders and unit.alive():
		bystanders.erase(unit)
		unit.side = Unit.Team.HOSTILE
		fighters.append(unit)
		order.append(unit)


func end_turn() -> void:
	Monster.end_turn(self, active())
	if finished():
		return
	for i: int in order.size() * 3:
		_turn += 1
		if _turn >= order.size():
			_turn = 0
			round_number += 1
			_strike_lightning()
		if not active().alive():
			continue
		if active().turns_lost > 0:
			active().turns_lost -= 1
			continue
		if _bleed(active()):
			continue
		break
	_begin_turn()


## Machines attract it, and so do blades and prods.
func _strike_lightning() -> void:
	if lightning <= 0 or rng.randi_range(1, 100) > lightning:
		return
	var metal: Array[Unit] = fighters.filter(func(unit: Unit) -> bool: return unit.alive() and (unit.is_machine or not unit.uses_gun() and str(unit.weapon.get("icon", "")) in METAL_ICONS))
	if metal.is_empty():
		return
	var victim: Unit = metal[rng.randi_range(0, metal.size() - 1)]
	var damage: int = rng.randi_range(LIGHTNING_DAMAGE.x, LIGHTNING_DAMAGE.y)
	Monster.hurt(self, victim, mini(damage, victim.hp - 1) if victim.is_hero else damage)
	events.append({"unit": victim, "kind": "lightning", "amount": damage})


## What dark and fog add to the penalty of a far shot.
func gloom(attacker: Unit, target: Unit) -> int:
	if not attacker.uses_gun() or HexGrid.distance(attacker.cell, target.cell) <= CLEAR_DISTANCE:
		return 0
	var lit: bool = _lamps.any(func(lamp: Vector2i) -> bool: return HexGrid.distance(lamp, target.cell) <= LAMP_REACH)
	return haze + (0 if lit else darkness)


## Returns true if the wounded did not make it.
func _bleed(unit: Unit) -> bool:
	if unit.bleeding <= 0:
		return false
	unit.bleeding -= 1
	Monster.hurt(self, unit, Wounds.BLEEDING_DAMAGE)
	events.append({"unit": unit, "kind": "bleed", "amount": Wounds.BLEEDING_DAMAGE})
	return not unit.alive()


func _begin_turn() -> void:
	var unit: Unit = active()
	unit.ap = unit.max_ap - unit.stunned_ap
	unit.stunned_ap = 0
	if unit.down:
		unit.down = false
		unit.ap -= Wounds.GETTING_UP
		events.append({"unit": unit, "kind": "stand", "amount": 0})
	unit.ap = maxi(0, unit.ap)
	Monster.begin_turn(self, unit)


## Everybody close to a bursting machine gets hurt. Returns {unit, damage} for each of them.
func blast(center: Unit) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for unit: Unit in fighters + bystanders:
		if unit != center and unit.alive() and HexGrid.distance(unit.cell, center.cell) <= BLAST_REACH:
			var damage: int = Rules.damage_after_armor(center.explodes + rng.randi_range(-2, 3), unit.armor)
			Monster.hurt(self, unit, damage)
			out.append({"unit": unit, "damage": damage})
	return out


func step(unit: Unit, to: Vector2i) -> bool:
	if unit.ap < unit.step_cost() or HexGrid.distance(unit.cell, to) != 1:
		return false
	if not Monster.can_enter(map, unit, to) or to in occupied():
		return false
	unit.ap -= unit.step_cost()
	unit.face(to)
	unit.cell = to
	return true


static func attack_cost(unit: Unit, part: String, burst: bool) -> int:
	if burst:
		return int(unit.weapon["burst"]["ap"])
	return int(unit.weapon.get("ap", 4)) + (Rules.AIM_COST if part != "" else 0)


## Empty text if the attack is possible, otherwise the reason why it is not.
func why_not(attacker: Unit, target: Unit, part: String = "", burst: bool = false) -> String:
	var distance: int = HexGrid.distance(attacker.cell, target.cell)
	if target.is_under:
		return Language.t("Unter Wasser")
	if attacker.uses_gun():
		var shots: int = int(attacker.weapon["burst"]["shots"]) if burst else 1
		if attacker.loaded < shots:
			return Language.t("Magazin leer")
		if distance > attacker.reach() * 2:
			return Language.t("Außer Reichweite")
		if not map.sees(attacker.cell, target.cell):
			return Language.t("Keine Sichtlinie")
	elif distance > attacker.reach():
		return Language.t("Zu weit weg")
	if attacker.ap < attack_cost(attacker, part, burst):
		return Language.t("Zu wenig Aktionspunkte")
	return ""


func chance(attacker: Unit, target: Unit, part: String = "", burst: bool = false) -> int:
	var penalty: int = -int(Rules.DIFFICULTIES[difficulty]["aim"]) if attacker.side == Unit.Team.HOSTILE else 0
	if part != "":
		penalty += int(Rules.BODY_PARTS[part]["penalty"])
		if not attacker.uses_gun():
			penalty = floori(penalty / 2.0)
	if attacker.arms_crippled:
		penalty += Rules.CRIPPLED_ARM_PENALTY
	if attacker.blinded:
		penalty += 30
	if burst:
		penalty += int(attacker.weapon["burst"].get("penalty", 10))
	var cover: int = map.cover(attacker.cell, target.cell) if attacker.uses_gun() else 0
	var distance: int = HexGrid.distance(attacker.cell, target.cell)
	if target.down:
		penalty += -DOWN_CLOSE_BONUS if distance <= 2 else DOWN_FAR_PENALTY
	penalty += gloom(attacker, target)
	return Rules.hit_chance(attacker.skill(), attacker.weapon, distance, target.evasion, cover, penalty)


## Result: {hits, shots, damage, critical, wound, fumble, chance}. The wound comes from data/wounds.json.
func attack(attacker: Unit, target: Unit, part: String = "", burst: bool = false) -> Dictionary:
	if why_not(attacker, target, part, burst) != "":
		return {}
	var needed: int = chance(attacker, target, part, burst)
	var shots: int = int(attacker.weapon["burst"]["shots"]) if burst else 1
	attacker.ap -= attack_cost(attacker, part, burst)
	attacker.face(target.cell)
	if attacker.uses_gun():
		attacker.loaded -= shots
	var result: Dictionary = {
		"hits": 0, "shots": shots, "damage": 0, "critical": false,
		"wound": {}, "fumble": false, "chance": needed, "part": part,
	}
	for i: int in shots:
		var roll: int = rng.randi_range(1, 100)
		if roll <= needed:
			_hit(attacker, target, part, result)
		elif roll >= 98 and attacker.luck < 9 and i == 0:
			result["fumble"] = true
			attacker.ap = 0
	Monster.hurt(self, target, target.hp if result.get("deadly", false) else int(result["damage"]), part)
	if int(result["damage"]) > 0:
		Monster.after_hit(self, attacker, target, result)
	return result


func _hit(attacker: Unit, target: Unit, part: String, result: Dictionary) -> void:
	result["hits"] = int(result["hits"]) + 1
	var weapon: Dictionary = attacker.weapon
	var rolled: int = rng.randi_range(int(weapon["min"]), int(weapon["max"])) + attacker.edge
	var crit_chance: int = attacker.luck + attacker.crit_bonus + int(weapon.get("crit", 0))
	if part != "":
		crit_chance += int(Rules.BODY_PARTS[part]["crit"])
	var armor: Dictionary = target.armor
	if rng.randi_range(1, 100) <= crit_chance:
		result["critical"] = true
		var wound: Dictionary = Wounds.pick(part, rng.randi_range(1, 100) + attacker.luck + attacker.crit_bonus)
		rolled = roundi(rolled * float(wound["factor"]))
		armor = {"block": 0, "absorb": floori(int(armor.get("absorb", 0)) / 2.0)}
		if Monster.feels(target, wound, part):
			result["wound"] = wound
			result["deadly"] = Wounds.inflict(target, wound) or result.get("deadly", false)
	elif weapon.get("ignores_armor", false) and target.is_machine:
		armor = {}
	if attacker.side == Unit.Team.HOSTILE:
		rolled = roundi(rolled * float(Rules.DIFFICULTIES[difficulty]["damage"]))
	result["damage"] = int(result["damage"]) + roundi(Rules.damage_after_armor(rolled, armor) * Monster.softness(target, part))


func reload(unit: Unit, available: int) -> int:
	var missing: int = int(unit.weapon.get("magazine", 0)) - unit.loaded
	var taken: int = mini(missing, available)
	if unit.ap < unit.reload_cost or taken <= 0:
		return 0
	unit.ap -= unit.reload_cost
	unit.loaded += taken
	return taken


## Next single action of a computer-controlled fighter.
## {"do": "attack"|"move"|"reload"|"wait", ...}. An attack may name a body part.
func decide(unit: Unit) -> Dictionary:
	var target: Unit = _pick_target(unit)
	if target == null:
		return {"do": "wait"}
	var habit: Dictionary = Monster.decide(self, unit, target)
	if not habit.is_empty():
		return habit
	if unit.flees and float(unit.hp) / unit.max_hp < unit.flee_share:
		return _flee(unit, target)
	if unit.uses_gun() and unit.loaded <= 0:
		return {"do": "reload"} if unit.ap >= unit.reload_cost else {"do": "wait"}
	var burst: bool = unit.weapon.has("burst") and HexGrid.distance(unit.cell, target.cell) <= 5 \
		and why_not(unit, target, "", true) == ""
	if why_not(unit, target, "", burst) == "":
		if chance(unit, target, "", burst) >= ACCEPTABLE_CHANCE or unit.ap <= attack_cost(unit, "", burst):
			return {"do": "attack", "target": target, "burst": burst, "part": "" if burst else _pick_part(unit, target)}
		var closer: Dictionary = _approach(unit, target)
		if closer["do"] == "move":
			return closer
		return {"do": "attack", "target": target, "burst": burst, "part": ""}
	if unit.uses_gun() and map.sees(unit.cell, target.cell) and HexGrid.distance(unit.cell, target.cell) <= unit.reach():
		return {"do": "wait"}
	return _approach(unit, target)


## Good shots sometimes aim at something that hurts.
func _pick_part(unit: Unit, target: Unit) -> String:
	if rng.randf() > AIMED_SHARE:
		return ""
	var part: String = ["legs", "arms", "head", "groin"][rng.randi_range(0, 3)]
	return part if why_not(unit, target, part) == "" and chance(unit, target, part) >= AIMED_CHANCE else ""


func _pick_target(unit: Unit) -> Unit:
	var best: Unit = null
	var best_score: float = INF
	for enemy: Unit in enemies_of(unit):
		var score: float = HexGrid.distance(unit.cell, enemy.cell)
		if not map.sees(unit.cell, enemy.cell):
			score += 8.0
		score += 3.0 * enemy.hp / enemy.max_hp
		if score < best_score:
			best_score = score
			best = enemy
	return best


func _approach(unit: Unit, target: Unit) -> Dictionary:
	if unit.ap < unit.step_cost() or HexGrid.distance(unit.cell, target.cell) <= 1:
		return {"do": "wait"}
	var route: Array[Vector2i] = map.path_beside(unit.cell, target.cell, occupied())
	return {"do": "wait"} if route.is_empty() else {"do": "move", "to": route[0]}


func _flee(unit: Unit, threat: Unit) -> Dictionary:
	if unit.ap < unit.step_cost():
		return {"do": "wait"}
	var best: Vector2i = unit.cell
	for cell: Vector2i in HexGrid.neighbors(unit.cell):
		if map.contains(cell) and not map.blocked(cell) and not cell in occupied():
			if HexGrid.distance(cell, threat.cell) > HexGrid.distance(best, threat.cell):
				best = cell
	return {"do": "wait"} if best == unit.cell else {"do": "move", "to": best}
