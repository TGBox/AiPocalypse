class_name ThingModel
extends RefCounted

## Solid models of things that only appear beside a conversation. Same measures as FigureModel.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const BONE: Color = BonesModel.BONE
const UPRIGHT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const KINDS: Array[String] = ["coffin", "coffin_open", "deer", "pump", "lever", "plug", "socket", "cactus", "bell", "hand", "stamp", "hat", "dachshund", "crate", "receiver", "clipboard", "lantern", "chair", "bowl", "sparrow", "robot"]

var _m: FigureModel = FigureModel.new()
var _color: Color = Color.WHITE


static func build(kind: String, color: Color) -> FigureModel:
	var made: ThingModel = ThingModel.new()
	made._color = color
	match kind:
		"coffin": made._add_coffin(false)
		"coffin_open": made._add_coffin(true)
		"deer": made._add_deer()
		"pump": made._add_pump()
		"lever": made._add_lever()
		"plug": made._add_plug()
		"socket": made._add_socket()
		"cactus": made._add_cactus()
		"bell": made._add_bell()
		"hand": made._add_hand()
		"stamp": made._add_stamp()
		"hat": made._add_hat()
		"dachshund": made._add_dachshund()
		"crate": made._add_crate()
		"receiver": made._add_receiver()
		"clipboard": made._add_clipboard()
		"lantern": made._add_lantern()
		"chair": made._add_chair()
		"bowl": made._add_bowl()
		"sparrow": made._add_sparrow()
		"robot": made._add_robot()
	return made._m


## Lies along z, the head end at the back.
func _add_coffin(open: bool) -> void:
	var dark: Color = _color.darkened(0.3)
	_m.block(Vector3(0, 5, 4), Vector3(6.4, 4.6, 14), 0.8, _color, Finish.WOOD)
	_m.block(Vector3(0, 5, -13), Vector3(5.2, 4.6, 5), 0.8, _color, Finish.WOOD, Join.SOFT, 1.5)
	if open:
		_m.block(Vector3(0, 9.5, -1), Vector3(4.6, 3.6, 16), 0.8, Color(0.75, 0.70, 0.60), Finish.CLOTH, Join.CUT, 0.2)
		_m.ball(Vector3(0, 6.4, -13), Vector3(4.0, 1.6, 3.0), Color(0.88, 0.84, 0.74))
	else:
		_m.block(Vector3(0, 10.4, 1), Vector3(5.4, 1.5, 15.5), 1.0, _color.lightened(0.06), Finish.WOOD)
		_m.block(Vector3(0, 12.1, -4), Vector3(0.7, 0.4, 6), 0.2, FigureModel.BRASS)
		_m.block(Vector3(0, 12.1, -6), Vector3(3, 0.4, 0.7), 0.2, FigureModel.BRASS)
	for side: float in [-1.0, 1.0]:
		_m.paint_block(Vector3(6 * side, 7.6, 0), Vector3(1.5, 0.4, 20), dark, Finish.WOOD)
		for i: int in 3:
			_m.ring(Vector3(6.8 * side, 5.4, -8 + i * 9), 1.5, 0.35, FigureModel.BRASS, Finish.METAL, Join.NEW, Basis(Vector3.BACK, PI / 2.0))


