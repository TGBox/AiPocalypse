extends RefCounted

## Choices for the own hero, and the readable list of what a quirk does.


func test_every_row_starts_on_one_of_its_choices() -> bool:
	var look: Dictionary = Appearance.default_look()
	for row: Dictionary in Appearance.rows():
		if not Appearance.values(row).any(func(value: Variant) -> bool: return Appearance.same(value, look[row["key"]])):
			return false
	return true


func test_no_choice_is_offered_twice() -> bool:
	for row: Dictionary in Appearance.rows():
		var seen: Array[String] = []
		for value: Variant in Appearance.values(row):
			var mark: String = var_to_str(value)
			if mark in seen:
				return false
			seen.append(mark)
	return true


func test_random_look_only_uses_offered_values() -> bool:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 40:
		var look: Dictionary = Appearance.random_look(rng)
		for row: Dictionary in Appearance.rows():
			if not Appearance.values(row).any(func(value: Variant) -> bool: return Appearance.same(value, look[row["key"]])):
				return false
	return true


func test_old_yes_or_no_values_still_mean_a_style() -> bool:
	return Appearance.style({"beard": true}, "beard", "full") == "full" and Appearance.style({"beard": false}, "beard", "full") == "" and Appearance.style({"beard": "goatee"}, "beard", "full") == "goatee"


func test_only_real_hats_cover_the_hair() -> bool:
	var bare: bool = Appearance.covers_hair(Appearance.default_look())
	var hat: bool = Appearance.covers_hair({"hat": "#2a323d", "hatkind": "brim"})
	var ribbon: bool = Appearance.covers_hair({"hat": "#2a323d", "hatkind": "band"})
	return hat and not bare and not ribbon


func test_every_quirk_says_what_it_does() -> bool:
	var traits: Dictionary = Content.load_file("perks")["traits"]
	for id: String in traits:
		for line: Dictionary in Rules.effect_lines(traits[id]["effects"]):
			if str(line["text"]).strip_edges().length() < 5 or str(line["text"]).ends_with(" "):
				return false
	return Rules.effect_text({"skill:melee": 15, "crit": 8, "hp": -8}) == "+15 Nahkampf, +8 % kritische Treffer, −8 Trefferpunkte"
