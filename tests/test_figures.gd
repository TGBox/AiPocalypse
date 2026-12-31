extends RefCounted

## The solid figures: every look and every creature can be built, and nothing is too large for the shader.


func _check(model: FigureModel) -> bool:
	return model.count > 0 and model.count < FigureModel.MAX_SHAPES and model.data.size() == model.count * FigureModel.ROWS


func test_every_look_can_be_built() -> bool:
	for row: Dictionary in Appearance.rows():
		for value: Variant in Appearance.values(row):
			var look: Dictionary = Appearance.default_look()
			look[row["key"]] = value
			if not _check(PersonModel.build(look, "rifle", {}, true)):
				return false
	return true


func test_every_unit_has_a_model_for_every_movement() -> bool:
	var types: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/units.json"))
	for id: String in types:
		var look: Dictionary = types[id]["look"]
		if look["kind"] != "person" and not CreatureModel.KINDS.has(look["kind"]):
			return false
		for what: String in ["idle0", "walk3", "strike1", "strike2", "ready", "wave1", "fall3", "down", "part6"]:
			if not _check(UnitView.build_model(look, "sword", what, false, true)):
				return false
		if not _check(Portrait.build_model(look, "talk2")) or not _check(Portrait.build_model(look, "blink")):
			return false
	return true


func test_every_weapon_can_be_held() -> bool:
	var look: Dictionary = Appearance.default_look()
	var bare: int = PersonModel.build(look, "fist").count
	for icon: String in PersonModel.FIREARMS + PersonModel.POLES + ["cleaver", "press", "book"]:
		if PersonModel.build(look, icon).count <= bare:
			return false
	return true


func test_pieces_come_to_rest_on_the_ground() -> bool:
	var model: FigureModel = UnitView.build_model(Appearance.default_look(), "fist", "part6", false, false)
	for i: int in model.count:
		var kind: int = roundi(model.data[i * FigureModel.ROWS].w)
		if kind == FigureModel.Shape.BALL and model.data[i * FigureModel.ROWS].y > 12.0:
			return false
	return true


func test_figures_turn_with_the_camera() -> bool:
	var unit: Unit = Unit.new()
	unit.look = Appearance.default_look()
	var view: UnitView = UnitView.create(unit)
	var before: float = view.yaw()
	HexGrid.turn = 2
	var after: float = view.yaw()
	HexGrid.turn = 0
	view.free()
	return is_equal_approx(absf(angle_difference(before, after)), PI)


func test_movements_follow_each_other() -> bool:
	var unit: Unit = Unit.new()
	unit.look = Appearance.default_look()
	var view: UnitView = UnitView.create(unit)
	var seen: Array[String] = [view.movement()]
	view.walking = true
	seen.append(view.movement())
	view.strike = 1.0
	seen.append(view.movement())
	view.fallen = 1.0
	seen.append(view.movement())
	view.torn = true
	seen.append(view.movement())
	view.free()
	return seen[0].begins_with("idle") and seen[1].begins_with("walk") and seen.slice(2) == ["strike1", "fall3", "part6"]


func test_nothing_is_photographed_without_a_screen() -> bool:
	return DisplayServer.get_name() != "headless" or FigureStudio.idle() and FigureStudio.picture("x", Callable(), 0.0, 1.0, Vector2i.ONE, Vector2i.ZERO) == null


func test_every_look_of_an_encounter_has_a_portrait() -> bool:
	for encounter: Dictionary in Content.load_file("city")["encounters"]:
		if encounter.has("look") and not (Portrait.FRAMING.has(encounter["look"]["kind"]) and _check(Portrait.build_model(encounter["look"], "talk2"))):
			return false
	return true


## Nobody should talk to an empty screen, unless it really is one.
func test_every_conversation_has_a_picture() -> bool:
	const REAL_SCREENS: Array[String] = ["aktualisierung", "protokoll", "neunter_tag", "webbi"]
	for file: String in ["city", "region"]:
		for encounter: Dictionary in Content.load_file(file)["encounters"]:
			if encounter["kind"] != "talk":
				continue
			var id: String = str(encounter["dialog"])
			if not encounter.has("look") and not Content.unit(id).has("look") and not SceneBook.has(id):
				printerr("Encounter without a picture: " + id)
				return false
	for map: String in DirAccess.get_files_at("res://data/maps"):
		for object: Dictionary in Content.map(map.get_basename()).get("objects", []):
			var id: String = str(object.get("dialog", object.get("lore", "")))
			if id != "" and not object.has("look") and not REAL_SCREENS.has(id) and not SceneBook.has(id):
				printerr("Object without a picture: %s in %s" % [id, map])
				return false
	return true


