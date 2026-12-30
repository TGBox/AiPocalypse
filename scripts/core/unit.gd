class_name Unit
extends RefCounted

## A figure on the map: the hero, a companion, a citizen or a machine.

enum Team { PARTY, NEUTRAL, HOSTILE }

## Share of life left after being knocked out.
const COME_ROUND_SHARE: float = 0.35

var id: String = ""
var type: String = ""
var name: String = ""
var side: Team = Team.NEUTRAL
var group: String = ""
var faction: String = ""
var dialog: String = ""
var is_hero: bool = false
var is_machine: bool = false
## Fights on the side of the hero for once, but does not come along.
var is_guest: bool = false
## Never dies and cannot be attacked. Gets knocked out at worst and stands up after the fight.
var is_spared: bool = false
## Comes running when somebody is attacked or robbed.
var is_guard: bool = false
## Nobody presses charges for them.
var is_outlaw: bool = false
## Animals and the like, who see everything and tell nothing.
var is_mute: bool = false
var cell: Vector2i = Vector2i.ZERO
var home: Vector2i = Vector2i.ZERO
## On the way back to that place.
var homeward: bool = false
## On the way out of the map, because the day goes on somewhere else.
var is_leaving: bool = false
## Lies there and hears nothing until somebody speaks up.
var is_asleep: bool = false
var facing: int = 0
var look: Dictionary = {}
var barks: Array = []

var hp: int = 1
var max_hp: int = 1
var ap: int = 0
var max_ap: int = 0
var sequence: int = 0
var perception: int = 5
var evasion: int = 0
var luck: int = 5
var crit_bonus: int = 0
## Added to every hit, because somebody has worked on the weapon.
var edge: int = 0
var medicine: int = 0
var guns: int = 30
var melee: int = 30
var armor: Dictionary = {}
var weapon_id: String = ""
var weapon: Dictionary = {}
var loaded: int = 0
var reload_cost: int = Rules.RELOAD_COST
var wanders: bool = false
var flees: bool = false
## Share of life below which somebody who flees starts running.
var flee_share: float = 0.25
var xp: int = 0
var loot: Dictionary = {}

var arms_crippled: bool = false
var legs_crippled: bool = false
var blinded: bool = false
var turns_lost: int = 0
## Turns that still cost life because something drips.
var bleeding: int = 0
## Lying on the ground, has to get up first.
var down: bool = false
## Action points missing at the start of the next turn.
var stunned_ap: int = 0
var lost_weapon: String = ""
## What makes a monster fight differently, see "nature" in data/units.json and core/monster.gd.
var nature: Dictionary = {}
## Heads that have already given up, for those who have several.
var heads_lost: int = 0
## Dead, but has not noticed yet. Falls over at the end of the next turn.
var is_late: bool = false
## Below the water, where nothing reaches it.
var is_under: bool = false
## Something has already helped itself to this body.
var is_used: bool = false
## Has lost its shell.
var is_bare: bool = false
## Damage to everybody next to this unit when it breaks.
var explodes: int = 0


static func from_type(unit_type: String) -> Unit:
	var data: Dictionary = Content.unit(unit_type)
	var unit: Unit = Unit.new()
	unit.type = unit_type
	unit.name = data.get("name", unit_type)
	unit.dialog = data.get("dialog", "")
	unit.faction = data.get("faction", "")
	unit.is_machine = data.get("machine", false)
	unit.is_spared = data.get("spared", false)
	unit.is_guard = data.get("guard", false)
	unit.is_outlaw = data.get("outlaw", false)
	unit.is_mute = data.get("mute", false)
	unit.look = data.get("look", {})
	unit.barks = data.get("barks", [])
	unit.max_hp = int(data.get("hp", 25))
	unit.hp = unit.max_hp
	unit.max_ap = int(data.get("ap", 7))
	unit.perception = int(data.get("perception", 5))
	unit.sequence = Rules.sequence(unit.perception)
	unit.evasion = int(data.get("evasion", 5))
	unit.luck = int(data.get("luck", 4))
	unit.guns = int(data.get("skill", 40))
	unit.melee = unit.guns
	unit.armor = data.get("armor", {})
	unit.wanders = data.get("wanders", false)
	unit.flees = data.get("flees", false)
	unit.xp = int(data.get("xp", 0))
	unit.loot = data.get("loot", {})
	unit.explodes = int(data.get("explodes", 0))
	unit.nature = data.get("nature", {})
	unit.is_under = unit.nature.get("swims", false)
	unit.equip(data.get("weapon", "fists"))
	unit.loaded = int(unit.weapon.get("magazine", 0))
	return unit


func alive() -> bool:
	return hp > 0


## Somebody who was only knocked out gets up again.
func come_round() -> void:
	hp = maxi(1, ceili(max_hp * COME_ROUND_SHARE))
	reset_conditions()


func equip(id_of_weapon: String) -> void:
	weapon_id = id_of_weapon
	weapon = Content.item(id_of_weapon)


func uses_gun() -> bool:
	return weapon.get("kind", "melee") == "gun"


func skill() -> int:
	return guns if uses_gun() else melee


func reach() -> int:
	return int(weapon.get("range", 1))


func step_cost() -> int:
	return 2 if legs_crippled else 1


func reset_conditions() -> void:
	arms_crippled = false
	legs_crippled = false
	blinded = false
	turns_lost = 0
	bleeding = 0
	down = false
	stunned_ap = 0
	if lost_weapon != "":
		equip(lost_weapon)
		lost_weapon = ""


func face(target: Vector2i) -> void:
	var direction: Vector2 = HexGrid.flat(Vector2(target - cell))
	if direction.is_zero_approx():
		return
	var best: float = -INF
	for i: int in HexGrid.DIRECTIONS.size():
		var match_value: float = HexGrid.flat(Vector2(HexGrid.DIRECTIONS[i])).normalized().dot(direction.normalized())
		if match_value > best:
			best = match_value
			facing = i