func _add_deer() -> void:
	for i: int in 9:
		_m.ball(Vector3(0, 21 + sin(i * 0.4) * 0.8, -10 + i * 2.4), Vector3(0.8, 0.9, 1.0), BONE, Finish.SHELL)
	for i: int in 6:
		_m.ring(Vector3(0, 17.5, 0 + i * 1.6), 3.4, 0.4, BONE.darkened(0.04 * i), Finish.SHELL, Join.NEW, UPRIGHT, 0.8)
	_m.ball(Vector3(0, 19.5, -9.5), Vector3(2.8, 2.6, 2.4), BONE, Finish.SHELL)
	_m.limb(Vector3(0, 20.5, 9), Vector3(0, 30, 13), 1.0, 0.8, BONE, Finish.SHELL)
	_m.ball(Vector3(0, 31.4, 13.6), Vector3(1.9, 2.0, 2.4), BONE, Finish.SHELL)
	_m.limb(Vector3(0, 31, 15), Vector3(0, 29.4, 19.4), 1.5, 0.9, BONE, Finish.SHELL, Join.SOFT, 0.8)
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(1.8 * side, 31.6, 14.6), Vector3(0.9, 0.8, 0.8), BonesModel.HOLE)
		_m.limb(Vector3(1.0 * side, 33, 12.8), Vector3(3.4 * side, 39, 11), 0.55, 0.4, FigureModel.WOOD, Finish.WOOD)
		_m.limb(Vector3(2.4 * side, 36.4, 11.8), Vector3(2.6 * side, 39.4, 14.6), 0.4, 0.25, FigureModel.WOOD, Finish.WOOD)
		_m.limb(Vector3(2 * side, 20, -9), Vector3(2.4 * side, 11, -11), 0.9, 0.6, BONE, Finish.SHELL)
		_m.limb(Vector3(2.4 * side, 11, -11), Vector3(2.4 * side, 0.8, -8.6), 0.6, 0.6, BONE, Finish.SHELL)
		_m.limb(Vector3(2 * side, 19, 8.5), Vector3(2.2 * side, 10, 8), 0.8, 0.6, BONE, Finish.SHELL)
		_m.limb(Vector3(2.2 * side, 10, 8), Vector3(2.2 * side, 0.8, 9), 0.6, 0.6, BONE, Finish.SHELL)


func _add_pump() -> void:
	_m.block(Vector3(0, 3, 0), Vector3(14, 3, 9), 0.8, FigureModel.DARK_STEEL)
	_m.disc(Vector3(-3, 14, 0), 8.5, 5, 1.2, _color, Finish.METAL, Join.NEW, UPRIGHT)
	_m.limb(Vector3(-3, 20, 0), Vector3(-3, 34, 0), 3.2, 3.2, _color, Finish.METAL, Join.SOFT, 1.5)
	_m.limb(Vector3(4, 13, 0), Vector3(18, 13, 0), 3.0, 3.0, _color.darkened(0.1), Finish.METAL, Join.SOFT, 1.5)
	_m.disc(Vector3(-3, 14, 5.4), 3.0, 0.8, 0.4, FigureModel.STEEL, Finish.METAL, Join.NEW, UPRIGHT)
	for at: Vector3 in [Vector3(-3, 34, 0), Vector3(-3, 25, 0)]:
		_m.disc(at, 4.8, 0.9, 0.3, _color.darkened(0.25))
	_m.disc(Vector3(16, 13, 0), 4.6, 0.9, 0.3, _color.darkened(0.25), Finish.METAL, Join.NEW, Basis(Vector3.BACK, PI / 2.0))
	_m.limb(Vector3(11, 15, 0), Vector3(11, 22, 0), 0.9, 0.9, FigureModel.STEEL, Finish.METAL)
	_m.ring(Vector3(11, 22, 0), 5.0, 0.8, Color(0.70, 0.16, 0.12), Finish.SHELL)
	for i: int in 2:
		var way: Vector3 = Vector3(cos(i * PI / 2.0 + 0.5), 0, sin(i * PI / 2.0 + 0.5)) * 5.0
		_m.limb(Vector3(11, 22, 0) - way, Vector3(11, 22, 0) + way, 0.5, 0.5, Color(0.70, 0.16, 0.12), Finish.SHELL)
	_m.disc(Vector3(-3, 38, 2), 3.8, 1.2, 0.3, FigureModel.BRASS, Finish.METAL, Join.NEW, UPRIGHT)
	_m.paint_ball(Vector3(-3, 38, 4), Vector3(2.9, 2.9, 1.4), FigureModel.LINEN, Finish.SHELL)
	_m.paint_limb(Vector3(-3, 38, 4), Vector3(-5, 36.6, 4), 0.35, FigureModel.BLOOD)


func _add_lever() -> void:
	_m.block(Vector3(0, 20, -2), Vector3(9, 14, 2), 0.8, FigureModel.DARK_STEEL.lightened(0.1))
	_m.block(Vector3(0, 20, 0.4), Vector3(2, 9, 1), 0.4, FigureModel.BLACK)
	_m.limb(Vector3(0, 18, 1), Vector3(0, 32, 9), 1.3, 1.1, FigureModel.STEEL, Finish.METAL)
	_m.limb(Vector3(-4.5, 32.6, 9.4), Vector3(4.5, 32.6, 9.4), 1.9, 1.9, _color, Finish.SHELL)