func test_skeletons_and_things_fit_into_a_model() -> bool:
	for posture: String in BonesModel.POSES:
		if not _check(BonesModel.build({"coat": "#5a4a3a", "trousers": "#33302f", "shoes": "#2a1c12", "hat": "#4a3a28", "hatkind": "brim", "glasses": true}, posture)):
			return false
	for kind: String in ThingModel.KINDS:
		if not _check(ThingModel.build(kind, Color.WHITE)):
			return false
	return _check(BonesModel.build_skull({"hat": "#d8a020", "hatkind": "helmet"}))


## Everything the pictures beside the conversations, the slides and the quirks consist of.
func test_every_picture_fits_into_the_studio() -> bool:
	var painter: ScenePainter = ScenePainter.new()
	painter.rehearsing = true
	painter.canvas = Control.new()
	# Outside of a redraw only the models count. The brushes complain about that.
	Engine.print_error_messages = false
	for moment: float in [0.0, 1.3, 4.1]:
		painter.time = moment
		painter.talking = moment > 1.0
		for id: String in RoadScenes.IDS + ThingScenes.IDS + FindScenes.IDS + PlaceScenes.IDS + MonsterScenes.IDS + StuttgartScenes.IDS + HeirScenes.ids():
			var nodes: Array = ["start"]
			if FileAccess.file_exists("res://data/dialogs/%s.json" % id):
				nodes.append_array(Content.dialog(id).keys())
			for node: String in nodes:
				SceneBook.draw(id, node, painter)
		for find: Dictionary in _surprises():
			SceneBook.draw(SurpriseScenes.ID, str(find["art"]), painter)
		for art: String in ["office", "ledger", "plug", "fort", "river", "glider", "sparrow", "dog", "hero", "grave", "tower", "ruin"]:
			SlideArt.paint(art, painter)
		for quirk: String in Content.load_file("perks")["traits"]:
			TraitPicture.paint(quirk, painter)
		PickleJar.draw_back(painter)
		PickleJar.draw_front(painter)
	Engine.print_error_messages = true
	painter.canvas.free()
	for key: String in painter.rehearsal:
		if int(painter.rehearsal[key]) < 1 or int(painter.rehearsal[key]) >= FigureModel.MAX_SHAPES:
			push_error("%s consists of %d shapes" % [key, painter.rehearsal[key]])
			return false
	return painter.rehearsal.size() > 400


func _surprises() -> Array:
	var out: Array = []
	var open: Array = [Content.load_file("finds")]
	while not open.is_empty():
		var next: Variant = open.pop_back()
		if next is Dictionary and next.has("art"):
			out.append(next)
		if next is Dictionary:
			open.append_array(next.values())
		elif next is Array:
			open.append_array(next)
	return out


func test_every_item_has_a_picture() -> bool:
	var unknown: PackedVector4Array = StageModel.build(ItemIcon.model.bind("no such thing")).data
	for id: String in Content.load_file("items"):
		var model: FigureModel = StageModel.build(ItemIcon.model.bind(ItemIcon.picture_of(id)))
		if not _check(model) or model.data == unknown:
			push_error("%s has no picture" % id)
			return false
	return true


func test_hands_find_what_they_hold() -> bool:
	for yaw: float in [-0.6, 0.0, 0.95]:
		var target: Vector2 = Vector2(-20, -70)
		var hand: Vector3 = ScenePainter.grasp(target, 8.0, 4, -12, 2.5, yaw, 0.1)
		if ScenePainter.spot(hand, 4, -12, 2.5, yaw, 0.1).distance_to(target) > 0.5:
			return false
	var look: Dictionary = {"kind": "person", "wear": "labcoat", "mask": "surgeon", "hat": "#6fa8a2", "hatkind": "surgeon", "gloves": "#b2d6d1"}
	return _check(PersonModel.build(look, "fist", {"reach": [null, Vector3(10, 30, 8)], "finger": true}))


## A mark that lies below the skin is one nobody sees. That has happened to the eye patch.
func test_marks_lie_on_the_skin() -> bool:
	for face: String in ["", "round", "square", "narrow"]:
		var model: FigureModel = PersonModel.build_head({"kind": "person", "face": face, "hairdo": "bald", "mark": "patch"})
		var leather: float = 0.0
		for group: int in range(1, 9):
			leather = maxf(leather, _front_of(model, group))
		if leather < _front_of(model, 0) + 0.3:
			return false
	return true


## How far a group reaches to the front where the right eye is.
func _front_of(model: FigureModel, group: int) -> float:
	model.frame = Transform3D(Basis.IDENTITY, PersonModel.HEAD).scaled_local(Vector3.ONE * PersonModel.HEAD_SIZE)
	return model.surface(group, 1.3, 0.5)


func test_figures_on_the_map_are_simpler() -> bool:
	var look: Dictionary = Appearance.default_look()
	var near: FigureModel = UnitView.build_model(look, "fist", "idle0", true, false)
	var far: FigureModel = UnitView.build_model(look, "fist", "idle0", true, false, true)
	return far.count < near.count * 0.75
