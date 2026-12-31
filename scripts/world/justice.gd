class_name Justice
extends RefCounted

## Who on the current map has seen what the hero did, and what they do about it.
## The rules are in Law, this part moves people and opens conversations.

const CONFRONT_DISTANCE: int = 7
const FLIGHT_STEPS: int = 3
const FLIGHT_TIME: float = 0.18
const POCKET_BLUFF: int = 40
const POCKET_PRICE: int = 15
const PICKING_MINUTES: int = 5

var world: World = null

## The person the current conversation about the law is held with.
var _accuser: Unit = null
var _goods: Dictionary = {}
var _store: Dictionary = {}
## Somebody has already spoken to the hero during this visit.
var _warned: bool = false

## The fight that is going on because the hero attacked somebody peaceful.
var _victims: Array[Unit] = []
var _witnesses: Array[Unit] = []
var _running: Array[Unit] = []


func _init(owner: World) -> void:
	world = owner


func arrive() -> void:
	_warned = false
	_clear_crime()
	_find_the_dead()


func area() -> String:
	return Law.area_of(world.map.id)


# --- Property -----------------------------------------------------------------

## Everybody who would notice a hand in the wrong place right now, the nearest first.
func watchers() -> Array[Unit]:
	var out: Array[Unit] = []
	for unit: Unit in world.units:
		if _has_eyes(unit) and HexGrid.distance(unit.cell, world.hero.cell) <= _sight(unit) and world.map.sees(unit.cell, world.hero.cell):
			out.append(unit)
	out.sort_custom(func(a: Unit, b: Unit) -> bool: return HexGrid.distance(a.cell, world.hero.cell) < HexGrid.distance(b.cell, world.hero.cell))
	return out


func _has_eyes(unit: Unit) -> bool:
	return unit.alive() and unit.side == Unit.Team.NEUTRAL and not unit.is_mute and not unit.is_asleep


func _sight(unit: Unit) -> int:
	var loss: int = Atmosphere.sight_loss(world.state) if world.map.is_outside() else 0
	return Rules.spot_distance(unit.perception, world.sneaking, world.state.skill("sneak"), loss) + Law.NOSY


## What the mouse says about a thing that belongs to somebody, empty for everything else.
func owner_hint(object: Dictionary) -> String:
	var owner: String = Law.owner_of(world.state, object)
	if owner == "":
		return ""
	var eyes: Array[Unit] = watchers()
	return Language.t("gehört %s") % Law.owner_name(owner) + (Language.t(", %s schaut her") % eyes[0].name if not eyes.is_empty() else "")


func owner_note(object: Dictionary) -> String:
	var owner: String = Law.owner_of(world.state, object)
	if owner == "":
		return ""
	return Language.t("Gehört %s. Gerade schaut niemand her.") % Law.owner_name(owner)


## Nobody lets a stranger work on a lock. True if somebody has stepped in.
func keeps_off(object: Dictionary) -> bool:
	var owner: String = Law.owner_of(world.state, object)
	var eyes: Array[Unit] = watchers()
	if owner == "" or eyes.is_empty():
		return false
	var lines: Array = Law.words()["keep_off"]
	if eyes[0].type == owner: # Nobody talks about themselves by name.
		lines = lines.filter(func(text: String) -> bool: return not "{owner}" in text)
	var line: String = str(_pick(lines)).format({"owner": Law.owner_name(owner)})
	eyes[0].face(world.hero.cell)
	world.floats.add(eyes[0], line, UiKit.RED)
	world.say(Language.t("%s: „%s“") % [eyes[0].name, line], UiKit.AMBER)
	return true


## Called when the hero closes a container that belongs to somebody.
func check_theft(object: Dictionary, before: Dictionary, store: Dictionary) -> void:
	var owner: String = Law.owner_of(world.state, object)
	var taken: Dictionary = Law.missing(before, store)
	if owner == "" or taken.is_empty():
		return
	var eyes: Array[Unit] = watchers()
	if eyes.is_empty():
		_sin_in_secret(object)
		return
	_accuser = eyes[0]
	for unit: Unit in eyes:
		if unit.type == owner:
			_accuser = unit
	if _accuser.is_outlaw:
		world.say(Language.t("%s schreibt keine Anzeige.") % _accuser.name, UiKit.RED)
		world.start_battle(_accuser.group, _accuser)
		return
	_goods = taken
	_store = store
	var names: Dictionary = {"watcher": _accuser.name, "owner": Law.owner_name(owner)}
	var value: int = Law.value_of(taken)
	_accuse(Law.caught_dialog("caught_owner" if _accuser.type == owner else "caught", names, maxi(2, value * 2), clampi(30 + floori(value / 4.0), 30, 90)))


func _sin_in_secret(object: Dictionary) -> void:
	world.say(Law.words()["unseen"], UiKit.PAPER)
	var key: String = "geklaut_%s_%s" % [world.map.id, object["id"]]
	if object.has("karma") and not world.state.flags.has(key):
		world.state.flags[key] = true
		world._gain("karma:%d" % int(object["karma"]))


