class_name BonesModel
extends RefCounted

## Builds the other half of the population: skeletons, as solid models of the same size as PersonModel.
## "look" may hold "coat" for something still worn, "trousers", and everything PersonModel puts on a head.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const BONE: Color = Color(0.86, 0.82, 0.68)
const HOLE: Color = Color(0.09, 0.07, 0.06)
## Joints of every posture. The left side comes first, "turn" bends the head down, sideways and askew.
const POSES: Dictionary = {
	"stand": {"hip": Vector3(0, 22, 0), "neck": Vector3(0, 38, 0), "hands": [Vector3(-7.5, 20, 1.5), Vector3(7.5, 20, 1.5)], "feet": [Vector3(-3, 1.5, 0), Vector3(3, 1.5, 0)]},
	"lean": {"hip": Vector3(0, 21, 2), "neck": Vector3(0, 36.5, -2), "hands": [Vector3(-6, 19, 2), Vector3(7, 21, 2)], "feet": [Vector3(-3, 1.5, 6), Vector3(3, 1.5, 4)], "turn": Vector3(0.45, 0.2, 0.25)},
	"phone": {"hip": Vector3(0, 22, 0), "neck": Vector3(0, 37, 1), "hands": [Vector3(-6, 19, 3), Vector3(6.5, 39, 7)], "feet": [Vector3(-3, 1.5, 0), Vector3(3, 1.5, 0)], "turn": Vector3(0.55, 0.0, 0.1)},
	"sit": {"hip": Vector3(0, 13, 0), "neck": Vector3(0, 29, -1), "hands": [Vector3(-4.5, 15.5, 9), Vector3(4.5, 15.5, 9)], "feet": [Vector3(-3.5, 1.5, 11), Vector3(3.5, 1.5, 11)], "knees": [Vector3(-3.5, 14, 11), Vector3(3.5, 14, 11)]},
	"lap": {"hip": Vector3(0, 13, 0), "neck": Vector3(0, 29, -2), "hands": [Vector3(-2, 16.5, 6), Vector3(2, 16.5, 7)], "feet": [Vector3(-3.5, 1.5, 11), Vector3(3.5, 1.5, 11)], "knees": [Vector3(-3.5, 14, 11), Vector3(3.5, 14, 11)], "turn": Vector3(0.35, 0.0, -0.15)},
	"wheel": {"hip": Vector3(0, 13, 0), "neck": Vector3(0, 29, 0), "hands": [Vector3(-4, 24, 12), Vector3(4, 24, 12)], "feet": [Vector3(-3.5, 1.5, 11), Vector3(3.5, 1.5, 11)], "knees": [Vector3(-3.5, 14, 11), Vector3(3.5, 14, 11)]},
	"deck": {"hip": Vector3(0, 8, 0), "neck": Vector3(0, 21, -9), "hands": [Vector3(-7, 10, 2), Vector3(7, 10, 2)], "feet": [Vector3(-3.5, 3, 20), Vector3(3.5, 3, 20)], "knees": [Vector3(-3.5, 11, 10), Vector3(3.5, 11, 10)], "turn": Vector3(-0.25, 0, 0.12)},
	"ride": {"hip": Vector3(0, 24, -5), "neck": Vector3(0, 37, 3), "hands": [Vector3(-4.5, 27, 13), Vector3(4.5, 27, 13)], "feet": [Vector3(-3, 6, 1), Vector3(3, 12, 4)], "knees": [Vector3(-3.5, 16, 5), Vector3(3.5, 23, 7)]},
	"aim": {"hip": Vector3(0, 13, 0), "neck": Vector3(0, 28, 1), "hands": [Vector3(-1, 28, 12), Vector3(3, 26, 6)], "feet": [Vector3(-3.5, 1.5, 9), Vector3(3.5, 1.5, 9)], "knees": [Vector3(-3.5, 14, 10), Vector3(3.5, 14, 10)], "turn": Vector3(0.1, 0, 0.12)},
	"hang": {"hip": Vector3(0, 20, 0), "neck": Vector3(0, 35, 0), "hands": [Vector3(-2, 53, 2), Vector3(3, 49, 2)], "feet": [Vector3(-3, -1, -1), Vector3(2, 1, 2)], "turn": Vector3(0.5, 0.2, 0.3)},
	"flat": {"hip": Vector3(0, 2.6, 0), "neck": Vector3(-16, 2.6, 0), "hands": [Vector3(-3, 1.5, 9), Vector3(-9, 5, -5)], "feet": [Vector3(20, 1.5, 4), Vector3(20, 1.5, -2)], "turn": Vector3(0.0, 0.4, 1.5)},
}

