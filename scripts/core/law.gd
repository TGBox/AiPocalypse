class_name Law
extends RefCounted

## What belongs to whom, what the hero is wanted for, and what it costs to be forgiven.
## The areas and the words are in data/law.json. Every area remembers its own crimes.

const THEFT_SHARE: float = 1.5
const ASSAULT_FINE: int = 40
const MURDER_FINE: int = 150
const LONGEST_SERVICE: int = 5
## How far somebody notices a hand in the wrong place, on top of ordinary sight.
const NOSY: int = 2
## Shots carry further than a blow, and a blow from the shadows is hardly heard at all.
const GUN_NOISE: int = 16
const BLOW_NOISE: int = 6
const QUIET_NOISE: int = 2
const BRAVE_LIFE: int = 30


static func words() -> Dictionary:
	return Content.load_file("law")


## The area a map belongs to, or an empty text where nobody cares.
static func area_of(map_id: String) -> String:
	var areas: Dictionary = words()["areas"]
	for id: String in areas:
		if map_id in areas[id]["maps"]:
			return id
	return ""


## Where that is, as the beginning of a sentence.
static func place_text(area: String) -> String:
	var text: String = str((words()["areas"] as Dictionary).get(area, {}).get("in", ""))
	return text.left(1).to_upper() + text.substr(1)


## Type of the living owner of an object, or an empty text. The dead own nothing.
static func owner_of(state: GameState, object: Dictionary) -> String:
	var owner: String = str(object.get("owner", ""))
	return "" if owner == "" or state.flags.has(owner + "_tot") else owner


static func owner_name(owner: String) -> String:
	return str(Content.unit(owner).get("name", ""))


static func value_of(goods: Dictionary) -> int:
	var total: int = 0
	for id: String in goods:
		total += maxi(1, int(Content.item(id).get("value", 1))) * int(goods[id])
	return total


