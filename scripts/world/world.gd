class_name World
extends Control

## Runs one game: exploring, talking, fighting, travelling. Connects the plain
## simulation in scripts/core with picture and panels.

signal ended(slides: Array)
signal died(title: String, text: String)
signal menu_requested
signal reload_requested
signal feedback_requested

enum Mode { EXPLORE, WALKING, BUSY, COMBAT, WINDOW, CITY }

const WALK_TIME: float = 0.29
const RUN_TIME: float = 0.17
const FIGHT_STEP_TIME: float = 0.2
const NAMED_VICTIM_KARMA: int = -5
const VICTIM_STANDING: int = -12
const EDGE: float = 12.0
const SCROLL_SPEED: float = 760.0
## A held right mouse button moves the map after this distance. Less than that is a plain right click.
## A resting mouse looks again after so many frames.
const HOVER_PAUSE: int = 6
const GRAB_DISTANCE: float = 6.0
## Way of the mouse with the middle button held that turns the camera by a quarter.
const TURN_DRAG: float = 110.0
const FOLLOW_ATTEMPTS: int = 3
const EARSHOT: int = 12
const CRY_CHANCE: float = 0.10
const TALK_PAUSE: float = 3.0
const RUMOR_CHANCE: float = 0.4
## A rest this long mends broken bones. People are practical about it.
const HEALING_REST: int = 6
## Footsteps stay in the background.
## Walking makes the clock move, one minute after this many cells.
const CELLS_PER_MINUTE: int = 6
const STEP_LOUDNESS: float = -13.0
const TEARING_DAMAGE: int = 14
const STEP_SOUNDS: Dictionary = {"wood": "step_wood", "dirt": "step_dirt", "metal": "step_metal"}
## The hero has come home after the ending and decided to keep going.
const GOES_ON: String = "weiter"
## Endings after which SPATZ is still sitting there.
const SPARROW_STAYS: Array[String] = ["amt", "gewalt", "beschluss", "anruf", "retoure", "haelfte", "flaschen", "doktor"]
const SILENT_KINDS: Array[String] = ["drone", "pigeon", "vacuum"]

var state: GameState = null
var map: HexMap = null
var hero: Unit = null
var units: Array[Unit] = []
var battle: Battle = null
var mode: Mode = Mode.BUSY
var armed: bool = false
var attack_mode: String = "single"
var _hover_place: Vector2 = Vector2.INF
var sneaking: bool = false
var floats: FloatLayer = null
var combat_hud: CombatHud = null
var level_notice: LevelNotice = LevelNotice.new()
var chapter_card: ChapterCard = ChapterCard.new()
var tracker: QuestTracker = null
var compass: Compass = Compass.new()
## The backpack next to the picture. Only visible on wide screens.
var side_pack: SidePack = SidePack.new()
var coach: Coach = Coach.new()

var justice: Justice = Justice.new(self)
var days: DayKeeper = DayKeeper.new(self)

var _texts: Dictionary = Content.texts()
var _dialog: Dictionary = {}
var _speaker: String = ""
## Recipe of the voice that belongs to the speaker, see Voice.
var _voice: String = ""
var _speaker_look: Dictionary = {}
var _dialog_object: Dictionary = {}
var _redirect: Vector2i = Vector2i(-1, -1)
var _hover: Vector2i = Vector2i(-1, -1)
var _dragged: float = 0.0
var _grabbed: bool = false
var _grab_length: float = 0.0
## The next attack asks for a body part, whatever the kind of attack is.
var _aim_once: bool = false
var _city: TravelMap = null
var _city_target: String = ""
var _watched: int = -1
var _idle_time: float = 0.0
var _steps: int = 0
## Cells the hero has walked since the clock last moved.
var _cells: int = 0
## The weather that has been announced last.
var _weather: String = ""
var _was_dark: bool = false
## Bodies that something walks around in, by what they are now.
var _hosts: Dictionary = {}
var _talk: Dictionary = {}
var _talk_pause: float = 0.0
var _told: Array[Dictionary] = []
## Companions who have already called for help in this fight.
var _alarmed: Array[Unit] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var view: WorldView = $View
@onready var windows: Control = $Windows
@onready var bar: InterfaceBar = $Bar
@onready var dialog_panel: DialogPanel = $Dialog


func _ready() -> void:
	PerfProbe.source = _describe_for_log
	_rng.randomize()
	floats = FloatLayer.new(view)
	view.add_sibling(floats)
	combat_hud = CombatHud.new(view)
	combat_hud.focused.connect(func(unit: Unit) -> void: view.center_on(Vector2(unit.cell)))
	floats.add_sibling(combat_hud)
	combat_hud.aimed.connect(_aim_at)
	combat_hud.add_sibling(compass)
	compass.turned.connect(_turn_camera)
	compass.home_requested.connect(_on_action.bind("center"))
	combat_hud.add_sibling(level_notice)
	combat_hud.add_sibling(chapter_card)
	combat_hud.add_sibling(coach)
	tracker = QuestTracker.new(view)
	tracker.opened.connect(_on_action.bind("quests"))
	tracker.switched.connect(_on_action.bind("track"))
	combat_hud.add_sibling(tracker)
	level_notice.opened.connect(_on_action.bind("character"))
	bar.action.connect(_on_action)
	dialog_panel.chosen.connect(_on_option)
	dialog_panel.hide()
	side_pack.used.connect(_use_item)
	side_pack.changed.connect(_state_changed)
	add_child(side_pack)
	resized.connect(_arrange)
	_arrange()


func _exit_tree() -> void:
	if PerfProbe.source.get_object() == self:
		PerfProbe.source = Callable()


## What the recording of the performance wants to know about the moment.
func _describe_for_log() -> Dictionary:
	if state == null or map == null or hero == null:
		return {}
	var moods: Dictionary = {Mode.EXPLORE: "Erkunden", Mode.WALKING: "Laufen", Mode.WINDOW: "Fenster offen", Mode.CITY: "Stadtplan"}
	return {
		"ort": str(map.def["name"]), "lage": "Kampf" if battle != null else str(moods.get(mode, "Beschäftigt")),
		"figuren": units.size(), "gegner": battle.enemies_of(hero).size() if battle != null else 0,
		"spielzeit": state.clock_text(), "wetter": Atmosphere.weather(state), "drehung": HexGrid.turn, "waende_flach": int(view.flat),
		"stufe": state.level(), "leben": hero.hp, "erfahrung": int(state.hero["xp"]), "feld_x": hero.cell.x, "feld_y": hero.cell.y,
	}


## For a report of the player: where everybody stands and what was said last.
func report() -> Dictionary:
	if state == null or hero == null:
		return {}
	_store_party()
	var plain: RegEx = RegEx.create_from_string("\\[/?[a-z]+[^\\]]*\\]")
	return {"situation": _describe_for_log(), "lines": plain.sub("\n".join(bar.last_lines()), "", true)}


## A wide window has room for the backpack on the right. Everything else stays left of it.
func _arrange() -> void:
	var side: float = WideLayout.side_width(size.x)
	for part: Control in [view, bar, windows, dialog_panel, floats, combat_hud, level_notice, chapter_card, tracker, compass, coach]:
		part.offset_right = -side
	side_pack.visible = side > 0.0
	side_pack.position = Vector2(size.x - side, 0)
	side_pack.size = Vector2(side, size.y)
	side_pack.refresh()


func begin(new_state: GameState) -> void:
	state = new_state
	side_pack.show_state(state)
	enter_map(state.map_id, state.cell)
	_teach("gehen")
	say(Language.t("Alt zeigt alles, was sich anfassen lässt, und legt die Wände flach. Rechtsklick zeigt, wie. Rechts halten und ziehen verschiebt die Karte. F1 erklärt den Rest."), UiKit.AMBER)


func say(text: String, color: Color = UiKit.GREEN) -> void:
	bar.say(text, color)
	if dialog_panel.visible:
		dialog_panel.notice(text)


# --- Maps ---------------------------------------------------------------------

func entry_cell(map_id: String, entry: String) -> Vector2i:
	return HexMap.to_cell(Content.map(map_id)["entries"][entry])


func enter_map(map_id: String, cell: Vector2i) -> void:
	battle = null
	armed = false
	state.map_id = map_id
	map = HexMap.new(map_id, _plan_of(map_id))
	state.cell = cell
	units.clear()
	_hosts.clear()
	_was_dark = Atmosphere.is_dark(state.minutes)
	_talk = {}
	_restore_objects()
	hero = state.make_hero_unit()
	units.append(hero)
	for raw: Variant in map.def.get("units", []):
		_spawn(raw as Dictionary)
	_place_companions()
	days.arrive()
	view.show_map(map, units)
	view.center_on(Vector2(cell), true)
	view.reveal_around(hero)
	floats.clear()
	bar.show()
	mode = Mode.EXPLORE
	PerfProbe.mark("Ort", str(map.def["name"]))
	say(str(map.def["name"]) + ".", UiKit.AMBER)
	refresh()
	if map_id == GameState.START_MAP and state.flags.has("finale") and not state.flags.has(GOES_ON):
		_come_home()
	elif not in_encounter():
		_comment_on_place()
	_greet_arrival()
	justice.arrive()
	if units.any(func(unit: Unit) -> bool: return unit.side == Unit.Team.HOSTILE and unit.max_ap > 0):
		_teach("schleichen")


## A copy of the map without the things nobody knows about yet.
func _plan_of(map_id: String) -> Dictionary:
	var plan: Dictionary = Content.map(map_id).duplicate(true)
	plan["objects"] = (plan.get("objects", []) as Array).filter(func(object: Dictionary) -> bool: return state.check_all(object.get("if", [])))
	Routine.arrange(state, map_id, plan)
	Jobs.furnish(state, map_id, plan)
	Ancestry.furnish(state, map_id, plan)
	return plan


## What a map does once when the hero arrives under certain conditions.
func _greet_arrival() -> void:
	var greeted: bool = false
	for greeting: Dictionary in map.def.get("arrivals", []):
		var key: String = "ankunft_" + str(greeting["id"])
		if state.flags.has(key) or not state.check_all(greeting.get("if", [])):
			continue
		state.flags[key] = true
		greeted = true
		for effect: Variant in greeting["do"]:
			_run_effect(str(effect))
	if greeted: # Whatever the greeting talks about is there right away.
		_catch_up()


func _restore_objects() -> void:
	var saved: Dictionary = state.map_state()
	for object: Dictionary in map.objects.duplicate():
		var id: String = object["id"]
		if id in saved["gone"]:
			map.remove_object(object)
		elif id in saved["open"]:
			map.set_open(object, true)


## Things and people of a "live" map come and go as soon as their conditions change.
## Everywhere else only those who keep to the night do, when it falls and when it ends.
func _catch_up(only_night: bool = false) -> void:
	var saved: Dictionary = state.map_state()
	var skips: Callable = func(data: Dictionary) -> bool: return only_night and not (data.get("if", []) as Array).any(func(condition: String) -> bool: return condition.ends_with("night"))
	for object: Dictionary in map.objects.duplicate():
		if not skips.call(object) and not state.check_all(object.get("if", [])):
			map.remove_object(object)
			view.remove_prop(HexMap.to_cell(object["at"]))
	for raw: Dictionary in Content.map(map.id)["objects"]:
		var present: bool = map.objects.any(func(object: Dictionary) -> bool: return object["id"] == raw["id"])
		if not present and not skips.call(raw) and not raw["id"] in saved["gone"] and state.check_all(raw.get("if", [])):
			map.place_object(raw.duplicate(true))
			view.show_object(map.objects.back())
	for spec: Dictionary in map.def.get("units", []):
		if skips.call(spec):
			continue
		var there: Array[Unit] = units.filter(func(unit: Unit) -> bool: return unit.id == str(spec["id"]) and unit.side != Unit.Team.PARTY)
		if there.is_empty():
			_appear(spec["id"])
		elif there[0].alive() and not state.check_all(spec.get("if", [])):
			units.erase(there[0])
			view.remove_unit(there[0])


## Beds with "asleep" have somebody in them until that flag is set.
func _tuck_in() -> void:
	for object: Dictionary in map.objects:
		if object.has("asleep"):
			var sleeping: bool = not state.flags.has(object["asleep"])
			if object.get("sleeping", false) != sleeping:
				object["sleeping"] = sleeping
				view.refresh_prop(HexMap.to_cell(object["at"]))


