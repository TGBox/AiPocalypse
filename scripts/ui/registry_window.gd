class_name RegistryWindow
extends GameWindow

## Notebook: the situation and a bed for the night, companions, people met, groups and their opinion, and the chronicle of what happened.

signal rest(hours: int)

const PAGES: Dictionary = {"now": "Lage und Rast", "home": "Burg", "company": "Begleitung", "people": "Leute", "groups": "Gruppen", "chronicle": "Chronik"}
const GROUPS: Dictionary = {
	"davor": "Die Zeit davor", "ende": "Neun Tage", "danach": "Siebenundsiebzig Jahre", "heute": "Ulm heute",
}

var _state: GameState = null
var _may_rest: bool = false
var _page: String = "now"
var _selected: Dictionary = {}
var _tabs: HBoxContainer = UiKit.row(8)
var _list: VBoxContainer = null
var _detail: VBoxContainer = null


func _init(state: GameState, may_rest: bool) -> void:
	super(Language.t("Notizbuch"), Vector2(1200, 670))
	_state = state
	_may_rest = may_rest
	content.add_child(_tabs)
	var columns: HBoxContainer = UiKit.row(10)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(columns)
	_list = add_monitor(columns, 1.0)
	_detail = add_monitor(columns, 1.6)
	show_page("now")


func show_page(page: String) -> void:
	_page = page
	UiKit.clear(_tabs)
	for id: String in PAGES:
		var tab: Button = UiKit.button(_tab_title(id), show_page.bind(id))
		tab.custom_minimum_size.x = 140
		UiKit.light_up(tab, id == page)
		_tabs.add_child(tab)
	_refresh()


func _tab_title(page: String) -> String:
	if page in ["now", "home", "groups"]:
		return Language.t(PAGES[page])
	if page == "company":
		return Language.t("%s (%d von %d)") % [Language.t(PAGES[page]), Company.party_size(_state), Rules.companion_limit(_state.attribute("presence"))]
	var people: bool = page == "people"
	return Language.t("%s (%d von %d)") % [Language.t(PAGES[page]), _known(people).size(), _all(people).size()]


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
		"now":
			_show_situation()
			_show_beds()
		"home":
			_list_home()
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


# --- The fortress -------------------------------------------------------------

func _list_home() -> void:
	if not Home.started(_state):
		_list.add_child(UiKit.wrapped(Language.t("Lebende: %d") % _state.residents, 24))
		_detail.add_child(_headline("Wilhelmsburg"))
		_detail.add_child(UiKit.wrapped(Language.t("Hier wird bisher nur überlebt. Direktorin Schäuffele weiß, was man daraus machen könnte."), 23))
		return
	var residents: Array[String] = Home.people(_state)
	if not Home.data()["rooms"].has(_selected.get("home", "")) and not _selected.get("home", "") in residents:
		_selected["home"] = Home.data()["rooms"].keys()[0]
	_show_larder()
	_list.add_child(UiKit.label(Language.t("Räume"), 20, UiKit.PAPER))
	for id: String in Home.data()["rooms"]:
		var stage: int = Home.stage(_state, id)
		_add_line(id, str(Home.data()["rooms"][id]["name"]), UiKit.GREEN if stage > 0 else UiKit.GREEN_DIM)
		_list.add_child(Meter.create(Vector2(0, 10), stage, 2.0, UiKit.GREEN if stage == 2 else UiKit.AMBER))
	_list.add_child(UiKit.label(Language.t("Eingezogen"), 20, UiKit.PAPER))
	if residents.is_empty():
		_list.add_child(UiKit.wrapped(Language.t("Noch niemand. Frag die, denen du geholfen hast und die nicht wissen, wohin."), 20, UiKit.GREEN_DIM))
	for id: String in residents:
		_add_line(id, str(Content.unit(id)["name"]), UiKit.GREEN)
	if Home.data()["rooms"].has(_selected["home"]):
		_show_room(_selected["home"])
	else:
		_show_resident(_selected["home"])


func _show_larder() -> void:
	var pots: int = Home.food(_state)
	var change: int = Home.per_day(_state)
	var color: Color = UiKit.RED if pots + change * 3 < 0 else UiKit.AMBER if change < 0 else UiKit.GREEN
	_list.add_child(UiKit.label(Language.t("Vorrat: %d Töpfe") % pots, 26, color))
	_list.add_child(Meter.create(Vector2(0, 14), pots, Home.LARDER, color))
	_list.add_child(UiKit.label(Language.t("Pro Tag: %s") % ("%+d" % change), 21, color))
	_list.add_child(UiKit.label(Language.t("Lebende: %d") % _state.residents, 21))
	_list.add_child(UiKit.label(Language.t("Betten: %d von %d belegt") % [Home.people(_state).size(), Home.beds(_state)], 21))
	var words: String = Language.t("Es wird nicht weniger. Das hat es hier noch nie gegeben.")
	if change < 0:
		words = Language.t("Leer. Ab jetzt stirbt jeden Tag jemand.") if pots == 0 else Language.t("So reicht es noch %d Tage.") % floori(pots / float(-change))
	_detail.add_child(UiKit.wrapped(words, 21, color))
	if Home.pending(_state):
		_detail.add_child(UiKit.wrapped(Language.t("Die Ratsglocke läutet. Jemand muss etwas entscheiden."), 21, UiKit.AMBER))
	if Home.free_beds(_state) <= 0:
		_detail.add_child(UiKit.wrapped(Language.t("Es fehlen Betten. Die Kammern sind im Gang vor dem Lager."), 21, UiKit.PAPER))


