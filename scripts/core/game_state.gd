class_name GameState
extends RefCounted

## Everything that gets saved: hero, inventory, flags, quests, maps and the water clock.
## Decoupled from scene nodes.

const VERSION: int = 2
const MAIN_QUEST: String = "wasser"
const START_MAP: String = "burg"
const MINUTES_PER_DAY: int = 1440
const START_MINUTE: int = 8 * 60
const REAL_WATER_DAYS: int = 8
const CLAIMED_WATER_DAYS: int = 20
const DEATHS_PER_DAY: int = 12
const RESIDENTS: int = 200
## What every saved game of this version has had from the beginning.
const NEEDED: Array[String] = ["hero", "items", "flags", "quests", "maps", "shops", "known_places", "companions", "map_id", "cell", "place", "city_position", "minutes", "residents", "dry_days", "karma", "kills", "finished"]
const OLD_GAME_PICKS: int = 8
const MIN_RESIDENTS: int = 23
const REPUTATION_LIMIT: int = 100
## Standing with a group: below the first they shoot on sight, above the last you belong to them.
const HATED: int = -30
const DISLIKED: int = -10
const LIKED: int = 15
const FRIEND: int = 35

var hero: Dictionary = {}
var items: Dictionary = {}
var flags: Dictionary = {}
var quests: Dictionary = {}
var maps: Dictionary = {}
var shops: Dictionary = {}
var known_places: Array = ["burg", "platz"]
var companions: Dictionary = {}
var map_id: String = START_MAP
var cell: Vector2i = Vector2i.ZERO
var place: String = "burg"
var city_position: Vector2 = Vector2(395, 70)
var region_position: Vector2 = Vector2(470, 330)
## Squares of the country that somebody has walked through, as "x,y".
var explored: Dictionary = {}
var minutes: int = START_MINUTE
var residents: int = RESIDENTS
var dry_days: int = 0
var karma: int = 0
var kills: Dictionary = {}
## Standing with every group of data/factions.json.
var reputation: Dictionary = {}
## Things that are simply counted, such as how often somebody has laughed.
var counters: Dictionary = {}
## Extra days of water found outside the fortress.
var water_bonus: int = 0
## Trust of every companion met so far, 0 to 100.
var bonds: Dictionary = {}
## How companions fight: "attack" or "careful".
var orders: Dictionary = {}
## Companions who left in anger and the day they did.
var offended: Dictionary = {}
## Group that runs the shop currently open. Not saved.
var trading_with: String = ""
## Lasting injuries of the hero: "arms", "legs", "head".
var injuries: Array = []
## One of Rules.DIFFICULTIES, can be changed at any time.
var difficulty: String = Rules.DEFAULT_DIFFICULTY
## Crimes that somebody has seen, by area: {"theft": value, "assault": victims, "murder": victims}.
var wanted: Dictionary = {}
## Victims nobody saw dying, by map. They are found on the next visit.
var unsolved: Dictionary = {}
## Work from the notice board, see core/jobs.gd.
var jobs: Dictionary = {}
## The hero of an earlier game this one descends from, see core/ancestry.gd.
var ancestor: Dictionary = {}
var finished: bool = false
## Decides which weather this game gets, and everything that is up to Chance.
var weather_seed: int = 0
## The quest whose next step is shown on screen.
var tracked: String = MAIN_QUEST
## The way of the main quest the hero follows, one of its "leads".
var lead: String = ""
## Everything written down so far: people met and documents read, ids from data/lore.json.
var lore: Array = []


static func create(choice: Dictionary) -> GameState:
	var state: GameState = GameState.new()
	state.difficulty = choice.get("difficulty", Rules.DEFAULT_DIFFICULTY)
	state.hero = {
		"name": choice["name"],
		"attributes": (choice["attributes"] as Dictionary).duplicate(),
		"tags": (choice["tags"] as Array).duplicate(),
		"traits": (choice.get("traits", []) as Array).duplicate(),
		"look": choice.get("look", {}),
		"perks": [],
		"trained": {},
		"xp": 0,
		"points": 0,
		"perk_picks": 0,
		"weapon": "dienstpistole",
		"second": "besen",
		"armor": "warnweste",
		"loaded": {"dienstpistole": 8},
	}
	state.items = {
		"dienstpistole": 1, "besen": 1, "warnweste": 1, "muni_klammern": 24,
		"wundspray": 3, "pfandbon": 25, "vesper": 1, "dietrich": 6,
	}
	state.weather_seed = randi()
	state.set_quest("wasser", "active")
	if choice.has("ancestor"):
		Ancestry.inherit(state, choice)
	state.hero["hp"] = state.max_hp()
	return state