func _add_plug() -> void:
	_m.disc(Vector3(0, 9, 0), 7.5, 5, 1.5, _color, Finish.SHELL)
	_m.disc(Vector3(0, 3, 0), 5.6, 2.4, 1.0, _color.darkened(0.15), Finish.SHELL, Join.SOFT, Basis.IDENTITY, 1.5)
	_m.limb(Vector3(0, 2, 0), Vector3(2, -8, 3), 2.0, 1.8, FigureModel.RUBBER, Finish.LEATHER)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(3.2 * side, 13, 0), Vector3(3.2 * side, 22, 0), 1.15, 1.0, FigureModel.BRASS, Finish.METAL)


## Seen from the front, 40 wide.
func _add_socket() -> void:
	_m.block(Vector3(0, 20, 0), Vector3(20, 20, 2), 1.5, _color, Finish.SHELL)
	_m.disc(Vector3(0, 20, 1), 15.5, 2, 0.8, _color.darkened(0.12), Finish.SHELL, Join.NEW, UPRIGHT)
	_m.disc(Vector3(0, 20, 4), 13, 3.2, 0.6, _color.darkened(0.3), Finish.SHELL, Join.CUT, UPRIGHT)
	for side: float in [-1.0, 1.0]:
		_m.disc(Vector3(6 * side, 20, 2.1), 2.0, 0.6, 0.2, BonesModel.HOLE, Finish.CLOTH, Join.NEW, UPRIGHT)
		_m.block(Vector3(0, 20 + 12.4 * side, 2.4), Vector3(2.2, 1.2, 1.4), 0.3, FigureModel.BRASS)


func _add_cactus() -> void:
	_m.limb(Vector3(0, 0.6, 0), Vector3(0, 5, 0), 3.4, 4.4, Color(0.62, 0.30, 0.18), Finish.LEATHER)
	_m.disc(Vector3(0, 7.6, 0), 4.9, 0.9, 0.4, Color(0.68, 0.34, 0.20), Finish.LEATHER)
	_m.limb(Vector3(0, 8, 0), Vector3(0, 21, 0), 3.4, 3.0, _color, Finish.LEATHER)
	_m.limb(Vector3(0, 13, 0), Vector3(6, 14.5, 0), 1.6, 1.6, _color, Finish.LEATHER, Join.SOFT, 1.0)
	_m.limb(Vector3(6, 14.5, 0), Vector3(6, 19, 0), 1.6, 1.4, _color, Finish.LEATHER, Join.SOFT, 1.0)
	_m.limb(Vector3(0, 11, 0), Vector3(-5.5, 12, 0.6), 1.5, 1.5, _color, Finish.LEATHER, Join.SOFT, 1.0)
	_m.limb(Vector3(-5.5, 12, 0.6), Vector3(-5.5, 15.5, 0.6), 1.5, 1.2, _color, Finish.LEATHER, Join.SOFT, 1.0)
	for i: int in 26:
		var turn: float = i * 2.4
		var at: Vector3 = Vector3(cos(turn) * 3.2, 9.4 + i * 0.52, sin(turn) * 3.2)
		_m.limb(at, at + Vector3(cos(turn), 0.3, sin(turn)) * 1.3, 0.16, 0.08, FigureModel.LINEN, Finish.SHELL)
	_m.ball(Vector3(0.6, 24.4, 0.4), Vector3(1.6, 1.1, 1.6), Color(0.86, 0.30, 0.45))


func _add_bell() -> void:
	_m.disc(Vector3(0, 1, 0), 7, 1, 0.4, FigureModel.BLACK)
	_m.ball(Vector3(0, 2, 0), Vector3(6.2, 5.4, 6.2), _color, Finish.METAL)
	_m.block(Vector3(0, -4, 0), Vector3(9, 5, 9), 0.1, _color, Finish.METAL, Join.CUT)
	_m.limb(Vector3(0, 7, 0), Vector3(0, 8.6, 0), 0.9, 1.2, FigureModel.STEEL, Finish.METAL)