## The picture shows the building site until something has been done about it.
func _show_room(id: String) -> void:
	var room: Dictionary = Home.data()["rooms"][id]
	var stage: int = Home.stage(_state, id)
	var picture: Portrait = Portrait.new()
	picture.custom_minimum_size = Vector2(250, 300)
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	picture.show_look({"scene": room["scene"] if stage > 0 else "bau_" + id})
	_detail.add_child(_headline(str(room["name"])))
	_detail.add_child(UiKit.label(Language.t("Stufe %d von 2") % stage, 20, UiKit.PAPER))
	_detail.add_child(picture)
	_detail.add_child(UiKit.wrapped(str(room["text"][stage]), 23))


func _show_resident(id: String) -> void:
	var portrait: Portrait = Portrait.new()
	portrait.custom_minimum_size = Vector2(230, 270)
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait.show_look(Content.unit(id).get("look", {}))
	_detail.add_child(_headline(str(Content.unit(id)["name"])))
	_detail.add_child(portrait)
	_detail.add_child(UiKit.wrapped(str(Home.data()["people"][id]["work"]), 23))


# --- People and chronicle -----------------------------------------------------

func _list_people() -> void:
	var known: Array = _known(true)
	if known.is_empty():
		_detail.add_child(UiKit.wrapped(Language.t("Noch niemand. Red mit den Leuten, solange sie antworten."), 23))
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
		words.add_child(UiKit.label(Language.t("Verstorben."), 22, UiKit.RED))
	top.add_child(words)
	_detail.add_child(top)


func _list_company() -> void:
	var present: Array = _state.companions.keys()
	if present.is_empty():
		_detail.add_child(_headline(Language.t("Du gehst allein")))
		_detail.add_child(UiKit.wrapped(Language.t("Niemand hält dir den Rücken frei, und niemand sagt dir, was du falsch machst. In Ulm und um Ulm herum gibt es ein paar, die mitkämen. Manche nur, wenn man fragt."), 23))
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
	facts.add_child(UiKit.wrapped(Language.t("Leben %d von %d · Treffsicherheit %d · AP %d") % [mini(int(_state.companions[id]), unit.max_hp), unit.max_hp, unit.skill(), unit.max_ap], 21, UiKit.PAPER))
	facts.add_child(UiKit.wrapped(Language.t("Vertrauen %d: %s") % [Company.trust(_state, id), Company.trust_title(_state, id)], 21, _trust_color(id)))
	top.add_child(facts)
	_detail.add_child(top)
	_detail.add_child(UiKit.wrapped(Language.t("Mag: %s") % words["likes"], 21))
	_detail.add_child(UiKit.wrapped(Language.t("Hasst: %s") % words["hates"], 21))
	_detail.add_child(UiKit.wrapped(Language.t("Ab %d Vertrauen: +%d Treffsicherheit und +%d AP. Bei 0 ist Schluss.") % [Company.CLOSE, Company.CLOSE_SKILL, Company.CLOSE_AP], 20, UiKit.PAPER))
	var gifts: Dictionary = words.get("gift", {})
	for skill: String in gifts:
		_detail.add_child(UiKit.wrapped(Language.t("Hilft dir: %s +%d") % [Language.t(Rules.SKILLS[skill]["name"]), int(gifts[skill])], 21, UiKit.AMBER))
	var order: Button = UiKit.button(Language.t("Befehl: %s") % (Language.t("Halt dich zurück") if Company.careful(_state, id) else Language.t("Greif an")), func() -> void:
		Company.toggle_order(_state, id)
		_refresh())
	order.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_detail.add_child(order)
	_detail.add_child(UiKit.wrapped(Language.t("Wer sich zurückhalten soll, flieht bei weniger als %d %% Leben.") % roundi(Company.WOUNDED_SHARE * 100), 20, UiKit.GREEN_DIM))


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
	_detail.add_child(UiKit.label(Language.t("Sitz: %s") % shown["place"], 21, UiKit.PAPER))
	_detail.add_child(UiKit.wrapped(str(shown["text"]), 23))
	_detail.add_child(UiKit.label("", 6))
	_detail.add_child(UiKit.wrapped(Language.t("Ansehen: %d. %s") % [_state.standing(_selected["groups"]), _standing_meaning(_selected["groups"])], 22, UiKit.PAPER))
	_detail.add_child(UiKit.wrapped(Language.t("Verfeindet mit: %s. Wer dem einen hilft, verärgert den anderen.") % groups[shown["rival"]]["name"], 21, UiKit.RED))


