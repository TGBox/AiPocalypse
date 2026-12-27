extends Node

## Autoload that synthesizes all sounds and the ambient music at start-up.
## No recordings are needed, everything is a few lines of arithmetic.

const RATE: int = 22050
const MUSIC_RATE: int = 11025
const VOICES: int = 8

var muted: bool = false

var _sounds: Dictionary = {}
var _tracks: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer = AudioStreamPlayer.new()
var _current: String = ""
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 2071
	for i: int in VOICES:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.volume_db = -8.0
		add_child(player)
		_players.append(player)
	_music.volume_db = -14.0
	add_child(_music)


func play(sound: String) -> void:
	if muted or DisplayServer.get_name() == "headless":
		return
	if not _sounds.has(sound):
		_sounds[sound] = _wave(_effect(sound), RATE, false)
	for player: AudioStreamPlayer in _players:
		if not player.playing:
			player.stream = _sounds[sound]
			player.pitch_scale = randf_range(0.94, 1.06)
			player.play()
			return


func play_music(track: String) -> void:
	if track == _current or DisplayServer.get_name() == "headless":
		return
	_current = track
	if track == "":
		_music.stop()
		return
	if not _tracks.has(track):
		_tracks[track] = _wave(_ambience(track), MUSIC_RATE, true)
	_music.stream = _tracks[track]
	if not muted:
		_music.play()


func toggle_mute() -> bool:
	muted = not muted
	if muted:
		_music.stop()
	elif _music.stream != null:
		_music.play()
	return muted


func _wave(samples: PackedFloat32Array, rate: int, looped: bool) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = samples.size()
	return stream


## Settings: length, start and end pitch, share of noise, fading speed.
func _effect(sound: String) -> PackedFloat32Array:
	match sound:
		"shot": return _burst(0.28, 420.0, 60.0, 0.85, 14.0)
		"boom": return _burst(0.55, 190.0, 35.0, 0.9, 8.0)
		"nail": return _burst(0.42, 900.0, 200.0, 0.6, 6.0, 5)
		"zap": return _burst(0.30, 1500.0, 160.0, 0.35, 9.0)
		"punch": return _burst(0.16, 160.0, 55.0, 0.5, 22.0)
		"blower": return _burst(0.70, 230.0, 150.0, 0.7, 3.0)
		"paper": return _burst(0.18, 2400.0, 1200.0, 0.95, 18.0)
		"hurt": return _burst(0.22, 240.0, 120.0, 0.3, 12.0)
		"fall": return _burst(0.45, 130.0, 40.0, 0.6, 9.0)
		"open": return _burst(0.30, 330.0, 110.0, 0.35, 9.0)
		"step": return _burst(0.05, 140.0, 90.0, 0.8, 60.0)
		"bell": return _burst(1.40, 523.0, 521.0, 0.0, 3.0)
		"level": return _burst(0.80, 392.0, 784.0, 0.0, 3.0)
		"type": return _burst(0.03, 1200.0, 900.0, 0.4, 90.0)
	return _burst(0.05, 700.0, 420.0, 0.3, 60.0)


func _burst(length: float, from: float, to: float, noise: float, fade: float, repeats: int = 1) -> PackedFloat32Array:
	var out: PackedFloat32Array = PackedFloat32Array()
	var total: int = int(length * RATE)
	out.resize(total)
	var phase: float = 0.0
	var smooth: float = 0.0
	for i: int in total:
		var share: float = float(i) / total
		var local: float = fmod(share * repeats, 1.0) * length / repeats
		phase += TAU * lerpf(from, to, share) / RATE
		smooth = lerpf(smooth, _rng.randf_range(-1.0, 1.0), 0.55)
		out[i] = (sin(phase) * (1.0 - noise) + smooth * noise) * exp(-local * fade) * 0.8
	return out


## Slow drones with wind. Each place gets its own chord and its own small noises.
func _ambience(track: String) -> PackedFloat32Array:
	var chords: Dictionary = {
		"burg": [55.0, 82.5, 110.0], "tief": [41.0, 43.5, 61.5], "stadt": [49.0, 73.5, 98.2],
		"orgel": [65.4, 98.0, 155.6], "amt": [58.0, 87.0, 116.3], "titel": [43.6, 65.4, 87.6],
	}
	var chord: Array = chords.get(track, chords["stadt"])
	var length: int = MUSIC_RATE * 12
	var out: PackedFloat32Array = PackedFloat32Array()
	out.resize(length)
	var wind: float = 0.0
	var slow: float = 0.0
	for i: int in length:
		var time: float = float(i) / MUSIC_RATE
		var turn: float = TAU * time / 12.0
		var value: float = 0.0
		for j: int in chord.size():
			var pitch: float = roundf(float(chord[j]) * 12.0) / 12.0
			value += sin(TAU * pitch * time + sin(turn * (j + 1)) * 1.5) * (0.20 - j * 0.04) * (0.7 + 0.3 * sin(turn * (j + 2)))
		wind = lerpf(wind, _rng.randf_range(-1.0, 1.0), 0.06)
		slow = lerpf(slow, wind, 0.2)
		value += slow * (0.5 + 0.4 * sin(turn * 2.0)) * (0.25 if track == "orgel" else 0.7)
		if track == "amt":
			var tick: float = fmod(time, 1.0)
			value += sin(TAU * 1800.0 * tick) * exp(-tick * 220.0) * 0.18
		elif track == "tief":
			var drop: float = fmod(time, 4.0)
			value += sin(TAU * (900.0 + drop * 300.0) * drop) * exp(-drop * 18.0) * 0.16
		out[i] = value * 0.7
	return out