func _accuse(dialog: Dictionary) -> void:
	_accuser.face(world.hero.cell)
	world.show_talk(_accuser.name, _accuser.look, dialog)


# --- Pockets ------------------------------------------------------------------

func can_rob(unit: Unit) -> bool:
	return unit.alive() and unit.side == Unit.Team.NEUTRAL and Law.has_pockets(unit)


func onlookers(victim: Unit) -> int:
	return watchers().filter(func(unit: Unit) -> bool: return unit != victim).size()


func open_pockets(unit: Unit) -> void:
	var store: Dictionary = world.store_of_body(unit)
	var window: PocketWindow = PocketWindow.new(unit.name, store, func(id: String) -> int:
		return Law.pocket_chance(world.state, unit, id, world.sneaking, onlookers(unit)), _pocket_note())
	window.reached.connect(func(id: String) -> void: _reach(unit, store, id, window))
	world.open_window(window)


func _pocket_note() -> String:
	var sources: String = StatSheet.source_text(world.state, "pocket")
	return "" if sources == "" else "%s: %s.%s" % [StatSheet.name_of("pocket"), StatSheet.shown(world.state, "pocket"), sources]


func _reach(unit: Unit, store: Dictionary, id: String, window: PocketWindow) -> void:
	var chance: int = Law.pocket_chance(world.state, unit, id, world.sneaking, onlookers(unit))
	if randi_range(1, 100) <= chance:
		var amount: int = int(store[id])
		store.erase(id)
		AudioManager.play("bag")
		world._gain("item:%s:%d" % [id, amount])
		world._gain("xp:10")
		window.refresh()
		return
	window.close()
	if unit.is_outlaw:
		world.start_battle(unit.group, unit)
		return
	_accuser = unit
	_goods = {}
	_store = {}
	_accuse(Law.caught_dialog("pocket", {"watcher": unit.name}, POCKET_PRICE, POCKET_BLUFF))


# --- Settling -----------------------------------------------------------------

## The answers of the conversations made by Law.
func answer(kind: String) -> void:
	var names: Dictionary = {"watcher": _accuser.name if _accuser != null else ""}
	var lines: Dictionary = Law.words()
	match kind:
		"return":
			for id: String in _goods:
				world.state.add_item(id, -int(_goods[id]))
				_store[id] = int(_store.get(id, 0)) + int(_goods[id])
			world.say(str(lines["returned"]).format(names), UiKit.AMBER)
			world._gain("karma:-1")
		"keep":
			world.say(str(lines["kept"]).format(names), UiKit.AMBER)
		"refuse":
			world.say(str(lines["refused"]).format(names), UiKit.RED)
			Law.report(world.state, area(), "theft", maxi(10, Law.value_of(_goods)))
			world._gain("karma:-3")
			_warned = true
			if _accuser.is_guard:
				_fight_back()
		"pay":
			_forgive(str(lines["wanted"]["paid"]).format(names))
		"serve":
			var days: int = Law.service(world.state, area())
			_forgive(str(lines["wanted"]["served"]).format(names))
			world.advance_time(days * GameState.MINUTES_PER_DAY)
		"excuse":
			_forgive(str(lines["wanted"]["excused"]).format(names))
		"fight":
			_fight_back()


func _forgive(line: String) -> void:
	Law.forgive(world.state, area())
	world.say(line, UiKit.AMBER)


## The accuser and everybody brave enough come at the hero. The others remember it as an attack.
func _fight_back() -> void:
	world.attack_peaceful(_accuser, _accuser)


## People on duty come up to somebody who is wanted. Without them the next best person does.
func look_out() -> bool:
	if _warned or not Law.is_wanted(world.state, area()):
		return false
	var speaker: Unit = null
	for unit: Unit in world.units:
		if not Law.can_tell(unit) or unit.dialog == "" and not unit.is_guard:
			continue
		if HexGrid.distance(unit.cell, world.hero.cell) > CONFRONT_DISTANCE or not world.map.sees(unit.cell, world.hero.cell):
			continue
		if speaker == null or unit.is_guard and not speaker.is_guard:
			speaker = unit
	if speaker == null:
		return false
	_warned = true
	_accuser = speaker
	_accuse(Law.wanted_dialog(world.state, area(), speaker.name, false))
	return true


## Nobody chats with a murderer as if nothing had happened. True if that is all they talk about.
func refuses_to_chat(unit: Unit) -> bool:
	if not Law.can_tell(unit) or Law.worst(world.state, area()) != "murder":
		return false
	_warned = true
	_accuser = unit
	_accuse(Law.wanted_dialog(world.state, area(), unit.name, true))
	return true


# --- Violence -----------------------------------------------------------------

func is_crime(target: Unit) -> bool:
	return target.side == Unit.Team.NEUTRAL and not target.is_outlaw and area() != ""


func in_progress() -> bool:
	return not _victims.is_empty()


