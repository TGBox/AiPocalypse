class_name Speech
extends Node

## Lets people mumble while their words are on the screen. The syllables of a voice are made in the
## background when somebody opens their mouth for the first time.

const PLAYERS: int = 4

var _voices: Dictionary = {}
var _tasks: Dictionary = {}
var _lock: Mutex = Mutex.new()
var _players: Array[AudioStreamPlayer] = []
var _opener: AudioStreamPlayer = AudioStreamPlayer.new()
var _next: int = 0
var _queue: Array[Dictionary] = []
var _how: Dictionary = {}
var _name: String = ""
var _time: float = 0.0
var _greeted: String = ""


func _ready() -> void:
	for i: int in PLAYERS:
		_players.append(AudioStreamPlayer.new())
	for player: AudioStreamPlayer in _players + [_opener]:
		player.bus = "Voices"
		add_child(player)
	set_process(false)


func _exit_tree() -> void:
	for name: String in _tasks:
		WorkerThreadPool.wait_for_task_completion(_tasks[name])


## Says the quoted part of the text. Nothing is said by things without a voice.
func speak(name: String, text: String) -> void:
	hush()
	var words: String = Voice.spoken(text)
	if name == "" or words == "":
		return
	_name = name
	_how = Voice.recipe(name)
	_queue = Voice.melody(words, _how)
	_time = 0.0
	if not _tasks.has(name):
		_tasks[name] = WorkerThreadPool.add_task(_prepare.bind(name, _how))
	set_process(not _queue.is_empty())


func hush() -> void:
	_queue.clear()
	set_process(false)


## The next conversation starts with a greeting again.
func forget() -> void:
	hush()
	_greeted = ""


func _process(delta: float) -> void:
	_lock.lock()
	var clips: Dictionary = _voices.get(_name, {})
	_lock.unlock()
	if clips.is_empty():
		return
	if _time == 0.0 and clips.has("opening") and _greeted != _name:
		_greeted = _name
		_opener.stream = clips["opening"]
		_opener.volume_db = float(_how["loud"])
		_opener.play()
		_time = -0.26
	_time += minf(delta, 0.05)
	while not _queue.is_empty() and float(_queue[0]["at"]) <= _time:
		_say(_queue.pop_front(), clips)
	if _queue.is_empty():
		set_process(false)


func _say(syllable: Dictionary, clips: Dictionary) -> void:
	var player: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % PLAYERS
	player.stream = clips[syllable["vowel"]]
	player.pitch_scale = pow(2.0, float(syllable["tune"]) / 12.0) * randf_range(0.985, 1.015)
	player.volume_db = float(_how["loud"]) + float(syllable["loud"]) + randf_range(-1.5, 0.0)
	player.play()


func _prepare(name: String, how: Dictionary) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = name.hash()
	var clips: Dictionary = {}
	if how.has("opening"):
		clips["opening"] = Voice.opening(str(how["opening"]), rng).stream()
	for vowel: String in Voice.VOWELS:
		clips[vowel] = Voice.syllable(how, vowel, rng).stream()
	_lock.lock()
	_voices[name] = clips
	_lock.unlock()