# --- Hero ---------------------------------------------------------------------

## Sum of one kind of bonus over all traits and perks.
func bonus(kind: String) -> int:
	var total: int = 0
	var catalog: Dictionary = Content.load_file("perks")
	for id: Variant in hero.get("traits", []):
		total += int(catalog["traits"][id]["effects"].get(kind, 0))
	for id: Variant in hero.get("perks", []):
		total += int(catalog["perks"][id]["effects"].get(kind, 0))
	return total


func attribute(id: String) -> int:
	var value: int = int(hero["attributes"][id]) + bonus("attribute:" + id)
	return clampi(value, Rules.ATTRIBUTE_MIN, Rules.ATTRIBUTE_MAX)


func skill(id: String) -> int:
	var attributes: Dictionary = {}
	for key: String in Rules.ATTRIBUTES:
		attributes[key] = attribute(key)
	var value: int = Rules.base_skill(attributes, id) + bonus("skill:" + id)
	value += int(hero["trained"].get(id, 0))
	if id in hero["tags"]:
		value += Rules.TAG_BONUS
	for item_id: String in items:
		value += int((Content.item(item_id).get("skill", {}) as Dictionary).get(id, 0))
	return clampi(value + Company.gift(self, id), 0, Rules.SKILL_MAX)


func level() -> int:
	return Rules.level_for_xp(int(hero["xp"]))


func max_hp() -> int:
	return maxi(5, Rules.max_hp(attribute("strength"), level()) + bonus("hp") + Home.extra_life(self))


func max_ap() -> int:
	return Rules.max_ap(attribute("agility")) + bonus("ap")


func evasion() -> int:
	return attribute("agility") + bonus("evasion") + int(armor().get("evasion", 0))


## Armor and thick skin together. Kind is "block" or "absorb".
func protection(kind: String) -> int:
	return int(armor().get(kind, 0)) + bonus(kind)


func sequence() -> int:
	return Rules.sequence(attribute("perception")) + bonus("sequence")


func reload_cost() -> int:
	return maxi(1, Rules.RELOAD_COST - bonus("fast_reload"))


func points_per_level() -> int:
	return Rules.points_per_level(attribute("intellect")) + bonus("points")


func armor() -> Dictionary:
	return Content.item(str(hero.get("armor", "")))


func weapon() -> Dictionary:
	return Content.item(str(hero.get("weapon", "fists")))


func train(id: String) -> bool:
	if int(hero["points"]) <= 0 or skill(id) >= Rules.SKILL_MAX:
		return false
	hero["points"] = int(hero["points"]) - 1
	hero["trained"][id] = int(hero["trained"].get(id, 0)) + (2 if id in hero["tags"] else 1)
	return true


func available_perks() -> Array[String]:
	var out: Array[String] = []
	var catalog: Dictionary = Content.load_file("perks")["perks"]
	for id: String in catalog:
		if id in hero["perks"]:
			continue
		var fits: bool = true
		for condition: Variant in catalog[id].get("if", []):
			fits = fits and check(str(condition))
		if fits:
			out.append(id)
	return out


func take_perk(id: String) -> bool:
	if int(hero["perk_picks"]) <= 0 or not id in available_perks():
		return false
	hero["perks"].append(id)
	hero["perk_picks"] = int(hero["perk_picks"]) - 1
	hero["hp"] = mini(max_hp(), int(hero["hp"]) + maxi(0, bonus("hp")))
	return true


## Returns true when at least one level was gained.
func gain_xp(amount: int) -> bool:
	var before: int = level()
	hero["xp"] = int(hero["xp"]) + amount
	var after: int = level()
	for reached: int in range(before + 1, after + 1):
		hero["points"] = int(hero["points"]) + points_per_level()
		hero["hp"] = int(hero["hp"]) + 5
		if reached % Rules.LEVELS_PER_PERK == 0:
			hero["perk_picks"] = int(hero["perk_picks"]) + 1
	hero["hp"] = mini(max_hp(), int(hero["hp"]))
	return after > before


