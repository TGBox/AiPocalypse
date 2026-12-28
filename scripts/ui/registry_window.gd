class_name RegistryWindow
extends GameWindow

## Notebook: quests, companions, people met, groups and their opinion, and the chronicle of what happened.

signal rest(hours: int)
signal tracked

const PAGES: Dictionary = {"quests": "Aufgaben", "company": "Begleitung", "people": "Leute", "groups": "Gruppen", "chronicle": "Chronik"}
const GROUPS: Dictionary = {
	"davor": "Die Zeit davor", "ende": "Neun Tage", "danach": "Siebenundsiebzig Jahre", "heute": "Ulm heute",
}

var _state: GameState = null
var _may_rest: bool = false
var _page: String = "quests"
var _selected: Dictionary = {}
var _tabs: HBoxContainer = UiKit.row(8)
var _list: VBoxContainer = null
var _detail: VBoxContainer = null
var _side: VBoxContainer = null


func _init(state: GameState, may_rest: bool) -> void:
	super("Notizbuch", Vector2(1200, 670))
	_state = state
	_may_rest = may_rest
	content.add_child(_tabs)
	var columns: HBoxContainer = UiKit.row(10)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_list = add_monitor(columns, 1.0)
	_detail = add_monitor(columns, 1.6)
	_side = add_monitor(columns, 0.85)
	_selected["quests"] = state.tracked
	_fill_side()
	show_page("quests")


func show_page(page: String) -> void:
	_page = page
	UiKit.clear(_tabs)
	for id: String in PAGES:
		var tab: Button = UiKit.button(_tab_title(id), show_page.bind(id))
		tab.custom_minimum_size.x = 150
		UiKit.light_up(tab, id == page)
		_tabs.add_child(tab)
	(_side.get_parent().get_parent() as Control).visible = page == "quests"
	_refresh()


func _tab_title(page: String) -> String:
	if page == "quests":
		return "%s (%d)" % [PAGES[page], _state.active_quests().size()]
	if page == "groups":
		return PAGES[page]
	if page == "company":
		return "%s (%d von %d)" % [PAGES[page], Company.party_size(_state), Rules.companion_limit(_state.attribute("presence"))]
	var people: bool = page == "people"
	return "%s (%d von %d)" % [PAGES[page], _known(people).size(), _all(people).size()]


func _all(people: bool) -> Array:
	return Content.load_file("lore").keys().filter(func(id: String) -> bool: return (Content.lore(id)["group"] == "leute") == people)


func _known(people: bool) -> Array:
	return _all(people).filter(func(id: String) -> bool: return id in _state.lore)


func _select(id: String) -> void:
	_selected[_page] = id
	_refresh()


func _refresh() -> void:
	UiKit.clear(_list)
	UiKit.clear(_detail)
	match _page:
		"quests":
			_list_quests()
			_show_quest(str(_selected.get("quests", "")))
		"people":
			_list_people()
		"company":
			_list_company()
		"groups":
			_list_groups()
		"chronicle":
			_list_chronicle()


func _add_line(id: String, text: String, color: Color) -> void:
	var button: Button = UiKit.screen_button(text, _select.bind(id), color, 22)
	if id == _selected.get(_page, ""):
		button.add_theme_stylebox_override("normal", UiKit.box(Color(0.08, 0.20, 0.10), UiKit.GREEN_DIM, 1, 3))
	_list.add_child(button)


# --- Quests -------------------------------------------------------------------

func _list_quests() -> void:
	for wanted: String in ["active", "done", "failed"]:
		var found: Array = _state.active_quests() if wanted == "active" else _state.quests.keys().filter(func(id: String) -> bool: return _state.quest_state(id) == wanted)
		if found.is_empty():
			continue
		_list.add_child(UiKit.label({"active": "Noch zu tun", "done": "Erledigt", "failed": "Zu spät"}[wanted], 20, UiKit.PAPER))
		for id: String in found:
			var mark: String = "► " if id == _state.tracked and wanted == "active" else ""
			_add_line(id, mark + str(Content.quest(id).get("title", id)), {"active": UiKit.AMBER, "done": UiKit.GREEN_DIM, "failed": UiKit.RED}[wanted])