func _standing_color(id: String) -> Color:
	var points: int = _state.standing(id)
	return UiKit.RED if points <= GameState.DISLIKED else UiKit.GREEN if points >= GameState.LIKED else UiKit.PAPER


func _standing_meaning(id: String) -> String:
	var points: int = _state.standing(id)
	if points <= GameState.HATED:
		return Language.t("Ihre Leute schießen auf dich, sobald sie dich sehen.")
	if points <= GameState.DISLIKED:
		return Language.t("Sie verlangen höhere Preise und reden schlecht über dich.")
	if points >= GameState.FRIEND:
		return Language.t("Große Rabatte, Hilfe unterwegs und Dinge, die sonst niemand bekommt.")
	if points >= GameState.LIKED:
		return Language.t("Sie geben Rabatt und helfen dir manchmal unterwegs.")
	return Language.t("Sie haben noch keine Meinung. Das ändert sich meistens schnell.")


func _list_chronicle() -> void:
	var known: Array = _known(false)
	if not _selected.get("chronicle", "") in known:
		_selected["chronicle"] = known.back() if not known.is_empty() else ""
	for group: String in GROUPS:
		var members: Array = _all(false).filter(func(id: String) -> bool: return Content.lore(id)["group"] == group)
		_list.add_child(UiKit.label(Language.t(GROUPS[group]), 20, UiKit.PAPER))
		var hidden: int = 0
		for id: String in members:
			if id in known:
				_add_line(id, str(Content.lore(id)["title"]), UiKit.GREEN)
			else:
				hidden += 1
		if hidden > 0:
			_list.add_child(UiKit.label(Language.t("  %d noch nicht gefunden") % hidden, 19, UiKit.GREEN_DIM))
	if known.is_empty():
		_detail.add_child(UiKit.wrapped(Language.t("Noch leer. Lies, was an den Wänden steht, und frag die Leute, wie es angefangen hat."), 23))
		return
	var page: Dictionary = Content.lore(_selected["chronicle"])
	_detail.add_child(_headline(str(page["title"])))
	_detail.add_child(UiKit.wrapped(str(page["text"]), 24))


func _headline(text: String) -> Label:
	var out: Label = UiKit.wrapped(text, 28, UiKit.AMBER)
	out.add_theme_font_override("font", UiKit.head_font())
	return out


# --- Time and rest ------------------------------------------------------------

func _show_situation() -> void:
	_list.add_child(UiKit.label(_state.clock_text(), 28, UiKit.AMBER))
	var flowing: bool = _state.flags.has("wasser_fliesst")
	_list.add_child(UiKit.label(Language.t("Wasser: fließt") if flowing else Language.t("Wasser: %d Tage") % _state.water_days_left(), 24))
	_list.add_child(Meter.create(Vector2(0, 14), 1.0 if flowing else float(_state.water_days_left()), 1.0 if flowing else 20.0, UiKit.WATER))
	_list.add_child(UiKit.wrapped(Language.t("Lebende auf der Burg: %d") % _state.residents, 21, UiKit.GREEN if _state.residents == GameState.RESIDENTS else UiKit.RED))
	_list.add_child(UiKit.wrapped(Language.t("Leumund: %s") % _state.karma_title(), 21))
	var total: int = 0
	for type: String in _state.kills:
		total += int(_state.kills[type])
	_list.add_child(UiKit.label(Language.t("Auf dem Gewissen: %d") % total, 21))


func _show_beds() -> void:
	_detail.add_child(_headline(Language.t("Warten und rasten")))
	if not _may_rest:
		_detail.add_child(UiKit.wrapped(Language.t("Hier rastet man nur einmal."), 20, UiKit.GREEN_DIM))
		return
	for entry: Array in [[Language.t("Eine Stunde warten"), 1], [Language.t("Vier Stunden rasten"), 4], [Language.t("Bis zum nächsten Morgen"), 0]]:
		var hours: int = entry[1]
		if hours == 0:
			hours = posmod(8 - _state.hour(), 24)
			hours = 24 if hours == 0 else hours
		_detail.add_child(UiKit.screen_button("> " + str(entry[0]), func() -> void:
			close()
			rest.emit(hours)))
	_detail.add_child(UiKit.wrapped(Language.t("Rasten heilt. Auf der Burg trinken sie solange weiter."), 19, UiKit.GREEN_DIM))