## Points along +x, cut off behind the wrist. The colour is that of the skin.
func _add_hand() -> void:
	var raw: Color = Color(0.52, 0.09, 0.08)
	_m.limb(Vector3(-15, 6, 0), Vector3(-3, 5.4, 0), 3.0, 2.3, _color, Finish.SKIN)
	_m.ball(Vector3(1.4, 5.2, 0), Vector3(4.0, 2.1, 3.6), _color, Finish.SKIN, Join.SOFT, 1.5)
	_m.limb(Vector3(4, 5.6, 1.6), Vector3(12, 5.2, 1.8), 1.15, 0.9, _color, Finish.SKIN, Join.SOFT, 0.7)
	for i: int in 3:
		var z: float = 0.2 - i * 1.7
		_m.limb(Vector3(4, 5.2, z), Vector3(7, 4.0, z), 1.1, 1.0, _color, Finish.SKIN, Join.SOFT, 0.4)
		_m.limb(Vector3(7, 4.0, z), Vector3(4.4, 2.4, z), 1.0, 0.8, _color, Finish.SKIN, Join.SOFT, 0.3)
	_m.limb(Vector3(-0.6, 5.0, 3.0), Vector3(4.4, 3.6, 4.4), 1.2, 0.9, _color, Finish.SKIN, Join.SOFT, 0.6)
	_m.paint_ball(Vector3(12.6, 5.8, 1.8), Vector3(1.1, 0.8, 0.8), Color(0.86, 0.80, 0.70), Finish.SHELL)
	_m.ball(Vector3(-17, 6, 0), Vector3(1.6, 3.2, 3.2), raw, Finish.SKIN)
	_m.limb(Vector3(-16, 6, 0), Vector3(-20, 6.2, 0), 1.1, 1.3, BONE, Finish.SHELL)


func _add_stamp() -> void:
	_m.block(Vector3(0, 1.6, 0), Vector3(4, 1.4, 2.6), 0.4, _color.darkened(0.2), Finish.WOOD)
	_m.block(Vector3(0, 0.2, 0), Vector3(3.8, 0.5, 2.4), 0.1, Color(0.45, 0.10, 0.10))
	_m.limb(Vector3(0, 2.5, 0), Vector3(0, 7, 0), 1.0, 0.8, _color, Finish.WOOD)
	_m.ball(Vector3(0, 9, 0), Vector3(2.0, 2.2, 2.0), _color, Finish.WOOD, Join.SOFT, 0.8)


func _add_hat() -> void:
	_m.frame = Transform3D(Basis.IDENTITY, Vector3(0, -4, 0)).scaled_local(Vector3.ONE * 1.6)
	PersonModel.dress_head(_m, {"hat": "#" + _color.to_html(false), "hatkind": "brim"})


## A nodding dog without its nod: lies on its side of the world, the head hangs.
func _add_dachshund() -> void:
	_m.limb(Vector3(0, 9, -12), Vector3(0, 9.6, 9), 5.0, 5.4, _color, Finish.HAIR)
	_m.limb(Vector3(0, 12, 11), Vector3(0, 10, 17), 3.0, 2.6, _color, Finish.HAIR, Join.SOFT, 1.5)
	_m.ball(Vector3(0, 7.4, 21), Vector3(3.8, 3.7, 4.2), _color, Finish.HAIR)
	_m.limb(Vector3(0, 6, 23), Vector3(0, 2.6, 29), 2.5, 1.7, _color.lightened(0.08), Finish.HAIR, Join.SOFT, 1.0)
	_m.ball(Vector3(0, 2.6, 30.6), Vector3(1.2, 1.0, 0.9), FigureModel.BLACK, Finish.GLASS)
	_m.ring(Vector3(0, 11, 14.6), 3.4, 0.7, Color(0.65, 0.14, 0.12), Finish.LEATHER, Join.NEW, UPRIGHT)
	_m.limb(Vector3(0, 11, -16), Vector3(2, 15, -23), 1.4, 0.5, _color, Finish.HAIR)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(3.6 * side, 9, 20), Vector3(5.0 * side, 2.6, 21), 1.2, 2.0, _color.darkened(0.3), Finish.HAIR)
		_m.ball(Vector3(1.9 * side, 7.6, 24.2), Vector3(0.8, 0.5, 0.6), FigureModel.BLACK, Finish.GLASS)
		_m.limb(Vector3(4 * side, 6, 7), Vector3(5.4 * side, 1.4, 11), 1.9, 1.6, _color, Finish.HAIR)
		_m.limb(Vector3(4 * side, 6, -11), Vector3(5.4 * side, 1.4, -8), 2.1, 1.6, _color, Finish.HAIR)