## What is missing in a container compared to before.
static func missing(before: Dictionary, after: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id: String in before:
		var gone: int = int(before[id]) - int(after.get(id, 0))
		if gone > 0:
			out[id] = gone
	return out


# --- Being wanted -------------------------------------------------------------

static func record(state: GameState, area: String) -> Dictionary:
	return state.wanted.get(area, {})


static func is_wanted(state: GameState, area: String) -> bool:
	return state.wanted.has(area)


## Kind is "theft" with the value of the goods, "assault" or "murder" with the number of victims.
static func report(state: GameState, area: String, kind: String, amount: int) -> void:
	if area == "" or amount <= 0:
		return
	if not state.wanted.has(area):
		state.wanted[area] = {}
	state.wanted[area][kind] = int(state.wanted[area].get(kind, 0)) + amount


static func forgive(state: GameState, area: String) -> void:
	state.wanted.erase(area)


static func fine(state: GameState, area: String) -> int:
	var file: Dictionary = record(state, area)
	return ceili(int(file.get("theft", 0)) * THEFT_SHARE) + int(file.get("assault", 0)) * ASSAULT_FINE + int(file.get("murder", 0)) * MURDER_FINE


## Days of work that make up for everything.
static func service(state: GameState, area: String) -> int:
	var file: Dictionary = record(state, area)
	return clampi(1 + int(file.get("assault", 0)) + 2 * int(file.get("murder", 0)), 1, LONGEST_SERVICE)


## The worst that is known: "murder", "assault", "theft" or an empty text.
static func worst(state: GameState, area: String) -> String:
	for kind: String in ["murder", "assault", "theft"]:
		if int(record(state, area).get(kind, 0)) > 0:
			return kind
	return ""


static func excuse_needed(state: GameState, area: String) -> int:
	return {"theft": 45, "assault": 60, "murder": 85}.get(worst(state, area), 0)


# --- Seeing and hearing -------------------------------------------------------

static func noise(uses_gun: bool, sneaking: bool) -> int:
	return GUN_NOISE if uses_gun else QUIET_NOISE if sneaking else BLOW_NOISE


## Whether somebody takes notice of a crime. Animals and enemies tell no tales.
static func can_tell(unit: Unit) -> bool:
	return unit.alive() and unit.side == Unit.Team.NEUTRAL and not unit.is_outlaw and not unit.is_mute


## Whoever is armed and tough, on duty or of the same group helps the victim. All others run.
static func steps_in(unit: Unit, victim: Unit) -> bool:
	if unit.is_spared:
		return false
	var armed: bool = not unit.weapon.get("natural", false) and unit.weapon_id != "fists"
	return unit.is_guard or armed and (unit.max_hp >= BRAVE_LIFE or unit.faction != "" and unit.faction == victim.faction)


# --- Pockets ------------------------------------------------------------------

## What somebody carries: their own things, those they still keep for a quest, and small change.
static func belongings(state: GameState, unit: Unit) -> Dictionary:
	var data: Dictionary = Content.unit(unit.type)
	var out: Dictionary = (data.get("loot", {}) as Dictionary).duplicate()
	for entry: Dictionary in data.get("keeps", []):
		if state.check_all(entry["if"]):
			out[entry["item"]] = 1
	if out.is_empty() and has_pockets(unit):
		var bundles: Array = words()["pockets"]
		out = (bundles[unit.type.hash() % bundles.size()] as Dictionary).duplicate()
	return out


static func has_pockets(unit: Unit) -> bool:
	return not unit.is_machine and not unit.is_mute


## What the hero brings along before anybody looks. Shown as a value of its own.
static func pocket_base(state: GameState) -> int:
	return 25 + state.skill("locks") + state.bonus("pocket")


## Fingers in the pocket of somebody who sleeps.
const SLEEPER: int = 25


## Heavy and precious things are missed at once, and so is a hand in broad daylight.
static func pocket_chance(state: GameState, unit: Unit, item: String, sneaking: bool, onlookers: int) -> int:
	var data: Dictionary = Content.item(item)
	var chance: int = pocket_base(state) - 3 * unit.perception
	chance -= floori(int(data.get("value", 0)) / 4.0) + floori(int(data.get("grams", 0)) / 100.0) + 15 * onlookers
	return clampi(chance + (15 if sneaking else 0) + (SLEEPER if unit.is_asleep else 0), 3, 95)


# --- Conversations ------------------------------------------------------------

## Somebody saw a hand where it does not belong. Kind is "caught", "caught_owner" or "pocket".
static func caught_dialog(kind: String, names: Dictionary, price: int, bluff: int) -> Dictionary:
	var data: Dictionary = words()[kind]
	return {"start": {"text": str(data["text"]).format(names), "options": [
		{"text": data["return"], "do": ["law:return"]},
		{"text": data["pay"], "price": price, "do": ["law:keep"]},
		{"text": data["bluff"], "skill": "office", "min": bluff, "do": ["law:keep", "xp:20"]},
		{"text": data["refuse"], "do": ["law:refuse"]},
	]}}


## Somebody wants to settle what is on file. Whoever was spoken to first can be left standing.
static func wanted_dialog(state: GameState, area: String, speaker: String, may_leave: bool) -> Dictionary:
	var data: Dictionary = words()["wanted"]
	var kind: String = worst(state, area)
	var days: int = service(state, area)
	var names: Dictionary = {"watcher": speaker, "area": place_text(area), "fine": fine(state, area), "days": days}
	var options: Array = [
		{"text": data["pay"], "price": fine(state, area), "do": ["law:pay"]},
		{"text": str(data["serve_one" if days == 1 else "serve"]).format(names), "do": ["law:serve"]},
		{"text": data["excuse"], "skill": "speech", "min": excuse_needed(state, area), "do": ["law:excuse"]},
		{"text": data["fight"], "do": ["law:fight"]},
	]
	if may_leave or kind == "theft":
		options.append({"text": data["leave"]})
	return {"start": {"text": str(data[kind]).format(names), "options": options}}