func heal(amount: int) -> int:
	var before: int = int(hero["hp"])
	hero["hp"] = clampi(before + amount, 0, max_hp())
	return int(hero["hp"]) - before


func make_hero_unit() -> Unit:
	var unit: Unit = Unit.new()
	unit.id = "hero"
	unit.type = "hero"
	unit.is_hero = true
	unit.side = Unit.Team.PARTY
	unit.cell = cell
	update_hero_unit(unit)
	unit.ap = unit.max_ap
	return unit


func update_hero_unit(unit: Unit) -> void:
	unit.name = str(hero["name"])
	unit.look = (hero.get("look", {}) as Dictionary).duplicate()
	unit.look["armor"] = armor().get("look", "")
	unit.max_hp = max_hp()
	unit.hp = int(hero["hp"])
	unit.max_ap = max_ap()
	unit.perception = attribute("perception")
	unit.sequence = sequence()
	unit.evasion = evasion()
	unit.luck = attribute("luck")
	unit.crit_bonus = bonus("crit")
	unit.medicine = skill("medicine")
	unit.guns = skill("guns")
	unit.melee = skill("melee")
	unit.armor = {"block": protection("block"), "absorb": protection("absorb")}
	unit.reload_cost = reload_cost()
	unit.edge = Home.edge(self)
	unit.equip(str(hero["weapon"]) if str(hero["weapon"]) != "" else "fists")
	unit.loaded = int(hero["loaded"].get(unit.weapon_id, 0))
	unit.arms_crippled = "arms" in injuries
	unit.legs_crippled = "legs" in injuries
	unit.blinded = "head" in injuries


## Writes what combat changed back into the state.
func store_hero_unit(unit: Unit) -> void:
	hero["hp"] = unit.hp
	injuries = Wounds.lasting(unit)
	if unit.uses_gun():
		hero["loaded"][unit.weapon_id] = unit.loaded
	cell = unit.cell


# --- Inventory ----------------------------------------------------------------

func count(id: String) -> int:
	return int(items.get(id, 0))


func add_item(id: String, amount: int) -> void:
	var total: int = count(id) + amount
	if total > 0:
		items[id] = total
		return
	items.erase(id)
	for slot: String in ["weapon", "second", "armor"]:
		if hero.get(slot, "") == id:
			hero[slot] = "" if slot == "armor" else "fists"


func weight() -> int:
	var grams: int = 0
	for id: String in items:
		grams += int(Content.item(id).get("grams", 0)) * count(id)
	return ceili(grams / 1000.0)


func carry_limit() -> int:
	return Rules.carry_limit(attribute("strength")) + bonus("carry")


func overloaded() -> bool:
	return weight() > carry_limit()


func equip(id: String) -> void:
	match str(Content.item(id).get("type", "")):
		"weapon":
			if hero["second"] == id:
				hero["second"] = hero["weapon"]
			hero["weapon"] = id
		"armor":
			hero["armor"] = "" if hero["armor"] == id else id


func swap_weapons() -> void:
	var first: Variant = hero["weapon"]
	hero["weapon"] = hero["second"]
	hero["second"] = first


func ammo_for(weapon_id: String) -> int:
	return count(str(Content.item(weapon_id).get("ammo", "")))


## Hit points a remedy brings to this hero.
func healing(id: String) -> int:
	var data: Dictionary = Content.item(id)
	var base: int = int(data.get("heal", 0))
	if data.get("food", false) and bonus("food") > 0:
		base *= 2
	return Rules.heal_amount(base, skill("medicine"))


## Uses up a consumable. Returns the log line or an empty text if nothing happened.
func consume(id: String) -> String:
	var data: Dictionary = Content.item(id)
	if data.get("type", "") != "aid" or count(id) <= 0:
		return ""
	var parts: PackedStringArray = PackedStringArray([str(data.get("used", ""))])
	if data.has("heal"):
		if int(hero["hp"]) >= max_hp() and injuries.is_empty() and not data.has("effect"):
			return Language.t("Du bist kerngesund. Den Doktor wird das traurig machen.")
		var amount: int = heal(healing(id))
		parts.append(Language.t("+%d TP.") % amount)
		if not data.get("food", false) and not injuries.is_empty():
			parts.append(Language.t("%s ist wieder zu gebrauchen.") % {"arms": Language.t("Der Arm"), "legs": Language.t("Das Bein"), "head": Language.t("Die Sicht")}[injuries.pop_back()])
	add_item(id, -1)
	if data.has("effect"):
		var message: String = apply(str(data["effect"]))
		if message != "":
			parts.append(message)
	return " ".join(parts)


