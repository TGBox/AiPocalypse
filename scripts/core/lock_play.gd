class_name LockPlay
extends RefCounted

## One lock and the pick inside it, without any presentation. The pick is moved to an angle, then the
## cylinder is turned. The closer the pick is to the hidden spot, the further it turns. Forcing it wears
## the pick down. Harder locks have a smaller spot and several pins, one after the other.

enum Event { NONE, STUCK, PIN, OPEN, SNAPPED }

const SWEEP: float = 180.0
## Outside of the spot the cylinder still turns a little, less and less up to this many degrees away.
const NEAR: float = 50.0
const TURN_SPEED: float = 1.5
const BACK_SPEED: float = 3.0
## Seconds a pick survives against a cylinder that does not want to.
const ENDURANCE: float = 0.75
const NARROWEST: float = 5.0
const WIDEST: float = 80.0
## Every further pin is this much narrower than the one before.
const PIN_SHRINK: float = 0.18
const LEVELS: Array[Dictionary] = [
	{"up_to": 35, "name": "Lächerlich", "width": 42.0, "pins": 1},
	{"up_to": 45, "name": "Einfach", "width": 32.0, "pins": 1},
	{"up_to": 55, "name": "Ordentlich", "width": 25.0, "pins": 2},
	{"up_to": 65, "name": "Gemein", "width": 19.0, "pins": 3},
	{"up_to": 999, "name": "Unverschämt", "width": 14.0, "pins": 4},
]

var pins: int = 1
var pin: int = 0
## Where the pick is, 0 to 180 degrees.
var angle: float = 90.0
## How far the cylinder is turned, 0 to 1.
var turned: float = 0.0
## How worn the pick is, 0 to 1.
var strain: float = 0.0
var broken: int = 0

var _width: float = 20.0
var _spot: float = 90.0
var _endurance: float = ENDURANCE
var _rng: RandomNumberGenerator = null


## Ease widens the spot by degrees, care makes picks last longer by percent.
func _init(minimum: int, skill: int, ease_bonus: int, care: int, rng: RandomNumberGenerator) -> void:
	var data: Dictionary = level(minimum)
	pins = int(data["pins"])
	_width = clampf(float(data["width"]) + (skill - minimum) * 0.3 + ease_bonus, NARROWEST, WIDEST)
	_endurance = ENDURANCE * (1.0 + skill / 100.0) * (1.0 + care / 100.0)
	_rng = rng
	_hide_spot()


static func level(minimum: int) -> Dictionary:
	for data: Dictionary in LEVELS:
		if minimum <= int(data["up_to"]):
			return data
	return LEVELS.back()


## Width of the spot at the current pin.
func width() -> float:
	return maxf(NARROWEST, _width * (1.0 - PIN_SHRINK * pin))


func spot() -> float:
	return _spot


func is_open() -> bool:
	return pin >= pins


## How far the cylinder can turn with the pick at its place. 1 means the pin gives way.
func reach() -> float:
	var off: float = absf(angle - _spot) - width() / 2.0
	return 1.0 if off <= 0.0 else clampf(1.0 - off / NEAR, 0.06, 0.94)


func move_to(degrees: float) -> void:
	if turned <= 0.02:
		angle = clampf(degrees, 0.0, SWEEP)


func turn(delta: float) -> Event:
	if is_open():
		return Event.NONE
	var limit: float = reach()
	turned = minf(limit, turned + TURN_SPEED * delta)
	if turned < limit:
		return Event.NONE
	if limit >= 1.0:
		pin += 1
		turned = 0.0
		if is_open():
			return Event.OPEN
		_hide_spot()
		return Event.PIN
	strain += delta / _endurance
	if strain < 1.0:
		return Event.STUCK
	strain = 0.0
	turned = 0.0
	broken += 1
	return Event.SNAPPED


func release(delta: float) -> void:
	turned = maxf(0.0, turned - BACK_SPEED * delta)


## Trusting to luck instead of the fingers, in percent.
static func blind_chance(minimum: int, skill: int, ease_bonus: int) -> int:
	return clampi(45 + (skill - minimum) * 2 + ease_bonus, 3, 90)


func _hide_spot() -> void:
	var margin: float = width() / 2.0
	_spot = _rng.randf_range(margin, SWEEP - margin)
