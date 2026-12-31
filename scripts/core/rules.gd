class_name Rules
extends RefCounted

## All formulas of the rule set. Stateless so that every number can be tested.

const WEAKENED_LIFE: float = 0.7
const ATTRIBUTES: Dictionary = {
	"strength": {"name": "Kraft", "text": "Lebenspunkte, Traglast, Nahkampf. Wer viel davon hat, muss bei jedem Umzug helfen."},
	"agility": {"name": "Geschick", "text": "Aktionspunkte, Ausweichen, Schusswaffen. Hilft auch beim Balancieren von Kaffee."},
	"perception": {"name": "Wahrnehmung", "text": "Reichweite, Reihenfolge im Kampf, Elektronik. Du liest das Kleingedruckte."},
	"intellect": {"name": "Verstand", "text": "Fertigkeitspunkte je Stufe, Mechanik, Hochstapeln. Macht einsam und den Doktor neugierig."},
	"presence": {"name": "Auftreten", "text": "Überreden, Feilschen, Zahl der Begleiter. Der feste Händedruck unter den Werten."},
	"luck": {"name": "Dusel", "text": "Kritische Treffer und warum der Ziegel immer den Nebenmann trifft."},
}
const SKILLS: Dictionary = {
	"guns": {"name": "Schusswaffen", "from": ["agility", "perception"], "text": "Alles, was vorne lauter ist als hinten."},
	"melee": {"name": "Nahkampf", "from": ["strength", "agility"], "text": "Besen, Fäuste, Spätzlepressen. Man lernt die Leute näher kennen."},
	"sneak": {"name": "Schleichen", "from": ["agility", "luck"], "text": "Maschinen bemerken dich später. Tote gar nicht."},
	"mechanics": {"name": "Mechanik", "from": ["strength", "intellect"], "text": "Pumpen, Prothesen, Dinge mit Schrauben."},
	"locks": {"name": "Schlossknacken", "from": ["agility", "perception"], "text": "Türen, Truhen und fremde Taschen. Alles, was jemand aus gutem Grund zugemacht hat."},
	"electronics": {"name": "Elektronik", "from": ["perception", "intellect"], "text": "Dinge ohne Schrauben."},
	"medicine": {"name": "Medizin", "from": ["intellect", "perception"], "text": "Wundspray wirkt stärker. Du weißt, welche Organe man doppelt hat."},
	"speech": {"name": "Überreden", "from": ["presence", "perception"], "text": "Menschen und Maschinen zu Dingen bewegen, die ihnen nicht nützen."},
	"barter": {"name": "Feilschen", "from": ["presence", "luck"], "text": "Bessere Preise. Im Schwäbischen eine Kampfkunst."},
	"office": {"name": "Hochstapeln", "from": ["intellect", "presence"], "text": "Als Arzt, Priester oder Leiche durchgehen. Notfalls alles gleichzeitig."},
	"survival": {"name": "Überleben", "from": ["strength", "perception"], "text": "Begegnungen unterwegs vermeiden. Riechen, wer hier schon wen gegessen hat."},
}

## Bonuses that belong to neither an attribute nor a skill.
const EFFECT_NAMES: Dictionary = {
	"crit": " % kritische Treffer", "absorb": " % Panzerung", "sequence": "Reihenfolge im Kampf",
	"ap": "Aktionspunkt", "hp": "Trefferpunkte", "points": "Punkte je Stufe",
	"lock_ease": "° Spiel im Schloss", "pick_care": " % haltbarere Dietriche", "pocket": " % beim Taschendiebstahl",
	"evasion": "Ausweichen", "block": "abgeprallter Schaden", "carry": "Kilo Traglast",
	"discount": " % Nachlass", "travel": " % kürzere Wege",
}
## Bonuses that are simply there or not.
const EFFECT_SWITCHES: Dictionary = {
	"drama": "Blutigere Tode", "food": "Essen heilt doppelt", "fast_reload": "Schnelleres Nachladen",
}

const ATTRIBUTE_BASE: int = 5
const ATTRIBUTE_MIN: int = 1
const ATTRIBUTE_MAX: int = 10
const ATTRIBUTE_POINTS: int = 5
const TAG_COUNT: int = 3
const TAG_BONUS: int = 20
const TRAIT_MAX: int = 2
const SKILL_MAX: int = 120
const LEVELS_PER_PERK: int = 2

const RELOAD_COST: int = 2
const ITEM_COST: int = 2
const AIM_COST: int = 1
const MAX_CHANCE: int = 95
const MIN_CHANCE: int = 5
const DISTANCE_PENALTY: int = 2
const FAR_PENALTY: int = 8
const CRIPPLED_ARM_PENALTY: int = 25
const HALF_COVER: int = 20
const FULL_COVER: int = 40
const POINT_BLANK_BONUS: int = 5
## Below the best possible buying price, so nobody gets rich by trading in circles.
const MAX_SELL_SHARE: float = 0.55

## How merciful the enemies are: percent added to their aim, factors for damage and life.
const DIFFICULTIES: Dictionary = {
	"easy": {"name": "Gnädig", "text": "Gegner zielen, als täten sie es ungern. Für alle, die wegen der Geschichte hier sind.", "aim": -15, "damage": 0.65, "life": 0.8},
	"normal": {"name": "Ulmer Durchschnitt", "text": "Fair. Man stirbt, aber man versteht hinterher, warum.", "aim": -6, "damage": 0.88, "life": 1.0},
	"hard": {"name": "Schmerzhaft ehrlich", "text": "Gegner treffen besser, halten mehr aus und meinen es persönlich.", "aim": 6, "damage": 1.18, "life": 1.18, "season": 0.5},
}
const DEFAULT_DIFFICULTY: String = "normal"