# --- Conditions and effects ---------------------------------------------------

## Conditions are short texts such as "flag", "!flag", "item:id:2",
## "attribute:presence:7", "skill:office:50", "quest:id:done", "karma:20", "with:kerstin",
## "known:document", "open:map:object", "dead:map:unit", "lore:8", "rep:zunft:15", "num:lachen:5", "bond:hilde:60", "chance:what:40". Several joined by "|" need only one of them to be true.
func check(condition: String) -> bool:
	if "|" in condition:
		for part_condition: String in condition.split("|"):
			if check(part_condition):
				return true
		return false
	if condition.begins_with("!"):
		return not check(condition.substr(1))
	var part: PackedStringArray = condition.split(":")
	match part[0]:
		"item":
			return count(part[1]) >= (int(part[2]) if part.size() > 2 else 1)
		"attribute":
			return attribute(part[1]) >= int(part[2])
		"skill":
			return skill(part[1]) >= int(part[2])
		"quest":
			return quest_state(part[1]) == part[2]
		"karma":
			return karma >= int(part[1])
		"level":
			return level() >= int(part[1])
		"with":
			return companions.has(part[1])
		"known":
			return part[1] in lore
		"lore":
			return documents_known() >= int(part[1])
		"rep":
			return standing(part[1]) >= int(part[2])
		"num":
			return int(counters.get(part[1], 0)) >= int(part[2])
		"bond":
			return Company.trust(self, part[1]) >= int(part[2])
		"trait":
			return part[1] in hero["traits"]
		"kills":
			return killed() >= int(part[1])
		"day":
			return day() >= int(part[1])
		"chance":
			return Chance.hits(self, part[1], int(part[2]))
		"dry":
			return dry_days >= int(part[1])
		"night":
			return is_night()
		"beds":
			return Home.free_beds(self) > 0
		"open":
			return maps.has(part[1]) and part[2] in maps[part[1]]["open"]
		"dead":
			return maps.has(part[1]) and (maps[part[1]]["dead"] as Dictionary).has(part[2])
	return flags.has(condition)


func check_all(conditions: Array) -> bool:
	for condition: Variant in conditions:
		if not check(str(condition)):
			return false
	return true


func option_visible(option: Dictionary) -> bool:
	return check_all(option.get("if", []))


func option_price(option: Dictionary) -> int:
	return int(option.get("price", 0))


func option_allowed(option: Dictionary) -> bool:
	if option.has("skill") and skill(str(option["skill"])) < int(option["min"]):
		return false
	return count("pfandbon") >= option_price(option) and has_all(option.get("needs", {}))


## Whether everything is in the backpack that an option uses up, given as {item: amount}.
func has_all(needs: Dictionary) -> bool:
	return needs.keys().all(func(id: String) -> bool: return count(id) >= int(needs[id]))


## The things an option uses up, as in "4 × Sortierter Schrott".
func needs_text(needs: Dictionary) -> String:
	return ", ".join(needs.keys().map(func(id: String) -> String:
		return "%d %s" % [int(needs[id]), Language.t("Bons")] if id == "pfandbon" else "%d × %s" % [int(needs[id]), Content.item(id)["name"]]))


func start_node(dialog: Dictionary) -> String:
	for raw: Variant in dialog.get("_start", []):
		var entry: Dictionary = raw as Dictionary
		if check_all(entry.get("if", [])):
			return entry["to"]
	return "start"


