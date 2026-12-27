class_name Wounds
extends RefCounted

## What a lucky hit does to a body part. The gruesome details are in data/wounds.json.

const BLEEDING_DAMAGE: int = 2
const GETTING_UP: int = 3
## Injuries that stay with the hero after the fight.
const LASTING: Dictionary = {"arms": "arms", "legs": "legs", "blind": "head"}


## Severity runs from 1 to 100, luck pushes it higher. The last entry of a part is the worst.
static func pick(part: String, severity: int) -> Dictionary:
	var entries: Array = Content.load_file("wounds")["parts"][part if part != "" else "torso"]
	for entry: Dictionary in entries:
		if severity <= int(entry["upto"]):
			return entry
	return entries.back()


## Important people never die from a single unlucky hit, they get a chance to be helped.
static func is_protected(unit: Unit) -> bool:
	return unit.side == Unit.Team.PARTY or unit.dialog != ""


## Applies a wound and returns true if it kills on the spot.
static func inflict(unit: Unit, wound: Dictionary) -> bool:
	var deadly: bool = false
	for raw: Variant in wound["do"]:
		var part: PackedStringArray = str(raw).split(":")
		match part[0]:
			"lose":
				unit.turns_lost += int(part[1])
			"bleed":
				unit.bleeding = maxi(unit.bleeding, int(part[1]))
			"fall":
				unit.down = true
			"blind":
				unit.blinded = true
			"arms":
				unit.arms_crippled = true
			"legs":
				unit.legs_crippled = true
			"disarm":
				_disarm(unit)
			"kill":
				if is_protected(unit):
					unit.bleeding = maxi(unit.bleeding, 3)
					unit.down = true
				else:
					deadly = true
	return deadly


## The hero picks the weapon up again but loses time, everybody else goes on with bare hands.
static func _disarm(unit: Unit) -> void:
	if unit.weapon.get("natural", false) or unit.is_hero:
		unit.stunned_ap = maxi(unit.stunned_ap, 4)
		return
	unit.lost_weapon = unit.weapon_id
	unit.equip("fists")


## Injuries of the hero that outlast the fight.
static func lasting(unit: Unit) -> Array[String]:
	var out: Array[String] = []
	if unit.arms_crippled:
		out.append("arms")
	if unit.legs_crippled:
		out.append("legs")
	if unit.blinded:
		out.append("head")
	return out


static func describe(injuries: Array) -> String:
	var names: Dictionary = Content.load_file("wounds")["names"]
	return ", ".join(injuries.map(func(id: String) -> String: return names[id]))
