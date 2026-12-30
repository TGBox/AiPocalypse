extends Node

## Autoload that plays all sounds, the voices and the music. SoundBook and Composer compute them in the
## background at start-up, no recordings are needed.

signal volume_changed

const VOICES: int = 14
const TRACKS: Array[String] = ["titel", "burg", "stadt", "kampf", "stadt_nacht", "umland", "tief", "amt", "orgel", "freistaat", "umland_nacht", "praxis"]
const SETTINGS_FILE: String = "user://settings.cfg"
const DEFAULT_VOLUMES: Dictionary = {"Effects": 0.8, "Music": 0.6, "Voices": 0.55}
const DRY_SOUNDS: Array[String] = ["click", "type", "bag", "bons", "level", "knell", "alarm"]
## Size and share of the echo for every kind of place.
const ROOMS: Dictionary = {
	"burg": [0.45, 0.14], "stadt": [0.55, 0.12], "tief": [0.72, 0.26], "orgel": [0.92, 0.34], "amt": [0.55, 0.18], "praxis": [0.4, 0.12], "titel": [0.5, 0.1],
	"umland": [0.3, 0.06], "umland_nacht": [0.35, 0.1], "stadt_nacht": [0.65, 0.18], "freistaat": [0.4, 0.1],
}
## How far to the side a sound can come from, one bus for each step.
const SIDES: Dictionary = {-2: "far_left", -1: "left", 1: "right", 2: "far_right"}
const WIDTH: float = 0.5
const MUSIC_FADE: float = 1.6
const WEATHER_FADE: float = 2.5

var speech: Speech = Speech.new()
var volumes: Dictionary = DEFAULT_VOLUMES.duplicate()
var muted: bool = false

var _sounds: Dictionary = {}
var _tracks: Dictionary = {}
var _last: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer = AudioStreamPlayer.new()
var _old_music: AudioStreamPlayer = AudioStreamPlayer.new()
var _current: String = ""
var _outside: AudioStreamPlayer = AudioStreamPlayer.new()
var _loops: Dictionary = {}
var _weather: String = ""
var _weather_fade: Tween = null
var _echo: AudioEffectReverb = AudioEffectReverb.new()
var _lock: Mutex = Mutex.new()
var _tasks: Array[int] = []
var _cancelled: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_buses()
	for i: int in VOICES:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	for player: AudioStreamPlayer in [_music, _old_music]:
		player.bus = "Music"
		add_child(player)
	_outside.bus = "Interface"
	add_child(_outside)
	add_child(speech)
	_load_settings()
	if DisplayServer.get_name() != "headless":
		_tasks.append(WorkerThreadPool.add_task(_prepare_sounds))
		_tasks.append(WorkerThreadPool.add_task(_prepare_tracks))


func _exit_tree() -> void:
	_cancelled = true
	for task: int in _tasks:
		WorkerThreadPool.wait_for_task_completion(task)


## A random variant, never the same one twice in a row. Pitch and loudness wander a little.
## "side" goes from -1 at the left edge of the picture to 1 at the right one.
func play(sound: String, loudness_db: float = 0.0, side: float = 0.0) -> void:
	_lock.lock()
	var variants: Array = (_sounds.get(sound, []) as Array).duplicate()
	_lock.unlock()
	if muted or variants.is_empty():
		return
	var choice: int = randi_range(0, variants.size() - 1)
	if variants.size() > 1 and choice == int(_last.get(sound, -1)):
		choice = (choice + 1) % variants.size()
	_last[sound] = choice
	for player: AudioStreamPlayer in _players:
		if not player.playing:
			player.stream = variants[choice]
			player.bus = "Interface" if sound in DRY_SOUNDS else str(SIDES.get(roundi(clampf(side, -1.0, 1.0) * 2.0), "Effects"))
			player.pitch_scale = randf_range(0.96, 1.05)
			player.volume_db = loudness_db + randf_range(-1.5, 0.5)
			player.play()
			return


func play_music(track: String) -> void:
	if track == _current:
		return
	_current = track
	if ROOMS.has(track):
		_echo.room_size = ROOMS[track][0]
		_echo.wet = ROOMS[track][1]
	_start_track()


## Rain and wind. Indoors they are only heard through the walls.
func play_weather(weather: String, is_outside: bool) -> void:
	var sound: String = weather if weather in SoundBook.LOOPS else ""
	var loudness: float = -10.0 if is_outside else -26.0
	if sound == _weather and is_equal_approx(loudness, _outside.get_meta("loudness", 0.0)):
		return
	_weather = sound
	_outside.set_meta("loudness", loudness)
	_start_weather()


func _start_weather() -> void:
	_lock.lock()
	var stream: AudioStream = _loops.get(_weather)
	_lock.unlock()
	if _weather_fade != null:
		_weather_fade.kill()
	_weather_fade = create_tween()
	if stream == null:
		_weather_fade.tween_property(_outside, "volume_db", -60.0, WEATHER_FADE)
		_weather_fade.tween_callback(_outside.stop)
		return
	if _outside.stream != stream or not _outside.playing:
		_outside.stream = stream
		_outside.volume_db = -50.0
		_outside.play()
	_weather_fade.tween_property(_outside, "volume_db", _outside.get_meta("loudness"), WEATHER_FADE)