var _m: FigureModel = FigureModel.new()
var _look: Dictionary = {}


static func build(look: Dictionary, posture: String = "stand") -> FigureModel:
	var made: BonesModel = BonesModel.new()
	made._look = look
	made._build(POSES[posture])
	return made._m


## Only a skull, resting on its jaw.
static func build_skull(look: Dictionary = {}) -> FigureModel:
	var made: BonesModel = BonesModel.new()
	made._look = look
	made._m.frame = Transform3D(Basis.IDENTITY, Vector3(0, 5.2, 0)).scaled_local(Vector3.ONE * PersonModel.HEAD_SIZE)
	made._add_skull()
	return made._m


func _build(pose: Dictionary) -> void:
	var hip: Vector3 = pose["hip"]
	var neck: Vector3 = pose["neck"]
	var up: Vector3 = (neck - hip).normalized()
	var across: Vector3 = Vector3.RIGHT if absf(up.x) < 0.7 else Vector3.BACK
	var front: Vector3 = across.cross(up).normalized()
	_add_trunk(hip, neck, across, front)
	for i: int in 2:
		var side: float = i * 2.0 - 1.0
		_add_arm(neck - up * 2.0 + across * 5.4 * side, pose["hands"][i], side, front)
		_add_leg(hip + across * 2.6 * side - up, pose["feet"][i], pose["knees"][i] if pose.has("knees") else null, front)
	var turn: Vector3 = pose.get("turn", Vector3.ZERO)
	var head: Basis = Basis.from_euler(turn)
	_m.frame = Transform3D(head, neck + up * 1.6 + head * Vector3(0, 4.2, 0.8)).scaled_local(Vector3.ONE * PersonModel.HEAD_SIZE)
	_add_skull()