func _show_quest(id: String) -> void:
	if id == "":
		return
	var active: bool = _state.quest_state(id) == "active"
	_detail.add_child(_headline(str(Content.quest(id).get("title", id))))
	var chapter: Dictionary = QuestGuide.chapter(_state, id)
	if not chapter.is_empty():
		_detail.add_child(UiKit.label("Hauptmission, Kapitel %d von %d: %s" % [chapter["number"], chapter["count"], chapter["title"]], 22, UiKit.PAPER))
	if active:
		_detail.add_child(UiKit.wrapped(_state.quest_note(id), 22))
		_detail.add_child(UiKit.label("", 6))
	var known: Array[Dictionary] = QuestGuide.steps(_state, id)
	known.reverse() # What to do now stands on top, the past below.
	for step: Dictionary in known:
		var done: bool = step["done"]
		var line: HBoxContainer = UiKit.row(8)
		var mark: CheckMark = CheckMark.new()
		mark.done = done
		line.add_child(mark)
		line.add_child(UiKit.wrapped(step["text"], 21, UiKit.GREEN_DIM.lightened(0.1) if done else UiKit.PAPER))
		_detail.add_child(line)
		if not done and step["sub"] != "" and _state.quest_state(step["sub"]) == "active":
			_detail.add_child(UiKit.wrapped("Dazu gehört: %s" % Content.quest(step["sub"])["title"], 20, UiKit.AMBER))
	if not active:
		return
	_detail.add_child(UiKit.label("", 6))
	var follow: Button = UiKit.button("Wird verfolgt" if id == _state.tracked else "Diese Aufgabe verfolgen", func() -> void:
		_state.tracked = id
		tracked.emit()
		_refresh())
	follow.disabled = id == _state.tracked
	follow.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail.add_child(follow)


# --- People and chronicle -----------------------------------------------------

func _list_people() -> void:
	var known: Array = _known(true)
	if known.is_empty():
		_detail.add_child(UiKit.wrapped("Noch niemand. Red mit den Leuten, solange sie antworten.", 23))
		return
	if not _selected.get("people", "") in known:
		_selected["people"] = known[0]
	var place: String = ""
	known.sort_custom(func(a: String, b: String) -> bool: return str(Content.lore(a)["place"]) + Content.lore(a)["title"] < str(Content.lore(b)["place"]) + Content.lore(b)["title"])
	for id: String in known:
		var person: Dictionary = Content.lore(id)
		if person["place"] != place:
			place = person["place"]
			_list.add_child(UiKit.label(place, 20, UiKit.PAPER))
		_add_line(id, str(person["title"]), UiKit.GREEN)
	_show_person(_selected["people"])


func _show_person(id: String) -> void:
	var person: Dictionary = Content.lore(id)
	var type: String = id.trim_prefix("p_")
	var top: HBoxContainer = UiKit.row(14)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(210, 250)
	portrait.show_look(Content.unit(type).get("look", {}))
	top.add_child(portrait)
	var words: VBoxContainer = UiKit.column(6)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_headline(str(person["title"])))
	words.add_child(UiKit.label(str(person["place"]), 21, UiKit.PAPER))
	words.add_child(UiKit.wrapped(_state.latest_note(person["notes"]), 24))
	if _state.flags.has(type + "_tot"):
		words.add_child(UiKit.label("Verstorben.", 22, UiKit.RED))
	top.add_child(words)
	_detail.add_child(top)


func _list_company() -> void:
	var present: Array = _state.companions.keys()
	if present.is_empty():
		_detail.add_child(_headline("Du gehst allein"))
		_detail.add_child(UiKit.wrapped("Niemand hält dir den Rücken frei, und niemand sagt dir, was du falsch machst. In Ulm und um Ulm herum gibt es ein paar, die mitkämen. Manche nur, wenn man fragt.", 23))
		return
	if not _selected.get("company", "") in present:
		_selected["company"] = present[0]
	for id: String in present:
		_add_line(id, str(Content.unit(id)["name"]), UiKit.GREEN)
		_list.add_child(Meter.create(Vector2(0, 12), Company.trust(_state, id), Company.TRUST_LIMIT, _trust_color(id)))
	_show_companion(_selected["company"])