func _add_crate() -> void:
	_m.block(Vector3(0, 8, 0), Vector3(12, 8, 9), 0.5, _color, Finish.WOOD)
	for i: int in 3:
		_m.paint_block(Vector3(0, 3 + i * 5.2, 0), Vector3(20, 0.35, 20), _color.darkened(0.55), Finish.WOOD)
	for side: float in [-1.0, 1.0]:
		_m.block(Vector3(10.4 * side, 8, 9.2), Vector3(1.4, 7.8, 0.5), 0.2, _color.lightened(0.1), Finish.WOOD)


## An old telephone receiver standing on end.
func _add_receiver() -> void:
	_m.limb(Vector3(0, 3, 0), Vector3(0, 17, 0), 1.6, 1.6, _color, Finish.SHELL)
	for y: float in [2.0, 18.0]:
		_m.ball(Vector3(0, y, 2.0), Vector3(2.8, 2.6, 2.6), _color, Finish.SHELL, Join.SOFT, 1.0)


func _add_clipboard() -> void:
	_m.block(Vector3(0, 8, 0), Vector3(5.6, 8, 0.5), 0.3, FigureModel.WOOD, Finish.WOOD)
	_m.block(Vector3(0, 7.4, 0.6), Vector3(4.8, 6.8, 0.2), 0.05, FigureModel.LINEN, Finish.CLOTH)
	_m.block(Vector3(0, 15.4, 0.8), Vector3(2.4, 1.0, 0.7), 0.3, FigureModel.STEEL)
	for i: int in 5:
		_m.paint_block(Vector3(0, 12 - i * 2.2, 1), Vector3(3.8, 0.2, 1), FigureModel.BLACK)


func _add_lantern() -> void:
	_m.disc(Vector3(0, 1.4, 0), 4.4, 1.4, 0.4, _color)
	_m.limb(Vector3(0, 4.6, 0), Vector3(0, 9.4, 0), 2.6, 2.6, Color(1.0, 0.76, 0.36), Finish.GLOW)
	_m.disc(Vector3(0, 13, 0), 3.8, 1.0, 0.4, _color)
	_m.ball(Vector3(0, 14.4, 0), Vector3(2.6, 1.8, 2.6), _color, Finish.METAL)
	_m.ring(Vector3(0, 17.4, 0), 2.8, 0.35, _color, Finish.METAL, Join.NEW, UPRIGHT)
	for i: int in 4:
		var way: Vector3 = Basis(Vector3.UP, i * PI / 2.0 + 0.6) * Vector3(0, 0, 3.5)
		_m.limb(way + Vector3(0, 2, 0), way + Vector3(0, 12.4, 0), 0.35, 0.35, _color, Finish.METAL)


## An office chair for people with a pension.
func _add_chair() -> void:
	_m.block(Vector3(0, 14, 0), Vector3(8, 2.2, 8), 1.8, _color, Finish.LEATHER)
	_m.block(Vector3(0, 28, -7), Vector3(7.4, 11, 1.8), 1.6, _color, Finish.LEATHER, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.12))
	_m.limb(Vector3(0, 12, 0), Vector3(0, 4, 0), 1.2, 1.2, FigureModel.STEEL, Finish.METAL)
	for i: int in 5:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 5.0) * Vector3(0, 0, 9)
		_m.limb(Vector3(0, 4, 0), way + Vector3(0, 2.4, 0), 1.0, 0.8, FigureModel.STEEL, Finish.METAL)
		_m.ball(way + Vector3(0, 1.2, 0), Vector3.ONE * 1.2, FigureModel.BLACK, Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(8.6 * side, 20, -5), Vector3(8.6 * side, 20, 5), 1.1, 1.1, FigureModel.BLACK, Finish.LEATHER)
		_m.limb(Vector3(8.6 * side, 20, 0), Vector3(7.6 * side, 14, 0), 0.7, 0.7, FigureModel.STEEL, Finish.METAL)


