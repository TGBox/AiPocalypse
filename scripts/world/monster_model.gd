class_name MonsterModel
extends RefCounted

## What SPATZ made of people, fish and churches, as solid models. Same poses as CreatureModel.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const UPRIGHT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const IVORY: Color = Color(0.90, 0.86, 0.72)
const PAPER: Color = Color(0.93, 0.92, 0.88)
const RAW: Color = Color(0.52, 0.11, 0.11)
## The tenants from left to right. The one with the glasses wrote the house rules.
const TENANTS: Array[Dictionary] = [
	{"skin": "#dcae90", "hair": "#6a3c22", "hairdo": "parted", "beard": "none", "hat": "", "eyes": "tired", "nose": "broken"},
	{"skin": "#a87856", "hair": "#1e1a1a", "hairdo": "slick", "beard": "moustache", "hat": "", "brows": "thick", "nose": "hook"},
	{"skin": "#e8c8b4", "hair": "#d4d0c8", "hairdo": "bun", "glasses": "round", "beard": "none", "hat": "", "face": "narrow"},
]

var _m: FigureModel = null
var _look: Dictionary = {}
var _pose: Dictionary = {}
var _color: Color = Color.WHITE
var _angry: bool = false
var _walking: bool = false
var _walk: float = 0.0
var _idle: float = 0.0
var _hit: float = 0.0
var _mouth: float = 0.0


static func add_to(model: FigureModel, look: Dictionary, pose: Dictionary, is_angry: bool) -> void:
	var made: MonsterModel = MonsterModel.new()
	made._m = model
	made._look = look
	made._pose = pose
	made._angry = is_angry
	made._color = PersonModel.color_of(look, "color", "#6c6c73")
	made._walking = pose.has("walk")
	made._walk = float(pose.get("walk", 0.0))
	made._idle = float(pose.get("idle", 0.0))
	made._hit = [0.0, 1.0, 0.45][int(pose.get("strike", 0))]
	made._mouth = float(pose.get("mouth", 0.0))
	match str(look["kind"]):
		"merged": made._add_merged()
		"catfish": made._add_catfish()
		"organ": made._add_organ()
		"builder": made._add_builder()


## A heart on somebody's head, with its legs in their hair.
static func sit_on(model: FigureModel, at: Vector3, beat: float) -> void:
	var made: MonsterModel = MonsterModel.new()
	var old: Transform3D = model.frame
	made._m = model
	made._angry = true
	made._color = Color("#a83a3c")
	model.frame = old.translated_local(at).scaled_local(Vector3.ONE * 0.72)
	var vein: Color = made._color.darkened(0.38)
	for i: int in 6:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 6.0 + 0.5) * Vector3(0, 0, 1)
		made._tube([way * 2.6 + Vector3(0, 2.4, 0), way * 5.4 + Vector3(0, 1.4, 0), way * 5.4 + Vector3(0, -3.4 - i % 2 * 1.6, 0.4)], 0.85, 0.35, vein if i % 2 == 0 else Color(0.32, 0.30, 0.48), Finish.WET)
	made._add_heart(Vector3(0, 5.0, 0), beat, vein)
	made._add_eye(Vector3(0.3, 6.0, 4.1))
	model.frame = old


# --- Shared parts -------------------------------------------------------------

func _stride(shift: float = 0.0) -> float:
	return sin(_walk + shift) if _walking else 0.0


func _lift(shift: float = 0.0) -> float:
	return maxf(0.0, cos(_walk + shift)) if _walking else 0.0


## A hand with fingers that point along "way". "curl" closes it.
func _hand(at: Vector3, way: Vector3, side: float, skin: Color, curl: float = 0.4, size: float = 1.0, finish: FigureModel.Finish = Finish.SKIN) -> void:
	var out: Vector3 = way.cross(Vector3(0, 0, 1)).normalized() if absf(way.z) < 0.9 else Vector3.RIGHT
	var palm: Vector3 = out.cross(way).normalized()
	_m.ball(at + way * 1.0 * size, Vector3(1.25, 1.5, 1.05) * size, skin, finish, Join.SOFT, 0.6)
	for i: int in 3:
		var root: Vector3 = at + way * 2.0 * size + out * (i - 1) * 0.85 * size
		var knuckle: Vector3 = root + (way * 1.5 + out * (i - 1) * 0.25 + palm * curl) * size
		_m.limb(root, knuckle, 0.52 * size, 0.46 * size, skin, finish, Join.SOFT, 0.25)
		_m.limb(knuckle, knuckle + (way * (1.2 - curl) + palm * curl * 1.5) * size, 0.45 * size, 0.30 * size, skin, finish, Join.SOFT, 0.15)
	_m.limb(at + way * 0.6 * size + out * 1.0 * side * size, at + (way * 1.8 + out * 2.1 * side + palm * 0.6) * size, 0.55 * size, 0.38 * size, skin, finish, Join.SOFT, 0.3)


## A tube through several points.
func _tube(points: Array[Vector3], thick: float, thin: float, color: Color, finish: FigureModel.Finish, seam: float = 0.4, join: FigureModel.Join = Join.NEW) -> void:
	for i: int in points.size() - 1:
		_m.limb(points[i], points[i + 1], lerpf(thick, thin, i / float(points.size() - 1)), lerpf(thick, thin, (i + 1) / float(points.size() - 1)), color, finish, join if i == 0 else Join.SOFT, seam)


# --- Three tenants, one contract ----------------------------------------------