## The same place sounds different at night, if somebody wrote a tune for it.
static func at_night(track: String) -> String:
	return track + "_nacht" if track + "_nacht" in TRACKS else track


func set_volume(bus: String, share: float) -> void:
	volumes[bus] = clampf(share, 0.0, 1.0)
	_apply_volumes()


func toggle_mute() -> bool:
	muted = not muted
	_apply_volumes()
	save_settings()
	return muted


## Other settings live in the same file and stay as they are.
func save_settings() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.load(SETTINGS_FILE)
	for bus: String in volumes:
		file.set_value("audio", bus, volumes[bus])
	file.set_value("audio", "muted", muted)
	file.save(SETTINGS_FILE)


func _load_settings() -> void:
	var file: ConfigFile = ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		for bus: String in volumes:
			volumes[bus] = clampf(float(file.get_value("audio", bus, volumes[bus])), 0.0, 1.0)
		muted = bool(file.get_value("audio", "muted", false))
	_apply_volumes()


## Effects run through an echo and a gentle low-pass, interface sounds stay dry.
func _build_buses() -> void:
	for bus: String in ["Effects", "Interface", "Music", "Voices"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	var effects: int = AudioServer.get_bus_index("Effects")
	var soft: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
	soft.cutoff_hz = 7500.0
	soft.resonance = 0.4
	_echo.damping = 0.7
	_echo.predelay_msec = 24.0
	_echo.predelay_feedback = 0.15
	_echo.hipass = 0.1
	_echo.dry = 1.0
	AudioServer.add_bus_effect(effects, soft)
	AudioServer.add_bus_effect(effects, _echo)
	for side: int in SIDES:
		if AudioServer.get_bus_index(SIDES[side]) < 0:
			AudioServer.add_bus()
			var index: int = AudioServer.bus_count - 1
			var panner: AudioEffectPanner = AudioEffectPanner.new()
			panner.pan = side / 2.0 * WIDTH
			AudioServer.set_bus_name(index, SIDES[side])
			AudioServer.set_bus_send(index, "Effects")
			AudioServer.add_bus_effect(index, panner)
	var gentle: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
	gentle.cutoff_hz = 4200.0
	gentle.resonance = 0.4
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Voices"), gentle)


func _apply_volumes() -> void:
	for entry: Array in [["Effects", "Effects"], ["Interface", "Effects"], ["Music", "Music"], ["Voices", "Voices"]]:
		var index: int = AudioServer.get_bus_index(entry[0])
		var share: float = volumes[entry[1]]
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.0001, share * share)))
		AudioServer.set_bus_mute(index, muted or share <= 0.0)
	volume_changed.emit()


func _start_track() -> void:
	_lock.lock()
	var stream: AudioStream = _tracks.get(_current)
	_lock.unlock()
	if _current != "" and stream == null:
		return
	var swap: AudioStreamPlayer = _old_music
	_old_music = _music
	_music = swap
	var fade: Tween = create_tween().set_parallel()
	fade.tween_property(_old_music, "volume_db", -50.0, MUSIC_FADE)
	if stream != null:
		_music.stream = stream
		_music.volume_db = -30.0
		_music.play()
		fade.tween_property(_music, "volume_db", 0.0, MUSIC_FADE)
	fade.chain().tween_callback(_old_music.stop)


func _prepare_sounds() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 2071
	var book: SoundBook = SoundBook.new(rng)
	for id: String in SoundBook.VARIANTS:
		for i: int in int(SoundBook.VARIANTS[id]):
			if _cancelled:
				return
			var stream: AudioStreamWAV = book.sound(id).stream()
			_lock.lock()
			if not _sounds.has(id):
				_sounds[id] = []
			_sounds[id].append(stream)
			_lock.unlock()


	for id: String in SoundBook.LOOPS:
		if _cancelled:
			return
		var stream: AudioStreamWAV = book.loop(id).stream()
		_lock.lock()
		_loops[id] = stream
		_lock.unlock()
		_on_loop_ready.call_deferred(id)


func _on_loop_ready(id: String) -> void:
	if id == _weather:
		_start_weather()


func _prepare_tracks() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1890
	var composer: Composer = Composer.new(rng)
	var waiting: Array[String] = TRACKS.duplicate()
	while not waiting.is_empty() and not _cancelled:
		var track: String = _current if _current in waiting else waiting[0]
		waiting.erase(track)
		var stream: AudioStreamWAV = composer.play(track).stream()
		_lock.lock()
		_tracks[track] = stream
		_lock.unlock()
		_on_track_ready.call_deferred(track)


func _on_track_ready(track: String) -> void:
	if track == _current:
		_start_track()