## Runs an effect that only touches the state and returns a line for the log.
func apply(effect: String) -> String:
	var part: PackedStringArray = effect.split(":")
	match part[0]:
		"flag":
			flags[part[1]] = true
		"unflag":
			flags.erase(part[1])
		"xp":
			var leveled: bool = gain_xp(int(part[1]))
			var line: String = Language.t("Du erhältst %s Erfahrungspunkte.") % part[1]
			return line + (Language.t(" Stufe %d erreicht!") % level() if leveled else "")
		"item":
			return _apply_item(part[1], int(part[2]) if part.size() > 2 else 1)
		"karma":
			karma += int(part[1])
			return Language.t("Dein Leumund steigt.") if int(part[1]) > 0 else Language.t("Dein Leumund sinkt.")
		"rep":
			return change_standing(part[1], int(part[2]))
		"add":
			counters[part[1]] = int(counters.get(part[1], 0)) + int(part[2])
		"bond":
			Company.shift(self, part[1], int(part[2]))
		"water":
			water_bonus += int(part[1])
			return Language.t("Das Wasser der Burg reicht %s Tage länger.") % part[1]
		"quest":
			return set_quest(part[1], part[2])
		"track":
			if quest_state(part[1]) == "active":
				tracked = part[1]
		"job":
			match part[1]:
				"take":
					return Jobs.take(self, part[2])
				"claim":
					return Jobs.claim(self, part[2])
				"da":
					Jobs.finish(self, part[2], part[3])
		"lore":
			if learn(part[1]):
				return Language.t("Neu in der Chronik: %s.") % Content.lore(part[1])["title"]
		"place":
			if not part[1] in known_places:
				known_places.append(part[1])
				return Language.t("Neuer Ort auf der Karte: %s.") % Content.place(part[1])["name"]
		"heal":
			heal(max_hp() if part[1] == "full" else int(part[1]))
			if part[1] == "full":
				injuries.clear()
			return Language.t("Du fühlst dich besser.")
		"hurt":
			hero["hp"] = maxi(1, int(hero["hp"]) - int(part[1]))
			return Language.t("Du verlierst %s Trefferpunkte.") % part[1]
		"rewind":
			minutes = maxi(START_MINUTE, minutes - int(part[1]) * 60)
			return Language.t("Es ist auf einmal %s Stunden früher.") % part[1]
		"call":
			hero["name"] = part[1].format({"name": hero["name"]})
			return Language.t("Man nennt dich jetzt %s.") % hero["name"]
		"gone":
			if not part[2] in map_state(part[1])["gone"]:
				map_state(part[1])["gone"].append(part[2])
		"residents":
			residents = clampi(residents + int(part[1]), 0, RESIDENTS)
		"skillup":
			hero["trained"][part[1]] = int(hero["trained"].get(part[1], 0)) + int(part[2])
			return "%s +%s." % [Language.t(Rules.SKILLS[part[1]]["name"]), part[2]]
	return ""


func _apply_item(id: String, amount: int) -> String:
	add_item(id, amount)
	var name: String = str(Content.item(id).get("name", id))
	var prefix: String = Language.t("Erhalten") if amount > 0 else Language.t("Abgegeben")
	return "%s: %s%s." % [prefix, name, "" if absi(amount) == 1 else " × %d" % absi(amount)]


# --- Quests -------------------------------------------------------------------

func quest_state(id: String) -> String:
	return str(quests.get(id, "unknown"))


func set_quest(id: String, new_state: String) -> String:
	if quest_state(id) == new_state or quest_state(id) in ["done", "failed"]:
		return ""
	quests[id] = new_state
	if id == tracked and new_state != "active":
		var open: Array[String] = active_quests()
		tracked = open[0] if not open.is_empty() else MAIN_QUEST
	var title: String = str(Content.quest(id).get("title", id))
	match new_state:
		"done":
			return Language.t("Mission erledigt: %s.") % title
		"failed":
			return Language.t("Mission gescheitert: %s.") % title
		"active":
			return Language.t("Neue Mission: %s.") % title
	return Language.t("Mission aktualisiert: %s.") % title


## Latest matching note of a quest, chosen by its conditions.
func quest_note(id: String) -> String:
	var epilogue: String = Fate.epilogue(self, id)
	return epilogue if epilogue != "" else latest_note(Content.quest(id).get("notes", []))


## Quests still open, the main quest first.
func active_quests() -> Array[String]:
	var out: Array[String] = []
	for id: String in quests:
		if quest_state(id) == "active":
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool: return a == MAIN_QUEST and b != MAIN_QUEST)
	return out


