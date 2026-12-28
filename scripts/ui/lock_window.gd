class_name LockWindow
extends GameWindow

## Picking a lock by hand. Mouse or A and D move the pick, holding the button or space turns the cylinder.

## Emitted once, when the last pin has given way.
signal opened

const PICK: String = "dietrich"
const KEY_SPEED: float = 70.0
const OPEN_PAUSE: float = 0.55

var play: LockPlay = null

var _state: GameState = null
var _lock: Dictionary = {}
var _rng: RandomNumberGenerator = null
var _dial: LockDial = null
var _facts: Label = UiKit.wrapped("", 23)
var _news: Label = UiKit.wrapped("", 22, UiKit.AMBER)
var _meter: Meter = null
var _blind: Button = null
var _held: bool = false
var _rattle: float = 0.0
var _closing: float = -1.0


func _init(title: String, lock: Dictionary, state: GameState, rng: RandomNumberGenerator, owner_note: String = "") -> void:
	super(title, Vector2(1080, 640))
	_state = state
	_lock = lock
	_rng = rng
	play = LockPlay.new(int(lock["min"]), state.skill("locks"), state.bonus("lock_ease"), state.bonus("pick_care"), rng)
	var halves: HBoxContainer = UiKit.row(14)
	halves.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(halves)
	_dial = LockDial.new(play)
	halves.add_child(_dial)
	var side: VBoxContainer = add_monitor(halves, 0.72)
	side.add_theme_constant_override("separation", 10)
	side.add_child(UiKit.wrapped(str(lock["text"]), 22, UiKit.PAPER))
	if owner_note != "":
		side.add_child(UiKit.wrapped(owner_note, 21, UiKit.RED.lightened(0.25)))
	side.add_child(_facts)
	for kind: String in ["lock_ease", "pick_care"]:
		if state.bonus(kind) != 0:
			side.add_child(UiKit.wrapped("%s: %s.%s" % [StatSheet.name_of(kind), StatSheet.shown(state, kind), StatSheet.source_text(state, kind)], 19, ItemFacts.BETTER))
	side.add_child(UiKit.label(Language.t("Was der Dietrich noch aushält"), 19, UiKit.GREEN_DIM.lightened(0.2)))
	_meter = Meter.create(Vector2(220, 18), 100, 100, UiKit.GREEN)
	side.add_child(_meter)
	side.add_child(_news)
	side.add_child(UiKit.wrapped(Language.t("Maus oder A und D bewegen den Dietrich. Linke Maustaste oder Leertaste halten dreht das Schloss. Wackelt es, lass los und such weiter."), 20, UiKit.GREEN_DIM.lightened(0.25)))
	_blind = UiKit.button("", _try_blind, Language.t("Kostet bei einem Fehlschlag einen Dietrich."))
	content.add_child(_blind)
	refresh()


func refresh() -> void:
	var picks: int = _state.count(PICK)
	_dial.has_pick = picks > 0
	_facts.text = "\n".join([
		"%s: %s" % [Language.t("Schloss"), Language.t(LockPlay.level(int(_lock["min"]))["name"])],
		"%s: %d %%" % [Language.t(Rules.SKILLS["locks"]["name"]), _state.skill("locks")],
		"%s: %d / %d" % [Language.t("Stifte"), play.pin, play.pins],
		"%s: %d" % [Language.t("Dietriche"), picks],
	])
	_blind.text = Language.t("Auf gut Glück stochern (%d %%)") % LockPlay.blind_chance(int(_lock["min"]), _state.skill("locks"), _state.bonus("lock_ease"))
	_blind.disabled = picks <= 0 or play.is_open()
	if picks <= 0:
		_news.text = Language.t("Kein Dietrich mehr. Händler haben welche, und Tote tragen oft Haarnadeln.")


func _process(delta: float) -> void:
	if _closing >= 0.0:
		_closing -= delta
		_dial.advance(delta, false)
		if _closing < 0.0:
			close()
			opened.emit()
		return
	var steer: float = Input.get_axis("ui_left", "ui_right")
	if Input.is_physical_key_pressed(KEY_A):
		steer = -1.0
	elif Input.is_physical_key_pressed(KEY_D):
		steer = 1.0
	if steer != 0.0:
		play.move_to(play.angle + steer * KEY_SPEED * delta)
	step(delta, _held or Input.is_physical_key_pressed(KEY_SPACE))


## One moment of work. Turning is true while the cylinder is being forced around.
func step(delta: float, turning: bool) -> void:
	var event: LockPlay.Event = LockPlay.Event.NONE
	if turning and _state.count(PICK) > 0 and not play.is_open():
		event = play.turn(delta)
	else:
		play.release(delta)
	match event:
		LockPlay.Event.STUCK:
			_rattle -= delta
			if _rattle <= 0.0:
				_rattle = 0.16
				AudioManager.play("rattle", -4.0)
		LockPlay.Event.PIN:
			AudioManager.play("click")
			_held = false
			_news.text = Language.t("Ein Stift gibt nach. Der nächste ist enger.")
			refresh()
		LockPlay.Event.SNAPPED:
			_snap()
		LockPlay.Event.OPEN:
			_succeed()
	_meter.set_value(1.0 - play.strain, 1.0, UiKit.GREEN if play.strain < 0.6 else UiKit.RED)
	_dial.advance(delta, event == LockPlay.Event.STUCK)


func _snap() -> void:
	AudioManager.play("snap")
	_held = false
	_dial.shock = 1.0
	_state.add_item(PICK, -1)
	_news.text = Language.t("Abgebrochen. Das Stück bleibt im Schloss, bei den anderen.")
	refresh()


func _succeed() -> void:
	AudioManager.play("open")
	_news.text = Language.t("Offen.")
	_closing = OPEN_PAUSE
	refresh()


func _try_blind() -> void:
	if _closing >= 0.0:
		return
	if _rng.randi_range(1, 100) <= LockPlay.blind_chance(int(_lock["min"]), _state.skill("locks"), _state.bonus("lock_ease")):
		play.pin = play.pins
		_succeed()
	else:
		play.broken += 1
		_snap()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _over_dial(event.global_position):
		play.move_to(_dial.angle_at(event.global_position - _dial.global_position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed and _over_dial(event.global_position)
	elif event is InputEventKey and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled() # Otherwise it would press the focused button.


func _over_dial(point: Vector2) -> bool:
	return _dial.get_global_rect().has_point(point)
