extends RefCounted

## Everybody who talks has a voice, and nobody hurts the ears.


func test_only_quoted_words_are_spoken() -> bool:
	return Voice.spoken("Er nickt. „Ja.“ Er geht. „Nein!“") == "Ja. Nein!" and Voice.spoken("She nods. “Yes.” She goes.") == "Yes." and Voice.spoken("Eine Tür.") == ""


func test_the_melody_follows_the_sentence() -> bool:
	var how: Dictionary = Voice.recipe("webbi")
	var question: Array[Dictionary] = Voice.melody("Hast du Zeit?", how)
	var answer: Array[Dictionary] = Voice.melody("Hast du Zeit.", how)
	if question.size() != 3 or question[0]["vowel"] != "a" or question[1]["vowel"] != "u":
		return false
	for index: int in range(1, question.size()):
		if question[index]["at"] <= question[index - 1]["at"]:
			return false
	return question[-1]["tune"] > answer[-1]["tune"] and Voice.melody("A".repeat(3) + " o u".repeat(60), how).size() == Voice.MOST_SYLLABLES


func test_every_speaker_has_a_voice() -> bool:
	var units: Dictionary = Content.load_file("units")
	for id: String in units:
		var dialog: String = str(units[id].get("dialog", ""))
		if dialog != "" and Voice.name_for(dialog, units[id]["look"].merged({"kind": "person"})) == "":
			push_error("%s has no voice" % id)
			return false
	return true


func test_important_people_sound_different() -> bool:
	var spatz: Dictionary = Voice.recipe(Voice.name_for("spatz", {"kind": "sparrow"}))
	var webbi: Dictionary = Voice.recipe(Voice.name_for("webbi", {"kind": "webbi"}))
	var frieda: Dictionary = Voice.recipe(Voice.name_for("frieda", {"kind": "scales"}))
	return spatz["pitch"] * 2.0 < webbi["pitch"] and spatz["opening"] == "chirp" and webbi["opening"] == "hello" and (frieda["chord"] as Array).size() == 2


func test_recipes_name_real_people_and_never_clip() -> bool:
	var book: Dictionary = Content.load_file("voices")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for id: String in book["people"]:
		if not Content.exists("dialogs/" + id):
			push_error("No conversation with %s" % id)
			return false
	for kind: String in book["kinds"]:
		var how: Dictionary = Voice.recipe("kind:" + kind)
		for key: String in how:
			if key != "opening" and not Voice.DEFAULT.has(key):
				push_error("%s: %s means nothing" % [kind, key])
				return false
		var clip: SoundClip = Voice.syllable(how, "a", rng)
		var highest: float = 0.0
		for value: float in clip.samples:
			highest = maxf(highest, absf(value))
		if highest < 0.2 or highest > 0.6 or absf(clip.samples[0]) > 0.02 or absf(clip.samples[-1]) > 0.02:
			push_error("%s: peak %.2f" % [kind, highest])
			return false
	return true
