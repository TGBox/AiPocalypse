class_name Voice
extends RefCounted

## Everybody mumbles in a voice of their own. No words, only syllables with the melody of the sentence,
## put together from the vowels of the text. The recipes are in data/voices.json.

const RATE: int = 16000
const VOWELS: String = "aeiou"
## The two resonances of the mouth for every vowel, in Hertz for a grown-up.
const FORMANTS: Dictionary = {"a": [760.0, 1250.0], "e": [430.0, 1850.0], "i": [300.0, 2100.0], "o": [450.0, 830.0], "u": [330.0, 690.0]}
const SPELLING: Dictionary = {"ä": "e", "ö": "o", "ü": "u", "y": "i", "á": "a", "é": "e", "ı": "i"}
const TABLE: int = 512
const LENGTH: float = 0.13
const MOST_SYLLABLES: int = 15
const PAUSES: Dictionary = {",": 0.10, ";": 0.12, ":": 0.12, ".": 0.20, "!": 0.20, "?": 0.20, "…": 0.24, "–": 0.12}
const DEFAULT: Dictionary = {"pitch": 150.0, "size": 1.0, "pace": 6.5, "lilt": 2.0, "tilt": 1.15, "breath": 0.10, "chord": [1.0], "ring": 0.0, "vibrato": 0.004, "echo": 0.0, "loud": 0.0}


## Name of the recipe for whoever talks in this conversation, or an empty text for things that keep silent.
static func name_for(id: String, look: Dictionary) -> String:
	var book: Dictionary = Content.load_file("voices")
	if (book["people"] as Dictionary).has(id):
		return id
	var kind: String = str(look.get("kind", ""))
	if (book["kinds"] as Dictionary).has(kind):
		return "kind:" + kind
	return "somebody:%d" % (absi(look.hash()) % int(book["somebody"])) if kind == "person" or look.has("coat") else ""


static func recipe(name: String) -> Dictionary:
	var book: Dictionary = Content.load_file("voices")
	var own: Dictionary = {}
	if name.begins_with("kind:"):
		own = book["kinds"][name.trim_prefix("kind:")]
	elif name.begins_with("somebody:"): # Strangers differ a little from each other.
		own = {"pitch": 112.0 + 13.0 * int(name.get_slice(":", 1)), "size": 0.94 + 0.02 * int(name.get_slice(":", 1))}
	else:
		own = book["people"].get(name, {})
	return DEFAULT.merged(own, true)


## Only what stands in quotation marks is said aloud.
static func spoken(text: String) -> String:
	var quotes: RegEx = RegEx.create_from_string("„([^“”]*)[“”]|“([^”]*)”")
	var out: PackedStringArray = []
	for found: RegExMatch in quotes.search_all(text):
		out.append(found.get_string(1) + found.get_string(2))
	return " ".join(out)