func _add_trunk(hip: Vector3, neck: Vector3, across: Vector3, front: Vector3) -> void:
	var up: Vector3 = (neck - hip).normalized()
	var chest: Vector3 = hip.lerp(neck, 0.66)
	var turn: Basis = Basis(across, up, across.cross(up))
	for i: int in 4:
		_m.ball(hip.lerp(neck, 0.12 + i * 0.13) - front * 0.8, Vector3(1.1, 0.9, 1.1), BONE, Finish.SHELL)
	_m.limb(neck - up, neck + up * 2.4, 0.75, 0.7, BONE, Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_m.ball(hip + across * 2.2 * side + up * 0.6, Vector3(2.4, 2.4, 1.4), BONE, Finish.SHELL, Join.NEW, 0.0, turn * Basis(Vector3.BACK, 0.5 * side))
	if _look.has("coat"):
		var coat: Color = Color(str(_look["coat"]))
		_m.ball(chest, Vector3(5.0, 6.4, 3.1), coat, Finish.CLOTH, Join.NEW, 0.0, turn)
		_m.limb(neck - up * 2.4 - across * 4.6, neck - up * 2.4 + across * 4.6, 1.9, 1.9, coat, Finish.CLOTH, Join.SOFT, 1.6)
		_m.ball(hip + up * 2.0, Vector3(3.9, 3.8, 2.7), coat, Finish.CLOTH, Join.SOFT, 2.0, turn)
		_m.paint_limb(neck - up * 1.0 + front * 3.0, chest - up * 1.0 + front * 3.0, 1.1, Color(str(_look.get("shirt", "#d8d0bc"))))
		return
	for i: int in 5:
		var wide: float = [2.9, 3.8, 4.2, 4.1, 3.5][i]
		_m.ring(neck - up * (2.8 + i * 1.9), wide, 0.42, BONE.darkened(0.04 * i), Finish.SHELL, Join.NEW, turn, 1.35)
	_m.limb(neck - up * 2.4 + front * 2.6, neck - up * 9.0 + front * 3.1, 0.7, 0.5, BONE, Finish.SHELL)
	_m.limb(neck - up * 2.0 - across * 5.2, neck - up * 2.0 + across * 5.2, 0.6, 0.6, BONE, Finish.SHELL)


func _add_arm(shoulder: Vector3, hand: Vector3, side: float, front: Vector3) -> void:
	var reach: Vector3 = hand - shoulder
	var spare: float = sqrt(maxf(0.0, 18.5 * 18.5 - reach.length_squared())) / 2.0
	var elbow: Vector3 = (shoulder + hand) / 2.0 + (Vector3(0.5 * side, -0.5, 0) - front * 0.5).normalized() * minf(spare, 6.0)
	if _look.has("coat"):
		var coat: Color = Color(str(_look["coat"])).darkened(0.08)
		_m.limb(shoulder, elbow, 1.9, 1.5, coat)
		_m.limb(elbow, elbow.lerp(hand, 0.8), 1.5, 1.4, coat, Finish.CLOTH, Join.SOFT, 0.6)
	else:
		_m.limb(shoulder, elbow, 0.85, 0.6, BONE, Finish.SHELL)
		_m.ball(elbow, Vector3.ONE * 0.95, BONE, Finish.SHELL)
	_m.limb(elbow, hand, 0.65, 0.5, BONE, Finish.SHELL)
	_m.ball(hand, Vector3(0.9, 0.8, 0.9), BONE, Finish.SHELL)
	var along: Vector3 = (hand - elbow).normalized()
	for i: int in 3:
		_m.limb(hand, hand + (along + Vector3((i - 1) * 0.45, -0.15, 0.25)).normalized() * 2.4, 0.38, 0.26, BONE, Finish.SHELL)


func _add_leg(hip: Vector3, foot: Vector3, bent: Variant, front: Vector3) -> void:
	var knee: Vector3 = bent if bent != null else (hip + foot) / 2.0 + front * 1.2
	if _look.has("trousers"):
		var cloth: Color = Color(str(_look["trousers"]))
		_m.limb(hip, knee, 2.4, 1.8, cloth)
		_m.limb(knee, knee.lerp(foot, 0.75), 1.8, 1.7, cloth, Finish.CLOTH, Join.SOFT, 0.6)
	else:
		_m.limb(hip, knee, 1.0, 0.8, BONE, Finish.SHELL)
		_m.ball(knee, Vector3.ONE * 1.25, BONE, Finish.SHELL)
	_m.limb(knee, foot, 0.8, 0.6, BONE, Finish.SHELL)
	if _look.has("shoes"):
		_m.ball(foot + Vector3(0, -0.2, 1.4), Vector3(1.7, 1.4, 3.2), Color(str(_look["shoes"])), Finish.LEATHER)
	else:
		_m.limb(foot, foot + Vector3(0, -0.6, 3.6), 0.8, 0.6, BONE, Finish.SHELL)


func _add_skull() -> void:
	_m.ball(Vector3(0, 1.0, -0.4), Vector3(3.15, 3.35, 3.6), BONE, Finish.SHELL)
	var skull: int = _m.group()
	_m.block(Vector3(0, -1.6, 1.4), Vector3(1.7, 1.3, 1.5), 0.6, BONE, Finish.SHELL, Join.SOFT, 1.0)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(1.35 * side, 0.3, 3.2), Vector3(1.0, 0.95, 1.1), BONE, Finish.SHELL, Join.CUT, 0.2)
		_m.paint_ball(Vector3(1.35 * side, 0.3, 2.8), Vector3(1.02, 0.98, 1.4), HOLE)
	_m.paint_ball(Vector3(0, -0.95, 3.2), Vector3(0.45, 0.62, 1.4), HOLE)
	_m.paint_block(Vector3(0, -2.5, 2.4), Vector3(1.35, 0.14, 2.0), HOLE)
	for i: int in 4:
		_m.paint_block(Vector3(-0.9 + i * 0.6, -2.4, 2.4), Vector3(0.07, 0.6, 2.0), HOLE)
	_m.ball(Vector3(0, -3.3, 1.1), Vector3(1.75, 0.95, 1.9), BONE.darkened(0.06), Finish.SHELL)
	_m.use_group(skull)
	PersonModel.dress_head(_m, _look)
