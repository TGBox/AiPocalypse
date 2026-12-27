class_name Composer
extends RefCounted

## Plays the scores of data/music.json on invented instruments and mixes them into one endless loop.

## Mellow instruments need no high notes, and the lower rate halves the work.
const RATE: int = 16000
const TABLE: int = 1024
const STEPS: Dictionary = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
## Plucked and struck instruments: [multiple of the pitch, loudness, seconds until quiet].
const STRUCK: Dictionary = {
	"zither": [[1.0, 0.9, 0.55], [2.0, 0.42, 0.34], [3.0, 0.22, 0.20], [4.02, 0.10, 0.12]],
	"box": [[1.0, 0.8, 0.50], [2.76, 0.28, 0.20], [5.40, 0.09, 0.08]],
	"bass": [[1.0, 1.0, 0.42], [2.0, 0.30, 0.20], [3.0, 0.10, 0.10]],
}
## Blown and bowed instruments: loudness of the overtones, seconds to rise and fall, vibrato.
const BLOWN: Dictionary = {
	"akkordeon": {"tones": [1.0, 0.55, 0.42, 0.22, 0.16, 0.10], "rise": 0.05, "fall": 0.10, "vibrato": 0.004},
	"orgel": {"tones": [1.0, 0.6, 0.18, 0.32, 0.0, 0.08, 0.0, 0.12], "rise": 0.05, "fall": 0.18, "vibrato": 0.0},
	"tuba": {"tones": [1.0, 0.62, 0.36, 0.16, 0.07], "rise": 0.04, "fall": 0.07, "vibrato": 0.003},
	"floete": {"tones": [1.0, 0.16, 0.05], "rise": 0.09, "fall": 0.14, "vibrato": 0.006},
	"geige": {"tones": [1.0, 0.50, 0.33, 0.25, 0.20, 0.16, 0.12], "rise": 0.03, "fall": 0.05, "vibrato": 0.004},
	"pad": {"tones": [1.0, 0.12, 0.05], "rise": 0.7, "fall": 0.9, "vibrato": 0.002},
}

var _rng: RandomNumberGenerator = null
var _tables: Dictionary = {}


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


static func score(track: String) -> Dictionary:
	return Content.load_file("music").get(track, {})


static func seconds(track: String) -> float:
	var sheet: Dictionary = score(track)
	return (sheet["chords"] as Array).size() * float(sheet["beats"]) * 60.0 / float(sheet["bpm"])


## "A4" is 440 Hz. Sharps and flats follow the letter: "G#3", "Bb4".
static func pitch(note: String) -> float:
	var step: int = STEPS[note[0]]
	step += 1 if "#" in note else -1 if note.substr(1).begins_with("b") else 0
	return 440.0 * pow(2.0, (step - 9 + (int(note.right(1)) - 4) * 12) / 12.0)


## Three notes of a chord such as "Dm" or "Bb", starting in the given octave.
static func chord(name: String, octave: int) -> Array[float]:
	var minor: bool = name.ends_with("m")
	var root: float = pitch(name.trim_suffix("m") + str(octave))
	return [root, root * pow(2.0, (3.0 if minor else 4.0) / 12.0), root * pow(2.0, 7.0 / 12.0)]


func play(track: String) -> SoundClip:
	var sheet: Dictionary = score(track)
	var clip: SoundClip = SoundClip.new(seconds(track), _rng, true, RATE)
	var beat: float = 60.0 / float(sheet["bpm"])
	var bar: float = beat * float(sheet["beats"])
	for part: Dictionary in sheet["parts"]:
		_melody(clip, part, beat, float(sheet.get("wobble", 0.0)))
	for index: int in (sheet["chords"] as Array).size():
		_accompany(clip, sheet, str(sheet["chords"][index]), index * bar, beat, bar)
	if float(sheet.get("wind", 0.0)) > 0.0:
		for i: int in ceili(clip.seconds() / 5.0):
			clip.noise(i * 5.0 + _rng.randf(), 7.0, _rng.randf_range(240.0, 380.0), _rng.randf_range(300.0, 520.0), sheet["wind"], 2.6, 1.8, SoundClip.Pass.BAND, 1.1)
	for entry: Array in sheet.get("extra", []):
		_extra(clip, entry[0], entry[1], beat)
	return clip.finish(0.55)