func _spawn(spec: Dictionary) -> void:
	var type: String = spec["type"]
	var saved: Dictionary = state.map_state()
	if not state.check_all(spec.get("if", [])):
		return
	var memory: Dictionary = state.map_state(Routine.memory_of(type, map.id))
	if spec["id"] in saved["gone"] or spec["id"] in memory["gone"] or state.companions.has(type) or state.flags.has(type + "_tot") and not (saved["dead"] as Dictionary).has(spec["id"]):
		return
	var unit: Unit = Unit.from_type(type)
	unit.id = spec["id"]
	unit.cell = HexMap.to_cell(spec["at"])
	unit.home = unit.cell
	unit.facing = int(spec.get("facing", 1))
	unit.group = spec.get("group", type)
	var calm: bool = _is_calm(spec) or _is_calm(Content.unit(type))
	var angry: bool = unit.dialog == "" and state.hated_by(unit.faction)
	if spec.get("side", "") == "hostile" and not calm or unit.group in saved["hostile"] or unit.group in memory["hostile"] or angry:
		unit.side = Unit.Team.HOSTILE
	unit.is_spared = Fate.is_protected(state, type)
	if spec.has("elite"):
		Elite.strengthen(unit, spec["elite"], str(spec.get("title", "")))
	else:
		Elite.meet(state, unit, "%s/%s" % [map.id, unit.id])
	if spec.get("wanted", false):
		Elite.grow(unit, state.level())
	else:
		Elite.season(state, unit)
	Rules.toughen(unit, state.difficulty)
	_soften(unit, spec)
	if (saved["dead"] as Dictionary).has(unit.id) or spec.get("dead", false):
		unit.hp = 0
		unit.cell = HexMap.to_cell((saved["dead"] as Dictionary).get(unit.id, spec["at"]))
	units.append(unit)


## Somebody has prepared this fight and it shows, for one in a place or for a whole kind.
func _soften(unit: Unit, spec: Dictionary = {}) -> void:
	for data: Dictionary in [spec, Content.unit(unit.type)]:
		if data.has("weak_if") and state.check_all(data["weak_if"]):
			Rules.weaken(unit)
			return


## Enemies of a place, or a whole kind of them, that have no quarrel with the hero any more.
func _is_calm(data: Dictionary) -> bool:
	return data.has("calm_if") and state.check_all(data["calm_if"])


## Whoever has just been given a reason lowers the weapon, but not a group the hero attacked.
func _calm_down() -> void:
	for spec: Dictionary in map.def.get("units", []):
		if spec.get("side", "") != "hostile" or not (_is_calm(spec) or _is_calm(Content.unit(spec["type"]))):
			continue
		for unit: Unit in units:
			if unit.id == str(spec["id"]) and unit.side == Unit.Team.HOSTILE and not unit.group in state.map_state()["hostile"]:
				unit.side = Unit.Team.NEUTRAL


func _place_companions() -> void:
	for id: String in state.companions:
		units.append(_make_companion(id))


func _make_companion(id: String) -> Unit:
	var unit: Unit = Unit.from_type(id)
	unit.id = id
	unit.side = Unit.Team.PARTY
	Company.prepare(state, unit)
	unit.hp = clampi(int(state.companions[id]), 1, unit.max_hp)
	unit.cell = map.free_cell_near(hero.cell, occupied())
	return unit


func occupied() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for unit: Unit in units:
		if unit.alive():
			out.append(unit.cell)
	return out


## Cells the hero cannot walk through. Companions make room.
func in_the_way() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for unit: Unit in units:
		if unit.alive() and unit.side != Unit.Team.PARTY:
			out.append(unit.cell)
	return out


func unit_at(cell: Vector2i) -> Unit:
	var body: Unit = null
	for unit: Unit in units:
		if unit.cell == cell:
			if unit.alive():
				return unit
			body = unit
	return body


## Everybody who died on this cell, in the order of the unit list.
func bodies_at(cell: Vector2i) -> Array[Unit]:
	return units.filter(func(unit: Unit) -> bool: return unit.cell == cell and not unit.alive())


func find_unit(type: String) -> Unit:
	for unit: Unit in units:
		if unit.type == type or unit.id == type:
			return unit
	return null


func leave_through(target: Dictionary) -> void:
	if not state.check_all(target.get("if", [])):
		say(target["barred"], UiKit.AMBER)
		tracker.tell(target["barred"])
		AudioManager.play("click")
		return
	_store_party()
	if target.has("flag") and not state.flags.has(target["flag"]):
		state.flags[target["flag"]] = true
		say(state.apply("quest:stollen:done"))
		_gain("xp:60")
		var start: Array = Content.load_file("city")["stollen_exit"]
		state.city_position = Vector2(float(start[0]), float(start[1]))
	if target.has("place") and not target["place"] in state.known_places:
		_gain("place:%s" % target["place"])
	if target.has("minutes"):
		advance_time(int(target["minutes"]))
	if target.has("to"):
		open_plan(target["to"])
	else:
		_travel_to(target["map"], target["entry"])


func _travel_to(map_id: String, entry: String) -> void:
	enter_map(map_id, entry_cell(map_id, entry))
	_autosave()


func _autosave() -> void:
	if not in_encounter():
		SaveStore.write(0, state)


func _store_party() -> void:
	state.store_hero_unit(hero)
	for unit: Unit in units:
		if _is_companion(unit) and unit.alive():
			state.companions[unit.id] = unit.hp


# --- City ---------------------------------------------------------------------

func in_encounter() -> bool:
	return map.def.get("encounter", false)


## Opens one of the plans: "city" or "region".
func open_plan(plan: String) -> void:
	mode = Mode.CITY
	PerfProbe.mark("Reise", "Stadtplan" if plan == "city" else "Umland")
	floats.clear()
	floats.hint = ""
	bar.hide()
	var here: String = _place_of(map.id)
	if (Content.load_file(plan)["places"] as Dictionary).has(here):
		_set_plan_position(plan, TravelMap.place_position(here))
	_show_plan(plan)


func _set_plan_position(plan: String, at: Vector2) -> void:
	if plan == "city":
		state.city_position = at
	else:
		state.region_position = at


func _show_plan(plan: String) -> void:
	mode = Mode.CITY
	AudioManager.play_music("stadt" if plan == "city" else "umland")
	AudioManager.play_weather("", false)
	_city = CityMap.new(state, state.city_position) if plan == "city" else RegionMap.new(state, state.region_position)
	_city.arrived.connect(_on_city_arrived)
	_city.interrupted.connect(_on_encounter)
	windows.add_child(_city)
	if _city_target != "" and in_encounter():
		_city.go_to(_city_target)
	_city_target = ""


func _place_of(map_id: String) -> String:
	return str(Content.map(map_id).get("place", map_id))


func _close_city() -> void:
	if _city != null:
		_set_plan_position(_city.area, _city.marker())
		_city_target = _city.target()
		_city.queue_free()
		_city = null
	settle_time()


func _on_city_arrived(place: String) -> void:
	_close_city()
	_city_target = ""
	var data: Dictionary = Content.place(place)
	if data.has("to"):
		_set_plan_position(data["to"], TravelMap.place_position(data["at_place"]))
		_show_plan(data["to"])
		return
	state.place = place
	_travel_to(data["map"], data["entry"])


func _on_encounter(encounter: Dictionary) -> void:
	if encounter["kind"] == "talk":
		state.flags["traf_" + str(encounter["id"])] = true
		var look: Dictionary = encounter.get("look", Content.unit(str(encounter["dialog"])).get("look", {}))
		start_dialog(encounter["dialog"], encounter["name"], look, {})
		return
	var plan: String = _city.area
	var scene: String = str(Content.load_file(plan)["scenes"][_city.terrain()])
	_close_city()
	state.maps.erase(scene)
	enter_map(scene, entry_cell(scene, "city"))
	_place_strangers(encounter["units"], entry_cell(scene, "feind"), false)
	_place_strangers(encounter.get("friends", []), entry_cell(scene, "city") + Vector2i(4, 0), true)
	say(encounter["text"], UiKit.AMBER)
	_show_note(Language.t("Unterwegs"), encounter["text"], [{"text": Language.t("Kämpfen"), "do": ["fight:begegnung"]}, {"text": Language.t("Weglaufen"), "skill": "survival", "min": 45, "do": ["goto:" + plan]}], Content.unit(str(encounter["units"][0])).get("look", {}))


## Starts an encounter by name, for example after taking sides in a conversation.
func _start_encounter(id: String) -> void:
	for entry: Dictionary in Content.load_file(_city.area)["encounters"]:
		if entry["id"] == id:
			_on_encounter(entry)
			return


func _place_strangers(types: Array, middle: Vector2i, friendly: bool) -> void:
	var before: int = units.size()
	for index: int in types.size():
		var unit: Unit = Unit.from_type(str(types[index]))
		unit.id = "%s%d" % ["hilfe" if friendly else "begegnung", before + index]
		unit.group = "hilfe" if friendly else "begegnung"
		unit.side = Unit.Team.PARTY if friendly else Unit.Team.HOSTILE
		unit.is_guest = friendly
		Elite.season(state, unit)
		Elite.meet(state, unit, "%d/%d" % [state.minutes, index])
		Rules.toughen(unit, state.difficulty)
		_soften(unit)
		var spread: Vector2i = Vector2i(_rng.randi_range(-3, 2), _rng.randi_range(-4, 4))
		unit.cell = map.free_cell_near(middle + spread, occupied())
		unit.home = unit.cell
		units.append(unit)
		view.add_unit(unit)


func _is_companion(unit: Unit) -> bool:
	return unit.side == Unit.Team.PARTY and not unit.is_hero and not unit.is_guest


# --- Time ---------------------------------------------------------------------

func advance_time(minutes: int) -> void:
	state.minutes += minutes
	settle_time()


## Collects what the passing time has done to the people in the fortress.
func settle_time() -> void:
	var maier_was_alive: bool = not state.flags.has("maier_tot")
	var dead: int = state.pass_time(0)
	if dead > 0:
		var lines: Array = _texts["dry"]
		say(str(lines[mini(state.dry_days - 1, 1)]).format({"n": dead, "r": state.residents}), UiKit.RED)
		if maier_was_alive and state.flags.has("maier_tot"):
			say(_texts["maier_dead"], UiKit.RED)
	elif state.day() - 1 == GameState.REAL_WATER_DAYS + state.water_bonus and not state.flags.has("wasser_fliesst") and not state.flags.has("trocken_gewarnt"):
		state.flags["trocken_gewarnt"] = true
		say(_texts["dry_warning"], UiKit.RED)
	var reports: Array[Dictionary] = Home.pass_days(state)
	reports.append_array(Succession.pass_days(state))
	for news: Dictionary in reports:
		say(news["text"], UiKit.RED if news["bad"] else UiKit.GREEN)
	for story: Dictionary in Meanwhile.pass_days(state):
		if story["known"]: # Only what the hero has already heard of gets around that quickly.
			say(Language.t("Man erzählt sich: %s") % story["text"], UiKit.AMBER)
			tracker.tell(Language.t("Man erzählt sich: %s") % story["headline"])
	if not reports.is_empty() and battle == null and map.def.get("live", false):
		_catch_up()
	refresh()


func rest(hours: int) -> void:
	_store_party()
	advance_time(hours * 60)
	state.heal(ceili(state.max_hp() * minf(1.0, hours / 8.0)))
	PerfProbe.mark("Rast", "%d Stunden" % hours)
	if hours >= HEALING_REST:
		state.injuries.clear()
	for id: String in state.companions:
		state.companions[id] = 999
	for unit: Unit in units:
		if _is_companion(unit):
			unit.hp = unit.max_hp
	state.update_hero_unit(hero)
	say(Language.t("Du rastest %d %s. Es ist %s.") % [hours, Language.t("Stunde") if hours == 1 else Language.t("Stunden"), state.clock_text()])
	refresh()


# --- Every frame --------------------------------------------------------------

func refresh() -> void:
	var started: int = PerfProbe.begin()
	_refresh_all()
	PerfProbe.end("refresh", started)


func _refresh_all() -> void:
	if hero == null or state == null:
		return
	_tuck_in()
	_follow_fate()
	if mode in [Mode.EXPLORE, Mode.WALKING]:
		days.follow()
	var hero_turn: bool = battle != null and mode == Mode.COMBAT
	if battle != null:
		state.store_hero_unit(hero)
	side_pack.refresh()
	bar.refresh(hero, state, attack_label(), battle != null, hero_turn, armed, sneaking)
	_refresh_sky()
	view.threats = battle.enemies_of(hero) if battle != null else ([] as Array[Unit])
	floats.wounded = battle.fighters.filter(func(unit: Unit) -> bool: return unit.alive()) if battle != null else ([] as Array[Unit])
	combat_hud.refresh(battle, hero, hero_turn, attack_mode == "burst")
	level_notice.refresh(state, battle != null, mode in [Mode.WINDOW, Mode.CITY])
	chapter_card.refresh(state, battle != null or mode in [Mode.WINDOW, Mode.CITY])
	_refresh_tracker()
	_offer_lessons()
	for unit: Unit in units:
		var unit_view: UnitView = view.view_of(unit)
		if unit_view != null:
			unit_view.selected = battle != null and not battle.finished() and battle.active() == unit


func _teach(lesson: String) -> void:
	coach.teach(state, lesson)


## Out of a fight there is time for a lesson, one after the other. Nobody reads two at once.
func _offer_lessons() -> void:
	if battle != null:
		if hero.uses_gun() and hero.loaded <= 1:
			_teach("laden")
		return
	if mode in [Mode.WINDOW, Mode.CITY] or coach.is_talking():
		return
	if state.overloaded():
		_teach("last")
	elif hero.hp * 2 < hero.max_hp:
		_teach("heilen")
	else:
		var waiting: Array[String] = Lessons.waiting(state)
		if not waiting.is_empty():
			_teach(waiting[0])


