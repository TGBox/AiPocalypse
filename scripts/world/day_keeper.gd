class_name DayKeeper
extends RefCounted

## Lets the people of a map follow their day: they walk off when the hour comes, turn up from
## somewhere else and lie down to sleep. Whoever has just been woken stays up for an hour.

## Minutes that may pass before people are simply where they should be instead of walking there.
const JUMP: int = 45

var _hour: int = -1
var _last: int = 0

var world: World = null


func _init(owner: World) -> void:
	world = owner


## Called once a map has been filled. Everybody is already where the hour wants them.
func arrive() -> void:
	_hour = _now()
	_last = world.state.minutes
	for unit: Unit in world.units:
		if _follows(unit):
			unit.barks = _barks(unit)
			unit.is_asleep = Routine.now(world.state, unit.type)["asleep"]


func _now() -> int:
	return world.state.minutes / 60


func _follows(unit: Unit) -> bool:
	return unit.alive() and unit.side == Unit.Team.NEUTRAL and Routine.has(unit.type)


func _barks(unit: Unit) -> Array:
	var special: Array = Routine.now(world.state, unit.type)["barks"]
	return special if not special.is_empty() else Content.unit(unit.type).get("barks", [])


## Looks at the clock and sends people on their way.
func follow() -> void:
	if world.battle != null or world.in_encounter() or _now() == _hour:
		return
	var jump: bool = world.state.minutes - _last > JUMP + 60
	_hour = _now()
	_last = world.state.minutes
	var plan: Dictionary = world.map.def
	for type: String in Routine.people_of(world.map.id):
		if world.state.companions.has(type):
			continue
		var here: bool = Routine.now(world.state, type)["map"] == world.map.id
		var unit: Unit = _present(type)
		if unit == null and not here or unit != null and not _follows(unit):
			continue
		Routine.arrange_one(world.state, world.map.id, plan, type)
		if unit == null:
			_turn_up(type, jump)
		elif here:
			_change_place(unit, jump)
		else:
			_send_off(unit, jump)


func _present(type: String) -> Unit:
	for unit: Unit in world.units:
		if unit.type == type and unit.side != Unit.Team.PARTY:
			return unit
	return null


func _turn_up(type: String, jump: bool) -> void:
	world._appear(Routine.id_of(type))
	var unit: Unit = _present(type)
	if unit == null or not unit.alive():
		return
	unit.barks = _barks(unit)
	if jump:
		settle(unit)
		return
	unit.cell = world.map.free_cell_near(_door(unit.home), world.occupied())
	unit.homeward = true
	world.view.view_of(unit).ground = Vector2(unit.cell)


func _change_place(unit: Unit, jump: bool) -> void:
	unit.home = HexMap.to_cell(Routine.now(world.state, unit.type)["at"])
	unit.barks = _barks(unit)
	unit.is_leaving = false
	unit.is_asleep = false
	if HexGrid.distance(unit.cell, unit.home) <= (4 if unit.wanders and not Routine.now(world.state, unit.type)["asleep"] else 0):
		settle(unit)
	elif jump:
		_put(unit)
		settle(unit)
	else:
		unit.homeward = true


func _send_off(unit: Unit, jump: bool) -> void:
	unit.is_asleep = false
	if jump:
		_vanish(unit)
		return
	unit.home = _door(unit.cell)
	unit.homeward = true
	unit.is_leaving = true


## The nearest way in or out.
func _door(from: Vector2i) -> Vector2i:
	var best: Vector2i = from
	var shortest: int = 9999
	for entry: Variant in (world.map.def["entries"] as Dictionary).values():
		var cell: Vector2i = HexMap.to_cell(entry)
		if HexGrid.distance(cell, from) < shortest:
			shortest = HexGrid.distance(cell, from)
			best = cell
	return best


func _put(unit: Unit) -> void:
	unit.cell = world.map.free_cell_near(unit.home, world.occupied().filter(func(cell: Vector2i) -> bool: return cell != unit.cell))
	world.view.view_of(unit).ground = Vector2(unit.cell)


func _vanish(unit: Unit) -> void:
	world.units.erase(unit)
	world.view.remove_unit(unit)


## Next step of somebody on the way. Whoever is stuck out of sight gets there anyway.
func walk_on(unit: Unit) -> void:
	if HexGrid.distance(unit.cell, unit.home) > 1:
		var before: Vector2i = unit.cell
		world._step_towards(unit, unit.home)
		if unit.cell != before or HexGrid.distance(unit.cell, world.hero.cell) < World.EARSHOT and world.map.sees(unit.cell, world.hero.cell):
			return
		_put(unit)
	unit.homeward = false
	settle(unit)


## Has arrived: goes out of the door, lies down or gets on with it.
func settle(unit: Unit) -> void:
	if unit.is_leaving:
		_vanish(unit)
	elif Routine.has(unit.type) and world.battle == null:
		unit.is_asleep = Routine.now(world.state, unit.type)["asleep"]


## Speaking to somebody who sleeps wakes them, and they have an opinion about that.
func wake(unit: Unit, rng: RandomNumberGenerator) -> void:
	unit.is_asleep = false
	world.floats.add(unit, Routine.line("woken", rng))


## Nobody sleeps through a fight.
func wake_all() -> void:
	for unit: Unit in world.units:
		unit.is_asleep = false