func _melody(clip: SoundClip, part: Dictionary, beat: float, wobble: float) -> void:
	var words: PackedStringArray = str(part["notes"]).split(" ", false)
	var at: float = 0.0
	for i: int in range(0, words.size(), 2):
		var length: float = float(words[i + 1]) * beat
		if words[i] != "-":
			var human: float = _rng.randf_range(0.0, 0.018)
			_sound(clip, part["voice"], at + human, length, pitch(words[i]) * (1.0 + _rng.randf_range(-wobble, wobble)), float(part["gain"]) * _rng.randf_range(0.85, 1.1))
		at += length


func _accompany(clip: SoundClip, sheet: Dictionary, name: String, at: float, beat: float, bar: float) -> void:
	var low: Array[float] = chord(name, 2)
	var pattern: PackedStringArray = str(sheet.get("bass", "")).split(" ", false)
	for i: int in pattern.size():
		if pattern[i] != "-":
			_sound(clip, sheet.get("bassvoice", "bass"), at + i * beat, beat * 0.95, low[0] if pattern[i] == "1" else low[2], 0.16)
	if float(sheet.get("pad", 0.0)) > 0.0:
		for tone: float in chord(name, 3):
			_sound(clip, "pad", at, bar + 0.6, tone, sheet["pad"])
	for drum: String in ["pauke", "trommel"]:
		var hits: PackedStringArray = str(sheet.get(drum, "")).split(" ", false)
		for i: int in hits.size():
			if hits[i] == "1" and drum == "pauke":
				clip.tone(at + i * beat, 0.5, 92.0, 54.0, 0.30, 0.006, 0.14)
			elif hits[i] == "1":
				clip.noise(at + i * beat, 0.16, 1500.0, 900.0, 0.16, 0.002, 0.04, SoundClip.Pass.BAND, 0.8)


func _sound(clip: SoundClip, voice: String, at: float, length: float, tone: float, gain: float) -> void:
	if STRUCK.has(voice):
		var modes: Array = (STRUCK[voice] as Array).filter(func(mode: Array) -> bool: return tone * float(mode[0]) < RATE * 0.4)
		clip.ring(at, modes.map(func(mode: Array) -> Array: return [tone * float(mode[0]), mode[1], mode[2]]), gain, 0.004)
		return
	var data: Dictionary = BLOWN[voice]
	clip.hold(at, length, tone, _table(voice), gain, data["rise"], data["fall"], data["vibrato"])


## One wave of an instrument with all its overtones.
func _table(voice: String) -> PackedFloat32Array:
	if _tables.has(voice):
		return _tables[voice]
	var wave: PackedFloat32Array = PackedFloat32Array()
	wave.resize(TABLE)
	var tones: Array = BLOWN[voice]["tones"]
	for i: int in TABLE:
		for overtone: int in tones.size():
			wave[i] += sin(TAU * i * (overtone + 1) / TABLE) * float(tones[overtone])
	_tables[voice] = wave
	return wave


func _extra(clip: SoundClip, kind: String, at: float, beat: float) -> void:
	match kind:
		"crow":
			for i: int in 3:
				clip.noise(at + i * 0.34, 0.26, _rng.randf_range(900.0, 1050.0), 760.0, 0.055, 0.04, 0.07, SoundClip.Pass.BAND, 5.0)
		"owl":
			for i: int in [0, 2, 3]:
				clip.tone(at + i * 0.36, 0.5, 372.0, 345.0, 0.05, 0.07, 0.12)
		"bell":
			clip.ring(at, [[73.4, 0.5, 2.0], [146.8, 0.8, 1.6], [174.6, 0.4, 1.1], [220.0, 0.25, 0.9], [293.7, 0.3, 0.7]], 0.07, 0.01)
		"drip":
			clip.tone(at, 0.35, _rng.randf_range(700.0, 820.0), 1050.0, 0.05, 0.004, 0.05)
		"groan":
			clip.ring(at, [[92.0, 0.8, 0.8], [145.0, 0.5, 0.64], [206.0, 0.3, 0.44]], 0.08, 0.05)
		"tick":
			for i: int in roundi(clip.seconds() / beat):
				clip.ring(i * beat, [[620.0 if i % 2 == 0 else 540.0, 1.0, 0.010]], 0.03, 0.002)