func _add_bowl() -> void:
	_m.ball(Vector3(0, 5, 0), Vector3(7, 5, 7), _color, Finish.SHELL)
	_m.block(Vector3(0, 9.6, 0), Vector3(9, 4, 9), 0.1, _color, Finish.SHELL, Join.CUT)
	for i: int in 9:
		var turn: float = i * 2.4
		_m.limb(Vector3(cos(turn) * 4, 5.6, sin(turn) * 4), Vector3(cos(turn + 1.4) * 3, 7.0 + i % 3 * 0.5, sin(turn + 1.4) * 3), 0.6, 0.5, Color(0.90, 0.76, 0.40), Finish.SKIN)


## The Ulm Sparrow with its straw, cast in metal.
func _add_sparrow() -> void:
	_m.ball(Vector3(0, 10, 0), Vector3(6, 6, 8), _color, Finish.METAL)
	_m.ball(Vector3(0, 17, 5), Vector3(4, 3.8, 4.2), _color, Finish.METAL, Join.SOFT, 1.5)
	_m.limb(Vector3(0, 17, 8), Vector3(0, 16.4, 12), 1.5, 0.3, _color.darkened(0.2), Finish.METAL)
	_m.limb(Vector3(0, 11, -6), Vector3(0, 13.4, -16), 2.6, 1.2, _color, Finish.METAL, Join.NEW)
	_m.limb(Vector3(-1, 16.4, 11.4), Vector3(9, 17, 13), 0.4, 0.4, FigureModel.BRASS, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(5 * side, 10.6, -2), Vector3(2.0, 4, 7), _color.darkened(0.12), Finish.METAL)
		_m.ball(Vector3(2.6 * side, 18, 7.6), Vector3.ONE * 0.8, FigureModel.BLACK, Finish.GLASS)
		_m.limb(Vector3(2 * side, 5, 0), Vector3(2.2 * side, 0.6, 1), 0.6, 0.6, _color, Finish.METAL)


## A robot of 2071 that holds a door open for good.
func _add_robot() -> void:
	var dark: Color = Color(0.13, 0.14, 0.16)
	_m.ball(Vector3(0, 31, 0), Vector3(5.6, 6.6, 3.6), _color, Finish.SHELL)
	_m.ball(Vector3(0, 23, 0), Vector3(4.0, 4.0, 2.8), dark, Finish.SHELL, Join.SOFT, 1.5)
	_m.ball(Vector3(1.0, 43, 2.0), Vector3(3.4, 4.2, 3.6), _color, Finish.SHELL, Join.NEW, 0.0, Basis(Vector3.RIGHT, 0.5))
	_m.paint_ball(Vector3(1.0, 42, 5.4), Vector3(2.9, 3.4, 2.4), dark, Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(6.6 * side, 35, 0), Vector3.ONE * 2.2, dark, Finish.SHELL)
		var hand: Vector3 = Vector3(7.4, 20, 1) if side > 0.0 else Vector3(-13, 33, 6)
		var elbow: Vector3 = (Vector3(6.6 * side, 35, 0) + hand) / 2.0 + Vector3(0.6 * side, -2, -1.6)
		_m.limb(Vector3(6.6 * side, 35, 0), elbow, 1.8, 1.5, _color, Finish.SHELL)
		_m.limb(elbow, hand, 1.5, 1.2, _color, Finish.SHELL)
		_m.ball(hand, Vector3(1.4, 1.8, 1.2), dark, Finish.SHELL)
		_m.limb(Vector3(2.6 * side, 20, 0), Vector3(3 * side, 11, 1.4), 2.3, 1.9, _color, Finish.SHELL)
		_m.limb(Vector3(3 * side, 11, 1.4), Vector3(3 * side, 2, 0), 1.9, 1.5, _color, Finish.SHELL)
		_m.ball(Vector3(3 * side, 1.4, 1.6), Vector3(1.8, 1.4, 3.2), dark, Finish.SHELL)