## "lost" heads hang down and are no longer part of the discussion.
func _add_merged() -> void:
	var lost: int = int(_look.get("lost", 0))
	var cloth: Array[Color] = [Color(0.48, 0.27, 0.20), Color(0.24, 0.33, 0.45), Color(0.46, 0.44, 0.30)]
	var skin: Array[Color] = [Color("#dcae90"), Color("#a87856"), Color("#e8c8b4")]
	var breath: float = sin(_idle) * 0.4
	for i: int in 5:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 5.0 + 0.3) * Vector3(0, 0, 1)
		var shift: float = i * TAU / 2.5
		var foot: Vector3 = way * 8.6 + Vector3(0, 1.6 + _lift(shift) * 2.4, _stride(shift) * 3.4)
		var hip: Vector3 = way * 4.4 + Vector3(0, 19.0, 0)
		var knee: Vector3 = (hip + foot) / 2.0 + way * 1.6 + Vector3(0, 0.6, 0.6)
		var trousers: Color = [Color(0.24, 0.22, 0.20), Color(0.30, 0.34, 0.42), Color(0.44, 0.38, 0.30)][i % 3]
		_m.limb(hip, knee, 3.0, 2.4, trousers)
		_m.limb(knee, foot + Vector3(0, 2.6, 0), 2.4, 1.9, trousers, Finish.CLOTH, Join.SOFT, 0.8)
		if i == 1: # One of them never got up for this.
			_m.limb(foot + Vector3(0, 2.4, 0), foot, 1.2, 1.1, skin[1], Finish.SKIN)
			_m.ball(foot + Vector3(0, -0.4, 1.8), Vector3(1.5, 1.0, 2.7), skin[1], Finish.SKIN, Join.SOFT, 0.6)
			_m.ball(foot + Vector3(0, -0.2, 2.4), Vector3(1.9, 1.4, 2.2), Color(0.72, 0.42, 0.50), Finish.CLOTH)
		else:
			_m.limb(foot + Vector3(0, 2.8, 0), foot + Vector3(0, 0.2, 0), 2.1, 1.8, [FigureModel.LEATHER, FigureModel.BLACK, FigureModel.LEATHER.darkened(0.35)][i % 3], Finish.LEATHER)
			_m.ball(foot + Vector3(0, -0.3, 1.9), Vector3(1.8, 1.3, 3.1), [FigureModel.LEATHER, FigureModel.BLACK, FigureModel.LEATHER.darkened(0.35)][i % 3], Finish.LEATHER, Join.SOFT, 0.8)
	# One belt had to do for everybody.
	_m.ball(Vector3(0, 20.6, 0), Vector3(9.4, 4.6, 7.2), Color(0.28, 0.26, 0.26), Finish.CLOTH)
	_m.paint_block(Vector3(0, 23.0, 0), Vector3(12, 0.9, 12), FigureModel.LEATHER.darkened(0.2), Finish.LEATHER)
	_m.block(Vector3(1.0, 23.0, 6.6), Vector3(1.6, 1.2, 0.5), 0.3, FigureModel.BRASS)
	for i: int in 2: # Keys to three flats that are one now.
		_m.limb(Vector3(-5.2 + i * 0.5, 22.4, 5.9), Vector3(-5.8 + i * 0.8, 19.4 - i % 2, 6.5), 0.28, 0.22, FigureModel.BRASS if i != 1 else FigureModel.STEEL, Finish.METAL)
	_m.ball(Vector3(-4.8, 29.0 + breath, 0.2), Vector3(6.6, 8.0, 5.8), cloth[0], Finish.CLOTH)
	var trunk: int = _m.group()
	_m.ball(Vector3(5.0, 28.4 - breath, 0.8), Vector3(6.4, 7.6, 6.0), cloth[1], Finish.CLOTH, Join.SOFT, 1.0)
	_m.ball(Vector3(0.4, 33.0, -2.0), Vector3(6.0, 7.0, 5.0), cloth[2], Finish.CLOTH, Join.SOFT, 1.4)
	_m.limb(Vector3(-8.4, 33.6, -0.4), Vector3(-3.0, 35.0, 0), 2.6, 2.2, cloth[0], Finish.CLOTH, Join.SOFT, 1.4)
	_m.limb(Vector3(8.4, 33.0, -0.2), Vector3(3.4, 34.6, 0.2), 2.6, 2.2, cloth[1], Finish.CLOTH, Join.SOFT, 1.4)
	for i: int in 3: # A checked shirt on the left, a work jacket with a pocket on the right.
		_m.paint_limb(Vector3(-11, 25.6 + i * 3.4, 5), Vector3(-1.6, 25.6 + i * 3.4, 6), 0.34, Color(0.78, 0.66, 0.46))
	for i: int in 2:
		_m.paint_limb(Vector3(-7.6 + i * 3.4, 21, 5.5), Vector3(-8.0 + i * 2.4, 37, 4.5), 0.34, Color(0.22, 0.12, 0.10))
	_m.paint_block(Vector3(6.4, 31.0, 6), Vector3(2.0, 1.9, 4), cloth[1].darkened(0.30))
	_m.limb(Vector3(7.4, 32.0, 5.4), Vector3(7.4, 34.0, 5.2), 0.3, 0.3, Color(0.75, 0.15, 0.12), Finish.SHELL)
	# The seam. Somebody was in a hurry and only had a stapler.
	_m.paint_limb(Vector3(0.3, 19.0, 6.6), Vector3(0.1, 36.0, 4.6), 0.75, RAW, Finish.WET)
	for i: int in 4:
		var y: float = 24.6 + i * 2.7
		var z: float = 6.1 - absf(y - 28.0) * 0.08
		_m.limb(Vector3(-1.3, y, z), Vector3(1.6, y + 0.8, z + 0.1), 0.28, 0.28, FigureModel.STEEL, Finish.METAL)
	_m.use_group(trunk)
	# The name plate from the front door is still valid.
	_m.block(Vector3(-5.4, 32.6, 5.2), Vector3(2.5, 1.2, 0.3), 0.2, FigureModel.BRASS, Finish.METAL, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.25))
	for i: int in 2:
		_m.paint_block(Vector3(-5.4, 33.0 - i * 0.8, 5.6), Vector3(1.8, 0.12, 1), FigureModel.BLACK)
	for i: int in 4:
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var high: float = 33.4 if i < 2 else 26.6
		var rest: Vector3 = Vector3((14.6 - i) * side, 19.0 + i * 2.6 + sin(_idle + i) * 1.2, 4.0 + i)
		var hand: Vector3 = rest.lerp(Vector3(3.6 * side, 30.0 - i * 2.0, 16.0), _hit)
		var elbow: Vector3 = Vector3(13.8 * side, high - 7.0, -0.5 + _hit * 5.0)
		var own: int = [0, 1, 2, 2][i]
		_m.limb(Vector3(8.8 * side, high, 0), elbow, 2.6, 2.1, cloth[own], Finish.CLOTH)
		_m.limb(elbow, elbow.lerp(hand, 0.55), 2.1, 1.8, cloth[own], Finish.CLOTH, Join.SOFT, 0.7)
		_m.limb(elbow.lerp(hand, 0.5), hand, 1.4, 1.05, skin[own], Finish.SKIN)
		var way: Vector3 = (hand - elbow).normalized()
		_m.ball(hand + way, Vector3(1.25, 1.6, 1.15), skin[own], Finish.SKIN, Join.SOFT, 0.6)
		for k: int in 3:
			_m.limb(hand + way * 1.6 + Vector3((k - 1) * 0.8, 0, 0.2), hand + way * 3.8 + Vector3((k - 1) * 1.1, 0, 1.0), 0.5, 0.32, skin[own], Finish.SKIN, Join.SOFT, 0.25)
		_m.limb(hand + way * 0.5, hand + way * 1.8 + Vector3(-1.5 * side, 0, 1.0), 0.55, 0.36, skin[own], Finish.SKIN, Join.SOFT, 0.3)
	var spots: Array[Vector3] = [Vector3(-8.0, 42.4, 1.4), Vector3(8.2, 41.2, 1.8), Vector3(0.2, 47.4, -1.6)]
	for i: int in 3:
		var gone: bool = i < lost
		var at: Vector3 = spots[i] + Vector3(sin(_idle + i * 2.0) * 0.7, cos(_idle * 1.3 + i) * 0.4, _hit * 1.6)
		var turn: Basis = Basis.from_euler(Vector3(0.04 + _hit * 0.2, [0.30, -0.30, 0.0][i], [0.20, -0.22, 0.05][i] + sin(_idle + i) * 0.04))
		if gone:
			at = Vector3(spots[i].x * 1.1, 35.6, 7.0)
			turn = Basis.from_euler(Vector3(1.0, [0.35, -0.35, 0.0][i], [0.35, -0.35, 0.2][i]))
		var look: Dictionary = TENANTS[i].duplicate()
		var face: Dictionary = {"mouth": 0.35 + _hit * 0.65 if i != lost or _mouth <= 0.0 else _mouth}
		if _pose.has("blink"):
			face["blink"] = true
		if gone:
			look["skin"] = "#" + skin[i].lerp(Color(0.50, 0.55, 0.48), 0.6).to_html(false)
			face = {"blink": true, "mouth": 0.7}
		_m.limb(Vector3(spots[i].x * 0.66, 34.6, spots[i].z * 0.5), at - turn.y * 4.0, 2.0, 1.7, Color(str(look["skin"])), Finish.SKIN)
		PersonModel.put_head(_m, look, Transform3D(turn, at), face)
		if _angry and not gone:
			for side: float in [-1.0, 1.0]:
				_m.mark(at + turn * Vector3(1.55 * side, 0.9, 4.2), turn.z, Vector2.ONE, Color(0.9, 0.12, 0.06))