func _trust_color(id: String) -> Color:
	var points: int = Company.trust(_state, id)
	return UiKit.RED if points <= Company.UNHAPPY else UiKit.GREEN if points >= Company.CLOSE else UiKit.AMBER


func _show_companion(id: String) -> void:
	var words: Dictionary = Company.data(id)
	var unit: Unit = Unit.from_type(id)
	Company.prepare(_state, unit)
	var top: HBoxContainer = UiKit.row(14)
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(190, 220)
	portrait.show_look(unit.look)
	top.add_child(portrait)
	var facts: VBoxContainer = UiKit.column(4)
	facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	facts.add_child(_headline(unit.name))
	facts.add_child(UiKit.wrapped(str(words["about"]), 22))
	facts.add_child(UiKit.wrapped("Leben %d von %d · Treffsicherheit %d · AP %d" % [mini(int(_state.companions[id]), unit.max_hp), unit.max_hp, unit.skill(), unit.max_ap], 21, UiKit.PAPER))
	facts.add_child(UiKit.wrapped("Vertrauen %d: %s" % [Company.trust(_state, id), Company.trust_title(_state, id)], 21, _trust_color(id)))
	top.add_child(facts)
	_detail.add_child(top)
	_detail.add_child(UiKit.wrapped("Mag: %s" % words["likes"], 21))
	_detail.add_child(UiKit.wrapped("Hasst: %s" % words["hates"], 21))
	_detail.add_child(UiKit.wrapped("Ab %d Vertrauen: +%d Treffsicherheit und +%d AP. Bei 0 ist Schluss." % [Company.CLOSE, Company.CLOSE_SKILL, Company.CLOSE_AP], 20, UiKit.PAPER))
	var gifts: Dictionary = words.get("gift", {})
	for skill: String in gifts:
		_detail.add_child(UiKit.wrapped("Hilft dir: %s +%d" % [Rules.SKILLS[skill]["name"], int(gifts[skill])], 21, UiKit.AMBER))
	var order: Button = UiKit.button("Befehl: %s" % ("Halt dich zurück" if Company.careful(_state, id) else "Greif an"), func() -> void:
		Company.toggle_order(_state, id)
		_refresh())
	order.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail.add_child(order)
	_detail.add_child(UiKit.wrapped("Wer sich zurückhalten soll, flieht bei weniger als %d %% Leben." % roundi(Company.WOUNDED_SHARE * 100), 20, UiKit.GREEN_DIM))


## Every group with its bar. The middle of the bar means that nobody knows you.
func _list_groups() -> void:
	var groups: Dictionary = Content.load_file("factions")["factions"]
	if not groups.has(_selected.get("groups", "")):
		_selected["groups"] = groups.keys()[0]
	for id: String in groups:
		_add_line(id, str(groups[id]["name"]), Color(str(groups[id]["color"])).lightened(0.25))
		_list.add_child(Meter.create(Vector2(0, 12), _state.standing(id) + GameState.REPUTATION_LIMIT, 2.0 * GameState.REPUTATION_LIMIT, _standing_color(id)))
		_list.add_child(UiKit.wrapped(_state.standing_title(id), 20, _standing_color(id)))
	var shown: Dictionary = groups[_selected["groups"]]
	_detail.add_child(_headline(str(shown["name"])))
	_detail.add_child(UiKit.label("Sitz: %s" % shown["place"], 21, UiKit.PAPER))
	_detail.add_child(UiKit.wrapped(str(shown["text"]), 23))
	_detail.add_child(UiKit.label("", 6))
	_detail.add_child(UiKit.wrapped("Ansehen: %d. %s" % [_state.standing(_selected["groups"]), _standing_meaning(_selected["groups"])], 22, UiKit.PAPER))
	_detail.add_child(UiKit.wrapped("Verfeindet mit: %s. Wer dem einen hilft, verärgert den anderen." % groups[shown["rival"]]["name"], 21, UiKit.RED))


func _standing_color(id: String) -> Color:
	var points: int = _state.standing(id)
	return UiKit.RED if points <= GameState.DISLIKED else UiKit.GREEN if points >= GameState.LIKED else UiKit.PAPER


