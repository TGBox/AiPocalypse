extends RefCounted

## The first half hour: advice at the right moment and a yard to practise in.


func _hero() -> GameState:
	return GameState.create({"name": "Test", "attributes": {"strength": 5, "agility": 5, "perception": 5, "intellect": 5, "presence": 5, "luck": 5}, "tags": ["guns"]})


func test_every_lesson_comes_up_once() -> bool:
	var state: GameState = _hero()
	Lessons.on = true
	for id: String in Lessons.all():
		if not Lessons.is_due(state, id):
			return false
		Lessons.remember(state, id)
		if Lessons.is_due(state, id):
			return false
	return not Lessons.is_due(state, "gibt es nicht")


## The shoe says who it is before it says anything else, in the story and in the game.
func test_the_shoe_introduces_itself() -> bool:
	if str(Lessons.all().keys()[0]) != "vorstellung" or not str(Lessons.all()["vorstellung"]["title"]).contains("Nummer drei"):
		return false
	for slides: Array in [Content.texts()["intro"], Ancestry.words()["intro"]]:
		if not slides.any(func(slide: Dictionary) -> bool: return slide["art"] == "shoe" and str(slide["text"]).contains("Nummer drei")):
			return false
	return true


func test_lessons_wait_for_their_moment() -> bool:
	var state: GameState = _hero()
	Lessons.on = true
	var before: Array[String] = Lessons.waiting(state)
	state.flags["auftrag"] = true
	return not "missionen" in before and "missionen" in Lessons.waiting(state) and not "stufe" in Lessons.waiting(state)


func test_a_silent_shoe_gives_no_advice() -> bool:
	Lessons.on = false
	var silent: bool = not Lessons.is_due(_hero(), "kampf")
	Lessons.on = true
	return silent


## Nobody gets into the tunnel before they have practised, declined or done all of it in an older game.
func test_the_way_out_is_barred_at_first() -> bool:
	var ways: Array = (Content.map("burg")["objects"] as Array).filter(func(object: Dictionary) -> bool: return object["id"] == "stollentuer")
	var needed: Array = ways[0]["exit"]["if"]
	var closed: GameState = _hero()
	closed.flags["auftrag"] = true
	var out: Array[GameState] = [_hero(), _hero(), _hero()]
	out[0].flags["probe_nein"] = true
	out[1].flags["stollen_frei"] = true
	out[2].set_quest("probe", "active")
	var practising: bool = out[2].check_all(needed)
	out[2].set_quest("probe", "done")
	return not closed.check_all(needed) and not practising and out.all(func(state: GameState) -> bool: return state.check_all(needed))


func test_the_tracker_leads_through_the_practice() -> bool:
	var state: GameState = _hero()
	state.flags["auftrag"] = true
	if QuestGuide.next_step(state, "wasser")["at"]["unit"] != "kerstin":
		return false
	state.set_quest("probe", "active")
	state.apply("track:probe")
	if state.tracked != "probe" or QuestGuide.next_step(state, "wasser")["at"]["unit"] != "puppe_eins":
		return false
	state.map_state("burg")["dead"]["puppe1"] = [7, 10]
	return QuestGuide.next_step(state, "probe")["at"]["unit"] == "puppe_zwei"


## An oven door in front of the belly means that only the turnip is worth a shot.
func test_number_two_only_minds_the_head() -> bool:
	var dummy: Unit = Unit.from_type("puppe_zwei")
	return Monster.softness(dummy, "") == 0.0 and Monster.softness(dummy, "legs") == 0.0 and Monster.softness(dummy, "head") > 1.0 and dummy.max_ap == 0