## Quests that have lost their point come to an end, and nobody is protected longer than needed.
func _follow_fate() -> void:
	for text: String in Fate.settle(state):
		say(text, UiKit.AMBER)
	for unit: Unit in units:
		if not unit.is_hero:
			unit.is_spared = Fate.is_protected(state, unit.type)


## Light, weather, their sounds, and the tune that fits the hour and the danger.
func _refresh_sky() -> void:
	var weather: String = Atmosphere.weather(state)
	view.set_ambience(state.minutes, weather)
	if mode == Mode.CITY:
		return
	var dark: bool = Atmosphere.is_dark(state.minutes)
	if dark != _was_dark and battle == null:
		_was_dark = dark
		_catch_up(true)
	var tune: String = str(map.def.get("music", "stadt"))
	if battle != null:
		tune = "kampf"
	elif Atmosphere.is_dark(state.minutes):
		tune = AudioManager.at_night(tune)
	AudioManager.play_music(tune)
	AudioManager.play_weather(weather, map.is_outside())
	if map.is_outside() and weather != _weather:
		if _weather != "" or weather != "wolken":
			var lines: Array = Atmosphere.data(weather)["start"]
			say(str(lines[_rng.randi_range(0, lines.size() - 1)]))
		_weather = weather


## New ways to the goal are news, and so is one that has just been closed.
func _tell_leads() -> void:
	if QuestGuide.leads_over(state, GameState.MAIN_QUEST):
		return
	for entry: Dictionary in QuestGuide.leads(state, GameState.MAIN_QUEST):
		var key: String = "spur_%s_%s" % ["verbaut" if entry["closed"] else "gemeldet", entry["id"]]
		if state.flags.has(key):
			continue
		state.flags[key] = true
		if entry["closed"]:
			tracker.tell(Language.t("Dieser Weg ist zu: %s") % entry["title"])
		elif state.flags.has("auftrag"):
			tracker.tell(Language.t("Neue Spur zu SPATZ: %s (M)") % entry["title"])


## Points the tracker at the next step, or at the exit that leads there.
func _refresh_tracker() -> void:
	_tell_leads()
	tracker.visible = battle == null and mode != Mode.CITY
	tracker.refresh(state)
	tracker.goal = Vector2i(-1, -1)
	tracker.goal_unit = null
	var at: Dictionary = QuestGuide.next_step(state, state.tracked).get("at", {})
	if at.is_empty():
		return
	if at["map"] != map.id:
		var leg: Dictionary = QuestGuide.next_leg(state, map.id, at["map"])
		if leg.has("rect"):
			var way_out: Rect2i = leg["rect"]
			tracker.goal = way_out.position + (way_out.size - Vector2i.ONE) / 2
	elif at.has("unit"):
		tracker.goal_unit = find_unit(at["unit"])
	else:
		for object: Dictionary in map.objects:
			if object["id"] == at["object"]:
				tracker.goal = HexMap.to_cell(object["at"])


func attack_label() -> String:
	match attack_mode:
		"aimed":
			return Language.t("Gezielt  AP %d") % Battle.attack_cost(hero, "torso", false)
		"burst":
			return Language.t("Dauerfeuer  AP %d") % Battle.attack_cost(hero, "", true)
	return Language.t("Einzeln  AP %d") % Battle.attack_cost(hero, "", false)


func _process(delta: float) -> void:
	coach.covered = mode == Mode.WINDOW or chapter_card.visible
	side_pack.set_usable(mode in [Mode.EXPLORE, Mode.WALKING, Mode.COMBAT])
	view.flat = WallSight.is_flat(Input.is_key_pressed(KEY_ALT) and mode != Mode.WINDOW)
	if state == null or map == null or mode in [Mode.CITY, Mode.WINDOW]:
		floats.hint = ""
		floats.names = false
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		return
	floats.names = Input.is_key_pressed(KEY_ALT)
	_scroll(delta)
	compass.show_home(view.wandering and not view.shows(hero.cell))
	_update_hover()
	if mode in [Mode.EXPLORE, Mode.WALKING]:
		_continue_talk(delta)
	if mode == Mode.EXPLORE:
		_idle_time += delta
		if _idle_time > 1.1:
			_idle_time = 0.0
			_idle()


func _scroll(delta: float) -> void:
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var mouse: Vector2 = get_viewport().get_mouse_position()
	if DisplayServer.window_is_focused() and Rect2(Vector2.ZERO, size).has_point(mouse):
		if mouse.x < EDGE:
			direction.x -= 1.0
		elif mouse.x > size.x - EDGE:
			direction.x += 1.0
		if mouse.y < EDGE:
			direction.y -= 1.0
		elif mouse.y > size.y - EDGE:
			direction.y += 1.0
	if not direction.is_zero_approx():
		view.scroll(direction * SCROLL_SPEED * (2.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0) * delta)


func _update_hover() -> void:
	var started: int = PerfProbe.begin()
	_find_hover()
	PerfProbe.end("hover", started)


func _find_hover() -> void:
	var mouse: Vector2 = view.get_local_mouse_position()
	var place: Vector2 = view.to_world(mouse)
	if place == _hover_place and Engine.get_process_frames() % HOVER_PAUSE != 0: # Only what is below a resting mouse may move.
		return
	_hover_place = place
	if not Rect2(Vector2.ZERO, view.size).has_point(mouse):
		floats.hint = ""
		view.hover = Vector2i(-1, -1)
		return
	var cell: Vector2i = view.pick(mouse)
	floats.hint = hint_for(cell)
	floats.hint_color = _hint_color(cell)
	_show_cursor(cell)
	if cell == _hover and mode != Mode.COMBAT:
		return
	_hover = cell
	view.hover = cell
	view.route.clear()
	if mode == Mode.COMBAT and unit_at(cell) == null and not armed:
		view.route = map.path(hero.cell, cell, occupied())
		view.route_affordable = floori(float(hero.ap) / hero.step_cost())


func hint_for(cell: Vector2i) -> String:
	var unit: Unit = unit_at(cell)
	if unit != null and unit.alive() and not unit.is_hero:
		var condition: String = _condition(unit)
		if battle != null and (unit.side == Unit.Team.HOSTILE or armed) and mode == Mode.COMBAT:
			var burst: bool = attack_mode == "burst"
			var reason: String = battle.why_not(hero, unit, "", burst)
			if reason != "":
				return "%s, %s: %s" % [unit.name, condition, reason]
			return "%s, %s: %d %%" % [unit.name, condition, battle.chance(hero, unit, "", burst)]
		if unit.is_asleep:
			return Language.t("%s schläft") % unit.name
		return unit.name if unit.side != Unit.Team.HOSTILE else "%s, %s" % [unit.name, condition]
	var bodies: Array[Unit] = bodies_at(cell)
	if not bodies.is_empty():
		return ", ".join(bodies.map(func(body: Unit) -> String: return body.name + (Language.t(" (Schrott)") if body.is_machine else Language.t(" (tot)"))))
	var object: Dictionary = map.object_at(cell)
	if not object.is_empty():
		var note: String = justice.owner_hint(object)
		return str(object.get("name", "")) + (Language.t(" (verschlossen)") if _is_locked(object) else "") + ("" if note == "" else ", " + note)
	if not map.exit_at(cell).is_empty():
		return Language.t("Nach draußen")
	if mode == Mode.COMBAT and not armed and not view.route.is_empty():
		return Language.t("%d AP") % (view.route.size() * hero.step_cost())
	return ""


func _hint_color(cell: Vector2i) -> Color:
	var unit: Unit = unit_at(cell)
	if unit == null and Law.owner_of(state, map.object_at(cell)) != "":
		return UiKit.RED.lightened(0.2)
	return UiKit.RED.lightened(0.2) if unit != null and unit.side == Unit.Team.HOSTILE and unit.alive() else UiKit.AMBER


func _show_cursor(cell: Vector2i) -> void:
	var unit: Unit = unit_at(cell)
	var shape: Input.CursorShape = Input.CURSOR_ARROW
	if armed or battle != null and unit != null and unit.alive() and unit.side == Unit.Team.HOSTILE:
		shape = Input.CURSOR_CROSS
	elif unit != null and not unit.is_hero or not map.object_at(cell).is_empty():
		shape = Input.CURSOR_POINTING_HAND
	Input.set_default_cursor_shape(shape)


func _condition(unit: Unit) -> String:
	if Monster.heads_left(unit) > 1:
		return Language.t("noch %d Köpfe") % Monster.heads_left(unit)
	var share: float = float(unit.hp) / unit.max_hp
	if share >= 0.99:
		return Language.t("unverletzt")
	if share > 0.6:
		return Language.t("angekratzt") if not unit.is_machine else Language.t("verbeult")
	return Language.t("verwundet") if share > 0.3 else Language.t("am Ende")


## People mumble and wander. Hostile ones look out for the hero.
func _idle() -> void:
	var started: int = PerfProbe.begin()
	_keep_busy()
	PerfProbe.end("idle", started)


func _keep_busy() -> void:
	if _look_for_trouble() or justice.look_out():
		return
	if _talk.is_empty() and _rng.randf() < 0.12:
		_start_talk()
	for unit: Unit in units.duplicate():
		if not unit.alive() or unit.is_hero:
			continue
		var distance: int = HexGrid.distance(unit.cell, hero.cell)
		if unit.side == Unit.Team.HOSTILE:
			_call_out(unit, distance)
			continue
		if unit.is_asleep:
			if distance < EARSHOT and _rng.randf() < 0.05:
				floats.add(unit, Routine.line("snores", _rng))
			continue
		if not unit.barks.is_empty() and distance < EARSHOT and _rng.randf() < 0.035 and not unit in _talk.values():
			floats.add(unit, _remark(unit))
		if unit.side == Unit.Team.PARTY:
			if distance > 3:
				_step_towards(unit, hero.cell)
		elif unit.homeward:
			days.walk_on(unit)
		elif unit.wanders and _rng.randf() < 0.22:
			var goal: Vector2i = unit.cell + HexGrid.DIRECTIONS[_rng.randi_range(0, 5)]
			if HexGrid.distance(goal, unit.home) <= 4 and not map.blocked(goal) and not goal in occupied() and map.object_at(goal).is_empty():
				_glide(unit, goal, WALK_TIME * 1.4)


## Some creatures wait for company and are heard long before they are seen.
func _call_out(unit: Unit, distance: int) -> void:
	var cries: Array = Content.unit(unit.type).get("cries", [])
	if not cries.is_empty() and distance < EARSHOT * 2 and _rng.randf() < CRY_CHANCE:
		floats.add(unit, str(cries[_rng.randi_range(0, cries.size() - 1)]))


## Something from the person's own life, or gossip about what the hero has done.
func _remark(unit: Unit) -> String:
	var lines: Array = unit.barks
	if not unit.is_machine and unit.side == Unit.Team.NEUTRAL and _rng.randf() < RUMOR_CHANCE:
		var at_home: bool = map.id == GameState.START_MAP
		var fitting: Array = (_texts["rumors"] as Array).filter(func(entry: Dictionary) -> bool: return entry.get("home", false) == at_home and state.check_all(entry["if"]))
		var fresh: Array = Meanwhile.rumors(state)
		if not fresh.is_empty() and not at_home and _rng.randf() < 0.5:
			lines = fresh
		elif not fitting.is_empty():
			lines = fitting[_rng.randi_range(0, fitting.size() - 1)]["lines"]
	return str(lines[_rng.randi_range(0, lines.size() - 1)])


## Two people nearby start a conversation. Each one is heard once per visit to the game.
func _start_talk() -> void:
	for talk: Dictionary in _texts["talks"]:
		if talk["map"] != map.id or talk in _told or not state.check_all(talk.get("if", [])):
			continue
		var first: Unit = find_unit(talk["a"])
		var second: Unit = find_unit(talk["b"])
		if _can_chat(first) and _can_chat(second):
			_told.append(talk)
			_talk = {"a": first, "b": second, "lines": talk["lines"], "next": 0}
			_talk_pause = 0.0
			return


func _can_chat(unit: Unit) -> bool:
	return unit != null and unit.alive() and not unit.is_asleep and unit.side != Unit.Team.HOSTILE and HexGrid.distance(unit.cell, hero.cell) < EARSHOT


func _continue_talk(delta: float) -> void:
	if _talk.is_empty():
		return
	_talk_pause -= delta
	if _talk_pause > 0.0:
		return
	var index: int = _talk["next"]
	var speaker: Unit = _talk["a"] if index % 2 == 0 else _talk["b"]
	if index >= (_talk["lines"] as Array).size() or not speaker.alive():
		_talk = {}
		return
	floats.add(speaker, str(_talk["lines"][index]))
	_talk["next"] = index + 1
	_talk_pause = TALK_PAUSE


func _step_towards(unit: Unit, goal: Vector2i) -> void:
	var route: Array[Vector2i] = map.path_beside(unit.cell, goal, occupied())
	if not route.is_empty() and not route[0] in occupied():
		_glide(unit, route[0], WALK_TIME)