func _standing_meaning(id: String) -> String:
	var points: int = _state.standing(id)
	if points <= GameState.HATED:
		return "Ihre Leute schießen auf dich, sobald sie dich sehen."
	if points <= GameState.DISLIKED:
		return "Sie verlangen höhere Preise und reden schlecht über dich."
	if points >= GameState.FRIEND:
		return "Große Rabatte, Hilfe unterwegs und Dinge, die sonst niemand bekommt."
	if points >= GameState.LIKED:
		return "Sie geben Rabatt und helfen dir manchmal unterwegs."
	return "Sie haben noch keine Meinung. Das ändert sich meistens schnell."


func _list_chronicle() -> void:
	var known: Array = _known(false)
	if not _selected.get("chronicle", "") in known:
		_selected["chronicle"] = known.back() if not known.is_empty() else ""
	for group: String in GROUPS:
		var members: Array = _all(false).filter(func(id: String) -> bool: return Content.lore(id)["group"] == group)
		_list.add_child(UiKit.label(GROUPS[group], 20, UiKit.PAPER))
		var hidden: int = 0
		for id: String in members:
			if id in known:
				_add_line(id, str(Content.lore(id)["title"]), UiKit.GREEN)
			else:
				hidden += 1
		if hidden > 0:
			_list.add_child(UiKit.label("  %d noch nicht gefunden" % hidden, 19, UiKit.GREEN_DIM))
	if known.is_empty():
		_detail.add_child(UiKit.wrapped("Noch leer. Lies, was an den Wänden steht, und frag die Leute, wie es angefangen hat.", 23))
		return
	var page: Dictionary = Content.lore(_selected["chronicle"])
	_detail.add_child(_headline(str(page["title"])))
	_detail.add_child(UiKit.wrapped(str(page["text"]), 24))


func _headline(text: String) -> Label:
	var out: Label = UiKit.wrapped(text, 28, UiKit.AMBER)
	out.add_theme_font_override("font", UiKit.head_font())
	return out


# --- Time and rest ------------------------------------------------------------

func _fill_side() -> void:
	_side.add_child(UiKit.label(_state.clock_text(), 28, UiKit.AMBER))
	var flowing: bool = _state.flags.has("wasser_fliesst")
	_side.add_child(UiKit.label("Wasser: fließt" if flowing else "Wasser: %d Tage" % _state.water_days_left(), 24))
	_side.add_child(Meter.create(Vector2(0, 14), 1.0 if flowing else float(_state.water_days_left()), 1.0 if flowing else 20.0, UiKit.WATER))
	_side.add_child(UiKit.wrapped("Lebende auf der Burg: %d" % _state.residents, 21, UiKit.GREEN if _state.residents == GameState.RESIDENTS else UiKit.RED))
	_side.add_child(UiKit.wrapped("Leumund: %s" % _state.karma_title(), 21))
	var total: int = 0
	for type: String in _state.kills:
		total += int(_state.kills[type])
	_side.add_child(UiKit.label("Auf dem Gewissen: %d" % total, 21))
	_side.add_child(UiKit.label("", 8))
	_side.add_child(UiKit.label("Warten und rasten", 22, UiKit.AMBER))
	if not _may_rest:
		_side.add_child(UiKit.wrapped("Hier rastet man nur einmal.", 20, UiKit.GREEN_DIM))
		return
	for entry: Array in [["Eine Stunde warten", 1], ["Vier Stunden rasten", 4], ["Bis zum nächsten Morgen", 0]]:
		var hours: int = entry[1]
		if hours == 0:
			hours = posmod(8 - _state.hour(), 24)
			hours = 24 if hours == 0 else hours
		_side.add_child(UiKit.screen_button("> " + str(entry[0]), func() -> void:
			close()
			rest.emit(hours)))
	_side.add_child(UiKit.wrapped("Rasten heilt. Auf der Burg trinken sie solange weiter.", 19, UiKit.GREEN_DIM))


## Box in front of a step, ticked when done.
class CheckMark:
	extends Control

	var done: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(20, 24)

	func _draw() -> void:
		draw_rect(Rect2(2, 5, 15, 15), UiKit.GREEN_DIM if done else UiKit.AMBER, false, 2.0)
		if done:
			draw_polyline(PackedVector2Array([Vector2(5, 12), Vector2(9, 16), Vector2(18, 3)]), UiKit.GREEN, 3.0)