## Body parts for called shots: chance penalty and critical bonus.
const BODY_PARTS: Dictionary = {
	"torso": {"penalty": 0, "crit": 5, "person": "Rumpf", "machine": "Gehäuse"},
	"head": {"penalty": 35, "crit": 30, "person": "Kopf", "machine": "Sensorkopf"},
	"arms": {"penalty": 25, "crit": 15, "person": "Arme", "machine": "Greifarme"},
	"legs": {"penalty": 15, "crit": 15, "person": "Beine", "machine": "Fahrwerk"},
	"groin": {"penalty": 25, "crit": 25, "person": "Weichteile", "machine": "Netzteil"},
}


## Points only go up to ATTRIBUTE_MAX. What quirks add comes on top and may go beyond it.
static func attribute_with(bought: int, quirks: int) -> int:
	return maxi(bought + quirks, ATTRIBUTE_MIN)


static func base_skill(attributes: Dictionary, skill: String) -> int:
	var sources: Array = SKILLS[skill]["from"]
	return 5 + 3 * (int(attributes[sources[0]]) + int(attributes[sources[1]]))


## What a set of bonuses does, one entry each: {"text": "+15 Nahkampf", "good": true}.
static func effect_lines(effects: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for kind: String in effects:
		var amount: int = int(effects[kind])
		var target: String = kind.get_slice(":", 1)
		if EFFECT_SWITCHES.has(kind):
			out.append({"text": Language.t(EFFECT_SWITCHES[kind]), "good": true})
			continue
		var name: String = Language.t(EFFECT_NAMES.get(kind, ""))
		if kind.begins_with("skill:"):
			name = Language.t(SKILLS[target]["name"])
		elif kind.begins_with("attribute:"):
			name = Language.t(ATTRIBUTES[target]["name"])
		out.append({"text": "%s%d%s" % ["+" if amount > 0 else "−", absi(amount), name if name[0] in " °" else " " + name], "good": amount > 0})
	return out


static func effect_text(effects: Dictionary) -> String:
	return ", ".join(effect_lines(effects).map(func(line: Dictionary) -> String: return line["text"]))


static func max_hp(strength: int, level: int) -> int:
	return 18 + 3 * strength + (level - 1) * (3 + floori(strength / 3.0))


static func max_ap(agility: int) -> int:
	return 5 + floori(agility / 2.0)


static func sequence(perception: int) -> int:
	return 2 * perception


static func carry_limit(strength: int) -> int:
	return 12 + 4 * strength


static func points_per_level(intellect: int) -> int:
	return 6 + 2 * intellect


static func companion_limit(presence: int) -> int:
	return maxi(2, floori(presence / 3.0))


static func xp_for_level(level: int) -> int:
	return 50 * level * (level - 1)


static func level_for_xp(xp: int) -> int:
	var level: int = 1
	while xp >= xp_for_level(level + 1):
		level += 1
	return level


static func heal_amount(base: int, medicine: int) -> int:
	return base + floori(medicine / 8.0)


static func hit_chance(skill: int, weapon: Dictionary, distance: int, evasion: int, cover: int, penalty: int) -> int:
	var reach: int = int(weapon.get("range", 1))
	var value: int = skill + int(weapon.get("accuracy", 0)) - evasion - cover - penalty
	if weapon.get("kind", "melee") == "gun":
		value -= DISTANCE_PENALTY * maxi(0, distance - 2)
		value -= FAR_PENALTY * maxi(0, distance - reach)
		if distance <= 1:
			value += POINT_BLANK_BONUS
	return clampi(value, MIN_CHANCE, MAX_CHANCE)


## Makes an enemy tougher or weaker. Does nothing for people on the hero's side.
static func toughen(unit: Unit, difficulty: String) -> void:
	if unit.side == Unit.Team.PARTY:
		return
	unit.max_hp = maxi(1, roundi(unit.max_hp * float(DIFFICULTIES[difficulty]["life"])))
	unit.hp = unit.max_hp


## Takes a good part of the life and half of the armour, for enemies with a well-known fault.
static func weaken(unit: Unit) -> void:
	unit.max_hp = maxi(1, roundi(unit.max_hp * WEAKENED_LIFE))
	unit.hp = unit.max_hp
	unit.armor = {"block": floori(int(unit.armor.get("block", 0)) / 2.0), "absorb": floori(int(unit.armor.get("absorb", 0)) / 2.0)}


static func damage_after_armor(rolled: int, armor: Dictionary) -> int:
	var reduced: float = float(rolled - int(armor.get("block", 0)))
	reduced *= 1.0 - float(armor.get("absorb", 0)) / 100.0
	return maxi(0, roundi(reduced))


static func buy_price(value: int, barter: int, discount: int) -> int:
	return maxi(1, ceili(value * (1.7 - barter / 200.0) * (1.0 - discount / 100.0)))


static func sell_price(value: int, barter: int) -> int:
	return maxi(0, floori(value * minf(MAX_SELL_SHARE, 0.35 + barter / 300.0)))


static func spot_distance(perception: int, sneaking: bool, sneak: int, sight_loss: int = 0) -> int:
	var reach: int = 6 + floori(perception / 2.0) - sight_loss
	if sneaking:
		reach -= floori(sneak / 14.0)
	return maxi(1, reach)
