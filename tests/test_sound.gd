extends RefCounted

## Every sound has to exist, start and end softly and must never clip.

func test_every_weapon_has_its_sound() -> bool:
	var items: Dictionary = Content.load_file("items")
	for id: String in items:
		if items[id]["type"] == "weapon" and not SoundBook.VARIANTS.has(str(items[id].get("sound", "punch"))):
			push_error("Unknown sound of %s" % id)
			return false
	return true


func test_sounds_are_soft_at_both_ends_and_never_clip() -> bool:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var book: SoundBook = SoundBook.new(rng)
	for id: String in SoundBook.VARIANTS:
		var clip: SoundClip = book.sound(id)
		var highest: float = 0.0
		for value: float in clip.samples:
			highest = maxf(highest, absf(value))
		if highest < 0.05 or highest > 0.95 or absf(clip.samples[0]) > 0.02 or absf(clip.samples[clip.samples.size() - 1]) > 0.02:
			push_error("%s: peak %.2f" % [id, highest])
			return false
	return true