## The melody: one entry per syllable as {"at", "vowel", "tune" in semitones, "loud" in decibels}.
static func melody(words: String, how: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var time: float = 0.0
	var beat: float = 1.0 / float(how["pace"])
	var lilt: float = float(how["lilt"])
	var in_vowel: bool = false
	var since_stop: int = 0
	for letter: String in words:
		var low: String = letter.to_lower()
		var vowel: String = str(SPELLING.get(low, low))
		if vowel in VOWELS and vowel != "":
			if not in_vowel:
				if out.size() >= MOST_SYLLABLES:
					break
				# Sentences start high and sink, with a small hop on every other syllable.
				var tune: float = lilt * (0.9 - 0.16 * mini(since_stop, 9) + (0.45 if since_stop % 2 == 0 else -0.25))
				out.append({"at": time, "vowel": vowel, "tune": tune, "loud": 2.0 if letter != low else 0.0})
				time += beat * (1.0 + 0.18 * float((since_stop * 7 + words.length()) % 3 - 1))
				since_stop += 1
			in_vowel = true
			continue
		in_vowel = false
		if PAUSES.has(letter):
			time += float(PAUSES[letter])
			if not out.is_empty() and since_stop > 0:
				_end_sentence(out[-1], letter, lilt)
			if letter in ".!?…":
				since_stop = 0
	if not out.is_empty() and since_stop > 0:
		_end_sentence(out[-1], ".", lilt)
	return out


static func _end_sentence(syllable: Dictionary, mark: String, lilt: float) -> void:
	if mark == "?":
		syllable["tune"] = float(syllable["tune"]) + lilt * 1.9
	elif mark in ".…":
		syllable["tune"] = float(syllable["tune"]) - lilt * 0.8


## One syllable of a voice.
static func syllable(how: Dictionary, vowel: String, rng: RandomNumberGenerator) -> SoundClip:
	var echo: float = float(how["echo"])
	var out: SoundClip = SoundClip.new(LENGTH + 0.07 + (0.34 if echo > 0.0 else 0.0), rng, false, RATE)
	var size: float = float(how["size"])
	var chord: Array = how["chord"]
	for step: Variant in chord:
		var pitch: float = float(how["pitch"]) * float(step)
		out.hold(0.0, LENGTH, pitch, _wave(pitch, vowel, size, float(how["tilt"])), 0.5 / chord.size(), 0.022, 0.055, float(how["vibrato"]))
	var breath: float = float(how["breath"])
	if breath > 0.0:
		var mouth: Array = FORMANTS[vowel]
		out.noise(0.0, LENGTH, float(mouth[1]) * size, float(mouth[0]) * size * 1.6, breath, 0.012, 0.05, SoundClip.Pass.BAND, 1.2)
	if float(how["ring"]) > 0.0:
		for i: int in out.samples.size():
			out.samples[i] *= 0.62 + 0.38 * sin(TAU * float(how["ring"]) * i / RATE)
	if echo > 0.0:
		for i: int in range(out.samples.size() - 1, -1, -1):
			for turn: int in [1, 2, 3]:
				var from: int = i - int(turn * 0.085 * RATE)
				if from >= 0:
					out.samples[i] += out.samples[from] * pow(echo, turn)
	return out.finish(0.42)


## What some of them do before they speak: SPATZ chirps, Webbi says hello, FRIEDA taps her scales.
static func opening(kind: String, rng: RandomNumberGenerator) -> SoundClip:
	var clip: SoundClip = SoundClip.new(0.42, rng, false, RATE)
	match kind:
		"chirp":
			clip.tone(0.0, 0.07, 1500.0, 2300.0, 0.4, 0.014, 0.030).tone(0.09, 0.12, 2500.0, 1500.0, 0.4, 0.014, 0.045).tone(0.09, 0.12, 1250.0, 750.0, 0.2, 0.014, 0.045)
		"hello":
			clip.tone(0.0, 0.12, 659.3, 659.3, 0.4, 0.012, 0.040).tone(0.10, 0.18, 880.0, 880.0, 0.4, 0.012, 0.060)
		"scales":
			clip.ring(0.0, [[523.3, 0.5, 0.075], [1046.5, 0.08, 0.04]], 0.7, 0.006).ring(0.12, [[392.0, 0.5, 0.060]], 0.7, 0.006)
		"power":
			clip.tone(0.0, 0.16, 180.0, 330.0, 0.4, 0.02, 0.06)
	return clip.finish(0.24)


## One full swing of the vocal cords, shaped by the mouth.
static func _wave(pitch: float, vowel: String, size: float, tilt: float) -> PackedFloat32Array:
	var table: PackedFloat32Array = PackedFloat32Array()
	table.resize(TABLE)
	var mouth: Array = FORMANTS[vowel]
	var highest: float = 0.001
	for harmonic: int in range(1, clampi(int(3400.0 / pitch), 2, 28) + 1):
		var at: float = harmonic * pitch
		var gain: float = 0.10
		for peak: int in 2:
			var away: float = (at - float(mouth[peak]) * size) / (130.0 + 90.0 * peak)
			gain += (1.0 if peak == 0 else 0.55) * exp(-0.5 * away * away)
		gain *= pow(harmonic, -tilt)
		for i: int in TABLE:
			table[i] += gain * sin(TAU * harmonic * i / TABLE)
	for value: float in table:
		highest = maxf(highest, absf(value))
	for i: int in TABLE:
		table[i] /= highest
	return table
