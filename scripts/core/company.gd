class_name Company
extends RefCounted

## What companions think of the hero. Their opinions are in data/companions.json.

const TRUST_LIMIT: int = 100
## From here on somebody fights better because they mean it.
const CLOSE: int = 60
const UNHAPPY: int = 15
## Trust after a day of sulking.
const FORGIVEN: int = 20
const CLOSE_SKILL: int = 10
const CLOSE_AP: int = 1
## Below this share of their life companions call for help, careful ones retreat.
const WOUNDED_SHARE: float = 0.4


static func data(id: String) -> Dictionary:
	return Content.load_file("companions").get(id, {})


## Companions who take up a place. Some are so light that nobody counts them.
static func party_size(state: GameState) -> int:
	return state.companions.keys().filter(func(id: String) -> bool: return not data(id).get("extra", false)).size()


static func has_room(state: GameState, id: String) -> bool:
	return data(id).get("extra", false) or party_size(state) < Rules.companion_limit(state.attribute("presence"))


## What companions add to a skill of the hero by whispering at the right moment.
static func gift(state: GameState, skill: String) -> int:
	var total: int = 0
	for id: String in state.companions:
		total += int((data(id).get("gift", {}) as Dictionary).get(skill, 0))
	return total


## Where somebody waits after being sent away. Some have moved since.
static func home(state: GameState, id: String) -> String:
	for other: Dictionary in data(id).get("homes", []):
		if state.check_all(other["if"]):
			return other["text"]
	return data(id)["home"]


## Whoever keeps a copy at home does not die for good.
static func has_backup(id: String) -> bool:
	return data(id).get("backup", false)


static func trust(state: GameState, id: String) -> int:
	return int(state.bonds.get(id, data(id).get("start", 40)))


static func shift(state: GameState, id: String, amount: int) -> void:
	state.bonds[id] = clampi(trust(state, id) + amount, 0, TRUST_LIMIT)


static func trust_title(state: GameState, id: String) -> String:
	var points: int = trust(state, id)
	if points >= CLOSE:
		return Language.t("Würde für dich ins Feuer gehen. Hat es schon getan.")
	if points > UNHAPPY * 2:
		return Language.t("Geht mit und schaut, was wird.")
	return Language.t("Bleibt in Türnähe.") if points > UNHAPPY else Language.t("Hat innerlich schon gepackt.")


## Everybody present comments on what just happened. Each entry: {id, line, change, mood}.
## Mood is "" or one of "close", "warn", "leave".
static func react(state: GameState, effect: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: String in state.companions:
		for opinion: Dictionary in data(id).get("opinions", []):
			if not _fits(str(opinion["on"]), effect):
				continue
			var before: int = trust(state, id)
			shift(state, id, int(opinion["bond"]))
			out.append({"id": id, "line": opinion["line"], "change": trust(state, id) - before, "mood": _mood(before, trust(state, id))})
			break
	return out


static func _fits(on: String, effect: String) -> bool:
	match on:
		"karma+":
			return effect.begins_with("karma:") and int(effect.get_slice(":", 1)) > 0
		"karma-":
			return effect.begins_with("karma:") and int(effect.get_slice(":", 1)) < 0
	return on == effect


static func _mood(before: int, after: int) -> String:
	if after <= 0:
		return "leave"
	if after <= UNHAPPY and before > UNHAPPY:
		return "warn"
	return "close" if after >= CLOSE and before < CLOSE else ""


## Offended companions need a day before they talk about it.
static func offend(state: GameState, id: String) -> void:
	state.offended[id] = state.day()


static func will_come(state: GameState, id: String) -> bool:
	if not state.offended.has(id):
		return true
	if state.day() <= int(state.offended[id]):
		return false
	state.offended.erase(id)
	state.bonds[id] = maxi(FORGIVEN, trust(state, id))
	return true


static func careful(state: GameState, id: String) -> bool:
	return state.orders.get(id, "attack") == "careful"


static func toggle_order(state: GameState, id: String) -> void:
	state.orders[id] = "attack" if careful(state, id) else "careful"


## Experience of the hero, trust and orders shape the figure on the map.
static func prepare(state: GameState, unit: Unit) -> void:
	var fresh: Unit = Unit.from_type(unit.type)
	var trusted: bool = trust(state, unit.type) >= CLOSE
	unit.max_hp = fresh.max_hp + 6 * (state.level() - 1)
	unit.guns = fresh.guns + 3 * (state.level() - 1) + (CLOSE_SKILL if trusted else 0)
	unit.melee = unit.guns
	unit.max_ap = fresh.max_ap + (CLOSE_AP if trusted else 0)
	unit.flees = careful(state, unit.type)
	unit.flee_share = WOUNDED_SHARE
	unit.wanders = false


## What is used to patch somebody up: spray for people, scrap for machines.
static func remedy(unit: Unit) -> String:
	return "schrott" if unit.is_machine else "wundspray"


static func healing(state: GameState, unit: Unit) -> int:
	var base: int = int(Content.item("wundspray")["heal"])
	return Rules.heal_amount(base, state.skill("mechanics" if unit.is_machine else "medicine"))


static func treat(state: GameState, unit: Unit) -> int:
	var before: int = unit.hp
	state.add_item(remedy(unit), -1)
	unit.hp = mini(unit.max_hp, unit.hp + healing(state, unit))
	unit.legs_crippled = false
	unit.arms_crippled = false
	unit.bleeding = 0
	return unit.hp - before