func track_next_quest() -> void:
	var open: Array[String] = active_quests()
	if not open.is_empty():
		tracked = open[(open.find(tracked) + 1) % open.size()]


func latest_note(notes: Array) -> String:
	var note: String = ""
	for raw: Variant in notes:
		var entry: Dictionary = raw as Dictionary
		if check_all(entry.get("if", [])):
			note = entry["text"]
	return note


# --- Groups -------------------------------------------------------------------

func standing(faction: String) -> int:
	return int(reputation.get(faction, 0))


func standing_title(faction: String) -> String:
	var title: String = ""
	for level_data: Dictionary in Content.load_file("factions")["levels"]:
		if standing(faction) >= int(level_data["from"]):
			title = level_data["title"]
	return title


func hated_by(faction: String) -> bool:
	return faction != "" and standing(faction) <= HATED


## Whoever helps a group annoys its rival half as much, and the other way round.
func change_standing(faction: String, amount: int) -> String:
	var rival: String = Content.faction(faction)["rival"]
	_shift(faction, amount)
	_shift(rival, -roundi(amount / 2.0))
	return "%s: %s (%s). %s: %s." % [
		Content.faction(faction)["short"], Language.t("Ansehen steigt") if amount > 0 else Language.t("Ansehen sinkt"), standing_title(faction).to_lower(),
		Content.faction(rival)["short"], Language.t("verärgert") if amount > 0 else Language.t("schadenfroh"),
	]


func _shift(faction: String, amount: int) -> void:
	reputation[faction] = clampi(standing(faction) + amount, -REPUTATION_LIMIT, REPUTATION_LIMIT)


# --- Notebook -----------------------------------------------------------------

## Writes something down. Returns false if it was known already or does not exist.
func learn(id: String) -> bool:
	if id in lore or Content.lore(id).is_empty():
		return false
	lore.append(id)
	return true


## Documents and stories, not counting people.
func documents_known() -> int:
	return lore.filter(func(id: String) -> bool: return Content.lore(id).get("group", "") != "leute").size()


# --- Trading ------------------------------------------------------------------

func buy_price(id: String) -> int:
	return Rules.buy_price(int(Content.item(id).get("value", 1)), skill("barter"), bonus("discount") + friend_discount())


## Friends pay less, people nobody likes pay more.
func friend_discount() -> int:
	if trading_with == "":
		return 0
	var points: int = standing(trading_with)
	return 20 if points >= FRIEND else 10 if points >= LIKED else -25 if points <= DISLIKED else 0


func sell_price(id: String) -> int:
	return Rules.sell_price(int(Content.item(id).get("value", 1)), skill("barter"))


func shop_stock(id: String) -> Dictionary:
	if not shops.has(id):
		shops[id] = (Content.load_file("shops")[id]["stock"] as Dictionary).duplicate()
	return shops[id]


# --- Time and water -----------------------------------------------------------

func day() -> int:
	return floori(float(minutes) / MINUTES_PER_DAY) + 1


func clock_text() -> String:
	var of_day: int = minutes % MINUTES_PER_DAY
	return Language.t("Tag %d, %02d:%02d") % [day(), floori(of_day / 60.0), of_day % 60]


func hour() -> int:
	return floori((minutes % MINUTES_PER_DAY) / 60.0)


func is_night() -> bool:
	return Atmosphere.is_dark(minutes)


func water_days_left() -> int:
	var known: int = water_bonus + REAL_WATER_DAYS if flags.has("wahrheit") or dry_days > 0 else water_bonus + CLAIMED_WATER_DAYS
	return maxi(0, known - (day() - 1))


## Lets time pass. Returns the residents who died because the water ran out.
func pass_time(amount: int) -> int:
	minutes += amount
	if flags.has("wasser_fliesst"):
		return 0
	var dry_now: int = maxi(0, day() - 1 - REAL_WATER_DAYS - water_bonus)
	var before: int = residents
	while dry_days < dry_now:
		dry_days += 1
		residents = maxi(MIN_RESIDENTS, residents - DEATHS_PER_DAY)
		if dry_days >= 3:
			flags["maier_tot"] = true
	return before - residents


# --- Maps ---------------------------------------------------------------------