# --- The one in the river -----------------------------------------------------

## Lies in the water with only its back and its hunger above the surface.
func _add_catfish() -> void:
	var belly: Color = Color(0.74, 0.70, 0.57)
	var gum: Color = Color(0.62, 0.24, 0.27)
	var gape: float = 1.6 + _hit * 5.0 + _mouth * 2.4
	var spine: Array[Vector3] = [Vector3(0, 7.0, 4.0)]
	for i: int in 7:
		spine.append(Vector3(sin(_idle + _walk * 0.5 - i * 0.65) * 0.9 * i, 7.0 - i * 0.55, 4.0 - (i + 1) * 5.6))
	for i: int in 7:
		_m.limb(spine[i], spine[i + 1], 9.4 - i * 1.12, 9.4 - (i + 1) * 1.12, _color, Finish.WET, Join.NEW if i == 0 else Join.SOFT, 2.0)
	_m.paint_block(Vector3(0, -2.0, -14.0), Vector3(12, 4.4, 40), belly, Finish.WET)
	for i: int in 11: # Marbled like the floor of a bank.
		var at: Vector3 = spine[1 + i % 6]
		var way: Vector3 = Vector3(sin(i * 2.3) * 0.9, 0.55 + 0.4 * absf(cos(i * 1.7)), cos(i * 3.1) * 0.5).normalized()
		_m.paint_ball(at + way * (8.6 - (i % 6) * 1.1), Vector3(1.3 + i % 3 * 0.7, 1.6, 2.4 - i % 2), _color.darkened(0.38) if i % 3 != 0 else _color.lightened(0.20), Finish.WET)
	var fin: Color = _color.darkened(0.22)
	var tail: Vector3 = spine[7]
	for i: int in 6: # Tail and back fin, with rays.
		var way: Vector3 = Vector3(sin(_idle - 4.5) * 0.15, sin(-0.9 + i * 0.46), -cos(-0.9 + i * 0.46)).normalized()
		_m.limb(tail, tail + way * (9.5 - absf(i - 2.5) * 0.4) + Vector3(0, 1.6, 0), 1.0, 0.35, fin, Finish.WET, Join.NEW if i == 0 else Join.SOFT, 2.4)
	for i: int in 5:
		var root: Vector3 = Vector3(0, 14.4 - i * 0.6, -5.0 - i * 2.0)
		_m.limb(root, root + Vector3(0, 6.4 - i * 1.0, -3.4), 0.6, 0.28, fin, Finish.WET, Join.NEW if i == 0 else Join.SOFT, 1.8)
	var head: Vector3 = Vector3(0, 9.0 + _hit * 5.0, 13.0 + _hit * 5.0)
	_m.ball(head + Vector3(0, 0.6, -1.0), Vector3(12.4, 6.6, 11.0), _color, Finish.WET)
	var skull: int = _m.group()
	_m.ball(head + Vector3(0, 0.4, 6.0), Vector3(11.4, 3.8, 6.4), _color.lightened(0.04), Finish.WET, Join.SOFT, 2.4)
	for side: float in [-1.0, 1.0]:
		_m.ball(head + Vector3(7.0 * side, 4.4, 4.2), Vector3(2.6, 2.2, 2.6), _color, Finish.WET, Join.SOFT, 1.4)
	_m.paint_ball(head + Vector3(0, -1.6, 11.0), Vector3(11.0, 1.7, 5.0), gum, Finish.WET)
	var jaw: Vector3 = head + Vector3(0, -3.6 - gape * 0.75, 0)
	_m.ball(jaw + Vector3(0, -0.8, 1.6), Vector3(11.4, 3.7, 11.4), belly, Finish.WET)
	_m.paint_ball(jaw + Vector3(0, 2.6, 6.0), Vector3(10.4, 1.6, 8.0), gum, Finish.WET)
	_m.ball(head + Vector3(0, -3.0 - gape * 0.35, -1.0), Vector3(9.6, 2.6 + gape * 0.4, 9.6), Color(0.20, 0.03, 0.05), Finish.WET)
	_m.ball(jaw + Vector3(0.6, 2.7, 6.4), Vector3(4.6, 1.2, 5.4), Color(0.76, 0.34, 0.38), Finish.WET) # Tongue.
	for i: int in 13:
		var a: float = -1.12 + i * 0.187
		var rim: Vector3 = Vector3(sin(a) * 10.6, 0, 0.8 + cos(a) * 11.0)
		_m.limb(head + rim + Vector3(0, -1.6, 0), head + rim * Vector3(0.96, 1, 0.97) + Vector3(0, -3.6 - i % 2 * 0.7, 0), 0.62, 0.14, IVORY.darkened(0.06 * (i % 3)), Finish.SHELL)
		if i % 2 == 0:
			_m.limb(jaw + rim * 0.95 + Vector3(0, 1.6, 0), jaw + rim * 0.93 + Vector3(0, 3.6, 0), 0.6, 0.14, IVORY.darkened(0.1), Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		var eye: Vector3 = head + Vector3(8.2 * side, 5.2, 6.0)
		var out: Vector3 = Vector3(0.55 * side, 0.35, 0.76).normalized()
		_m.ball(eye, Vector3.ONE * 1.75, Color(0.86, 0.70, 0.24), Finish.GLASS)
		_m.paint_ball(eye + out * 1.7, Vector3(0.7, 1.1, 0.9), Color(0.75, 0.05, 0.03) if _angry else FigureModel.BLACK, Finish.GLASS)
		_m.mark(eye + out * 1.7, out, Vector2.ONE, Color(1.0, 0.25, 0.14) if _angry else FigureModel.BLACK)
		_m.use_group(skull)
		_m.paint_ball(head + Vector3(3.0 * side, 3.4, 10.0), Vector3(0.7, 0.6, 1.4), _color.darkened(0.7), Finish.WET)
		# Barbels taste the water. It mostly tastes of people from Ulm.
		var root: Vector3 = head + Vector3(8.6 * side, 0.4, 9.6)
		var wave: float = sin(_idle + side) * 1.6
		_tube([root, root + Vector3(4.6 * side, 5.0, 2.6), root + Vector3(9.4 * side, 6.4 + wave, 5.0 + _hit * 4.0), root + Vector3(13.4 * side - _hit * 6.0 * side, 3.0 + wave, 8.0 + _hit * 6.0), root + Vector3(15.6 * side - _hit * 10.0 * side, -1.6 + wave * 0.6, 9.0 + _hit * 8.0)], 1.15, 0.26, _color.lightened(0.10), Finish.WET)
		for i: int in 2:
			var low: Vector3 = jaw + Vector3((3.0 + i * 3.4) * side, -2.8, 10.0 - i * 2.0)
			_tube([low, low + Vector3(0.8 * side, -2.0, 2.0), low + Vector3(2.0 * side, -2.6 + wave * 0.3, 4.0)], 0.55, 0.18, belly.darkened(0.18), Finish.WET)
		for i: int in 4: # Pectoral fin.
			var shoulder: Vector3 = Vector3(9.4 * side, 4.4, 5.0)
			_m.limb(shoulder, shoulder + Vector3((7.6 - i * 0.9) * side, -1.4 + sin(_idle + side) * 0.8, 1.0 - i * 2.4), 0.95, 0.32, fin, Finish.WET, Join.NEW if i == 0 else Join.SOFT, 1.6)
		for i: int in 3:
			_m.use_group(skull)
			_m.paint_limb(head + Vector3(11.0 * side, 3.0 - i * 0.4, -3.6 - i * 1.8), head + Vector3(11.4 * side, -3.4, -2.0 - i * 1.8), 0.38, gum.darkened(0.45), Finish.WET)
	# People have tried. Hooks, a spoon bait and a rubber duck.
	for i: int in 3:
		var lip: Vector3 = head + Vector3(-6.4 + i * 5.6, -1.0, 11.6 - absf(-6.4 + i * 5.6) * 0.32)
		_m.ring(lip, 1.0, 0.2, FigureModel.STEEL, Finish.METAL, Join.NEW, Basis(Vector3.UP, 0.7 + i) * UPRIGHT)
		_m.limb(lip + Vector3(0, -0.8, 0.4), lip + Vector3(0.4 - i * 0.5, -4.0 - i % 2 * 1.4, 1.0), 0.12, 0.12, PAPER, Finish.CLOTH)
	_m.ball(head + Vector3(-6.0, -5.4, 11.4), Vector3(0.9, 1.7, 0.4), Color(0.80, 0.16, 0.12), Finish.METAL)
	# "Baden verboten". It did not read it, it ate it.
	_m.limb(Vector3(3.6, 13.0, -3.0), Vector3(6.8, 27.4, -5.4), 0.55, 0.55, FigureModel.STEEL, Finish.METAL)
	_m.block(Vector3(6.8, 27.6, -4.7), Vector3(5.0, 3.0, 0.35), 0.3, PAPER, Finish.METAL, Join.NEW, 0.0, Basis(Vector3.BACK, -0.2))
	_m.paint_block(Vector3(6.8, 27.6, -4.7), Vector3(4.5, 2.5, 2), Color(0.75, 0.12, 0.10), Finish.METAL, Basis(Vector3.BACK, -0.2))
	_m.paint_block(Vector3(6.8, 27.6, -4.7), Vector3(3.9, 1.9, 2), PAPER, Finish.METAL, Basis(Vector3.BACK, -0.2))
	_m.paint_limb(Vector3(3.2, 26.0, -4.4), Vector3(10.4, 29.2, -4.4), 0.42, Color(0.75, 0.12, 0.10), Finish.METAL)
	_m.ball(Vector3(3.6, 14.0, -3.0), Vector3(1.8, 0.8, 1.8), RAW, Finish.WET)
	for i: int in 5: # Weed.
		var weed: Vector3 = Vector3(-6.0 + i * 2.2, 15.0 - absf(i - 2) * 0.7, -6.0 + i % 3 * 5.0)
		_tube([weed, weed + Vector3(-2.2 + i, -2.6, 2.4), weed + Vector3(-3.4 + i * 1.5, -6.4, 2.8)], 0.55, 0.25, Color(0.26, 0.40, 0.16), Finish.WET)
	_m.ring(Vector3(0, 1.8, 1.0), 16.5, 0.55, Color(0.78, 0.88, 0.90), Finish.WATER)
	_m.ring(Vector3(0, 1.4, -2.0), 21.5, 0.35, Color(0.66, 0.78, 0.80), Finish.WATER)


# --- Parts without an owner ---------------------------------------------------

## A spare organ that nobody has collected. It has learned to walk and has high hopes.
func _add_organ() -> void:
	var beat: float = 1.0 + sin(_idle * 2.0) * 0.06
	var middle: Vector3 = Vector3(0, 8.0 + absf(_stride()) * 1.6 + _hit * 3.0, _hit * 6.0)
	var vein: Color = _color.darkened(0.38)
	for i: int in 6:
		var way: Vector3 = Basis(Vector3.UP, (i + 0.5) * TAU / 6.0) * Vector3(0, 0, 1)
		var foot: Vector3 = way * 8.0 + Vector3(0, 0.6 + _lift(i * PI) * 1.8, _stride(i * PI) * 2.0)
		var knee: Vector3 = way * 6.0 + Vector3(0, middle.y * 0.80, 0)
		_tube([middle + way * 2.6 - Vector3(0, 1.4, 0), knee, foot.lerp(knee, 0.3) + way * 0.5, foot], 1.05, 0.50, vein if i % 2 == 0 else Color(0.32, 0.30, 0.48), Finish.WET, 0.5)
		for side: float in [-1.0, 1.0]:
			_m.limb(foot, foot + way * 1.7 + way.cross(Vector3.UP) * side * 0.9 + Vector3(0, -0.4, 0), 0.42, 0.20, vein, Finish.WET, Join.SOFT, 0.3)
	if int(_look.get("sort", 0)) == 1:
		_add_lung(middle, beat, vein)
	else:
		_add_heart(middle, beat, vein)
	_add_eye(middle + Vector3(0.3, 1.0, 4.1))
	if _hit > 0.0 or _mouth > 0.0:
		_m.ball(middle + Vector3(0.6, -2.4, 3.6), Vector3(1.7, 0.5 + _mouth * 0.6 + _hit * 0.8, 1.0), Color(0.18, 0.02, 0.03), Finish.WET)
	# The tag it was stored with.
	var tag: Vector3 = middle + Vector3(-6.0, -3.0, 3.0)
	_m.limb(middle + Vector3(-3.4, 1.2, 1.8), tag + Vector3(0, 1.6, 0), 0.16, 0.16, PAPER, Finish.CLOTH)
	var swing: Basis = Basis(Vector3.BACK, 0.15 + sin(_idle) * 0.1)
	_m.block(tag, Vector3(1.6, 2.0, 0.18), 0.15, IVORY, Finish.CLOTH, Join.NEW, 0.0, swing)
	_m.paint_block(tag + Vector3(0, 0.9, 0), Vector3(1.2, 0.35, 1), Color(0.72, 0.14, 0.12), Finish.CLOTH, swing)
	for i: int in 4:
		_m.paint_block(tag + Vector3(-0.9 + i * 0.6, -0.6, 0), Vector3(0.14 + 0.08 * (i % 2), 0.7, 1), FigureModel.BLACK, Finish.CLOTH, swing)


## One eye, donated. The lid is improvised.
func _add_eye(eye: Vector3) -> void:
	_m.ball(eye, Vector3.ONE * 1.9, PAPER, Finish.GLASS)
	_m.paint_ball(eye + Vector3(0, 0, 1.8), Vector3(1.05, 1.05, 0.8), Color(0.75, 0.10, 0.06) if _angry else Color(0.20, 0.42, 0.50), Finish.GLASS)
	_m.paint_ball(eye + Vector3(0, 0, 2.0), Vector3(0.5, 0.5, 0.7), FigureModel.BLACK, Finish.GLASS)
	for i: int in 3:
		_m.paint_limb(eye + Vector3(1.8 - i * 1.7, 1.2 - i * 1.1, 0.8), eye + Vector3(0.9 - i * 0.8, 0.5 - i * 0.6, 1.7), 0.09, Color(0.80, 0.15, 0.12), Finish.GLASS)
	_m.mark(eye + Vector3(0, 0, 1.9), Vector3(0, 0, 1), Vector2(1, 2), FigureModel.BLACK)
	var lid: float = -1.4 if _pose.has("blink") else 0.9
	_m.ball(eye + Vector3(0, 1.0, -0.3), Vector3(2.35, 1.5, 2.2), _color.darkened(0.12), Finish.WET)
	_m.block(eye + Vector3(0, lid - 1.7, 1.0), Vector3(3, 1.7, 3), 0.1, _color.darkened(0.12), Finish.WET, Join.CUT, 0.1)
	for i: int in 4:
		_m.limb(eye + Vector3(-1.4 + i * 0.95, lid, 1.7), eye + Vector3(-2.0 + i * 1.35, lid + 0.9, 2.7), 0.13, 0.06, FigureModel.BLACK, Finish.HAIR)


func _add_heart(middle: Vector3, beat: float, vein: Color) -> void:
	_m.ball(middle + Vector3(0.9, -0.8, 0), Vector3(4.0, 5.0, 3.8) * beat, _color, Finish.WET, Join.NEW, 0.0, Basis(Vector3.BACK, 0.35))
	var flesh: int = _m.group()
	_m.ball(middle + Vector3(-1.9, 0.2, 0.5), Vector3(3.2, 4.0, 3.2) * beat, _color.darkened(0.08), Finish.WET, Join.SOFT, 1.0)
	_m.ball(middle + Vector3(2.2, -4.0, 0.6), Vector3(2.0, 2.4, 2.0) * beat, _color.darkened(0.05), Finish.WET, Join.SOFT, 1.4)
	for side: float in [-1.0, 1.0]: # The two little ears.
		_m.ball(middle + Vector3(3.0 * side, 3.4, 1.0), Vector3(1.9, 1.5, 1.7) * beat, _color.darkened(0.22), Finish.WET, Join.SOFT, 0.5)
	for i: int in 4: # A little fat. It had a good life before.
		_m.paint_ball(middle + Vector3(-2.8 + i * 1.9, 2.2 - i % 2 * 0.8, 3.4 - i % 2), Vector3(1.1, 0.55, 1.2), Color(0.88, 0.70, 0.38), Finish.WET)
	_tube([middle + Vector3(-0.4, 2.0, 3.6), middle + Vector3(-1.0, -0.8, 3.9), middle + Vector3(0.6, -3.4, 3.6), middle + Vector3(1.8, -5.4, 2.4)], 0.36, 0.20, vein, Finish.WET, 0.3)
	_tube([middle + Vector3(-1.0, -0.8, 3.9), middle + Vector3(-3.2, -1.8, 3.0), middle + Vector3(-3.9, -3.0, 1.6)], 0.26, 0.14, vein, Finish.WET, 0.3)
	_tube([middle + Vector3(0.6, -3.0, 3.7), middle + Vector3(3.0, -1.4, 3.2), middle + Vector3(4.6, -1.0, 1.4)], 0.26, 0.14, Color(0.30, 0.30, 0.52), Finish.WET, 0.3)
	# Aorta with its three branches, everything else goes where it wants.
	var bend: float = sin(_idle) * 0.4
	_tube([middle + Vector3(-0.4, 3.2, 0), middle + Vector3(-0.6, 6.6, 0.2), middle + Vector3(1.0, 8.6, -0.4 + bend), middle + Vector3(3.2, 7.8, -1.4), middle + Vector3(3.8, 5.6, -2.0)], 1.5, 1.2, _color.lightened(0.16), Finish.WET, 0.7)
	for i: int in 3:
		var stub: Vector3 = middle + Vector3(-0.2 + i * 1.4, 8.4 - absf(i - 1) * 0.5, -0.2 - i * 0.4)
		_m.limb(stub, stub + Vector3(-0.5 + i * 0.5, 2.4, bend * 0.5), 0.62, 0.55, _color.lightened(0.10), Finish.WET, Join.SOFT, 0.4)
		_m.paint_ball(stub + Vector3(-0.5 + i * 0.5, 3.0, bend * 0.5), Vector3(0.42, 0.5, 0.42), Color(0.16, 0.02, 0.03), Finish.WET)
	_tube([middle + Vector3(-2.8, 2.8, -0.6), middle + Vector3(-3.4, 6.0, -0.8), middle + Vector3(-3.6, 8.4, -0.6 + bend)], 1.25, 1.05, Color(0.30, 0.34, 0.56), Finish.WET)
	_m.paint_ball(middle + Vector3(-3.6, 9.4, -0.6 + bend), Vector3(0.7, 0.8, 0.7), Color(0.06, 0.06, 0.14), Finish.WET)
	_m.use_group(flesh)
	for i: int in 4: # Somebody has opened it before.
		_m.limb(middle + Vector3(-3.4 + i * 0.35, -0.6 - i * 1.1, 3.1 - i * 0.2), middle + Vector3(-2.0 + i * 0.35, -0.2 - i * 1.1, 3.7 - i * 0.2), 0.14, 0.14, FigureModel.BLACK, Finish.LEATHER)


func _add_lung(middle: Vector3, beat: float, vein: Color) -> void:
	for side: float in [-1.0, 1.0]:
		var lobes: int = 3 if side < 0.0 else 2
		for i: int in lobes:
			var share: float = i / float(lobes - 1)
			_m.ball(middle + Vector3((2.4 + share * 1.0) * side, 4.2 - share * 6.0, -0.3 + share * 0.5), Vector3(2.3 + share * 0.8, 2.9, 2.9 + share * 0.6) * beat, _color.darkened(0.05 * i), Finish.WET, Join.NEW if i == 0 else Join.SOFT, 0.35)
		for i: int in 4: # It used to belong to a smoker.
			_m.paint_ball(middle + Vector3((2.0 + i % 3 * 1.2) * side, 3.8 - i * 2.4, 2.8), Vector3(0.8 + i % 2 * 0.5, 0.6, 1.4), _color.darkened(0.55), Finish.WET)
		_tube([middle + Vector3(1.0 * side, 2.8, 2.6), middle + Vector3(2.6 * side, 0.6, 3.3), middle + Vector3(3.0 * side, -2.8, 3.4)], 0.30, 0.12, vein, Finish.WET, 0.3)
		_m.limb(middle + Vector3(2.5 * side, 0.8, 3.2), middle + Vector3(4.4 * side, -0.6, 2.4), 0.2, 0.1, Color(0.34, 0.34, 0.55), Finish.WET)
		_tube([middle + Vector3(0, 5.4, 0.2), middle + Vector3(1.3 * side, 4.0, 0.6), middle + Vector3(2.4 * side, 2.8, 0.8)], 0.95, 0.7, PAPER.darkened(0.12), Finish.WET)
	var tilt: float = sin(_idle) * 0.5
	for i: int in 6: # Windpipe, ring by ring.
		_m.ring(middle + Vector3(tilt * i * 0.12, 5.4 + i * 0.95, -i * 0.12), 1.15, 0.42, PAPER.darkened(0.06 + 0.05 * (i % 2)), Finish.WET)
	_m.limb(middle + Vector3(0, 5.0, 0), middle + Vector3(tilt * 0.6, 10.4, -0.6), 1.05, 1.05, Color(0.70, 0.38, 0.38), Finish.WET)
	_m.paint_ball(middle + Vector3(tilt * 0.6, 11.4, -0.6), Vector3(0.8, 0.8, 0.8), Color(0.12, 0.02, 0.03), Finish.WET)


# --- The one who was told to finish the Minster -------------------------------

## Nobody said where the material should come from. "bare" is without the scaffold.
func _add_builder() -> void:
	var bare: bool = bool(_look.get("bare", false))
	var bone: Color = Color(0.84, 0.79, 0.65)
	var sway: float = sin(_idle) * 0.5
	var pale: Color = _color.lightened(0.10)
	for side: float in [-1.0, 1.0]:
		var shift: float = 0.0 if side > 0.0 else PI
		var lift: float = _lift(shift)
		var foot: Vector3 = Vector3(9.6 * side, 2.4 + lift * 3.4, _stride(shift) * 7.0)
		# Feet like the base of a column, shins like a buttress, knees that were somebody's head.
		_m.block(foot, Vector3(5.4, 2.4, 6.8), 0.7, _color.darkened(0.14), Finish.ROCK)
		_m.block(foot + Vector3(0, 3.4, -0.4), Vector3(4.4, 1.4, 5.2), 0.9, pale, Finish.PLASTER, Join.SOFT, 0.5)
		var shin: Vector3 = foot * Vector3(1, 0, 0.6) + Vector3(0, 12.6 + lift * 2.0, 0)
		_m.block(shin, Vector3(3.5, 6.4, 3.7), 0.6, _color, Finish.MASONRY)
		_m.ball(shin + Vector3(0, -0.4, 3.9), Vector3(1.5, 4.4, 1.3), Color(0.10, 0.09, 0.09), Finish.PLASTER, Join.CUT, 0.3)
		_m.block(shin + Vector3(0, 6.6, 0), Vector3(4.0, 0.8, 4.2), 0.4, pale, Finish.PLASTER)
		var knee: Vector3 = foot * Vector3(1, 0, 0.3) + Vector3(0, 21.6, 0.8)
		_skull(Transform3D(Basis(Vector3.UP, 0.2 * side), knee + Vector3(0, 0, 0.6)).scaled_local(Vector3.ONE * 0.95), bone)
		_m.limb(knee + Vector3(0, 0, -1.4), Vector3(7.2 * side, 32.0, 0), 2.2, 2.6, bone, Finish.SHELL)
		_m.limb(knee + Vector3(1.6 * side, 0, -2.2), Vector3(9.2 * side, 32.0, -1.4), 1.1, 1.3, bone.darkened(0.12), Finish.SHELL)
	_m.block(Vector3(0, 33.6, 0), Vector3(11.0, 3.6, 7.0), 1.0, _color.darkened(0.08), Finish.ROCK)
	_m.block(Vector3(0, 37.6, 0), Vector3(12.4, 0.8, 8.0), 0.4, pale, Finish.PLASTER)
	var chest: Vector3 = Vector3(sway * 0.3, 47.0, 0)
	_m.block(chest, Vector3(13.4, 9.6, 7.8), 0.7, _color, Finish.MASONRY)
	# A pointed window where other people keep a heart. Somebody is still in there.
	_m.ball(chest + Vector3(0, 0.6, 9.0), Vector3(5.4, 8.6, 5.0), _color.darkened(0.4), Finish.PLASTER, Join.CUT, 0.4)
	_m.block(chest + Vector3(0, 0.4, 4.4), Vector3(4.8, 7.4, 0.4), 0.1, Color(0.95, 0.42, 0.14), Finish.GLOW)
	for i: int in 9: # What is left of the glass.
		_m.paint_ball(chest + Vector3(-3.0 + i % 3 * 3.0, 4.4 - floorf(i / 3.0) * 4.0, 4.8), Vector3(1.4, 1.9, 1.2), [Color(0.20, 0.32, 0.78), Color(0.86, 0.16, 0.12), Color(0.92, 0.70, 0.20), Color(0.18, 0.56, 0.34)][(i * 3 + i / 3) % 4], Finish.GLOW)
	for i: int in 3:
		_m.limb(chest + Vector3(-2.4 + i * 2.4, -7.0, 5.4), chest + Vector3(-2.4 + i * 2.4, 4.0 if i != 1 else 6.0, 5.4), 0.42, 0.42, pale, Finish.PLASTER)
	_m.ring(chest + Vector3(0, 4.4, 5.4), 1.7, 0.42, pale, Finish.PLASTER, Join.NEW, UPRIGHT)
	for side: float in [-1.0, 1.0]:
		_tube([chest + Vector3(4.8 * side, -7.6, 7.8), chest + Vector3(4.9 * side, 1.6, 8.0), chest + Vector3(3.0 * side, 6.6, 8.0), chest + Vector3(0, 9.6, 8.0)], 0.85, 0.75, pale, Finish.PLASTER)
		for i: int in 3: # Ribs hold it together. They are not his.
			_tube([chest + Vector3(12.6 * side, -5.0 + i * 4.4, 6.6), chest + Vector3(9.4 * side, -4.0 + i * 4.4, 9.4), chest + Vector3(6.2 * side, -5.4 + i * 4.4, 8.6)], 0.75, 0.45, bone.darkened(0.06 * i), Finish.SHELL)
	_m.block(Vector3(0, 57.2, 0), Vector3(14.4, 1.0, 8.6), 0.5, pale, Finish.PLASTER)
	_skull(Transform3D(Basis(Vector3.RIGHT, 0.1), Vector3(-9.4, 60.2, 4.0)), bone.darkened(0.08))
	for side: float in [-1.0, 1.0]:
		var rest: Vector3 = Vector3(21.0 * side, 25.0 + sway * 2.0, 6.0)
		var hand: Vector3 = rest.lerp(Vector3(7.0 * side, 42.0 + side * 4.0, 24.0), _hit)
		var elbow: Vector3 = Vector3(20.6 * side, 41.0, -1.0 + _hit * 8.0)
		_m.block(Vector3(16.4 * side, 54.6, 0), Vector3(4.6, 4.2, 5.4), 0.8, _color.lightened(0.05), Finish.MASONRY)
		_m.limb(Vector3(17.6 * side, 58.0, -1.0), Vector3(17.6 * side, 70.0, -1.6), 2.2, 0.35, pale, Finish.PLASTER)
		for i: int in 3: # A pinnacle with its little stone leaves.
			_m.ball(Vector3((17.6 + 1.7 - i * 0.4) * side, 60.6 + i * 2.8, -0.6), Vector3(0.9, 0.7, 1.2), pale.lightened(0.05), Finish.PLASTER)
		for i: int in 2: # Two bones for one arm, and a rope around both.
			var shove: Vector3 = Vector3(0, 0, -1.6 + i * 3.2)
			_m.limb(Vector3(17.4 * side, 52.0, 0) + shove, elbow + shove * 0.7, 1.7, 1.4, bone.darkened(0.08 * i), Finish.SHELL)
			_m.limb(elbow + shove * 0.7, hand + shove * 0.4, 1.6, 1.3, bone.darkened(0.08 * i), Finish.SHELL)
		_m.ball(elbow, Vector3(2.7, 2.5, 3.0), bone, Finish.SHELL)
		_m.limb(Vector3(18.8 * side, 46.6, -1.9), Vector3(19.0 * side, 47.0, 1.9), 2.3, 2.3, Color(0.60, 0.50, 0.32), Finish.HAIR)
		if side > 0.0:
			_hand(hand + Vector3(0, 0.6, 0), Vector3(0, -0.75, 0.66).normalized(), -1.0, bone, 0.7, 1.7, Finish.SHELL)
			_m.limb(hand + Vector3(-2.6, -3.4, 1.4), hand + Vector3(1.6, -3.0, 5.4), 1.1, 0.9, FigureModel.WOOD, Finish.WOOD)
			_m.limb(hand + Vector3(1.6, -3.0, 5.4), hand + Vector3(2.4, -4.6, 7.6), 0.55, 0.55, FigureModel.STEEL, Finish.METAL)
			_m.block(hand + Vector3(2.6, -4.9, 12.0), Vector3(4.2, 0.35, 5.0), 0.3, FigureModel.STEEL, Finish.METAL, Join.NEW, 0.0, Basis(Vector3.UP, 0.12))
			_m.ball(hand + Vector3(2.8, -4.0, 12.4), Vector3(3.2, 1.3, 3.6), Color(0.62, 0.56, 0.50), Finish.ROCK)
			_m.paint_ball(hand + Vector3(4.0, -3.4, 13.4), Vector3(1.9, 1.4, 1.8), RAW, Finish.WET)
		else: # The other hand is a gargoyle that lost its gutter.
			_m.ball(hand + Vector3(0, -1.8, 1.6), Vector3(4.2, 3.8, 4.4), _color.darkened(0.08), Finish.ROCK)
			_m.block(hand + Vector3(0, -3.4, 6.0), Vector3(2.4, 1.1, 2.8), 0.7, _color.darkened(0.08), Finish.ROCK, Join.SOFT, 1.0)
			_m.block(hand + Vector3(0, -0.4, 5.8), Vector3(2.6, 1.2, 3.0), 0.7, _color, Finish.ROCK, Join.SOFT, 1.0)
			for ear: float in [-1.0, 1.0]:
				_m.limb(hand + Vector3(2.8 * ear, 1.0, 0.6), hand + Vector3(4.6 * ear, 4.0, -1.4), 1.1, 0.25, _color, Finish.ROCK)
				_m.ball(hand + Vector3(1.6 * ear, 0.9, 5.0), Vector3.ONE * 0.7, FigureModel.BLACK, Finish.GLASS)
	_add_builder_head(Vector3(sway, 65.4, 3.0 + _hit * 3.0), pale, bone)
	if not bare:
		_add_scaffold()


func _add_builder_head(head: Vector3, pale: Color, bone: Color) -> void:
	var glow: Color = Color(1.0, 0.25, 0.14) if _angry else Color(1.0, 0.66, 0.26)
	for i: int in 3:
		_m.ball(Vector3(head.x * i / 3.0, 58.0 + i * 1.8, i * 0.9), Vector3(3.6 - i * 0.2, 1.4, 3.4), bone.darkened(0.05 * i), Finish.SHELL)
	_m.block(head, Vector3(5.0, 4.4, 5.0), 1.6, _color.lightened(0.10), Finish.ROCK)
	_m.block(head + Vector3(0, 2.4, 4.6), Vector3(5.0, 1.0, 1.4), 0.7, _color.lightened(0.06), Finish.ROCK, Join.SOFT, 0.8) # Brow.
	for side: float in [-1.0, 1.0]:
		_m.ball(head + Vector3(2.3 * side, 0.6, 5.2), Vector3(1.5, 1.2, 1.4), _color.darkened(0.6), Finish.ROCK, Join.CUT, 0.3)
		_m.ball(head + Vector3(3.4 * side, -1.6, 3.8), Vector3(1.4, 1.2, 1.4), _color.lightened(0.08), Finish.ROCK, Join.SOFT, 0.6)
	_m.limb(head + Vector3(0, 1.6, 5.0), head + Vector3(0, -1.0, 7.2), 0.8, 1.2, _color.lightened(0.12), Finish.ROCK, Join.SOFT, 0.5)
	var jaw: Vector3 = head + Vector3(0, -4.4 - _mouth * 1.4 - _hit * 1.4, 1.6)
	_m.block(jaw, Vector3(4.0, 1.3, 4.4), 0.8, _color.darkened(0.06), Finish.ROCK)
	for i: int in 5: # Teeth of all sizes, from all kinds of people.
		_m.block(jaw + Vector3(-2.8 + i * 1.4, 1.5, 4.0 - absf(i - 2) * 0.3), Vector3(0.52, 0.7 + 0.25 * (i % 2), 0.4), 0.2, IVORY.darkened(0.1 * (i % 3)), Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_m.ball(head + Vector3(2.3 * side, 0.5, 4.6), Vector3(1.0, 0.8, 0.8), glow, Finish.GLOW)
		_m.mark(head + Vector3(2.3 * side, 0.5, 5.2), Vector3(0, 0, 1), Vector2(2, 1), glow)
		_tube([head + Vector3(3.8 * side, 3.4, -1.0), head + Vector3(6.6 * side, 5.4, -2.0), head + Vector3(7.6 * side, 9.0, -2.6)], 1.4, 0.35, _color, Finish.ROCK, 0.6)
	# Rules are rules: a safety helmet, and on top of it what is still missing up there.
	_m.ball(head + Vector3(0, 4.0, -0.4), Vector3(5.6, 4.2, 5.8), Color(0.92, 0.70, 0.12), Finish.SHELL)
	_m.disc(head + Vector3(0, 4.2, 0.4), 6.6, 0.4, 0.3, Color(0.92, 0.70, 0.12), Finish.SHELL, Join.SOFT, Basis.IDENTITY, 0.5)
	_m.limb(head + Vector3(0, 7.4, -0.6), head + Vector3(0, 21.6, -0.6), 2.9, 0.45, pale, Finish.PLASTER)
	for i: int in 4:
		for side: float in [-1.0, 1.0]:
			_m.ball(head + Vector3((2.7 - i * 0.55) * side, 9.6 + i * 2.8, -0.2), Vector3(0.95, 0.75, 1.0), pale.lightened(0.06), Finish.PLASTER)
	_m.limb(head + Vector3(0, 21.0, -0.6), head + Vector3(0, 25.6, -0.6), 0.4, 0.3, FigureModel.BRASS, Finish.METAL)
	_m.limb(head + Vector3(-1.5, 24.0, -0.6), head + Vector3(1.5, 24.0, -0.6), 0.35, 0.35, FigureModel.BRASS, Finish.METAL)


## Small enough to be used by the dozen.
func _skull(at: Transform3D, bone: Color) -> void:
	var old: Transform3D = _m.frame
	_m.frame = old * at
	_m.ball(Vector3(0, 0.6, -0.4), Vector3(2.9, 3.0, 3.3), bone, Finish.SHELL)
	_m.block(Vector3(0, -2.0, 1.2), Vector3(1.6, 1.2, 1.5), 0.6, bone, Finish.SHELL, Join.SOFT, 0.9)
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(1.25 * side, 0.2, 2.6), Vector3(0.95, 0.95, 1.4), BonesModel.HOLE)
	_m.paint_ball(Vector3(0, -1.1, 3.0), Vector3(0.4, 0.6, 1.2), BonesModel.HOLE)
	_m.paint_block(Vector3(0, -2.4, 2.6), Vector3(1.3, 0.14, 1.5), BonesModel.HOLE)
	_m.frame = old


func _add_scaffold() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_m.limb(Vector3(15.6 * x, 30.0, 10.4 * z), Vector3(15.6 * x, 66.0, 10.4 * z), 0.6, 0.6, FigureModel.STEEL, Finish.METAL)
		for y: float in [33.0, 58.0]:
			_m.limb(Vector3(15.6 * x, y, -11.4), Vector3(15.6 * x, y, 11.4), 0.55, 0.55, FigureModel.STEEL, Finish.METAL)
			_m.ball(Vector3(15.6 * x, y, 10.4), Vector3(1.0, 0.9, 1.0), FigureModel.DARK_STEEL, Finish.METAL)
	for y: float in [33.0, 58.0]:
		_m.limb(Vector3(-17.4, y, 10.4), Vector3(17.4, y, 10.4), 0.55, 0.55, FigureModel.STEEL, Finish.METAL)
		_m.block(Vector3(0, y + 0.8, -11.8), Vector3(17.0, 0.5, 2.6), 0.2, FigureModel.WOOD, Finish.WOOD)
	_m.limb(Vector3(-15.6, 34.0, 10.8), Vector3(-6.0, 57.0, 10.8), 0.45, 0.45, FigureModel.STEEL, Finish.METAL)
	# Rope, pulley and a bucket with whatever is left over.
	var swing: float = sin(_idle * 0.8) * 1.2
	_m.limb(Vector3(12.6, 57.4, 11.6), Vector3(12.6 + swing, 42.4, 12.4), 0.25, 0.25, Color(0.66, 0.56, 0.38), Finish.HAIR)
	_m.disc(Vector3(12.6 + swing, 40.0, 12.4), 2.0, 1.9, 0.4, Color(0.24, 0.34, 0.44), Finish.METAL)
	_m.limb(Vector3(12.0 + swing, 41.6, 12.2), Vector3(11.4 + swing, 45.0, 12.6), 0.6, 0.5, Color(0.84, 0.66, 0.54), Finish.SKIN)
	_m.limb(Vector3(13.2 + swing, 41.6, 12.4), Vector3(13.8 + swing, 44.4, 12.2), 0.6, 0.45, Color(0.62, 0.44, 0.34), Finish.SKIN)
	# "Betreten verboten". Nobody does, voluntarily.
	_m.block(Vector3(-11.0, 60.8, 11.2), Vector3(3.6, 2.2, 0.3), 0.2, Color(0.92, 0.76, 0.20), Finish.METAL)
	_m.paint_limb(Vector3(-13.4, 59.6, 11.6), Vector3(-8.8, 62.0, 11.6), 0.45, FigureModel.BLACK, Finish.METAL)
	_m.paint_limb(Vector3(-13.4, 62.0, 11.6), Vector3(-8.8, 59.6, 11.6), 0.45, FigureModel.BLACK, Finish.METAL)
