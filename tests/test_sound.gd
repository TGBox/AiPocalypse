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


func test_every_score_fills_its_bars_with_real_notes() -> bool:
	var music: Dictionary = Content.load_file("music")
	for track: String in AudioManager.TRACKS:
		if not music.has(track):
			push_error("No score for %s" % track)
			return false
		var sheet: Dictionary = music[track]
		var beats: float = (sheet["chords"] as Array).size() * float(sheet["beats"])
		for part: Dictionary in sheet["parts"]:
			var words: PackedStringArray = str(part["notes"]).split(" ", false)
			var length: float = 0.0
			for i: int in range(0, words.size(), 2):
				length += float(words[i + 1])
				if words[i] != "-" and (Composer.pitch(words[i]) < 60.0 or Composer.pitch(words[i]) > 1400.0):
					push_error("%s: strange note %s" % [track, words[i]])
					return false
			if length > beats:
				push_error("%s: %s plays longer than the score" % [track, part["voice"]])
				return false
	return is_equal_approx(Composer.pitch("A4"), 440.0) and absf(Composer.pitch("Bb4") - 466.16) < 0.1


func test_music_never_clips_and_loops_without_a_click() -> bool:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var clip: SoundClip = Composer.new(rng).play("amt")
	var highest: float = 0.0
	for value: float in clip.samples:
		highest = maxf(highest, absf(value))
	return highest > 0.1 and highest < 0.95 and absf(clip.samples[0] - clip.samples[clip.samples.size() - 1]) < 0.05


func test_every_map_has_a_tune() -> bool:
	for file: String in DirAccess.get_files_at("res://data/maps"):
		if not str(Content.map(file.get_basename()).get("music", "")) in AudioManager.TRACKS:
			push_error("No music for %s" % file)
			return false
	return true


## The strongest 50 milliseconds in decibels.
static func _loudness(clip: SoundClip) -> float:
	var width: int = int(0.05 * clip.rate)
	var strongest: float = 0.0
	for start: int in range(0, maxi(1, clip.samples.size() - width), width / 2):
		var sum: float = 0.0
		for i: int in mini(width, clip.samples.size() - start):
			sum += clip.samples[start + i] * clip.samples[start + i]
		strongest = maxf(strongest, sum / width)
	return linear_to_db(sqrt(strongest))


func test_a_hit_is_louder_than_the_swing_and_a_step_is_quiet() -> bool:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var book: SoundBook = SoundBook.new(rng)
	var loud: Dictionary = {}
	for id: String in ["swing", "miss", "punch", "slice", "clank", "shot", "level", "step_stone", "step_wood", "step_dirt", "step_metal"]:
		loud[id] = _loudness(book.sound(id))
	for hit: String in ["punch", "slice", "clank"]:
		if loud[hit] < loud["swing"] + 3.0 or loud[hit] > loud["shot"]:
			push_error("%s: %.1f, swing %.1f, shot %.1f" % [hit, loud[hit], loud["swing"], loud["shot"]])
			return false
	for step: String in ["step_stone", "step_wood", "step_dirt", "step_metal"]:
		if loud[step] > loud["punch"] - 3.0:
			push_error("%s: %.1f" % [step, loud[step]])
			return false
	return loud["level"] < loud["shot"] - 3.0