## Permanent changes of a map: dead units, removed units, opened and emptied objects.
func map_state(id: String = "") -> Dictionary:
	var key: String = id if id != "" else map_id
	if not maps.has(key):
		maps[key] = {"dead": {}, "gone": [], "open": [], "used": [], "loot": {}, "hostile": []}
	return maps[key]


func count_kill(type: String) -> void:
	kills[type] = int(kills.get(type, 0)) + 1


## How many lives the hero has ended so far.
func killed() -> int:
	var total: int = 0
	for type: String in kills:
		total += int(kills[type])
	return total


func karma_title() -> String:
	var title: String = ""
	for raw: Variant in Content.texts()["karma_titles"]:
		var entry: Dictionary = raw as Dictionary
		if karma >= int(entry["from"]):
			title = entry["title"]
	return title


# --- Saving -------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"version": VERSION, "hero": hero, "items": items, "flags": flags, "quests": quests,
		"maps": maps, "shops": shops, "known_places": known_places, "companions": companions,
		"map_id": map_id, "cell": [cell.x, cell.y], "place": place,
		"city_position": [city_position.x, city_position.y], "minutes": minutes,
		"region_position": [region_position.x, region_position.y], "explored": explored,
		"residents": residents, "dry_days": dry_days, "karma": karma, "kills": kills,
		"finished": finished, "tracked": tracked, "lead": lead, "lore": lore,
		"reputation": reputation, "counters": counters, "water_bonus": water_bonus,
		"bonds": bonds, "orders": orders, "offended": offended, "injuries": injuries, "difficulty": difficulty,
		"weather_seed": weather_seed, "wanted": wanted, "unsolved": unsolved, "jobs": jobs, "ancestor": ancestor,
	}


## Returns null when the data comes from an incompatible version or something is missing.
static func from_dict(data: Dictionary) -> GameState:
	if int(data.get("version", 0)) != VERSION or not data.has_all(NEEDED):
		return null
	var state: GameState = GameState.new()
	state.hero = data["hero"]
	state.items = data["items"]
	state.flags = data["flags"]
	state.quests = data["quests"]
	state.maps = data["maps"]
	state.shops = data["shops"]
	state.known_places = data["known_places"]
	state.companions = data["companions"]
	state.map_id = data["map_id"]
	state.cell = Vector2i(int(data["cell"][0]), int(data["cell"][1]))
	state.place = data["place"]
	state.city_position = Vector2(float(data["city_position"][0]), float(data["city_position"][1]))
	state.minutes = int(data["minutes"])
	state.residents = int(data["residents"])
	state.dry_days = int(data["dry_days"])
	state.karma = int(data["karma"])
	state.kills = data["kills"]
	state.finished = data["finished"]
	state.tracked = data.get("tracked", MAIN_QUEST)
	state.lead = data.get("lead", "")
	state.lore = data.get("lore", [])
	state.explored = data.get("explored", {})
	state.reputation = data.get("reputation", {})
	state.counters = data.get("counters", {})
	state.bonds = data.get("bonds", {})
	state.weather_seed = int(data.get("weather_seed", 0))
	state.orders = data.get("orders", {})
	state.offended = data.get("offended", {})
	state.injuries = data.get("injuries", [])
	state.difficulty = data.get("difficulty", Rules.DEFAULT_DIFFICULTY)
	state.water_bonus = int(data.get("water_bonus", 0))
	state.wanted = data.get("wanted", {})
	state.unsolved = data.get("unsolved", {})
	state.jobs = data.get("jobs", {})
	state.ancestor = data.get("ancestor", {})
	if not data.has("wanted"):
		state._hand_out_picks()
	if not data.has("lead"):
		state._restock("seil")
	if not data.has("jobs"):
		state._restock("schrott")
	if data.has("region_position"):
		state.region_position = Vector2(float(data["region_position"][0]), float(data["region_position"][1]))
	return state


## Games from before there were locks to pick would otherwise find no pick anywhere.
func _hand_out_picks() -> void:
	add_item("dietrich", OLD_GAME_PICKS)
	_restock("dietrich")


## Shops that were stocked before something was invented get it now.
func _restock(item: String) -> void:
	for id: String in shops:
		var stock: Dictionary = Content.load_file("shops")[id]["stock"]
		if stock.has(item):
			shops[id][item] = int(stock[item])