func _look_for_trouble() -> bool:
	var spotted: Unit = null
	for unit: Unit in units:
		if unit.side != Unit.Team.HOSTILE or not unit.alive():
			continue
		var reach: int = Rules.spot_distance(unit.perception, sneaking, state.skill("sneak"), Atmosphere.sight_loss(state) if map.is_outside() else 0)
		reach = mini(reach, int(unit.nature.get("wakes", reach)))
		if HexGrid.distance(unit.cell, hero.cell) <= reach and map.sees(unit.cell, hero.cell):
			spotted = unit
			break
	if spotted == null:
		return false
	if not spotted.barks.is_empty():
		floats.add(spotted, str(spotted.barks[0]), UiKit.RED)
	start_battle(spotted.group, null if sneaking else spotted)
	return true


# --- Input --------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if state == null or mode in [Mode.CITY, Mode.WINDOW]:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.position.y > view.size.y:
			return
		var cell: Vector2i = view.pick(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			click(cell, event.double_click or event.shift_pressed)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_grabbed = true
			_grab_length = 0.0
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_dragged = 0.0
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if _grabbed and _grab_length < GRAB_DISTANCE:
			_right_click(view.pick(event.position), event.position)
		_grabbed = false
	elif event is InputEventMouseMotion and _grabbed and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		_grab_length += event.relative.length()
		if _grab_length >= GRAB_DISTANCE:
			view.scroll(-event.relative)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		_dragged += event.relative.x
		if absf(_dragged) > TURN_DRAG:
			_turn_camera(signi(int(_dragged)))
			_dragged = 0.0
	elif event is InputEventKey and event.pressed and not event.echo:
		_key((event as InputEventKey).keycode)


func _key(code: Key) -> void:
	var actions: Dictionary = {
		KEY_I: "inventory", KEY_C: "character", KEY_R: "registry", KEY_M: "quests", KEY_S: "sneak", KEY_A: "combat",
		KEY_ESCAPE: "menu", KEY_SPACE: "weapon", KEY_F: "mode", KEY_Q: "swap", KEY_L: "reload",
		KEY_ENTER: "end_turn", KEY_KP_ENTER: "end_turn", KEY_F6: "quicksave", KEY_F7: "quickload", KEY_HOME: "center", KEY_H: "center",
		KEY_TAB: "next_enemy", KEY_F1: "help", KEY_T: "track", KEY_W: "walls", KEY_V: "aim",
		KEY_Y: "turn_left", KEY_X: "turn_right",
	}
	if actions.has(code):
		_on_action(actions[code])


## Looks at everything from another side. Possible at any time, even while somebody walks.
func _turn_camera(quarters: int) -> void:
	if state == null or mode in [Mode.CITY, Mode.WINDOW]:
		return
	view.rotate_view(quarters)
	PerfProbe.mark("Kamera", "gedreht")
	view.route.clear()
	_hover = Vector2i(-1, -1)
	compass.queue_redraw()
	AudioManager.play("click")


func click(cell: Vector2i, run: bool = false) -> void:
	match mode:
		Mode.WALKING:
			_redirect = cell
		Mode.EXPLORE:
			_explore_click(cell, run)
		Mode.COMBAT:
			_combat_click(cell)


func _right_click(cell: Vector2i, at: Vector2) -> void:
	if armed:
		armed = false
		_aim_once = false
		refresh()
		return
	if not mode in [Mode.EXPLORE, Mode.COMBAT]:
		return
	var actions: Array[Dictionary] = []
	var unit: Unit = unit_at(cell)
	var object: Dictionary = map.object_at(cell)
	var title: String = ""
	if unit != null and not unit.is_hero:
		title = unit.name
		actions.append({"id": "look", "text": Language.t("Ansehen")})
		if not unit.alive():
			actions.append({"id": "use", "text": Language.t("Durchsuchen")})
		else:
			if unit.dialog != "" and mode == Mode.EXPLORE and unit.side != Unit.Team.HOSTILE:
				actions.append({"id": "use", "text": Language.t("Reden")})
			if unit.side != Unit.Team.PARTY and not unit.is_spared:
				actions.append({"id": "attack", "text": Language.t("Angreifen")})
				actions.append({"id": "aim", "text": Language.t("Körperteil anvisieren")})
			if mode == Mode.EXPLORE and justice.can_rob(unit):
				actions.append({"id": "rob", "text": Language.t("Bestehlen")})
			if _is_companion(unit):
				actions.append_array(_companion_actions(unit))
	elif not object.is_empty() and (unit == null or bodies_at(cell).is_empty()):
		title = object.get("name", "")
		actions.append({"id": "look", "text": Language.t("Ansehen")})
		if mode == Mode.EXPLORE:
			actions.append({"id": "use", "text": Language.t("Benutzen")})
	if unit != null and unit.alive() and mode == Mode.EXPLORE:
		for body: Unit in bodies_at(cell).slice(0, 1): # Somebody stands on top of it.
			title = body.name if title == "" else title
			actions.append({"id": "search", "text": Language.t("Am Boden durchsuchen")})
	if actions.is_empty():
		if battle != null:
			armed = true
			refresh()
		return
	var menu: ActionMenu = ActionMenu.new(title, actions, at)
	menu.picked.connect(func(id: String) -> void: _menu_action(id, cell, unit))
	windows.add_child(menu)


## The person may have taken a few steps while the menu was open, so it is not looked up again.
func _menu_action(id: String, cell: Vector2i, unit: Unit) -> void:
	match id:
		"look":
			if unit != null and not unit.is_hero:
				say("%s, %s. %s" % [unit.name, _condition(unit) if unit.alive() else Language.t("erledigt"), _weapon_note(unit)])
			else:
				say(str(map.object_at(cell).get("text", "")))
		"use":
			click(cell if unit == null else unit.cell)
		"search":
			if await walk_beside(cell, false):
				_search_bodies(cell)
		"attack":
			if mode == Mode.EXPLORE:
				_attack_from_peace(unit)
			else:
				_combat_attack(unit)
		"aim":
			if battle == null:
				_threaten(unit, _aim_first.bind(unit))
			else:
				_aim_at(unit)
		"rob":
			_rob(unit)
		"treat":
			_treat(unit)
		"order":
			Company.toggle_order(state, unit.type)
			Company.prepare(state, unit)
			floats.add(unit, Language.t("Ich halte mich zurück.") if unit.flees else Language.t("Ich geh ran."))


func _aim_first(unit: Unit) -> void:
	if justice.is_crime(unit):
		attack_peaceful(unit, hero)
	else:
		start_battle(unit.group, hero)
	_aim_at(unit)


func _rob(unit: Unit) -> void:
	for attempt: int in FOLLOW_ATTEMPTS: # People do not wait for a thief.
		if not await walk_beside(unit.cell, false) or not justice.can_rob(unit):
			return
		if HexGrid.distance(hero.cell, unit.cell) <= 1:
			hero.face(unit.cell)
			justice.open_pockets(unit)
			return


func _companion_actions(unit: Unit) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if unit.hp < unit.max_hp:
		var remedy: String = Company.remedy(unit)
		out.append({"id": "treat", "text": "%s: +%d (%d × %s)" % [Language.t("Reparieren") if unit.is_machine else Language.t("Verarzten"), Company.healing(state, unit), state.count(remedy), Content.item(remedy)["name"]]})
	out.append({"id": "order", "text": Language.t("Befehl: Greif an") if unit.flees else Language.t("Befehl: Halt dich zurück")})
	return out


## The hero patches up a companion, in a fight for action points.
func _treat(unit: Unit) -> void:
	var remedy: String = Company.remedy(unit)
	if state.count(remedy) <= 0:
		say(Language.t("Dafür brauchst du: %s.") % Content.item(remedy)["name"])
		return
	if battle != null:
		if HexGrid.distance(hero.cell, unit.cell) > 1:
			say(Language.t("Dafür musst du danebenstehen."))
			return
		if hero.ap < Rules.ITEM_COST:
			say(Language.t("Zu wenig Aktionspunkte."))
			return
		hero.ap -= Rules.ITEM_COST
	var amount: int = Company.treat(state, unit)
	AudioManager.play("reload" if unit.is_machine else "spray")
	floats.add(unit, "+%d" % amount, UiKit.GREEN, 1.6)
	say(Language.t("%s: %d von %d Lebenspunkten.") % [unit.name, unit.hp, unit.max_hp])
	_state_changed()


func _weapon_note(unit: Unit) -> String:
	if not unit.alive() or unit.weapon.get("natural", false):
		return ""
	return Language.t("Trägt: %s.") % unit.weapon["name"]


# --- Exploring ----------------------------------------------------------------

func _explore_click(cell: Vector2i, run: bool) -> void:
	var target: Vector2i = cell
	while target.x >= 0:
		_redirect = Vector2i(-1, -1)
		await _go_and_use(target, run)
		target = _redirect if mode == Mode.EXPLORE else Vector2i(-1, -1)
	_redirect = Vector2i(-1, -1)


func _go_and_use(cell: Vector2i, run: bool) -> void:
	var unit: Unit = unit_at(cell)
	var object: Dictionary = map.object_at(cell)
	if unit != null and not unit.is_hero:
		if armed and unit.alive() and unit.side != Unit.Team.PARTY:
			_attack_from_peace(unit)
		elif await walk_beside(cell, run):
			hero.face(cell)
			_meet(unit)
	elif unit != null and not bodies_at(cell).is_empty():
		_search_bodies(cell)
	elif not object.is_empty() and (map.blocked(cell) or not map.is_door(object)):
		if await walk_beside(cell, run):
			hero.face(cell)
			use_object(object)
	else:
		await walk(map.path(hero.cell, cell, in_the_way()), run)


func _meet(unit: Unit) -> void:
	if not unit.alive():
		_search_bodies(unit.cell)
	elif unit.side == Unit.Team.HOSTILE:
		_attack_from_peace(unit)
	elif unit.dialog != "" and not justice.refuses_to_chat(unit):
		unit.face(hero.cell)
		if unit.is_asleep:
			days.wake(unit, _rng)
		start_dialog(unit.dialog, unit.name, unit.look, {})
	elif unit.is_asleep:
		days.wake(unit, _rng)
	elif unit.dialog == "" and not unit.barks.is_empty():
		floats.add(unit, _remark(unit))


func walk_beside(cell: Vector2i, run: bool) -> bool:
	if HexGrid.distance(hero.cell, cell) <= 1:
		return true
	var route: Array[Vector2i] = map.path_beside(hero.cell, cell, in_the_way())
	if route.is_empty():
		say(Language.t("Da kommst du nicht hin."))
		return false
	return await walk(route, run)


## True if the end was reached. A new click, an exit or a fight stops the walk.
func walk(route: Array[Vector2i], run: bool) -> bool:
	if route.is_empty():
		return false
	if state.overloaded():
		say(Language.t("Du trägst zu viel. Deine Knie schreiben schon ihr Testament."), UiKit.RED)
		run = false
	mode = Mode.WALKING
	view.wandering = false
	var duration: float = RUN_TIME if run and not sneaking else WALK_TIME
	for cell: Vector2i in route:
		if cell in in_the_way():
			break
		_open_if_door(cell)
		_change_places(cell)
		await _glide(hero, cell, duration)
		state.cell = hero.cell
		if not view.wandering: # Whoever looks around while walking keeps the view.
			view.center_on(Vector2(hero.cell))
		_companions_follow()
		_cells += 1
		if _cells % CELLS_PER_MINUTE == 0:
			advance_time(1)
		mode = Mode.EXPLORE
		if _look_for_trouble():
			return false
		var zone: Dictionary = map.exit_at(cell)
		if not zone.is_empty():
			leave_through(zone)
			return false
		if _redirect.x >= 0:
			return false
		mode = Mode.WALKING
	mode = Mode.EXPLORE
	return hero.cell == route[route.size() - 1]


## Whoever of the party stands on this cell takes the one the hero is leaving.
func _change_places(cell: Vector2i) -> void:
	var friend: Unit = unit_at(cell)
	if friend != null and friend != hero and friend.alive():
		_glide(friend, hero.cell, WALK_TIME)


func _companions_follow() -> void:
	for unit: Unit in units:
		if unit.side == Unit.Team.PARTY and not unit.is_hero and unit.alive() and HexGrid.distance(unit.cell, hero.cell) > 2:
			_step_towards(unit, hero.cell)


func _open_if_door(cell: Vector2i) -> void:
	var object: Dictionary = map.object_at(cell)
	if map.is_door(object) and not object.get("open", false):
		_open_object(object)


func _open_object(object: Dictionary) -> void:
	map.set_open(object, true)
	state.map_state()["open"].append(object["id"])
	view.refresh_prop(HexMap.to_cell(object["at"]))
	AudioManager.play("open")


func _glide(unit: Unit, cell: Vector2i, duration: float) -> void:
	unit.face(cell)
	unit.cell = cell
	var unit_view: UnitView = view.view_of(unit)
	if unit_view == null:
		return
	unit_view.walking = true
	_play_step(unit, duration)
	var tween: Tween = unit_view.create_tween()
	tween.tween_property(unit_view, "ground", Vector2(cell), duration)
	if unit.is_hero:
		tween.parallel().tween_callback(view.reveal_around.bind(unit)).set_delay(duration * 0.5)
	await tween.finished
	if is_instance_valid(unit_view):
		unit_view.walking = false
	if unit.is_hero:
		view.reveal_around(unit)


## Shoes on the ground below. Runners only sound every second cell, others sound far away.
func _play_step(unit: Unit, duration: float) -> void:
	var distance: int = HexGrid.distance(unit.cell, hero.cell)
	if str(unit.look.get("kind", "person")) in SILENT_KINDS or not unit.is_hero and (distance > 9 or battle == null):
		return
	if unit.is_hero:
		_steps += 1
		if duration <= RUN_TIME and _steps % 2 == 0:
			return
	var loudness: float = STEP_LOUDNESS - (8.0 if unit.is_hero and sneaking else distance * 1.2)
	AudioManager.play("step_metal" if unit.is_machine else str(STEP_SOUNDS.get(map.floor_kind(unit.cell), "step_stone")), loudness, _side_of(unit))


## Where in the picture somebody is, from -1 at its left edge to 1 at the right one.
func _side_of(unit: Unit) -> float:
	return clampf(view.to_screen(HexGrid.to_pixel(Vector2(unit.cell))).x / maxf(1.0, view.size.x) * 2.0 - 1.0, -1.0, 1.0)


# --- Objects ------------------------------------------------------------------

func use_object(object: Dictionary) -> void:
	var saved: Dictionary = state.map_state()
	if _is_locked(object):
		if not _try_lock(object) or map.is_door(object):
			return
	if object.has("lore") and state.learn(object["lore"]):
		_read(object)
	elif object.has("exit"):
		leave_through(object["exit"])
	elif object.has("dialog"):
		start_dialog(object["dialog"], object["name"], object.get("look", {}), object)
	elif object.has("loot"):
		if not (saved["loot"] as Dictionary).has(object["id"]) and _fill(object):
			return
		say(str(object["text"]))
		_open_loot(object)
	elif object.has("once") and not object["id"] in saved["used"]:
		saved["used"].append(object["id"])
		say(str(object["text"]))
		say(str(object["once_text"]), UiKit.AMBER)
		for effect: Variant in object["once"]:
			_gain(str(effect))
	elif map.is_door(object):
		say(str(object["text"]))
		_open_if_door(HexMap.to_cell(object["at"]))
	else:
		say(str(object["text"]))


## Shows a document right away. Afterwards the thing it was on is used as usual.
func _read(object: Dictionary) -> void:
	var page: Dictionary = Content.lore(object["lore"])
	tracker.tell(Language.t("Neu in der Chronik: %s") % page["title"])
	_show_note(page["title"], page["text"], [{"text": Language.t("Ins Notizbuch damit."), "do": ["search:" + str(object["id"])]}], SceneBook.look_for({}, str(object["lore"])))


## Whatever has been emptied in an older game counts as open.
func _is_locked(object: Dictionary) -> bool:
	var saved: Dictionary = state.map_state()
	return object.has("lock") and not object["id"] in saved["open"] and not (saved["loot"] as Dictionary).has(object["id"])


func lock_chance(lock: Dictionary) -> int:
	return clampi(50 + (state.skill(lock["skill"]) - int(lock["min"])) * 2, 0, 95)


## Keys work at once and electronics are a matter of chance. Everything else is picked by hand.
func _try_lock(object: Dictionary) -> bool:
	var lock: Dictionary = object["lock"]
	var skill_name: String = Language.t(Rules.SKILLS[lock["skill"]]["name"])
	if lock.has("key") and state.count(lock["key"]) > 0:
		say((Language.t("%s: Der Schlüssel passt. Offen.") if lock["skill"] == "locks" else Language.t("%s: Es piept freundlich. Offen.")) % object["name"])
		_open_object(object)
		return true
	if HexMap.is_inside(lock, hero.cell):
		say(Language.t("%s: Von dieser Seite ist es nur ein Knopf.") % object["name"])
		_open_object(object)
		return true
	if justice.keeps_off(object):
		return false
	_teach("schloss")
	if lock["skill"] == "locks":
		_pick_lock(object)
		return false
	var chance: int = lock_chance(lock)
	if chance <= 5:
		say(Language.t("%s Mit %d %% %s hast du hier keine Chance.") % [lock["text"], state.skill(lock["skill"]), skill_name])
		return false
	advance_time(10)
	if _rng.randi_range(1, 100) > chance:
		AudioManager.play("click")
		say(Language.t("%s Fehlschlag (%s, %d %% Chance). Zehn Minuten vergehen.") % [lock["text"], skill_name, chance])
		return false
	say(Language.t("Offen (%s, %d %% Chance).") % [skill_name, chance])
	_open_object(object)
	_gain("xp:25")
	return true


## The window with the lock. Every broken pick costs time, too.
func _pick_lock(object: Dictionary) -> void:
	var window: LockWindow = LockWindow.new(object["name"], object["lock"], state, _rng, justice.owner_note(object))
	window.closed.connect(func() -> void: advance_time(Justice.PICKING_MINUTES * (1 + window.play.broken)))
	window.opened.connect(func() -> void:
		say(Language.t("%s ist offen.") % object["name"])
		_open_object(object)
		_gain("xp:%d" % (10 + int(object["lock"]["min"]) / 2))
		if not map.is_door(object):
			use_object(object))
	open_window(window)


## The object is given for containers, which may belong to somebody.
## Decides what is inside when something is opened for the first time.
## Returns true when there is a surprise to look at first.
func _fill(object: Dictionary) -> bool:
	var owned: bool = Law.owner_of(state, object) != ""
	var found: Dictionary = Finds.fill(state, map.id, object, owned)
	state.map_state()["loot"][object["id"]] = found["loot"]
	if object.has("karma") and not owned:
		_gain("karma:%d" % int(object["karma"]))
	var find: Dictionary = found["find"]
	if find.is_empty():
		return false
	AudioManager.play("bag")
	_speaker = object["name"]
	_speaker_look = {"scene": SurpriseScenes.ID}
	_dialog_object = object
	_dialog = {find["art"]: Finds.page(find, object["id"])}
	mode = Mode.WINDOW
	_show_node(find["art"])
	return true


func _open_loot(object: Dictionary) -> void:
	var stores: Dictionary = state.map_state()["loot"]
	var id: String = object["id"]
	var owned: bool = Law.owner_of(state, object) != ""
	var before: Dictionary = (stores[id] as Dictionary).duplicate()
	AudioManager.play("bag")
	var window: ExchangeWindow = ExchangeWindow.new(object["name"], state, stores[id], false)
	window.changed.connect(_state_changed)
	open_window(window)
	if owned:
		window.closed.connect(justice.check_theft.bind(object, before, stores[id]))


## Belongings of somebody, the same whether they are still alive or not.
func store_of_body(unit: Unit) -> Dictionary:
	var stores: Dictionary = state.map_state(Routine.memory_of(unit.type, map.id))["loot"]
	var id: String = "unit_" + unit.id
	if not stores.has(id):
		stores[id] = Law.belongings(state, unit)
	return stores[id]


## Whoever ran a shop leaves everything that has not been sold.
func _leave_wares(unit: Unit) -> void:
	var shop: String = Content.unit(unit.type).get("wares", "")
	if shop == "":
		return
	var store: Dictionary = store_of_body(unit)
	var stock: Dictionary = state.shop_stock(shop)
	for id: String in stock:
		store[id] = int(store.get(id, 0)) + int(stock[id])
	stock.clear()


## All bodies of a cell at once. The upper one would hide the others for good.
func _search_bodies(cell: Vector2i) -> void:
	var piles: Array[Dictionary] = []
	for unit: Unit in bodies_at(cell):
		piles.append({"name": unit.name, "items": store_of_body(unit)})
	if piles.is_empty():
		return
	AudioManager.play("bag")
	_teach("eigentum")
	var window: ExchangeWindow = ExchangeWindow.new(" + ".join(piles.map(func(pile: Dictionary) -> String: return pile["name"])), state, piles[0]["items"], false, piles)
	window.changed.connect(_state_changed)
	open_window(window)


# --- Windows ------------------------------------------------------------------

func open_window(window: GameWindow) -> void:
	var before: Mode = mode
	mode = Mode.WINDOW
	PerfProbe.mark("Fenster", window.window_name)
	floats.hint = ""
	window.theme = theme
	window.closed.connect(func() -> void:
		mode = before if before != Mode.WALKING else Mode.EXPLORE
		_state_changed())
	windows.add_child(window)


func _state_changed() -> void:
	if battle == null:
		state.update_hero_unit(hero)
		_calm_down()
	else:
		var ap: int = hero.ap
		state.update_hero_unit(hero)
		hero.ap = ap
	if attack_mode == "burst" and not hero.weapon.has("burst"):
		attack_mode = "single"
	refresh()


func _on_action(action: String) -> void:
	if action in ["turn_left", "turn_right"]:
		_turn_camera(-1 if action == "turn_left" else 1)
		return
	if not mode in [Mode.EXPLORE, Mode.COMBAT]:
		return
	if battle != null:
		state.store_hero_unit(hero)
	match action:
		"inventory":
			_open_inventory()
		"character":
			var file: CharacterWindow = CharacterWindow.new(state)
			file.changed.connect(_state_changed)
			open_window(file)
		"registry":
			var may_rest: bool = battle == null and not units.any(func(unit: Unit) -> bool: return unit.alive() and unit.side == Unit.Team.HOSTILE and unit.max_ap > 0)
			var registry: RegistryWindow = RegistryWindow.new(state, may_rest)
			registry.rest.connect(rest)
			open_window(registry)
		"quests":
			state.flags["missionen_gesehen"] = true
			var missions: QuestWindow = QuestWindow.new(state)
			missions.tracked.connect(refresh)
			open_window(missions)
		"track":
			state.track_next_quest()
			AudioManager.play("click")
			refresh()
		"walls":
			WallSight.toggle()
			WallSight.save_choice()
			say(Language.t("Die Wände sind weg. Wer sich dahinter versteckt hat, weiß es noch nicht.") if WallSight.mode == WallSight.ALWAYS else Language.t("Die Wände stehen wieder. Hoffentlich tragen sie auch."))
			refresh()
		"menu":
			_open_menu()
		"sneak":
			sneaking = not sneaking
			_show_sneaking()
			refresh()
			say(Language.t("Du schleichst.") if sneaking else Language.t("Du gehst wieder wie jemand, der noch lebt."))
		"weapon":
			armed = not armed
			refresh()
		"mode":
			_next_attack_mode()
		"aim":
			_aim_at(null)
		"swap":
			_swap_weapons()
		"reload":
			_reload()
		"combat":
			if battle == null:
				armed = true
				say(Language.t("Du bist kampfbereit. Klicke auf jemanden, den du nicht mehr brauchst, oder rechts zum Abbrechen."), UiKit.AMBER)
				refresh()
		"end_turn":
			if mode == Mode.COMBAT:
				_end_hero_turn()
		"end_combat":
			if battle != null and battle.can_disengage():
				say(_texts["combat"]["leave"])
				_finish_battle()
			elif justice.can_surrender() and mode == Mode.COMBAT:
				say(_texts["alarm"]["surrender"], UiKit.AMBER)
				_finish_battle()
			elif battle != null:
				say(_texts["combat"]["cannot_leave"])
		"quicksave":
			save_game(1)
		"quickload":
			if SaveStore.read(1) != null:
				GameManager.load_slot(1)
				reload_requested.emit()
		"next_enemy":
			if battle != null and not battle.enemies_of(hero).is_empty():
				var enemies: Array[Unit] = battle.enemies_of(hero)
				_watched = (_watched + 1) % enemies.size()
				view.center_on(Vector2(enemies[_watched].cell))
		"help":
			open_window(HelpWindow.new())
		"center":
			view.center_on(Vector2(hero.cell))


func _show_sneaking() -> void:
	view.view_of(hero).modulate.a = 0.6 if sneaking else 1.0


func _open_inventory() -> void:
	var window: InventoryWindow = InventoryWindow.new(state)
	window.changed.connect(_state_changed)
	window.used.connect(func(id: String) -> void:
		_use_item(id)
		window.refresh())
	open_window(window)


func _use_item(id: String) -> void:
	if battle != null:
		if hero.ap < Rules.ITEM_COST:
			say(Language.t("Zu wenig Aktionspunkte."))
			return
		hero.ap -= Rules.ITEM_COST
	AudioManager.play("eat" if Content.item(id).get("food", false) or id == "kaffee" else "spray" if id == "wundspray" else "bag")
	say(state.consume(id))
	_state_changed()


func _open_menu() -> void:
	var may_save: bool = battle == null and not in_encounter()
	var window: SystemWindow = SystemWindow.new(may_save, true, state)
	window.save_requested.connect(func(slot: int) -> void:
		save_game(slot)
		window.refresh())
	window.load_requested.connect(func(slot: int) -> void:
		if GameManager.load_slot(slot):
			reload_requested.emit())
	window.quit_requested.connect(func() -> void: menu_requested.emit())
	window.language_changed.connect(func() -> void:
		_store_party()
		reload_requested.emit())
	window.feedback_requested.connect(func() -> void:
		window.close()
		feedback_requested.emit())
	open_window(window)


func save_game(slot: int) -> void:
	if battle != null or in_encounter():
		say(Language.t("Hier kannst du nicht speichern."))
		return
	_store_party()
	say(Language.t("Gespeichert.") if GameManager.save(slot) else Language.t("Speichern hat nicht geklappt. Ist die Festplatte voll?"))


func _next_attack_mode() -> void:
	var modes: Array[String] = ["single", "aimed"]
	if hero.weapon.has("burst"):
		modes.append("burst")
	attack_mode = modes[(modes.find(attack_mode) + 1) % modes.size()]
	AudioManager.play("click")
	refresh()


func _swap_weapons() -> void:
	state.store_hero_unit(hero)
	state.swap_weapons()
	attack_mode = "single"
	_state_changed()


func _reload() -> void:
	if not hero.weapon.has("ammo"):
		say(Language.t("Daran gibt es nichts zu laden."))
		return
	if battle == null:
		hero.ap = hero.max_ap
	var taken: int = battle.reload(hero, state.ammo_for(hero.weapon_id)) if battle != null else mini(int(hero.weapon["magazine"]) - hero.loaded, state.ammo_for(hero.weapon_id))
	if battle == null:
		hero.loaded += taken
	if taken <= 0:
		say(Language.t("Nachladen geht gerade nicht."))
		return
	state.add_item(str(hero.weapon["ammo"]), -taken)
	state.store_hero_unit(hero)
	AudioManager.play("reload")
	say(Language.t("Nachgeladen: %d Schuss.") % taken)
	refresh()


# --- Dialogs ------------------------------------------------------------------

func start_dialog(id: String, speaker: String, look: Dictionary, object: Dictionary) -> void:
	state.store_hero_unit(hero)
	if id == Ancestry.GRAVE:
		HeirScenes.ancestor = state.ancestor["look"]
	_dialog = Jobs.board(state) if id == Jobs.DIALOG else Ancestry.grave(state) if id == Ancestry.GRAVE else Gazette.edition(state) if id == Gazette.DIALOG else Content.dialog(id)
	PerfProbe.mark("Gespräch", speaker)
	var interlude: Dictionary = Interlude.next(state, id)
	state.learn("p_" + id)
	_speaker = speaker
	_speaker_look = SceneBook.look_for(look, id)
	_voice = Voice.name_for(id, look)
	_dialog_object = object
	mode = Mode.WINDOW
	if interlude.is_empty():
		_show_node(state.start_node(_dialog))
		return
	_dialog = Interlude.merged(state, _dialog, interlude)
	Interlude.remember(state, interlude)
	_show_node(Interlude.page(interlude, "start"))


## A conversation that was put together on the spot.
func show_talk(speaker: String, look: Dictionary, dialog: Dictionary) -> void:
	state.store_hero_unit(hero)
	_dialog = dialog
	_speaker = speaker
	_speaker_look = look
	_voice = Voice.name_for("", look)
	_dialog_object = {}
	mode = Mode.WINDOW
	_show_node("start")


func _show_node(id: String) -> void:
	var node: Dictionary = _dialog[id]
	for effect: Variant in node.get("do", []):
		_run_effect(str(effect))
	if node.has("speaker"): # Somebody else takes over, for example out of a van.
		var other: Dictionary = Content.unit(node["speaker"])
		_speaker = other["name"]
		_speaker_look = other["look"]
	dialog_panel.show_node(_speaker, _speaker_look, node, state, id)
	AudioManager.speech.speak(_voice if not node.has("speaker") else Voice.name_for(str(node["speaker"]), _speaker_look), dialog_panel.words())


func _show_note(title: String, text: String, options: Array, look: Dictionary = {}) -> void:
	_dialog = {"start": {"text": text, "options": options}}
	_speaker = title
	_speaker_look = look
	_voice = ""
	_dialog_object = {}
	mode = Mode.WINDOW
	_show_node("start")


## Some answers have to be given twice.
func _on_option(chosen: Dictionary) -> void:
	_ask_first(Caution.warning(state, chosen, _dialog), str(chosen["text"]), _answer.bind(chosen))


## Goes on at once if there is nothing to consider. Otherwise the player has to say yes.
func _ask_first(warning: String, choice: String, go_on: Callable) -> void:
	if warning == "":
		go_on.call()
		return
	AudioManager.play("click")
	var question: ConfirmWindow = ConfirmWindow.new(warning, choice)
	question.theme = theme
	question.agreed.connect(go_on)
	if mode == Mode.EXPLORE: # Nobody walks on while the hero is thinking.
		mode = Mode.WINDOW
		question.closed.connect(func() -> void: mode = Mode.EXPLORE)
	add_child(question)


## An option can turn out differently than expected, see "twists".
func _answer(chosen: Dictionary) -> void:
	var option: Dictionary = Fate.version(state, chosen, "twists")
	AudioManager.play("click")
	var price: int = state.option_price(option)
	if price > 0:
		state.add_item("pfandbon", -price)
	for item: String in option.get("needs", {}):
		state.add_item(item, -int(option["needs"][item]))
	if option.has("skill"):
		say(Language.t("%s hat geholfen.") % Language.t(Rules.SKILLS[option["skill"]]["name"]))
	if not option.has("to"):
		dialog_panel.hide()
		AudioManager.speech.forget()
		mode = Mode.EXPLORE if _city == null else Mode.CITY
	var place: HexMap = map
	for effect: Variant in option.get("do", []):
		_run_effect(str(effect))
	if option.has("to"):
		_show_node(option["to"])
	elif _city != null:
		if mode == Mode.CITY: # The way goes on. The map behind the plan is history.
			_city.set_process(true)
	elif map == place and battle == null and map.def.get("live", false):
		_catch_up()
	_state_changed()


## Effects that need the map or the screen. Everything else is up to the state.
func _run_effect(effect: String) -> void:
	var part: PackedStringArray = effect.split(":")
	match part[0]:
		"say":
			say(effect.substr(4), UiKit.AMBER)
		"bark":
			floats.add(find_unit(part[1]), part[2])
		"time":
			advance_time(int(part[1]))
		"rest":
			rest(int(part[1]))
		"fight":
			start_battle(part[1], hero)
		"trade":
			_open_trade(part[1])
		"join":
			_join(part[1])
		"leave":
			_send_home(part[1])
		"ambush":
			_start_encounter(part[1])
		"appear":
			_appear(part[1])
		"remove":
			_remove_units(part[1])
		"removeobj":
			_remove_object()
		"search":
			for object: Dictionary in map.objects.duplicate():
				if object["id"] == part[1]:
					use_object(object)
		"goto":
			if _city != null and not part[1] in QuestGuide.PLANS: # Carried off on the way.
				_close_city()
			if part[1] in QuestGuide.PLANS:
				_store_party()
				open_plan(part[1])
			else:
				_travel_to(part[1], part[2])
		"ending":
			_decide_ending(part[1])
		"hint":
			_give_hint()
		"wave":
			_call_wave(part[1])
		"law":
			justice.answer(part[1])
		"slides":
			finish_game()
		_:
			_gain(effect)


## Somebody helpful says what to do next in the followed quest.
func _give_hint() -> void:
	var step: Dictionary = QuestGuide.next_step(state, state.tracked)
	var text: String = str(step.get("text", state.quest_note(state.tracked)))
	say(text, UiKit.AMBER)
	tracker.tell(text)


## Enemies of a map that only come when something calls them, and friends who come to help.
func _call_wave(id: String) -> void:
	var wave: Dictionary = map.def["waves"][id]
	_place_strangers(wave["units"], HexMap.to_cell(wave["at"]), false)
	for help: Dictionary in wave.get("friends", []):
		if state.check_all(help["if"]):
			_place_strangers(help["units"], hero.cell, true)
	start_battle("begegnung", hero)


## Companions say what they think. Whoever has had enough goes home.
func _hear_opinions(effect: String) -> void:
	for opinion: Dictionary in Company.react(state, effect):
		var id: String = opinion["id"]
		var unit: Unit = find_unit(id)
		var words: Dictionary = Company.data(id)
		var line: String = str(words[opinion["mood"]]) if opinion["mood"] != "" else str(opinion["line"])
		if line != "" and unit != null:
			floats.add(unit, line)
			say(Language.t("%s: „%s“") % [unit.name, line], UiKit.PAPER)
		if absi(int(opinion["change"])) >= 5 and unit != null:
			tracker.tell("%s %s" % [unit.name, Language.t("vertraut dir mehr") if int(opinion["change"]) > 0 else Language.t("vertraut dir weniger")])
		if opinion["mood"] == "leave" and unit != null:
			Company.offend(state, id)
			_send_home(id)
		elif unit != null:
			Company.prepare(state, unit)


## The first time in a new place somebody has something to say about it.
func _comment_on_place() -> void:
	for id: String in state.companions:
		var key: String = "sagt_%s_%s" % [id, map.id]
		var line: String = str((Company.data(id).get("places", {}) as Dictionary).get(map.id, ""))
		if line != "" and not state.flags.has(key):
			state.flags[key] = true
			floats.add(find_unit(id), line, Color(0.95, 0.90, 0.72), 7.0)
			return


func _gain(effect: String) -> void:
	var before: int = state.level()
	var message: String = state.apply(effect)
	say(message, UiKit.AMBER if effect.begins_with("quest") else UiKit.GREEN)
	if message != "" and effect.get_slice(":", 0) in ["quest", "lore", "rep"]:
		tracker.tell(message)
	if message != "":
		PerfProbe.mark("Fortschritt", message)
	_hear_opinions(effect)
	if state.level() > before:
		PerfProbe.mark("Stufe", str(state.level()))
		AudioManager.play("level")
		say(Language.t("Neue Stufe! Klick oben rechts oder drück C."), UiKit.AMBER)
	_state_changed()


func _open_trade(shop: String) -> void:
	var data: Dictionary = Content.load_file("shops")[shop]
	state.trading_with = data.get("faction", "")
	if state.hated_by(state.trading_with):
		say(Language.t("Mit dir handelt man hier nicht mehr. Man handelt höchstens noch um dich."), UiKit.RED)
		return
	if Law.worst(state, justice.area()) in ["assault", "murder"]:
		say(Law.words()["no_trade"], UiKit.RED)
		return
	var window: ExchangeWindow = ExchangeWindow.new(data["name"], state, state.shop_stock(shop), true)
	window.changed.connect(_state_changed)
	open_window(window)


func _join(id: String) -> void:
	if not Company.has_room(state, id):
		say(Language.t("Mehr Begleitung verträgt dein Auftreten nicht. Schick erst jemanden heim."), UiKit.RED)
		return
	if not Company.will_come(state, id):
		say(Language.t("%s ist noch beleidigt. Versuch es morgen wieder.") % Content.unit(id)["name"], UiKit.RED)
		return
	state.companions[id] = 999
	var present: Unit = find_unit(id)
	if present != null:
		present.side = Unit.Team.PARTY
		present.id = id
		Company.prepare(state, present)
		present.hp = present.max_hp
	else:
		present = _make_companion(id)
		units.append(present)
		view.add_unit(present)
	_teach("begleiter")
	say(Language.t("%s begleitet dich jetzt.") % present.name, UiKit.AMBER)


func _send_home(id: String) -> void:
	state.companions.erase(id)
	var unit: Unit = find_unit(id)
	units.erase(unit)
	view.remove_unit(unit)
	say(Language.t("%s geht zurück und wartet.") % unit.name)
	if id == "wackeldackel":
		state.map_state("fischer")["gone"].erase("dackelwrack")
		state.quests.erase("dackel")
		if map.id == "fischer":
			_catch_up()
	for spec: Dictionary in map.def.get("units", []):
		if spec["type"] == id:
			_walk_home(spec, unit.cell)


## Whoever lives on this map can be seen walking home from where they were sent away.
func _walk_home(spec: Dictionary, from: Vector2i) -> void:
	_appear(spec["id"])
	var unit: Unit = find_unit(spec["type"])
	if unit == null:
		return
	unit.cell = map.free_cell_near(from, occupied())
	unit.homeward = unit.cell != unit.home
	view.view_of(unit).ground = Vector2(unit.cell)


## Somebody of this map whose conditions hold by now shows up without a new visit.
func _appear(id: String) -> void:
	for spec: Dictionary in map.def.get("units", []):
		if spec["id"] != id or units.any(func(unit: Unit) -> bool: return unit.id == id):
			continue
		var before: int = units.size()
		_spawn(spec)
		if units.size() > before:
			var unit: Unit = units.back()
			if units.any(func(other: Unit) -> bool: return other != unit and other.alive() and other.cell == unit.cell):
				unit.cell = map.free_cell_near(unit.cell, occupied())
			view.add_unit(unit)


func _remove_units(type: String) -> void:
	for unit: Unit in units.duplicate():
		if unit.type == type and unit.alive():
			state.map_state(Routine.memory_of(type, map.id))["gone"].append(unit.id)
			units.erase(unit)
			view.remove_unit(unit)


func _remove_object() -> void:
	state.flags[_dialog_object["id"]] = true
	state.map_state()["gone"].append(_dialog_object["id"])
	view.remove_prop(HexMap.to_cell(_dialog_object["at"]))
	map.remove_object(_dialog_object)


# --- Combat -------------------------------------------------------------------

func start_battle(group: String, first: Unit) -> void:
	if battle != null:
		return
	var fighting: Array[Unit] = []
	var watching: Array[Unit] = []
	for unit: Unit in units:
		if not unit.alive():
			continue
		if unit.group == group and unit.side != Unit.Team.PARTY:
			unit.side = Unit.Team.HOSTILE
		var close_by: bool = HexGrid.distance(unit.cell, hero.cell) <= 9 and map.sees(unit.cell, hero.cell)
		if unit.side == Unit.Team.PARTY or unit.group == group or unit.side == Unit.Team.HOSTILE and close_by:
			fighting.append(unit)
		else:
			watching.append(unit)
	if not group in state.map_state()["hostile"]:
		state.map_state()["hostile"].append(group)
	_alarmed.clear()
	days.wake_all()
	battle = Battle.new(map, hero, fighting, watching)
	battle.difficulty = state.difficulty
	battle.fallen = units.filter(func(unit: Unit) -> bool: return not unit.alive())
	_apply_sky_to_battle()
	battle.start(first if first != null else hero)
	PerfProbe.mark("Kampf", "beginnt, %d Gegner" % battle.enemies_of(hero).size())
	armed = false
	if not state.flags.has(Lessons.PREFIX + "kampf"):
		coach.interrupt()
	_teach("kampf")
	if battle.enemies_of(hero).any(func(unit: Unit) -> bool: return Monster.softness(unit, "torso") <= 0.0):
		coach.interrupt()
		_teach("zielen")
	AudioManager.play("alarm")
	say(_texts["combat"]["start"], UiKit.RED)
	if not state.flags.has("zielhilfe"):
		state.flags["zielhilfe"] = true
		say(Language.t("Mit V suchst du dir den Körperteil aus. Kopf, Beine, was dir gerade fehlt."), UiKit.AMBER)
	_next_turn()


func _apply_sky_to_battle() -> void:
	if not map.is_outside():
		return
	var weather: Dictionary = Atmosphere.data(Atmosphere.weather(state))
	battle.haze = int(weather["aim"])
	battle.darkness = Atmosphere.DARK_PENALTY if Atmosphere.is_dark(state.minutes) else 0
	battle.lightning = int(weather.get("lightning", 0))
	if battle.haze + battle.darkness > 0:
		say(Language.t("%s: Schüsse über %d Felder treffen um %d Prozent schlechter.%s") % [Atmosphere.describe(state), Battle.CLEAR_DISTANCE, battle.haze + battle.darkness, "" if battle.darkness == 0 else Language.t(" Neben einer Laterne nur um %d.") % battle.haze if battle.haze > 0 else Language.t(" Neben einer Laterne nicht.")], UiKit.AMBER)


func _attack_from_peace(target: Unit) -> void:
	if target == null or target.side == Unit.Team.PARTY or _is_off_limits(target):
		return
	_threaten(target, _strike_first.bind(target))


## Turning on somebody peaceful needs a second yes.
func _threaten(target: Unit, go_on: Callable) -> void:
	var peaceful: bool = target.side == Unit.Team.NEUTRAL
	_ask_first(Caution.violence(target) if peaceful else "", Language.t("%s angreifen.") % target.name, go_on)


func _strike_first(target: Unit) -> void:
	if justice.is_crime(target):
		attack_peaceful(target, hero)
	else:
		start_battle(target.group, hero)
	if mode == Mode.COMBAT:
		_combat_attack(target)


## A fight against somebody who has done nothing. Everybody around has an opinion on that.
func attack_peaceful(target: Unit, first: Unit) -> void:
	justice.add_victim(target)
	start_battle(target.group, first)
	justice.spread_alarm(target)


## Some people are simply not shot at. The hero is told so.
func _is_off_limits(target: Unit) -> bool:
	if not target.is_spared:
		return false
	armed = false
	var reason: String = str(Content.unit(target.type).get("spared_text", ""))
	say(reason if reason != "" else Language.t("Auf %s zielt man nicht. Deine Hand hat das vor dir verstanden.") % target.name, UiKit.AMBER)
	refresh()
	return true


func _combat_click(cell: Vector2i) -> void:
	var target: Unit = unit_at(cell)
	if target != null and target.alive() and not target.is_hero:
		if target.side == Unit.Team.HOSTILE or armed and target.side == Unit.Team.NEUTRAL:
			_combat_attack(target)
		return
	if armed:
		return
	var route: Array[Vector2i] = map.path(hero.cell, cell, battle.occupied())
	mode = Mode.BUSY
	for next: Vector2i in route:
		if hero.ap < hero.step_cost():
			break
		var from_cost: int = hero.ap - hero.step_cost()
		_open_if_door(next)
		await _glide(hero, next, FIGHT_STEP_TIME)
		hero.ap = from_cost
		view.center_on(Vector2(hero.cell))
	state.cell = hero.cell
	var zone: Dictionary = map.exit_at(hero.cell)
	if not zone.is_empty():
		_escape(zone)
		return
	_after_hero_action()


## Running off the edge of the map is a perfectly good way to survive.
func _escape(zone: Dictionary) -> void:
	say(_texts["combat"]["escape"], UiKit.AMBER)
	battle = null
	_wake_spared()
	justice.settle()
	view.threats.clear()
	state.store_hero_unit(hero)
	hero.reset_conditions()
	leave_through(zone)


func _combat_attack(target: Unit) -> void:
	if _is_off_limits(target):
		return
	if attack_mode == "aimed" or _aim_once:
		_aim_once = false
		var reason: String = battle.why_not(hero, target, "torso")
		if reason != "":
			say(reason + ".")
			return
		_aim_at(target)
		return
	_hero_strike(target, "", attack_mode == "burst")


## Opens the figure with the body parts. Without a target it takes the one below the mouse or the easiest one.
func _aim_at(target: Unit) -> void:
	if battle == null:
		if mode == Mode.EXPLORE:
			armed = true
			_aim_once = true
			say(Language.t("Klick jemanden an, dem etwas fehlen soll. Danach suchst du aus, was."), UiKit.AMBER)
			refresh()
		return
	if mode != Mode.COMBAT:
		return
	var targets: Array[Unit] = battle.enemies_of(hero)
	if target == null:
		var below: Unit = unit_at(_hover)
		target = below if below in targets else _easiest(targets)
	if target == null:
		return
	if not target in targets:
		targets.push_front(target)
	var window: TargetWindow = TargetWindow.new(battle, hero, targets, target)
	window.part_chosen.connect(func(unit: Unit, part: String) -> void: _hero_strike(unit, part, false))
	open_window(window)


func _easiest(targets: Array[Unit]) -> Unit:
	var best: Unit = null
	var highest: int = -1
	for unit: Unit in targets:
		var chance: int = battle.chance(hero, unit, "torso") if battle.why_not(hero, unit, "torso") == "" else 0
		if chance > highest:
			highest = chance
			best = unit
	return best


func _hero_strike(target: Unit, part: String, burst: bool) -> void:
	var reason: String = battle.why_not(hero, target, part, burst)
	if reason != "":
		say(reason + ".")
		return
	mode = Mode.BUSY
	if target.side == Unit.Team.NEUTRAL or target in battle.bystanders:
		_provoke_group(target)
	await _strike(hero, target, part, burst)
	justice.spread_alarm(target)
	_after_hero_action()


func _provoke_group(target: Unit) -> void:
	if justice.is_crime(target):
		justice.add_victim(target)
	if not target.group in state.map_state()["hostile"]:
		state.map_state()["hostile"].append(target.group)
	for unit: Unit in units:
		if unit.group == target.group:
			battle.provoke(unit)


func _after_hero_action() -> void:
	state.store_hero_unit(hero)
	if battle == null:
		return
	if battle.finished():
		_finish_battle()
		return
	mode = Mode.COMBAT
	refresh()
	if hero.ap <= 0:
		_end_hero_turn()


func _end_hero_turn() -> void:
	armed = false
	mode = Mode.BUSY
	battle.end_turn()
	_show_events()
	_next_turn()


## Plays all computer turns until it is the hero's turn again.
func _next_turn() -> void:
	mode = Mode.BUSY
	refresh()
	while battle != null and not battle.finished() and not battle.active().is_hero:
		await _computer_turn(battle.active())
		if battle == null:
			return
		battle.end_turn()
		_show_events()
	if battle == null:
		return
	if battle.finished():
		_finish_battle()
		return
	justice.run_away()
	if battle.round_number > 1 and not battle.enemies_of(hero).any(func(unit: Unit) -> bool: return unit.nature.get("stuffed", false)):
		_teach("zielen")
	mode = Mode.COMBAT
	view.center_on(Vector2(hero.cell))
	refresh()


## Bleeding and getting up happen between the turns.
func _show_events() -> void:
	var words: Dictionary = Content.load_file("wounds")
	var events: Array[Dictionary] = battle.events.duplicate()
	battle.events.clear()
	for event: Dictionary in events:
		var unit: Unit = event["unit"]
		if (_texts["monster"] as Dictionary).has(event["kind"]):
			_show_habit(unit, event["kind"], event["amount"])
			continue
		if event["kind"] == "lightning":
			_show_lightning(unit, event["amount"])
			continue
		if event["kind"] == "stand":
			say(str(words["stand_up"]).format({"t": unit.name}))
			continue
		var lines: Array = words["bleeding"] if unit.alive() else words["bled_out"]
		say(str(lines[_rng.randi_range(0, lines.size() - 1)]).format({"t": unit.name, "d": event["amount"]}), UiKit.RED if unit.side == Unit.Team.PARTY else UiKit.GREEN)
		floats.add(unit, "−%d" % event["amount"], UiKit.RED, 1.3)
		view.add_stain(unit, 6)
		if not unit.alive():
			_kill(unit, unit if unit.side == Unit.Team.PARTY else hero, false)


## Something only a monster does, in the words of data/texts.json.
func _show_habit(unit: Unit, kind: String, amount: int) -> void:
	var lines: Array = _texts["monster"][kind]
	say(str(lines[_rng.randi_range(0, lines.size() - 1)]).format({"t": unit.name, "n": amount}), UiKit.RED if unit.side == Unit.Team.PARTY else UiKit.AMBER)
	match kind:
		"head":
			AudioManager.play("snap")
			view.add_stain(unit, 10)
			view.shake(2.0)
		"shed":
			AudioManager.play("scrap")
			view.add_impact(unit, 14)
			view.shake(6.0)
		"pulled":
			AudioManager.play("swing")
			_slide(unit)
		"under":
			AudioManager.play("splash")
		"notices":
			_kill(unit, unit if unit.side == Unit.Team.PARTY else hero, false)


## Moved by somebody else, without lifting a foot.
func _slide(unit: Unit) -> void:
	var unit_view: UnitView = view.view_of(unit)
	if unit_view == null:
		return
	var tween: Tween = unit_view.create_tween()
	tween.tween_property(unit_view, "ground", Vector2(unit.cell), 0.18)
	if unit.is_hero:
		tween.tween_callback(view.reveal_around.bind(unit))


func _dive(unit: Unit) -> void:
	unit.is_under = true
	AudioManager.play("splash", -4.0)
	refresh()
	await _pause(0.3)


## The guest disappears in the body, and the body gets up.
func _nest(unit: Unit, body: Unit) -> void:
	var host: Unit = Monster.nest(battle, unit, body)
	Rules.toughen(host, state.difficulty)
	units.erase(unit)
	view.remove_unit(unit)
	state.map_state()["gone"].append(unit.id)
	view.view_of(body).visible = false
	_hosts[host] = body
	units.append(host)
	view.add_unit(host)
	view.view_of(host).fallen = 1.0
	AudioManager.play("growl")
	_show_habit(host, "nest", 0)
	refresh()
	await _pause(0.6)


## The guest is dead. The body may lie down again, with everything in its pockets.
func _leave_host(host: Unit) -> void:
	var body: Unit = _hosts[host]
	_hosts.erase(host)
	body.cell = host.cell
	var body_view: UnitView = view.view_of(body)
	body_view.ground = Vector2(host.cell)
	body_view.torn = true
	body_view.visible = true
	units.erase(host)
	view.remove_unit(host)
	if (state.map_state()["dead"] as Dictionary).has(body.id):
		state.map_state()["dead"][body.id] = [host.cell.x, host.cell.y]


func _build_in(unit: Unit, body: Unit) -> void:
	unit.face(body.cell)
	view.view_of(unit).strike = 1.0
	AudioManager.play("scrap")
	var gained: int = Monster.build(unit, body)
	view.view_of(body).torn = true
	floats.add(unit, "+%d" % gained, UiKit.GREEN, 1.3)
	say(str((_texts["monster"]["build"] as Array).pick_random()).format({"t": unit.name, "b": body.name}), UiKit.RED)
	refresh()
	await _pause(0.5)


func _show_lightning(unit: Unit, damage: int) -> void:
	var lines: Array = _texts["combat"]["lightning"]
	say(str(lines[_rng.randi_range(0, lines.size() - 1)]).format({"t": unit.name, "d": damage}), UiKit.AMBER)
	view.add_lightning(unit)
	AudioManager.play("thunder")
	floats.add(unit, "−%d" % damage, UiKit.RED, 1.3)
	if not unit.alive():
		_kill(unit, unit if unit.side == Unit.Team.PARTY else hero, false)


func _computer_turn(unit: Unit) -> void:
	refresh()
	if HexGrid.distance(unit.cell, hero.cell) < 16:
		view.center_on(Vector2(unit.cell + hero.cell) / 2.0)
	for i: int in 24:
		if battle.finished() or not unit.alive():
			return
		var started: int = PerfProbe.begin()
		var next: Dictionary = battle.decide(unit)
		PerfProbe.end("decide", started)
		match next["do"]:
			"move":
				var target: Vector2i = next["to"]
				_open_if_door(target)
				if not battle.step(unit, target):
					return
				await _glide(unit, target, FIGHT_STEP_TIME)
			"attack":
				await _strike(unit, next["target"], next["part"], next["burst"])
			"dive":
				await _dive(unit)
				return
			"nest":
				await _nest(unit, next["body"])
				return
			"build":
				await _build_in(unit, next["body"])
			"reload":
				battle.reload(unit, 99)
				say(Language.t("%s lädt nach.") % unit.name)
				await _pause(0.3)
			_:
				return


func _pause(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _strike(attacker: Unit, target: Unit, part: String, burst: bool) -> void:
	var result: Dictionary = battle.attack(attacker, target, part, burst)
	if result.is_empty():
		return
	PerfProbe.mark("Angriff", "%s auf %s%s: Chance %d %%, %d von %d getroffen, Schaden %d%s" % [attacker.name, target.name, "" if part == "" else ", " + str(Rules.BODY_PARTS[part]["person"]), int(result["chance"]), int(result["hits"]), int(result["shots"]), int(result["damage"]), ", kritisch" if result["critical"] else ""])
	var attacker_view: UnitView = view.view_of(attacker)
	var target_view: UnitView = view.view_of(target)
	var shots: int = int(result["shots"])
	var hits: int = int(result["hits"])
	var sound: String = str(attacker.weapon.get("sound", "punch"))
	for i: int in shots:
		attacker_view.strike = 1.0
		if attacker.uses_gun():
			AudioManager.play(sound, -3.0 if burst else 0.0, _side_of(attacker))
			view.add_beam(attacker, target, i < hits, Color(0.55, 0.85, 1.0) if attacker.weapon.get("sound", "") == "zap" else Color(1.0, 0.75, 0.35))
		else:
			AudioManager.play("swing", 0.0, _side_of(attacker))
		await _pause(0.07 if burst else 0.16)
	if hits <= 0 and attacker.uses_gun():
		AudioManager.play("miss", 0.0, _side_of(target))
	if hits > 0:
		target_view.flash = 1.0
		if not attacker.uses_gun():
			AudioManager.play(sound, 0.0, _side_of(target))
		AudioManager.play("clank" if target.is_machine else "flesh", -2.0, _side_of(target))
		var damage: int = int(result["damage"])
		floats.add(target, str(damage) if damage > 0 else Language.t("prallt ab"), UiKit.RED if result["critical"] else UiKit.AMBER, 1.3)
		if damage > 0:
			view.add_stain(target, damage)
			view.add_impact(target, damage)
		if result["critical"] or damage > 14:
			view.shake(3.0)
	_report(attacker, target, result, burst)
	var manners: Array = Content.unit(attacker.type).get("manners", [])
	if not manners.is_empty() and hits > 0 and attacker.side == Unit.Team.HOSTILE:
		floats.add(attacker, str(manners[_rng.randi_range(0, manners.size() - 1)]))
	if _is_companion(target) and target.alive() and not target in _alarmed and target.hp < target.max_hp * Company.WOUNDED_SHARE:
		_alarmed.append(target)
		floats.add(target, str(Company.data(target.type)["wounded"]), UiKit.RED)
		if not target.is_spared:
			say(Language.t("%s ist schwer verletzt und kann sterben! Rechtsklick zum Verarzten.") % target.name, UiKit.RED)
	if not target.alive():
		_kill(target, attacker, result["critical"] or int(result["damage"]) >= TEARING_DAMAGE)
	_show_events()
	refresh()
	await _pause(0.28)


func _pick_line(key: String) -> String:
	var lines: Array = _texts["combat"][key]
	return lines[_rng.randi_range(0, lines.size() - 1)]


func _report(attacker: Unit, target: Unit, result: Dictionary, burst: bool) -> void:
	var part: String = result["part"]
	var words: Dictionary = {"a": attacker.name, "t": target.name, "w": attacker.weapon["name"], "d": result["damage"], "h": result["hits"], "s": result["shots"], "p": ""}
	if part != "":
		words["p"] = Language.t(Rules.BODY_PARTS[part]["machine" if target.is_machine else "person"])
	var line: String = ""
	if int(result["hits"]) == 0:
		line = _pick_line("miss" if attacker.uses_gun() else "miss_melee")
	elif int(result["damage"]) == 0:
		line = _pick_line("no_damage")
	elif burst:
		line = _texts["combat"]["burst"]
	else:
		line = _pick_line("hit_part" if part != "" else "hit")
	if result["critical"]:
		line = _pick_line("critical") + " " + line
	say(line.format(words), UiKit.RED if target.side == Unit.Team.PARTY and int(result["damage"]) > 0 else UiKit.GREEN)
	if not (result["wound"] as Dictionary).is_empty():
		say(str(result["wound"]["machine" if target.is_machine else "person"]).format(words), UiKit.AMBER)
	if result["fumble"]:
		say(_pick_line("fumble").format(words), UiKit.AMBER)


func _kill(unit: Unit, killer: Unit, brutal: bool) -> void:
	if unit.is_hero:
		AudioManager.play("fall")
		AudioManager.play("knell")
		return
	if unit.is_spared:
		AudioManager.play("fall")
		say(Language.t("%s legt sich kurz hin. Nach dem Kampf geht es wieder.") % unit.name, UiKit.AMBER)
		return
	AudioManager.play("scrap" if unit.is_machine else "fall", 0.0, _side_of(unit))
	var key: String = "death_machine" if unit.is_machine else "death_person"
	if state.bonus("drama") > 0:
		key = "death_drama"
		brutal = true
		view.shake(5.0)
	if brutal and not unit.is_machine:
		view.view_of(unit).torn = true
		AudioManager.play("splat", 0.0, _side_of(unit))
	say(_pick_line(key).format({"t": unit.name}), UiKit.AMBER)
	if unit.explodes > 0 and battle != null:
		_blow_up(unit, killer)
	if _hosts.has(unit):
		state.count_kill(unit.type)
		_leave_host(unit)
		return
	if unit.is_guest:
		return
	if unit.nature.get("stuffed", false): # Nobody has died, at least not today.
		state.map_state()["dead"][unit.id] = [unit.cell.x, unit.cell.y]
		return
	if unit.side == Unit.Team.PARTY:
		state.companions.erase(unit.id)
		var home: String = Company.data(unit.type).get("home", Language.t("Zuhause"))
		if Company.has_backup(unit.type):
			state.flags[unit.type + "_ersatz"] = true
			say(Language.t("%s ist kaputt. In %s wacht gerade eine Kopie auf und fragt, was fehlt.") % [unit.name, home], UiKit.AMBER)
		else:
			state.flags[unit.type + "_tot"] = true
			say(Language.t("%s ist tot. %s wartet vergeblich.") % [unit.name, home], UiKit.RED)
		_hear_opinions("death")
	else:
		if map.is_water(unit.cell): # Whoever dies in the river is washed ashore, with everything inside.
			unit.cell = map.free_cell_near(unit.cell, occupied())
			_slide(unit)
		state.map_state()["dead"][unit.id] = [unit.cell.x, unit.cell.y]
		_leave_wares(unit)
		if Jobs.is_job(unit.id) and unit.id in Jobs.active(state):
			state.flags[unit.id + "_da"] = true
			say(Jobs.words()["board"]["done"], UiKit.GREEN)
		if killer.side == Unit.Team.PARTY:
			state.count_kill(unit.type)
			if unit.faction != "" and not justice.in_progress(): # Otherwise it depends on who saw it.
				_gain("rep:%s:%d" % [unit.faction, VICTIM_STANDING])
		if unit.dialog != "":
			state.flags[unit.type + "_tot"] = true
		if unit.dialog != "" and not unit.is_machine and not unit.is_outlaw:
			_gain("karma:%d" % NAMED_VICTIM_KARMA)


func _blow_up(center: Unit, killer: Unit) -> void:
	say(str(Content.load_file("wounds")["blast"]).format({"t": center.name}), UiKit.RED)
	AudioManager.play("boom", 0.0, _side_of(center))
	view.shake(6.0)
	view.add_blast(center)
	for hit: Dictionary in battle.blast(center):
		var unit: Unit = hit["unit"]
		floats.add(unit, str(hit["damage"]), UiKit.RED, 1.4)
		view.view_of(unit).flash = 1.0
		view.add_stain(unit, int(hit["damage"]))
		if not unit.alive():
			_kill(unit, killer, true)


func _finish_battle() -> void:
	var fought: Battle = battle
	PerfProbe.mark("Kampf", "vorbei nach %d Runden, noch %d Leben" % [fought.round_number, maxi(0, hero.hp)])
	battle = null
	armed = false
	if not hero.alive():
		var lines: Array = _texts["death"]["texts"]
		await _pause(1.2)
		PerfProbe.mark("Tod", str(map.def["name"]))
		died.emit(_texts["death"]["title"], lines[_rng.randi_range(0, lines.size() - 1)])
		return
	_wake_spared()
	var reward: int = 0
	for unit: Unit in fought.fighters:
		if unit.side == Unit.Team.HOSTILE and not unit.alive():
			reward += unit.xp
		if unit.is_hero:
			state.store_hero_unit(hero)
		unit.reset_conditions()
		unit.ap = unit.max_ap
	state.update_hero_unit(hero)
	hero.ap = hero.max_ap
	if not state.injuries.is_empty():
		say(str(Content.load_file("wounds")["injured"]).format({"n": Wounds.describe(state.injuries)}), UiKit.RED)
	mode = Mode.EXPLORE
	if reward > 0:
		say(str(_texts["combat"]["win"]).format({"x": reward}), UiKit.AMBER)
		_gain("xp:%d" % reward)
	justice.settle()
	_check_battle_goals()
	_store_party()
	refresh()


func _wake_spared() -> void:
	for unit: Unit in units:
		if unit.is_spared and not unit.alive():
			if unit.cell in occupied():
				unit.cell = map.free_cell_near(unit.cell, occupied())
				view.view_of(unit).ground = Vector2(unit.cell)
			unit.come_round()
			unit.ap = unit.max_ap
			floats.add(unit, Language.t("Geht schon wieder."))


## What a map does when a group is beaten: "goals" with the group, conditions and effects.
func _check_battle_goals() -> void:
	for goal: Dictionary in map.def.get("goals", []):
		var group: Array[Unit] = units.filter(func(unit: Unit) -> bool: return unit.group == goal["group"] and unit.side != Unit.Team.PARTY)
		if not group.is_empty() and not group.any(func(unit: Unit) -> bool: return unit.alive()) and state.check_all(goal.get("if", [])):
			for effect: Variant in goal["do"]:
				_run_effect(str(effect))
	var gang_left: bool = units.any(func(unit: Unit) -> bool: return unit.group == "metzger" and unit.alive())
	if map.id == "fischer" and not gang_left and not state.flags.has("innung_erledigt"):
		state.flags["innung_erledigt"] = true
		say(Language.t("Der Metzgerturm ist still. Nur der Fleischwolf dreht sich noch, aus Gewohnheit."), UiKit.AMBER)
	if state.flags.has("spatz_tot") and not state.flags.has("finale"):
		say(Language.t("Der Spatz liegt still. Hinter ihm steckt noch das Kabel in der Steckdose, und daneben ist ein Handrad."), UiKit.AMBER)


# --- Endings ------------------------------------------------------------------

func _decide_ending(id: String) -> void:
	state.flags["ende_" + id] = true
	state.flags["finale"] = true
	settle_time()
	state.flags["wasser_fliesst"] = true
	_gain("xp:300")
	if not id in SPARROW_STAYS:
		_remove_units("spatz")


## The hero decides whether the story ends here. If nobody is left to ask, the empty room does.
func _come_home() -> void:
	var director: Unit = find_unit("schaeuffele")
	if director == null or not director.alive():
		var words: Dictionary = _texts["homecoming"]
		_show_note(words["title"], words["text"], words["options"], SceneBook.look_for({}, "bett"))
		return
	start_dialog(director.dialog, director.name, director.look, {})


func finish_game() -> void:
	state.apply("quest:wasser:done")
	state.finished = true
	Ancestry.remember(state)
	ended.emit(ending_slides(state))


static func ending_slides(state: GameState) -> Array:
	var out: Array = []
	for raw: Variant in Content.texts()["endings"]:
		var entry: Dictionary = raw as Dictionary
		if state.check_all(entry["if"]):
			var words: Dictionary = {"tote": GameState.RESIDENTS - state.residents, "lebende": state.residents, "ahn": state.ancestor.get("name", "")}
			out.append({"art": entry["art"], "text": str(entry["text"]).format(words)})
	out.append({"art": "tower", "text": Content.texts()["credits"]})
	return out
