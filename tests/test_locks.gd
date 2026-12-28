extends RefCounted


func _rng() -> RandomNumberGenerator:
	var out: RandomNumberGenerator = RandomNumberGenerator.new()
	out.seed = 7
	return out


func _lock(minimum: int, skill: int, ease_bonus: int = 0, care: int = 0) -> LockPlay:
	return LockPlay.new(minimum, skill, ease_bonus, care, _rng())


func test_the_right_spot_opens_a_lock() -> bool:
	var lock: LockPlay = _lock(65, 30)
	for i: int in 400:
		lock.move_to(lock.spot())
		if lock.turn(0.05) == LockPlay.Event.OPEN:
			return lock.is_open() and lock.broken == 0 and lock.pins == 3
	return false


func test_forcing_a_lock_breaks_the_pick() -> bool:
	var lock: LockPlay = _lock(65, 30)
	lock.move_to(0.0 if lock.spot() > 90.0 else 180.0)
	for i: int in 400:
		if lock.turn(0.05) == LockPlay.Event.SNAPPED:
			return lock.broken == 1 and not lock.is_open() and lock.strain == 0.0
	return false


func test_harder_locks_are_narrower_and_have_more_pins() -> bool:
	var easy: LockPlay = _lock(30, 40)
	var hard: LockPlay = _lock(75, 40)
	return easy.width() > hard.width() and easy.pins < hard.pins


func test_skill_and_quirks_make_locks_easier() -> bool:
	var plain: LockPlay = _lock(55, 30)
	return _lock(55, 80).width() > plain.width() and _lock(55, 30, 7).width() > plain.width() \
		and LockPlay.blind_chance(55, 80, 0) > LockPlay.blind_chance(55, 30, 0)


func test_careful_hands_wear_picks_down_slower() -> bool:
	var rough: LockPlay = _lock(55, 30)
	var calm: LockPlay = _lock(55, 30, 0, 100)
	for lock: LockPlay in [rough, calm]:
		lock.angle = 0.0 if lock.spot() > 90.0 else 180.0
		for i: int in 12:
			lock.turn(0.05)
	return calm.strain < rough.strain


func test_nobody_is_locked_out_for_good() -> bool:
	return _lock(75, 0).width() >= LockPlay.NARROWEST and LockPlay.blind_chance(99, 0, 0) > 0


func test_the_window_uses_up_picks_and_reports_success() -> bool:
	var state: GameState = GameState.create({"name": "Test", "attributes": {"strength": 5, "agility": 5, "perception": 5, "intellect": 5, "presence": 5, "luck": 5}, "tags": []})
	var window: LockWindow = LockWindow.new("Truhe", {"min": 45, "text": "Zu."}, state, _rng())
	var before: int = state.count(LockWindow.PICK)
	window.play.angle = 0.0 if window.play.spot() > 90.0 else 180.0
	for i: int in 100:
		window.step(0.05, true)
		if window.play.broken > 0:
			break
	var used: int = before - state.count(LockWindow.PICK)
	window.play.turned = 0.0
	window.play.move_to(window.play.spot())
	for i: int in 100:
		window.step(0.05, true)
	var worked: bool = used == 1 and window.play.is_open()
	window.free()
	return worked