## The attacked person, and their friends who draw their weapons at the same moment.
func add_victim(unit: Unit) -> void:
	if not unit in _victims:
		_witnesses.erase(unit)
		_victims.append(unit)
	for friend: Unit in world.units:
		if friend != unit and friend.alive() and friend.group == unit.group and friend.side != Unit.Team.PARTY and not friend in _victims and not friend in _witnesses:
			_witnesses.append(friend)


## Whoever sees or hears a blow against somebody peaceful reacts at once, each person only once.
func spread_alarm(victim: Unit) -> void:
	if not in_progress() or world.battle == null:
		return
	var loud: int = Law.noise(world.hero.uses_gun(), world.sneaking)
	for unit: Unit in world.units.duplicate():
		if unit in _witnesses or unit in _victims or not Law.can_tell(unit):
			continue
		var distance: int = mini(HexGrid.distance(unit.cell, victim.cell), HexGrid.distance(unit.cell, world.hero.cell))
		var seen: bool = HexGrid.distance(unit.cell, world.hero.cell) <= _sight(unit) + (0 if world.sneaking else 5) and world.map.sees(unit.cell, world.hero.cell)
		if distance > loud and not seen:
			continue
		_witnesses.append(unit)
		if Law.steps_in(unit, victim):
			world.floats.add(unit, str(_pick(world._texts["alarm"]["help"])).format({"t": victim.name}), UiKit.RED)
			world.battle.provoke(unit)
		else:
			_running.append(unit)
			world.floats.add(unit, str(_pick(world._texts["alarm"]["flee"])).format({"t": victim.name}), UiKit.AMBER)


## Everybody who is scared moves away from the hero, a few cells per round.
func run_away() -> void:
	for unit: Unit in _running:
		if unit.alive() and unit.side == Unit.Team.NEUTRAL:
			_flee(unit)


func _flee(unit: Unit) -> void:
	for i: int in FLIGHT_STEPS:
		if world.battle == null or not unit.alive():
			return
		var best: Vector2i = unit.cell
		for cell: Vector2i in HexGrid.neighbors(unit.cell):
			if world.map.contains(cell) and not world.map.blocked(cell) and world.map.object_at(cell).is_empty() and not cell in world.occupied() \
				and HexGrid.distance(cell, world.hero.cell) > HexGrid.distance(best, world.hero.cell):
				best = cell
		if best == unit.cell:
			return
		await world._glide(unit, best, FLIGHT_TIME)


## Whether everybody still fighting only does so because of the hero's crime.
func can_surrender() -> bool:
	return in_progress() and world.battle != null and world.battle.enemies_of(world.hero).all(func(unit: Unit) -> bool: return unit in _victims or unit in _witnesses)


## The fight is over. Whoever survived tells everybody, and calms down as far as possible.
func settle() -> void:
	if not in_progress():
		return
	var dead: Array[Unit] = []
	var tellers: int = 0
	for unit: Unit in _victims + _witnesses:
		if not unit.alive() and not unit.is_spared:
			dead.append(unit)
		elif unit in _victims or unit.alive():
			tellers += 1
		if unit.alive() and unit.side == Unit.Team.HOSTILE:
			unit.side = Unit.Team.NEUTRAL
		world.state.map_state()["hostile"].erase(unit.group)
	if tellers > 0 and area() != "": # In the wild and at SPATZ there is nobody to tell.
		_accuse_in_public(dead)
	elif tellers == 0 and not dead.is_empty():
		_leave_a_riddle(dead)
	_clear_crime()


func _accuse_in_public(dead: Array[Unit]) -> void:
	_warned = true
	Law.report(world.state, area(), "murder", dead.size())
	if dead.is_empty():
		Law.report(world.state, area(), "assault", 1)
	for unit: Unit in dead:
		if unit.faction != "":
			world._gain("rep:%s:%d" % [unit.faction, World.VICTIM_STANDING])
	var line: String = str(world._texts["alarm"]["known" if dead.is_empty() else "known_murder"]).format({"area": Law.place_text(area())})
	world.say(line, UiKit.RED)
	world.tracker.tell(line)


func _leave_a_riddle(dead: Array[Unit]) -> void:
	world.say(world._texts["alarm"]["unknown"], UiKit.PAPER)
	if not world.state.unsolved.has(world.map.id):
		world.state.unsolved[world.map.id] = []
	for unit: Unit in dead:
		world.state.unsolved[world.map.id].append(unit.type)


## Somebody stumbled over the bodies while the hero was away.
func _find_the_dead() -> void:
	var found: Array = world.state.unsolved.get(world.map.id, [])
	if found.is_empty() or not world.units.any(func(unit: Unit) -> bool: return Law.can_tell(unit)):
		return
	var names: Array = found.map(func(type: String) -> String: return str(Content.unit(type)["name"]))
	world.say(str(world._texts["alarm"]["found"]).format({"t": ", ".join(names)}), UiKit.AMBER)
	world.state.unsolved.erase(world.map.id)


func _clear_crime() -> void:
	_victims.clear()
	_witnesses.clear()
	_running.clear()


func _pick(lines: Array) -> Variant:
	return lines[randi_range(0, lines.size() - 1)]
