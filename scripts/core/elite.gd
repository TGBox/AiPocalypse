class_name Elite
extends RefCounted

## Stronger versions of the enemies, for heroes who have seen a lot. They are older, larger or in a bad
## mood, which is worth more. The kinds are described in data/elites.json.

## Enemies worth more than this are something special already.
const MOST_XP: int = 200
const MOST_LIKELY: int = 42


static func data() -> Dictionary:
	return Content.load_file("elites")


## Whether an ordinary enemy turns out to be one of the stronger kind, decided once and for all by "key".
static func meet(state: GameState, unit: Unit, key: String) -> void:
	if unit.side != Unit.Team.HOSTILE or unit.dialog != "" or unit.is_guard or unit.xp <= 0 or unit.xp > MOST_XP or state.level() < int(data()["from"]):
		return
	if not Chance.hits(state, "elite/" + key, chance(state.level())):
		return
	var kinds: Array = (data()["kinds"] as Dictionary).keys()
	strengthen(unit, kinds[Chance.roll(state, "elite_art/" + key) % kinds.size()])


## In percent, grows with the level of the hero.
static func chance(level: int) -> int:
	return clampi((level - int(data()["from"]) + 2) * 5, 0, MOST_LIKELY)


static func strengthen(unit: Unit, kind: String, title: String = "") -> void:
	var how: Dictionary = data()["kinds"][kind]
	unit.name = title if title != "" else str(how["name"]) % unit.name
	unit.max_hp = roundi(unit.max_hp * float(how["life"]))
	unit.hp = unit.max_hp
	unit.guns += int(how["skill"])
	unit.melee += int(how["skill"])
	unit.edge += int(how["edge"])
	unit.xp = roundi(unit.xp * float(how["xp"]))
	unit.look = unit.look.duplicate(true)
	var skin: String = "coat" if unit.look.get("kind", "person") == "person" else "color"
	unit.look[skin] = "#" + Color(str(unit.look.get(skin, "#808080"))).lerp(Color(str(how["tint"])), 0.5).to_html(false)
	unit.look["size"] = float(unit.look.get("size", 1.0)) * float(how["size"])


## Somebody with a price on the head grows with the hero, so that a bounty is never a stroll.
static func grow(unit: Unit, level: int) -> void:
	unit.max_hp = roundi(unit.max_hp * (1.0 + 0.09 * level)) + 4 * level
	unit.hp = unit.max_hp
	unit.guns += level
	unit.melee += level
	unit.edge += level / 4
	unit.xp = maxi(unit.xp, 60) + 12 * level
