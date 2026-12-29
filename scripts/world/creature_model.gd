class_name CreatureModel
extends RefCounted

## Builds machines and animals as solid models. All of them look along +z.
## "pose" may hold "walk" as an angle, "strike" 1 or 2 for the two pictures of an attack and
## "idle" as an angle for breathing, nodding and turning parts.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
const KINDS: Array[String] = [
	"vacuum", "drone", "pigeon", "guard", "walker", "sweeper", "desk", "clerk", "kiosk", "delegate", "dog", "sparrow",
	"boar", "mower", "diver", "nymph", "mortar", "android", "webbi", "penguin", "croc", "silverfish",
	"olm", "brain", "dough", "merged", "catfish", "organ", "builder",
]
const UPRIGHT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const DARK: Color = Color(0.20, 0.21, 0.23)
const TEAL: Color = Color(0.13, 0.50, 0.48)
const IVORY: Color = Color(0.90, 0.86, 0.72)
const PAPER: Color = Color(0.93, 0.92, 0.88)

var _m: FigureModel = FigureModel.new()
var _look: Dictionary = {}
var _pose: Dictionary = {}
var _color: Color = Color.WHITE
var _angry: bool = false
var _walk: float = 0.0
var _idle: float = 0.0
var _hit: float = 0.0
var _walking: bool = false


static func build(look: Dictionary, pose: Dictionary = {}, is_hostile: bool = false) -> FigureModel:
	var made: CreatureModel = CreatureModel.new()
	made._look = look
	made._pose = pose
	made._color = PersonModel.color_of(look, "color", "#6c6c73")
	made._angry = is_hostile
	made._walking = pose.has("walk")
	made._walk = float(pose.get("walk", 0.0))
	made._idle = float(pose.get("idle", 0.0))
	made._hit = [0.0, 1.0, 0.45][int(pose.get("strike", 0))]
	made._m.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * float(look.get("size", 1.0))), Vector3.ZERO)
	if pose.has("fall"):
		var share: float = float(pose["fall"])
		made._m.frame = Transform3D(Basis(Vector3.BACK, PI * 0.5 * share), Vector3(0, 4.5 * share, 0)) * made._m.frame
	made._add(str(look.get("kind", "")))
	return made._m


func _add(kind: String) -> void:
	match kind:
		"vacuum": _add_vacuum()
		"drone": _add_drone()
		"pigeon": _add_pigeon()
		"guard": _add_guard()
		"walker": _add_walker()
		"sweeper": _add_sweeper()
		"desk": _add_desk()
		"clerk": _add_clerk()
		"kiosk": _add_kiosk()
		"delegate": _add_delegate()
		"dog": _add_dog()
		"sparrow": _add_sparrow()
		"boar": _add_boar()
		"mower": _add_mower()
		"diver": _add_diver()
		"nymph": _add_nymph()
		"mortar": _add_mortar()
		"android": _add_android()
		"webbi": _add_webbi()
		"penguin": _add_penguin()
		"croc": _add_croc()
		"silverfish": _add_silverfish()
		"olm": _add_olm()
		"brain": _add_brain()
		"dough": _add_dough()
		"merged": _add_merged()
		"catfish": _add_catfish()
		"organ": _add_organ()
		"builder": _add_builder()


# --- Shared parts -------------------------------------------------------------

func _stride(shift: float = 0.0) -> float:
	return sin(_walk + shift) if _walking else 0.0


func _lift(shift: float = 0.0) -> float:
	return maxf(0.0, cos(_walk + shift)) if _walking else 0.0


func _glow() -> Color:
	return Color(1.0, 0.25, 0.14) if _angry else Color(0.45, 0.95, 0.65)


func _eye(at: Vector3, radius: float, out: Vector3 = Vector3(0, 0, 1)) -> void:
	_m.ball(at - out * radius * 0.4, Vector3.ONE * radius * 1.35, FigureModel.BLACK, Finish.GLASS)
	_m.ball(at, Vector3.ONE * radius, _glow(), Finish.GLOW)


## Small dark animal eye with a glint of light.
func _bead(at: Vector3, radius: float, out: Vector3) -> void:
	_m.ball(at, Vector3.ONE * radius, Color(1.0, 0.25, 0.14) if _angry else FigureModel.BLACK, Finish.GLOW if _angry else Finish.GLASS)
	_m.mark(at + out * radius, out, Vector2.ONE, _glow() if _angry else FigureModel.BLACK)


func _leg(hip: Vector3, foot: Vector3, thick: float, thin: float, bend: Vector3, color: Color, finish: Finish) -> void:
	var knee: Vector3 = (hip + foot) / 2.0 + bend
	_m.limb(hip, knee, thick, lerpf(thick, thin, 0.6), color, finish)
	_m.limb(knee, foot, lerpf(thick, thin, 0.6), thin, color, finish, Join.SOFT, 0.5)


func _wheel(at: Vector3, radius: float, half: float) -> void:
	var side: Basis = Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1))
	_m.disc(at, radius, half, 0.5, FigureModel.RUBBER, Finish.LEATHER, Join.NEW, side)
	_m.disc(at, radius * 0.5, half + 0.3, 0.2, FigureModel.STEEL, Finish.METAL, Join.NEW, side)


# --- Machines -----------------------------------------------------------------

func _add_vacuum() -> void:
	_m.disc(Vector3(0, 3.4, 0), 11.5, 2.4, 1.2, _color, Finish.SHELL)
	_m.paint_block(Vector3(0, 1.0, 0), Vector3(20, 1.4, 20), DARK, Finish.SHELL)
	_m.paint_block(Vector3(0, 3.6, 11), Vector3(7, 1.0, 4), FigureModel.BLACK, Finish.GLASS)
	_m.disc(Vector3(0, 6.2, -1.0), 5.0, 0.6, 0.4, _color.lightened(0.2), Finish.SHELL)
	_m.disc(Vector3(0, 7.0, -1.0), 1.6, 0.4, 0.2, _glow(), Finish.GLOW)
	_eye(Vector3(-2.6, 4.0, 11.0), 1.1)
	_eye(Vector3(2.6, 4.0, 11.0), 1.1)
	# Somebody gave it a knife. Nobody asked it to give the knife back.
	var hand: Vector3 = Vector3(8.0 - _hit * 3.0, 14.0 - _hit * 5.0 + sin(_idle) * 0.6, 4.0 + _hit * 11.0)
	_m.limb(Vector3(7, 5, 0), Vector3(10, 11, -1), 0.9, 0.8, FigureModel.STEEL, Finish.METAL)
	_m.limb(Vector3(10, 11, -1), hand, 0.8, 0.7, FigureModel.STEEL, Finish.METAL)
	_m.limb(hand, hand + Vector3(-0.3, 0.2, 2.6), 0.9, 0.8, FigureModel.BLACK, Finish.SHELL)
	_m.block(hand + Vector3(-0.6, 0.5, 6.6), Vector3(0.35, 1.2, 4.2), 0.2, FigureModel.STEEL.lightened(0.2), Finish.METAL)
	_m.paint_ball(hand + Vector3(-0.6, 0.5, 9.5), Vector3(1.5, 1.6, 2.4), FigureModel.BLOOD)


func _add_drone() -> void:
	_m.frame = _m.frame.translated_local(Vector3(0, 38.0 + sin(_idle) * 1.6 - _hit * 4.0, _hit * 3.0))
	_m.ball(Vector3.ZERO, Vector3(7.4, 5.8, 8.0), _color, Finish.METAL)
	_m.paint_block(Vector3(0, -1.0, 0), Vector3(12, 0.6, 12), DARK, Finish.METAL)
	_m.ball(Vector3(0, 3.4, -1.5), Vector3(4.6, 3.6, 5.2), _color.lightened(0.18), Finish.SHELL, Join.SOFT, 1.0)
	_eye(Vector3(0, 0.6, 7.6), 2.2)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var tip: Vector3 = Vector3(13.0 * x, 3.0, 9.0 * z)
			_m.limb(Vector3(5.0 * x, 1.0, 3.6 * z), tip, 1.3, 0.8, DARK, Finish.METAL)
			_m.disc(tip + Vector3(0, 1.4, 0), 1.2, 1.0, 0.3, FigureModel.STEEL, Finish.METAL)
			var turn: Basis = Basis(Vector3.UP, _idle * 1.5 + x + z * 0.6)
			_m.block(tip + Vector3(0, 2.8, 0), Vector3(6.0, 0.25, 0.8), 0.2, Color(0.80, 0.84, 0.88), Finish.SHELL, Join.NEW, 0.0, turn)
	_m.block(Vector3(0, -9.2, 0), Vector3(5.6, 3.6, 4.6), 0.4, Color(0.66, 0.50, 0.31), Finish.CLOTH)
	_m.paint_block(Vector3(0, -9.2, 0), Vector3(0.9, 9, 9), Color(0.86, 0.78, 0.58), Finish.SHELL)
	_m.paint_block(Vector3(3.2, -8.0, 5), Vector3(1.4, 1.1, 2), PAPER)
	for x: float in [-1.0, 1.0]:
		_m.limb(Vector3(4.5 * x, -3.5, 0), Vector3(5.8 * x, -9.0, 0), 0.6, 0.5, DARK, Finish.METAL)


func _add_guard() -> void:
	var step: float = _stride()
	var bob: float = absf(_lift(PI / 2.0)) * 0.6 + sin(_idle) * 0.3
	for side: float in [-1.0, 1.0]:
		var foot: Vector3 = Vector3(4.4 * side, 2.6 + _lift(0.0 if side > 0.0 else PI) * 2.0, step * side * 5.5)
		_leg(Vector3(3.6 * side, 19, 0), foot, 2.7, 2.1, Vector3(0.6 * side, 0.4, 1.6), DARK, Finish.METAL)
		_m.ball((Vector3(3.6 * side, 19, 0) + foot) / 2.0 + Vector3(0.6 * side, 0.6, 2.4), Vector3(2.5, 2.7, 2.2), _color, Finish.METAL)
		_m.block(foot + Vector3(0, -1.0, 1.4), Vector3(2.6, 1.5, 4.2), 0.8, _color.darkened(0.3), Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, bob, 0))
	_m.ball(Vector3(0, 20.4, 0), Vector3(6.0, 3.0, 4.4), DARK, Finish.METAL)
	_m.block(Vector3(0, 29.2, 0), Vector3(8.4, 7.0, 5.0), 2.6, _color, Finish.METAL)
	_m.block(Vector3(0, 35.4, 0), Vector3(10.6, 2.6, 5.2), 2.2, _color, Finish.METAL, Join.SOFT, 2.0)
	_m.paint_block(Vector3(0, 30.0, 6), Vector3(4.4, 5.0, 2.8), _color.darkened(0.35), Finish.METAL)
	# Dressed for a visit at the customer's.
	_m.block(Vector3(0, 33.8, 5.4), Vector3(1.3, 1.1, 0.5), 0.3, Color(0.62, 0.14, 0.12), Finish.CLOTH)
	_m.limb(Vector3(0, 32.4, 5.4), Vector3(0, 25.4, 5.6), 0.8, 1.5, Color(0.62, 0.14, 0.12), Finish.CLOTH)
	_m.block(Vector3(5.0, 32.0, 5.2), Vector3(1.9, 1.2, 0.3), 0.1, PAPER, Finish.SHELL)
	_m.limb(Vector3(0, 37, 0), Vector3(0, 40, 0), 2.0, 2.0, DARK, Finish.METAL)
	_m.block(Vector3(0, 43.6, 0.4), Vector3(5.0, 4.2, 4.6), 1.5, _color.lightened(0.14), Finish.METAL)
	_m.paint_block(Vector3(0, 44.0, 5), Vector3(4.0, 1.4, 2.4), FigureModel.BLACK, Finish.GLASS)
	_m.paint_block(Vector3(0, 41.2, 5), Vector3(2.6, 0.4, 2.4), FigureModel.BLACK, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		_eye(Vector3(1.9 * side, 44.0, 4.8), 0.9)
	_m.limb(Vector3(-4.4, 47, -1), Vector3(-5.2, 53, -1.6), 0.4, 0.3, FigureModel.STEEL, Finish.METAL)
	var hand: Vector3 = Vector3(12.4, 30.0, 9.0 - _hit * 2.4)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(11.4 * side, 35.4, 0), Vector3(3.6, 3.4, 3.8), _color.lightened(0.05), Finish.METAL)
	_m.limb(Vector3(11.8, 34, 0), Vector3(13.4, 28.6, 2.0), 2.0, 1.8, DARK, Finish.METAL)
	_m.limb(Vector3(13.4, 28.6, 2.0), hand, 2.4, 2.0, _color, Finish.METAL)
	_m.limb(hand, hand + Vector3(0, 0, 6.5), 1.3, 1.1, FigureModel.STEEL, Finish.METAL)
	_m.ball(hand + Vector3(0, 0, 6.8), Vector3.ONE * (0.8 + _hit), Color(1.0, 0.62, 0.35) if _hit > 0.0 else FigureModel.BLACK, Finish.GLOW if _hit > 0.0 else Finish.METAL)
	var other: Vector3 = Vector3(-13.0, 22.4, 1.0 - step * 4.0)
	_m.limb(Vector3(-11.8, 34, 0), Vector3(-13.6, 28.0, -1.4), 2.0, 1.8, DARK, Finish.METAL)
	_m.limb(Vector3(-13.6, 28.0, -1.4), other, 2.3, 1.7, _color, Finish.METAL)
	_m.block(other + Vector3(0, -4.4, 0), Vector3(0.9, 3.2, 4.6), 0.4, Color(0.34, 0.22, 0.14), Finish.LEATHER)


func _add_walker() -> void:
	var bob: float = sin(_idle) * 0.6
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var shift: float = 0.0 if x * z > 0.0 else PI
			var knee: Vector3 = Vector3(15.0 * x, 28.0 + bob, 9.0 * z)
			var foot: Vector3 = Vector3(17.0 * x, 1.4 + _lift(shift) * 3.0, 12.0 * z + _stride(shift) * 5.0)
			_m.limb(Vector3(6.0 * x, 22.0 + bob, 5.0 * z), knee, 2.0, 1.7, DARK, Finish.METAL)
			_m.ball(knee, Vector3.ONE * 2.3, _color, Finish.METAL)
			_m.limb(knee, foot, 1.6, 0.9, FigureModel.DARK_STEEL, Finish.METAL)
			_m.disc(foot + Vector3(0, -0.6, 0), 2.4, 0.7, 0.4, FigureModel.RUBBER, Finish.LEATHER)
	_m.frame = _m.frame.translated_local(Vector3(0, bob, 0))
	_m.block(Vector3(0, 27.0, 0), Vector3(9.4, 8.4, 8.6), 1.8, _color, Finish.METAL)
	_m.paint_block(Vector3(0, 20.4, 0), Vector3(14, 1.0, 14), DARK, Finish.METAL)
	_m.disc(Vector3(0, 36.4, -2.0), 4.4, 1.6, 0.5, _color.darkened(0.2), Finish.METAL)
	_m.limb(Vector3(-6, 35, -5), Vector3(-6, 44, -5), 0.5, 0.4, FigureModel.STEEL, Finish.METAL)
	_m.ball(Vector3(-6, 44.6, -5), Vector3.ONE * 1.1, Color(1.0, 0.55, 0.15), Finish.GLOW)
	_m.block(Vector3(-3.6, 26.0, 8.7), Vector3(3.6, 4.6, 0.3), 0.1, PAPER, Finish.CLOTH)
	_m.paint_block(Vector3(-3.6, 28.6, 9), Vector3(2.8, 0.7, 1), Color(0.70, 0.12, 0.10))
	for i: int in 3:
		_m.paint_block(Vector3(-3.6, 26.4 - i * 1.6, 9), Vector3(2.6, 0.3, 1), DARK)
	_eye(Vector3(4.4, 30.0, 8.6), 2.0)
	# The stamp of the last reminder.
	var elbow: Vector3 = Vector3(6.0, 41.0 - _hit * 6.0, 9.0)
	var ram: Vector3 = Vector3(4.0, 31.0 - _hit * 15.0, 17.0 + _hit * 5.0)
	_m.limb(Vector3(7, 33, 2), elbow, 2.0, 1.7, DARK, Finish.METAL)
	_m.limb(elbow, ram, 1.7, 1.5, FigureModel.STEEL, Finish.METAL)
	_m.disc(ram + Vector3(0, -1.8, 0), 4.0, 2.0, 0.7, Color(0.56, 0.12, 0.10), Finish.SHELL)
	_m.paint_block(ram + Vector3(0, -3.8, 0), Vector3(6, 0.7, 6), FigureModel.BLACK, Finish.CLOTH)


func _add_sweeper() -> void:
	var hop: float = sin(_idle * 2.0) * 0.3
	for side: float in [-1.0, 1.0]:
		_wheel(Vector3(9.6 * side, 3.8, -5), 3.8, 1.5)
		_m.disc(Vector3(7.0 * side, 1.8, 10.0), 5.4, 1.3, 0.8, Color(0.60, 0.48, 0.24), Finish.HAIR)
		for i: int in 4:
			var way: Vector3 = Basis(Vector3.UP, _idle * side + i * PI / 2.0) * Vector3(5.6, -0.6, 0)
			_m.limb(Vector3(7.0 * side, 2.2, 10.0) + way * 0.4, Vector3(7.0 * side, 1.8, 10.0) + way, 0.9, 0.7, Color(0.42, 0.33, 0.16), Finish.HAIR)
		_m.disc(Vector3(7.0 * side, 3.6, 10.0), 1.9, 0.8, 0.3, DARK, Finish.METAL)
	_m.block(Vector3(0, 6.0, 0), Vector3(9.0, 2.6, 10.0), 0.9, DARK, Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, hop, 0))
	_m.block(Vector3(0, 24.4, -1.0), Vector3(9.0, 16.2, 8.4), 2.4, _color, Finish.METAL)
	_m.paint_block(Vector3(0, 12.4, 0), Vector3(14, 1.6, 14), PAPER, Finish.METAL)
	for i: int in 5:
		_m.paint_block(Vector3(-8.0 + i * 4.0, 12.4, 0), Vector3(1.0, 1.7, 14), Color(0.70, 0.14, 0.12), Finish.METAL)
	_m.block(Vector3(0, 31.6, 7.0), Vector3(6.8, 4.6, 0.8), 0.6, FigureModel.BLACK, Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_eye(Vector3(2.8 * side, 32.4, 7.9), 1.3)
	for i: int in 5:
		_m.ball(Vector3(-3.0 + i * 1.5, 29.4 + absf(i - 2.0) * (-0.4 if _angry else 0.45), 7.9), Vector3.ONE * 0.45, _glow(), Finish.GLOW)
	for i: int in 4:
		_m.paint_block(Vector3(0, 18.0 + i * 1.8, 8), Vector3(4.6, 0.4, 3), DARK, Finish.METAL)
	_m.disc(Vector3(0, 41.6, -1.0), 2.8, 1.0, 0.3, DARK, Finish.METAL)
	_m.ball(Vector3(0, 43.6, -1.0), Vector3(2.4, 2.6, 2.4), Color(1.0, 0.66, 0.16) if sin(_idle) > -0.1 else Color(0.50, 0.28, 0.06), Finish.GLOW if sin(_idle) > -0.1 else Finish.GLASS)
	_m.limb(Vector3(-8.4, 34, -6), Vector3(-9.4, 46, -7), 1.4, 1.4, FigureModel.STEEL, Finish.METAL)
	var hose: Vector3 = Vector3(13.0, 15.0 + _hit * 10.0, 9.0 + _hit * 7.0)
	_m.limb(Vector3(8.6, 31, 0), Vector3(15.0, 25.0, 3.0), 2.2, 2.0, FigureModel.RUBBER, Finish.LEATHER)
	_m.limb(Vector3(15.0, 25.0, 3.0), hose, 2.0, 1.8, FigureModel.RUBBER, Finish.LEATHER, Join.SOFT, 0.7)
	_m.limb(hose, hose + Vector3(-0.5, -1.0, 4.4), 1.8, 3.0, DARK, Finish.METAL)


func _add_desk() -> void:
	var metal: Color = Color(0.62, 0.62, 0.60)
	_m.block(Vector3(0, 8.0, 0), Vector3(14.6, 8.0, 7.6), 0.9, metal, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		_m.paint_block(Vector3(7.4 * side, 9.6, 8), Vector3(5.8, 0.35, 2), DARK, Finish.METAL)
		_m.block(Vector3(7.4 * side, 12.4, 7.8), Vector3(1.8, 0.5, 0.5), 0.2, FigureModel.BRASS, Finish.METAL)
		_m.block(Vector3(7.4 * side, 6.2, 7.8), Vector3(1.8, 0.5, 0.5), 0.2, FigureModel.BRASS, Finish.METAL)
	_m.block(Vector3(0, 16.8, 0), Vector3(16.2, 0.9, 8.8), 0.5, FigureModel.WOOD, Finish.WOOD)
	_m.block(Vector3(0, 18.4, 4.4), Vector3(6.4, 0.7, 2.4), 0.4, _color.darkened(0.15), Finish.SHELL)
	_m.block(Vector3(11.6, 18.8, 2.6), Vector3(3.0, 1.0, 3.8), 0.2, PAPER, Finish.CLOTH)
	_m.disc(Vector3(-11.8, 19.4, 3.6), 1.8, 1.9, 0.4, Color(0.70, 0.18, 0.14), Finish.SHELL)
	_m.disc(Vector3(0, 18.4, -2), 5.0, 0.7, 0.4, DARK, Finish.METAL)
	_m.limb(Vector3(0, 18, -2), Vector3(0, 28, -2), 1.8, 1.6, DARK, Finish.METAL)
	var nod: float = sin(_idle) * 0.04 + _hit * 0.22
	_m.frame = _m.frame.translated_local(Vector3(0, 38.6, -1.0 + _hit * 4.0)).rotated_local(Vector3.RIGHT, -0.12 + nod)
	_m.block(Vector3.ZERO, Vector3(14.4, 11.0, 4.6), 2.2, _color, Finish.SHELL)
	_m.block(Vector3(0, 0, -5.0), Vector3(9.0, 7.6, 4.0), 2.4, _color.darkened(0.1), Finish.SHELL, Join.SOFT, 2.0)
	_m.block(Vector3(0, 1.0, 5.0), Vector3(12.0, 8.0, 2.0), 1.6, _color, Finish.SHELL, Join.CUT, 0.4)
	_m.block(Vector3(0, 1.0, 3.6), Vector3(11.8, 7.8, 0.8), 0.7, Color(0.05, 0.10, 0.11), Finish.GLASS)
	_m.ball(Vector3(11.6, -9.0, 4.5), Vector3.ONE * 0.7, _glow(), Finish.GLOW)
	var glow: Color = Color(1.0, 0.35, 0.25) if _angry else Color(0.45, 0.95, 0.80)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(4.6 * side, 2.4, 4.5), Vector3(4.6 * side, 4.4, 4.5), 1.1, 1.1, glow, Finish.GLOW)
		if _angry:
			_m.limb(Vector3(2.8 * side, 6.0, 4.5), Vector3(6.6 * side, 7.4, 4.5), 0.5, 0.5, glow, Finish.GLOW)
	var bend: float = -0.08 if _angry else 0.08
	for i: int in 6:
		var x: float = (i - 3) * 1.8
		var next: float = x + 1.8
		_m.limb(Vector3(x, -3.4 + x * x * bend, 4.6), Vector3(next, -3.4 + next * next * bend, 4.6), 0.75, 0.75, glow, Finish.GLOW)
	if float(_pose.get("mouth", 0.0)) > 0.0:
		_m.ball(Vector3(0, -2.8, 4.6), Vector3(3.0, 0.6 + 1.4 * float(_pose["mouth"]), 0.6), glow, Finish.GLOW)


func _add_clerk() -> void:
	_m.block(Vector3(0, 15.6, 0), Vector3(8.6, 15.6, 8.0), 0.9, _color, Finish.METAL)
	for i: int in 4:
		_m.paint_block(Vector3(0, 7.8 * i, 8), Vector3(12, 0.35, 3), DARK, Finish.METAL)
		_m.block(Vector3(0, 4.6 + i * 7.6, 8.2), Vector3(2.0, 0.6, 0.6), 0.2, FigureModel.BRASS, Finish.METAL)
		_m.block(Vector3(0, 6.6 + i * 7.6 - 0.2, 8.1), Vector3(2.6, 0.7, 0.2), 0.1, PAPER, Finish.CLOTH)
	_m.block(Vector3(0.6, 24.6, 10.0 + _hit * 3.0), Vector3(7.6, 2.8, 2.6 + _hit * 3.0), 0.4, _color.lightened(0.08), Finish.METAL)
	_m.block(Vector3(0.6, 27.8, 10.4 + _hit * 3.0), Vector3(6.6, 1.4, 1.6), 0.1, PAPER, Finish.CLOTH)
	_m.limb(Vector3(0, 31, 0), Vector3(0, 35, 0), 2.2, 2.0, DARK, Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, 39.6 + sin(_idle) * 0.4, 0.6))
	_m.block(Vector3.ZERO, Vector3(7.8, 5.8, 6.0), 1.8, _color.lightened(0.2), Finish.METAL)
	_m.paint_block(Vector3(0, 0.6, 6), Vector3(6.2, 2.6, 2.4), FigureModel.BLACK, Finish.GLASS)
	_m.paint_block(Vector3(0, -3.6, 6), Vector3(3.0, 0.4, 2.4), FigureModel.BLACK, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		_eye(Vector3(3.0 * side, 0.6, 6.1), 1.3)
	_m.block(Vector3(0, 4.0, 7.6), Vector3(7.0, 0.35, 3.0), 0.3, Color(0.14, 0.42, 0.24), Finish.GLASS)
	_m.ring(Vector3(0, 4.2, -0.2), 7.2, 0.7, FigureModel.BLACK, Finish.LEATHER)
	for side: float in [-1.0, 1.0]:
		var shoulder: Vector3 = Vector3(8.8 * side, -11.6, 0)
		var elbow: Vector3 = Vector3(13.6 * side, -17.6, 2.0)
		var hand: Vector3 = Vector3(11.6 * side, -21.0 + _hit * 11.0 + sin(_idle + side) * 0.8, 10.0 + _hit * 4.0)
		_m.limb(shoulder, elbow, 2.0, 1.8, FigureModel.BLACK, Finish.CLOTH)
		_m.limb(elbow, hand, 2.1, 1.8, FigureModel.BLACK, Finish.CLOTH)
		_m.ball(hand, Vector3.ONE * 1.8, FigureModel.STEEL, Finish.METAL)
		_m.limb(hand + Vector3(0, 0.6, 0.6), hand + Vector3(0, -2.4, 1.2), 0.9, 0.9, FigureModel.WOOD, Finish.WOOD)
		_m.disc(hand + Vector3(0, -3.6, 1.4), 1.9, 0.9, 0.3, Color(0.56, 0.14, 0.12), Finish.SHELL)


## A bust on a coin machine. The hair is still growing.
func _add_kiosk() -> void:
	_m.block(Vector3(0, 16.0, 0), Vector3(8.4, 16.0, 7.6), 1.4, _color, Finish.METAL)
	_m.paint_block(Vector3(0, 31.0, 0), Vector3(12, 1.0, 12), FigureModel.BRASS, Finish.METAL)
	_m.paint_block(Vector3(0, 1.0, 0), Vector3(12, 1.4, 12), DARK, Finish.METAL)
	_m.block(Vector3(0, 21.4, 7.6), Vector3(5.6, 4.4, 0.6), 0.4, Color(0.06, 0.12, 0.12), Finish.GLASS)
	for i: int in 3:
		_m.limb(Vector3(-3.8, 23.4 - i * 1.9, 8.3), Vector3(1.0 + (i * 2) % 3, 23.4 - i * 1.9, 8.3), 0.4, 0.4, _glow(), Finish.GLOW)
	_m.block(Vector3(3.0, 13.4, 7.8), Vector3(1.8, 1.8, 0.4), 0.2, FigureModel.STEEL, Finish.METAL)
	_m.paint_block(Vector3(3.0, 13.4, 8), Vector3(0.3, 1.2, 1), FigureModel.BLACK)
	_m.block(Vector3(-2.6, 8.0, 7.8), Vector3(3.2, 2.0, 0.6), 0.3, DARK, Finish.METAL)
	var skin: Color = Color(0.88, 0.70, 0.56)
	_m.frame = _m.frame.translated_local(Vector3(0, 32.0 + sin(_idle) * 0.3, 0))
	_m.ball(Vector3(0, 1.6, 0), Vector3(7.2, 3.6, 4.8), Color(0.36, 0.34, 0.38), Finish.CLOTH)
	_m.limb(Vector3(0, 3, 0), Vector3(0, 7, 0.4), 2.4, 2.2, skin, Finish.SKIN)
	_m.ball(Vector3(0, 12.0, 0.4), Vector3(5.2, 6.2, 5.6), skin, Finish.SKIN)
	var head: int = _m.group()
	_m.ball(Vector3(0, 8.4, 1.8), Vector3(4.0, 3.6, 4.2), skin, Finish.SKIN, Join.SOFT, 1.6)
	_m.limb(Vector3(0, 13.0, 5.6), Vector3(0, 10.4, 7.0), 0.7, 1.4, skin, Finish.SKIN, Join.SOFT, 0.7)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(2.2 * side, 12.4, 6.0), Vector3(1.3, 1.0, 1.0), skin, Finish.SKIN, Join.CUT, 0.5)
		_m.paint_ball(Vector3(2.2 * side, 12.2, 5.0), Vector3(1.5, 0.95, 2.4), PAPER, Finish.SHELL)
		_m.paint_ball(Vector3(2.2 * side, 12.2, 5.2), Vector3(0.7, 0.75, 2.6), Color(1.0, 0.3, 0.2) if _angry else Color(0.24, 0.17, 0.12), Finish.GLASS)
		_m.mark(Vector3(2.2 * side, 12.0, 6.0), Vector3(0.2 * side, 0, 1), Vector2(1, 2), FigureModel.BLACK)
	_m.paint_ball(Vector3(0, 7.2, 6), Vector3(1.8, 0.9 + _hit, 3), Color(0.28, 0.06, 0.07))
	# He never wasted a chance to stick his tongue out.
	_m.block(Vector3(0, 6.0, 6.4), Vector3(1.0, 1.4, 0.4), 0.4, Color(0.82, 0.34, 0.36), Finish.SKIN)
	_m.use_group(head)
	var white: Color = Color(0.90, 0.90, 0.92)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(0.6 * side, 9.0, 6.6), Vector3(3.0 * side, 8.4, 5.6), 1.0, 0.7, white, Finish.HAIR)
		_m.limb(Vector3(1.0 * side, 14.2, 5.8), Vector3(3.8 * side, 14.6, 4.8), 0.7, 0.5, white, Finish.HAIR)
	_m.ball(Vector3(0, 14.0, -2.0), Vector3(5.8, 5.6, 5.2), white, Finish.HAIR)
	for i: int in 15:
		var way: Vector3 = Vector3(cos(i * 2.4), 0.15 + 0.85 * fmod(i * 0.37, 1.0), sin(i * 2.4) * 0.8 - 0.35).normalized()
		var wobble: float = sin(_idle + i) * 0.5
		_m.limb(Vector3(0, 13.4, -1.4) + way * 4.6, Vector3(wobble, 13.6, -1.4) + way * (9.0 + (i % 3)), 1.8, 0.5, white, Finish.HAIR)


func _add_delegate() -> void:
	for side: float in [-1.0, 1.0]:
		_wheel(Vector3(5.6 * side, 3.2, 0), 3.2, 1.2)
	_m.block(Vector3(0, 5.0, 0), Vector3(4.6, 2.0, 5.6), 0.8, DARK, Finish.METAL)
	_m.frame = _m.frame.rotated_local(Vector3.RIGHT, 0.10 if _walking else 0.0)
	_m.limb(Vector3(0, 9.0, 0), Vector3(0, 25.0, 0), 5.0, 6.6, _color, Finish.SHELL)
	for i: int in 3:
		_m.paint_block(Vector3(0, 12.0 + i * 5.6, 0), Vector3(12, 0.7, 12), Color(0.94, 0.78, 0.28), Finish.SHELL)
	_m.disc(Vector3(0, 32.0, 0), 2.0, 1.4, 0.3, DARK, Finish.METAL)
	_m.ball(Vector3(0, 37.6 + sin(_idle) * 0.4, 0), Vector3(5.6, 5.2, 5.4), Color(0.78, 0.78, 0.75), Finish.METAL)
	_m.paint_ball(Vector3(0, 38.0, 5), Vector3(4.2, 2.4, 2.8), FigureModel.BLACK, Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_eye(Vector3(1.9 * side, 38.2, 4.6), 1.0)
	# The badge of the congress and a camera, both still in use.
	_m.block(Vector3(-2.4, 22.6, 6.8), Vector3(2.0, 1.5, 0.3), 0.1, PAPER, Finish.CLOTH)
	_m.block(Vector3(2.6, 17.4, 7.0), Vector3(2.4, 1.7, 1.4), 0.4, FigureModel.BLACK, Finish.SHELL)
	_m.disc(Vector3(2.6, 17.4, 8.8), 1.2, 0.6, 0.2, FigureModel.STEEL, Finish.METAL, Join.NEW, UPRIGHT)
	_m.limb(Vector3(-6.0, 26, 0), Vector3(-9.6, 18, 2.0 + _hit * 8.0), 1.2, 1.0, DARK, Finish.METAL)
	_m.ball(Vector3(-9.6, 17.4, 2.0 + _hit * 8.0), Vector3.ONE * 1.6, FigureModel.STEEL, Finish.METAL)
	var pole: float = 50.0 + sin(_idle) * 1.5
	_m.limb(Vector3(6.0, 26, 0), Vector3(9.6, 23, 3.0), 1.2, 1.0, DARK, Finish.METAL)
	_m.ball(Vector3(9.6, 23.0, 3.0), Vector3.ONE * 1.6, FigureModel.STEEL, Finish.METAL)
	_m.limb(Vector3(9.6, 16, 3.0), Vector3(9.6, pole, 3.0), 0.55, 0.45, FigureModel.STEEL, Finish.METAL)
	_m.block(Vector3(13.4, pole - 3.0, 3.0), Vector3(3.8, 2.6, 0.3), 0.1, Color(0.94, 0.78, 0.28), Finish.CLOTH)


func _add_mower() -> void:
	var shake: float = sin(_idle * 3.0) * 0.3
	for side: float in [-1.0, 1.0]:
		_wheel(Vector3(9.6 * side, 4.0, -6), 4.0, 1.5)
		_wheel(Vector3(8.6 * side, 2.8, 6), 2.8, 1.3)
	_m.frame = _m.frame.translated_local(Vector3(0, shake, 0))
	_m.block(Vector3(0, 5.0, 0), Vector3(8.4, 2.0, 10.6), 1.4, DARK, Finish.METAL)
	_m.ball(Vector3(0, 7.6, -1.0), Vector3(8.6, 6.0, 10.4), _color, Finish.SHELL)
	_m.block(Vector3(0, 1.6, 0), Vector3(20, 4.0, 20), 0.1, _color, Finish.SHELL, Join.CUT, 0.4)
	_m.paint_block(Vector3(0, 12.0, 0), Vector3(1.2, 6, 14), _color.lightened(0.4), Finish.SHELL)
	_m.paint_ball(Vector3(-5, 9.0, 4), Vector3(3.0, 2.0, 3.0), FigureModel.BLOOD)
	for side: float in [-1.0, 1.0]:
		_eye(Vector3(3.4 * side, 9.4, 8.2), 1.4)
	_m.limb(Vector3(-5, 10, -7), Vector3(-6, 21, -9), 0.6, 0.5, FigureModel.STEEL, Finish.METAL)
	_m.ball(Vector3(-6, 21.8, -9), Vector3.ONE * 1.5, Color(1.0, 0.62, 0.12), Finish.GLOW if sin(_idle) > 0.0 else Finish.GLASS)
	var hub: Vector3 = Vector3(0, 4.0 + _hit * 5.0, 13.0 + _hit * 3.0)
	_m.limb(Vector3(0, 5, 8), hub, 1.4, 1.2, DARK, Finish.METAL)
	_m.disc(hub, 1.8, 0.8, 0.3, DARK, Finish.METAL)
	for i: int in 2:
		_m.block(hub, Vector3(8.4 + _hit * 3.0, 0.3, 1.1), 0.2, FigureModel.STEEL.lightened(0.2), Finish.METAL, Join.NEW, 0.0, Basis(Vector3.UP, _idle * 1.3 + i * PI / 2.0))


func _add_diver() -> void:
	var step: float = _stride()
	for side: float in [-1.0, 1.0]:
		var foot: Vector3 = Vector3(4.6 * side, 3.4 + _lift(0.0 if side > 0.0 else PI) * 1.6, step * side * 4.0)
		_leg(Vector3(3.8 * side, 18, 0), foot, 4.6, 3.6, Vector3(0.4 * side, 0, 1.0), _color.darkened(0.2), Finish.LEATHER)
		_m.block(foot + Vector3(0, -1.4, 1.4), Vector3(3.3, 1.9, 5.0), 1.2, FigureModel.DARK_STEEL, Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, sin(_idle) * 0.4, 0))
	_m.ball(Vector3(0, 21.0, 0), Vector3(7.6, 6.4, 6.2), _color, Finish.LEATHER)
	_m.ball(Vector3(0, 30.0, 0), Vector3(8.4, 8.0, 6.6), _color, Finish.LEATHER, Join.SOFT, 3.0)
	_m.paint_block(Vector3(0, 21.6, 0), Vector3(14, 1.0, 14), FigureModel.BLACK, Finish.LEATHER)
	for side: float in [-1.0, 1.0]:
		_m.block(Vector3(4.6 * side, 21.4, 5.4), Vector3(1.8, 1.8, 1.2), 0.4, FigureModel.DARK_STEEL, Finish.METAL)
	_m.disc(Vector3(0, 37.0, 0), 7.4, 1.0, 0.5, FigureModel.BRASS, Finish.METAL)
	var copper: Color = Color(0.74, 0.48, 0.24)
	_m.ball(Vector3(0, 44.0, 0), Vector3(7.6, 7.8, 7.6), copper, Finish.METAL)
	_m.ring(Vector3(0, 44.4, 6.4), 4.4, 0.9, FigureModel.BRASS, Finish.METAL, Join.NEW, UPRIGHT)
	_m.disc(Vector3(0, 44.4, 6.6), 4.2, 0.7, 0.3, Color(0.08, 0.20, 0.24), Finish.GLASS, Join.NEW, UPRIGHT)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(1.6 * side, 44.6, 7.4), Vector3.ONE * 0.8, _glow(), Finish.GLOW)
		_m.disc(Vector3(7.2 * side, 44.6, 0.6), 2.4, 0.8, 0.3, FigureModel.BRASS, Finish.METAL, Join.NEW, Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)))
	_m.limb(Vector3(-2.2, 44.4, 8.2), Vector3(-2.2, 40.8, 8.0), 0.4, 0.4, FigureModel.BRASS, Finish.METAL)
	_m.limb(Vector3(2.2, 48.0, 8.0), Vector3(2.2, 40.8, 8.0), 0.4, 0.4, FigureModel.BRASS, Finish.METAL)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(3.4 * side, 24, -7.4), Vector3(3.4 * side, 34, -7.4), 3.0, 3.0, FigureModel.DARK_STEEL.lightened(0.1), Finish.METAL)
	_m.limb(Vector3(-3.4, 36, -7), Vector3(-6.4, 42, -5), 1.0, 1.0, FigureModel.RUBBER, Finish.LEATHER)
	var hand: Vector3 = Vector3(8.6, 27.0, 9.0 - _hit * 3.0)
	_m.limb(Vector3(8.4, 33, 0), Vector3(11.6, 26.0, 2.0), 3.4, 3.0, _color, Finish.LEATHER)
	_m.limb(Vector3(11.6, 26.0, 2.0), hand, 3.0, 2.6, _color, Finish.LEATHER, Join.SOFT, 1.0)
	_m.limb(hand + Vector3(0, 0.8, -3), hand + Vector3(0, 0.8, 9.0), 1.1, 0.9, FigureModel.DARK_STEEL, Finish.METAL)
	if _hit < 0.9:
		_m.limb(hand + Vector3(0, 0.8, 9.0), hand + Vector3(0, 0.8, 16.0), 0.45, 0.3, FigureModel.STEEL.lightened(0.2), Finish.METAL)
	_m.limb(Vector3(-8.4, 33, 0), Vector3(-11.8, 26, -1.0), 3.4, 3.0, _color, Finish.LEATHER)
	_m.limb(Vector3(-11.8, 26, -1.0), Vector3(-10.8, 19.0, 2.0 - step * 3.0), 3.0, 2.6, _color, Finish.LEATHER, Join.SOFT, 1.0)


## Throws wreaths. The next one is already loaded.
func _add_mortar() -> void:
	for side: float in [-1.0, 1.0]:
		_m.block(Vector3(10.0 * side, 4.0, 0), Vector3(2.6, 3.8, 12.4), 2.6, FigureModel.RUBBER, Finish.LEATHER)
		for i: int in 3:
			_m.disc(Vector3(12.4 * side, 4.0, -8.0 + i * 8.0), 2.6, 0.6, 0.3, _color.lightened(0.15), Finish.METAL, Join.NEW, Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)))
	_m.block(Vector3(0, 8.0, 0), Vector3(8.4, 3.4, 10.6), 1.2, DARK, Finish.METAL)
	_m.disc(Vector3(0, 12.4, -1), 7.4, 2.0, 0.6, _color.darkened(0.15), Finish.METAL)
	_m.block(Vector3(0, 17.6, -2), Vector3(6.8, 5.0, 6.4), 1.6, _color, Finish.METAL)
	_eye(Vector3(-4.0, 19.4, 4.4), 1.7)
	_m.block(Vector3(3.6, 18.4, 4.4), Vector3(2.4, 2.0, 0.3), 0.1, PAPER, Finish.CLOTH)
	_m.paint_block(Vector3(3.6, 18.4, 4.5), Vector3(0.3, 1.4, 1), FigureModel.BLACK)
	_m.paint_block(Vector3(3.6, 18.9, 4.5), Vector3(1.0, 0.3, 1), FigureModel.BLACK)
	var aim: Vector3 = Vector3(0, 0.62, 0.78).normalized()
	var root: Vector3 = Vector3(0, 21.0, 0) - aim * _hit * 4.0
	_m.limb(root, root + aim * 19.0, 4.0, 4.6, _color.darkened(0.2), Finish.METAL)
	var mouth: Vector3 = root + aim * 23.0
	var turn: Basis = Basis(Quaternion(Vector3.UP, aim))
	_m.disc(mouth - aim * 1.5, 5.4, 1.4, 0.5, DARK, Finish.METAL, Join.NEW, turn)
	if _hit < 0.9:
		_m.ring(mouth + aim * 1.2, 5.6, 2.2, Color(0.16, 0.38, 0.16), Finish.HAIR, Join.NEW, turn)
		for i: int in 7:
			var spot: Vector3 = mouth + aim * 2.6 + turn * (Basis(Vector3.UP, i * TAU / 7.0) * Vector3(5.8, 0, 0))
			_m.ball(spot, Vector3.ONE * 1.3, [Color(0.82, 0.18, 0.20), PAPER, Color(0.86, 0.62, 0.74)][i % 3], Finish.CLOTH)
		_m.limb(mouth + turn * Vector3(4.6, 1.0, 2.0), mouth + Vector3(6.0 + sin(_idle), -11.0, 3.0), 0.9, 1.3, Color(0.86, 0.82, 0.94), Finish.CLOTH)


## Slim robot with a dark glass face. "badge" is the name on its tag and a red cross, the others still wear the price.
func _add_android() -> void:
	var is_nurse: bool = _look.has("badge")
	var step: float = _stride()
	for side: float in [-1.0, 1.0]:
		var foot: Vector3 = Vector3(3.2 * side, 2.0 + _lift(0.0 if side > 0.0 else PI) * 2.2, step * side * 6.0)
		var hip: Vector3 = Vector3(2.8 * side, 21.0, 0)
		var knee: Vector3 = (hip + foot) / 2.0 + Vector3(0.3 * side, 0.6, 1.8)
		_m.limb(hip, knee, 2.7, 1.9, _color, Finish.SHELL)
		_m.ball(knee, Vector3.ONE * 1.8, DARK, Finish.METAL)
		_m.limb(knee + Vector3(0, -1.2, 0), foot + Vector3(0, 1.4, 0), 2.1, 1.4, _color, Finish.SHELL)
		_m.block(foot + Vector3(0, -0.8, 1.4), Vector3(1.8, 1.2, 3.8), 1.0, DARK, Finish.SHELL)
	_m.frame = _m.frame.translated_local(Vector3(0, sin(_idle) * 0.3, 0))
	_m.ball(Vector3(0, 21.6, 0), Vector3(4.6, 2.8, 3.4), DARK, Finish.METAL)
	_m.limb(Vector3(0, 22, 0), Vector3(0, 27, 0), 2.8, 2.8, DARK, Finish.LEATHER)
	_m.ball(Vector3(0, 32.0, 0), Vector3(6.4, 6.4, 4.4), _color, Finish.SHELL)
	_m.limb(Vector3(-4.8, 35, 0), Vector3(4.8, 35, 0), 2.6, 2.6, _color, Finish.SHELL, Join.SOFT, 2.0)
	_m.paint_block(Vector3(0, 28.2, 0), Vector3(10, 0.35, 8), DARK, Finish.METAL)
	if is_nurse:
		_m.block(Vector3(-2.8, 33.0, 4.3), Vector3(1.9, 1.7, 0.3), 0.2, PAPER, Finish.SHELL)
		_m.paint_block(Vector3(-2.8, 33.0, 4.6), Vector3(0.45, 1.3, 1), Color(0.80, 0.14, 0.12), Finish.SHELL)
		_m.paint_block(Vector3(-2.8, 33.0, 4.6), Vector3(1.3, 0.45, 1), Color(0.80, 0.14, 0.12), Finish.SHELL)
		_m.block(Vector3(3.0, 34.0, 4.0), Vector3(1.9, 0.7, 0.3), 0.1, PAPER, Finish.SHELL)
	else:
		_m.block(Vector3(2.4, 31.6, 4.6), Vector3(3.2, 2.2, 0.3), 0.2, Color(0.96, 0.80, 0.16), Finish.CLOTH, Join.NEW, 0.0, Basis(Vector3.BACK, 0.16))
		_m.paint_limb(Vector3(0.2, 30.4, 5), Vector3(4.6, 32.8, 5), 0.5, Color(0.76, 0.12, 0.10))
	for side: float in [-1.0, 1.0]:
		var swing: float = -step * side * 4.0
		var hand: Vector3 = Vector3(8.2 * side, 20.8, 1.6 + swing)
		if side > 0.0 and _hit > 0.0:
			hand = Vector3(3.6, 33.0, 13.0) if _hit < 0.9 else Vector3(8.0, 31.0, -3.0)
		var elbow: Vector3 = (Vector3(7.0 * side, 34, 0) + hand) / 2.0 + Vector3(1.2 * side, 0, -1.4)
		_m.ball(Vector3(7.2 * side, 34.8, 0), Vector3.ONE * 2.6, _color.lightened(0.08), Finish.SHELL)
		_m.limb(Vector3(7.2 * side, 34, 0), elbow, 1.8, 1.5, DARK, Finish.METAL)
		_m.limb(elbow, hand, 2.0, 1.4, _color, Finish.SHELL)
		_m.ball(hand + Vector3(0, -1.2, 0.4), Vector3(1.4, 1.8, 1.6), DARK, Finish.SHELL)
	_m.limb(Vector3(0, 36, 0), Vector3(0, 40, 0), 1.7, 1.6, DARK, Finish.METAL)
	_m.ball(Vector3(0, 44.4, 0), Vector3(4.6, 5.6, 5.0), _color, Finish.SHELL)
	_m.paint_ball(Vector3(0, 44.2, 4.6), Vector3(3.8, 4.6, 3.4), Color(0.07, 0.08, 0.10), Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(1.6 * side, 45.0, 4.7), Vector3.ONE * 0.8, _glow(), Finish.GLOW)
		_m.disc(Vector3(4.6 * side, 44.4, 0), 1.5, 0.6, 0.3, DARK, Finish.METAL, Join.NEW, Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)))
	if is_nurse:
		for i: int in 3:
			_m.ball(Vector3(-1.1 + i * 1.1, 42.2 + absf(i - 1.0) * 0.5, 4.7), Vector3.ONE * 0.45, _glow(), Finish.GLOW)


## Round and white, a big screen for a face and a stethoscope around the neck.
func _add_webbi() -> void:
	var step: float = _stride()
	for side: float in [-1.0, 1.0]:
		var foot: Vector3 = Vector3(4.0 * side, 2.4 + _lift(0.0 if side > 0.0 else PI) * 2.0, step * side * 4.0)
		_m.limb(Vector3(3.6 * side, 11.0, 0), foot + Vector3(0, 0.6, 0), 3.4, 3.0, _color, Finish.SHELL)
		_m.ring(foot + Vector3(0, 1.8, 0), 2.7, 0.7, TEAL, Finish.SHELL)
		_m.block(foot + Vector3(0, -0.6, 1.0), Vector3(3.2, 1.7, 4.2), 1.6, _color, Finish.SHELL)
	_m.frame = _m.frame.translated_local(Vector3(0, sin(_idle) * 0.4 + _lift(PI / 2.0) * 0.5, 0))
	_m.block(Vector3(0, 18.4, 0), Vector3(8.4, 8.8, 7.0), 6.2, _color, Finish.SHELL)
	_m.paint_block(Vector3(0, 11.0, 0), Vector3(14, 0.4, 14), _color.darkened(0.25), Finish.SHELL)
	_m.disc(Vector3(0, 17.4, 6.7), 4.2, 0.6, 0.3, TEAL, Finish.SHELL, Join.NEW, UPRIGHT)
	_m.paint_block(Vector3(0, 17.4, 7), Vector3(2.6, 0.8, 2), Color.WHITE, Finish.SHELL)
	_m.paint_block(Vector3(0, 17.4, 7), Vector3(0.8, 2.6, 2), Color.WHITE, Finish.SHELL)
	_m.ring(Vector3(0, 26.4, 0), 5.0, 1.1, TEAL, Finish.SHELL)
	# Stethoscope.
	_m.limb(Vector3(-3.6, 26.4, 4.4), Vector3(-5.4, 19.4, 7.0), 0.6, 0.6, TEAL.darkened(0.35), Finish.SHELL)
	_m.limb(Vector3(3.6, 26.4, 4.4), Vector3(5.6, 20.4, 6.6), 0.6, 0.6, TEAL.darkened(0.35), Finish.SHELL)
	_m.disc(Vector3(-5.4, 18.4, 7.2), 1.6, 0.5, 0.3, FigureModel.STEEL, Finish.METAL, Join.NEW, UPRIGHT)
	for side: float in [-1.0, 1.0]:
		var hand: Vector3 = Vector3(12.0 * side, 13.6, 2.0 - step * side * 3.0)
		if side > 0.0:
			hand = hand.lerp(Vector3(7.0, 25.0, 13.0), _hit)
			hand = hand.lerp(Vector3(16.0, 33.0, 3.0), float(_pose.get("wave", 0.0)))
		var shoulder: Vector3 = Vector3(8.4 * side, 23.0, 0)
		var elbow: Vector3 = (shoulder + hand) / 2.0 + Vector3(1.6 * side, 0, -0.6)
		_m.limb(shoulder, elbow, 2.6, 2.4, _color, Finish.SHELL)
		_m.limb(elbow, hand, 2.4, 2.5, _color, Finish.SHELL, Join.SOFT, 0.8)
		_m.paint_ball(elbow.lerp(hand, 0.45), Vector3.ONE * 2.9, TEAL, Finish.SHELL)
		_m.paint_ball(elbow.lerp(hand, 0.05), Vector3.ONE * 2.6, _color, Finish.SHELL)
		_m.ball(hand + Vector3(0, -1.0, 0.4), Vector3(2.5, 2.7, 2.6), _color, Finish.SHELL)
	_m.frame = _m.frame.translated_local(Vector3(0, 38.4 + sin(_idle + 0.6) * 0.3, 0.4))
	_m.block(Vector3.ZERO, Vector3(12.4, 10.0, 9.4), 7.4, _color, Finish.SHELL)
	_m.block(Vector3(0, -0.4, 8.2), Vector3(9.8, 6.8, 1.9), 1.8, Color(0.05, 0.06, 0.08), Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_m.disc(Vector3(12.4 * side, -0.4, 0), 3.8, 1.3, 0.8, TEAL, Finish.SHELL, Join.NEW, Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)))
		_m.disc(Vector3(13.8 * side, -0.4, 0), 2.2, 0.6, 0.4, _color, Finish.SHELL, Join.NEW, Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)))
	var glow: Color = Color(0.45, 0.95, 0.95)
	for side: float in [-1.0, 1.0]:
		var at: Vector3 = Vector3(4.4 * side, 0.4, 10.0)
		if _pose.get("blink", false):
			_m.limb(at + Vector3(-1.8, 0.2, 0), at + Vector3(1.8, 0.2, 0), 0.6, 0.6, glow, Finish.GLOW)
			continue
		_m.limb(at + Vector3(-2.0, -0.6, 0), at + Vector3(-0.9, 1.5, 0), 0.65, 0.65, glow, Finish.GLOW)
		_m.limb(at + Vector3(-0.9, 1.5, 0), at + Vector3(0.9, 1.5, 0), 0.65, 0.65, glow, Finish.GLOW)
		_m.limb(at + Vector3(0.9, 1.5, 0), at + Vector3(2.0, -0.6, 0), 0.65, 0.65, glow, Finish.GLOW)
	var open: float = float(_pose.get("mouth", 0.0))
	for i: int in 4:
		var x: float = (i - 2) * 1.2
		var next: float = x + 1.2
		_m.limb(Vector3(x, -4.0 + x * x * 0.24, 10.0), Vector3(next, -4.0 + next * next * 0.24, 10.0), 0.65, 0.65, glow, Finish.GLOW)
	if open > 0.0:
		_m.ball(Vector3(0, -3.6, 10.0), Vector3(1.9, 0.5 + open, 0.6), glow, Finish.GLOW)


# --- Animals ------------------------------------------------------------------

func _add_pigeon() -> void:
	var hop: float = absf(_stride()) * 2.6
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(1.8 * side, 5.5 + hop, 0), Vector3(1.9 * side, 0.6 + hop * 0.6, 0.6), 0.6, 0.5, Color(0.78, 0.34, 0.26), Finish.SKIN)
		_m.limb(Vector3(1.9 * side, 0.6 + hop * 0.6, -0.6), Vector3(2.0 * side, 0.5 + hop * 0.6, 2.2), 0.5, 0.4, Color(0.78, 0.34, 0.26), Finish.SKIN)
	_m.frame = _m.frame.translated_local(Vector3(0, hop, _hit * 3.0))
	_m.ball(Vector3(0, 9.0, -0.6), Vector3(4.6, 4.6, 7.2), _color, Finish.HAIR, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.3))
	_m.limb(Vector3(0, 7.6, -5), Vector3(0, 6.6, -11.5), 2.4, 1.0, _color.darkened(0.3), Finish.HAIR, Join.SOFT, 1.2)
	_m.limb(Vector3(0, 11.0, 3.4), Vector3(0, 15.6, 5.0), 3.2, 2.4, Color(0.24, 0.42, 0.38), Finish.HAIR, Join.SOFT, 1.4)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(4.0 * side, 9.6, -2.0), Vector3(1.4, 3.4, 6.2), _color.lightened(0.12), Finish.HAIR, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.2))
		_m.paint_block(Vector3(4.0 * side, 8.0, -3), Vector3(3, 0.6, 8), DARK, Finish.HAIR)
	var nod: float = sin(_idle) * 0.7 + _hit * 2.0
	var head: Vector3 = Vector3(0, 17.8, 5.6 + nod)
	_m.ball(head, Vector3(2.9, 2.9, 3.2), _color.darkened(0.25), Finish.HAIR)
	_m.limb(head + Vector3(0, -0.4, 2.6), head + Vector3(0, -1.2, 5.6), 0.9, 0.3, Color(0.86, 0.62, 0.24), Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_bead(head + Vector3(2.3 * side, 0.5, 1.4), 0.9, Vector3(0.75 * side, 0, 0.66))
	# Cap of the parcel service.
	_m.ball(head + Vector3(0, 1.8, -0.4), Vector3(3.2, 2.2, 3.4), Color(0.16, 0.22, 0.42), Finish.CLOTH)
	_m.ball(head + Vector3(0, 1.8, 3.0), Vector3(2.0, 0.4, 1.9), Color(0.10, 0.12, 0.20), Finish.LEATHER)


## The head is on a spring and always agrees.
func _add_dog() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var shift: float = 0.0 if x * z > 0.0 else PI
			var foot: Vector3 = Vector3(3.0 * x, 1.2 + _lift(shift) * 1.4, 7.6 * z + _stride(shift) * 2.6)
			_m.limb(Vector3(2.8 * x, 7.0, 7.4 * z), foot, 1.9, 1.4, _color.darkened(0.15), Finish.HAIR)
			_m.ball(foot + Vector3(0, -0.2, 0.8), Vector3(1.5, 1.0, 2.0), _color.lightened(0.2), Finish.HAIR)
	_m.limb(Vector3(0, 8.8, -9.0), Vector3(0, 9.2, 8.6), 4.0, 4.4, _color, Finish.HAIR)
	_m.paint_ball(Vector3(0, 4.6, 0), Vector3(4, 2.2, 14), _color.lightened(0.25), Finish.HAIR)
	_m.limb(Vector3(0, 11, -12), Vector3(sin(_idle * 2.0) * 3.0, 18, -16), 1.4, 0.6, _color, Finish.HAIR)
	_m.ring(Vector3(0, 13.4, 10.4), 2.8, 0.8, Color(0.70, 0.14, 0.12), Finish.LEATHER, Join.NEW, Basis(Vector3.RIGHT, 0.6))
	_m.limb(Vector3(0, 12, 9.4), Vector3(0, 17, 12), 1.0, 1.0, FigureModel.STEEL, Finish.METAL)
	var nod: float = sin(_idle) * 0.24 + _hit * 0.3
	_m.frame = _m.frame.translated_local(Vector3(0, 19.6, 12.6 + _hit * 3.0)).rotated_local(Vector3.RIGHT, nod)
	_m.ball(Vector3(0, 0.6, 0), Vector3(4.4, 4.2, 4.8), _color.lightened(0.05), Finish.HAIR)
	_m.limb(Vector3(0, -0.6, 3.4), Vector3(0, -1.8, 9.0), 2.6, 1.8, _color.lightened(0.16), Finish.HAIR, Join.SOFT, 1.2)
	_m.ball(Vector3(0, -0.8, 10.6), Vector3(1.4, 1.1, 1.0), FigureModel.BLACK, Finish.GLASS)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(3.8 * side, 2.2, -0.8), Vector3(5.2 * side, -5.0, 0.4), 1.4, 2.2, _color.darkened(0.35), Finish.HAIR)
		_bead(Vector3(2.0 * side, 1.8, 4.0), 0.9, Vector3(0.35 * side, 0, 0.93))


## The Ulm sparrow, cast in brass and far too large.
func _add_sparrow() -> void:
	var breath: float = sin(_idle) * 0.6
	var brass: Color = _color
	for side: float in [-1.0, 1.0]:
		var foot: Vector3 = Vector3(8.0 * side, 1.6 + _lift(0.0 if side > 0.0 else PI) * 3.0, 3.0 + _stride() * side * 6.0)
		_m.limb(Vector3(7.4 * side, 20, 0), foot, 2.8, 2.2, brass.darkened(0.45), Finish.METAL)
		for toe: float in [-0.5, 0.0, 0.5]:
			_m.limb(foot, foot + Vector3(sin(toe) * 7.0, -0.6, cos(toe) * 7.0), 1.8, 0.9, brass.darkened(0.45), Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, breath, _hit * 5.0))
	_m.ball(Vector3(0, 34, -2), Vector3(19, 19, 23), brass, Finish.METAL, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.35))
	_m.limb(Vector3(0, 30, -18), Vector3(0, 32, -42), 9.0, 4.0, brass.darkened(0.25), Finish.METAL, Join.SOFT, 5.0)
	_m.paint_ball(Vector3(0, 30, 18), Vector3(11, 15, 12), brass.lightened(0.2), Finish.METAL)
	for i: int in 4:
		_m.paint_block(Vector3(0, 20.0 + i * 7.0, 0), Vector3(26, 0.4, 40), brass.darkened(0.5), Finish.METAL)
	for side: float in [-1.0, 1.0]:
		var spread: float = _hit * 0.8
		_m.ball(Vector3(18.0 * side + spread * side * 8.0, 36 + spread * 6.0, -4), Vector3(3.4, 11, 18), brass.darkened(0.22), Finish.METAL, Join.NEW, 0.0, Basis(Vector3.BACK, side * spread) * Basis(Vector3.RIGHT, -0.25))
		for i: int in 3:
			_m.limb(Vector3((20.0 + spread * 8.0) * side, 34 - i * 4.0, -8), Vector3((19.0 + spread * 10.0) * side, 29 - i * 4.0, -27 + i * 3.0), 3.0, 1.2, brass.darkened(0.35 + i * 0.06), Finish.METAL)
	# Organ pipes: this is what it sings with.
	for i: int in 5:
		var pipe: float = 13.0 + (2.0 - absf(i - 2.0)) * 4.0 + _hit * 3.0
		_m.limb(Vector3(-10.0 + i * 5.0, 48, -9), Vector3(-11.0 + i * 5.5, 48 + pipe, -14), 1.7, 2.1, Color(0.62, 0.58, 0.50), Finish.METAL)
	_m.frame = _m.frame.translated_local(Vector3(0, 60, 13 + _hit * 4.0)).rotated_local(Vector3.RIGHT, _hit * 0.25)
	_m.ball(Vector3.ZERO, Vector3(12.6, 12.0, 13.0), brass.lightened(0.06), Finish.METAL)
	_m.paint_ball(Vector3(0, 9, -3), Vector3(11, 8, 12), brass.darkened(0.35), Finish.METAL)
	_m.limb(Vector3(0, -0.6, 11), Vector3(0, -2.4, 23), 5.0, 0.8, Color(0.42, 0.32, 0.18), Finish.METAL)
	_m.limb(Vector3(0, -3.6 - _hit * 2.0, 10), Vector3(0, -5.0 - _hit * 4.0, 20), 3.6, 0.7, Color(0.36, 0.27, 0.15), Finish.METAL)
	# The straw it is famous for. Crosswise, as always.
	_m.limb(Vector3(-22, -2.4, 19), Vector3(22, -1.0, 19), 1.2, 1.1, Color(0.80, 0.64, 0.28), Finish.HAIR)
	for side: float in [-1.0, 1.0]:
		var out: Vector3 = Vector3(0.72 * side, 0.1, 0.68)
		var at: Vector3 = Vector3(8.6 * side, 2.6, 8.2)
		_m.disc(at, 4.0, 1.0, 0.4, DARK, Finish.METAL, Join.NEW, Basis(Quaternion(Vector3.UP, out.normalized())))
		_m.ball(at + out * 0.8, Vector3.ONE * 2.6, Color(1.0, 0.28, 0.16) if _angry else Color(0.40, 1.0, 0.52), Finish.GLOW)


func _add_boar() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var shift: float = 0.0 if x * z > 0.0 else PI
			var foot: Vector3 = Vector3(4.4 * x, 1.2 + _lift(shift) * 2.0, 8.6 * z + _stride(shift) * 4.0)
			_m.limb(Vector3(4.2 * x, 11.0, 8.0 * z), foot, 3.4, 1.5, _color.darkened(0.25), Finish.HAIR)
			_m.limb(foot + Vector3(0, 0.6, 0), foot + Vector3(0, -0.4, 0.8), 1.6, 1.5, FigureModel.BLACK, Finish.SHELL)
	_m.frame = _m.frame.translated_local(Vector3(0, sin(_idle) * 0.4, _hit * 3.0))
	_m.ball(Vector3(0, 15.0, -5), Vector3(7.4, 8.0, 10.0), _color, Finish.HAIR)
	_m.ball(Vector3(0, 17.0, 5), Vector3(8.0, 9.4, 9.0), _color, Finish.HAIR, Join.SOFT, 3.0)
	_m.paint_ball(Vector3(0, 7.6, 0), Vector3(7, 4, 16), _color.darkened(0.2), Finish.HAIR)
	for i: int in 9:
		var z: float = -11.0 + i * 2.7
		var top: float = 22.0 + sin(PI * (i + 1) / 10.0) * 4.0
		_m.limb(Vector3(0, top - 1.0, z), Vector3(0, top + 4.0, z - 2.6), 1.5, 0.3, _color.darkened(0.45), Finish.HAIR)
	_m.limb(Vector3(0, 17, -14), Vector3(sin(_idle * 2.0) * 2.0, 11, -18), 0.8, 0.5, _color.darkened(0.3), Finish.HAIR)
	_m.frame = _m.frame.translated_local(Vector3(0, 15.6 - _hit * 2.0, 14.0)).rotated_local(Vector3.RIGHT, 0.30 - _hit * 0.5)
	_m.ball(Vector3(0, 0, 0), Vector3(5.8, 6.4, 6.8), _color.lightened(0.05), Finish.HAIR)
	_m.limb(Vector3(0, -1.0, 4.0), Vector3(0, -2.0, 11.0), 4.2, 2.6, _color.lightened(0.10), Finish.HAIR, Join.SOFT, 1.8)
	_m.disc(Vector3(0, -2.0, 13.4), 2.5, 0.7, 0.4, Color(0.74, 0.46, 0.43), Finish.SKIN, Join.NEW, UPRIGHT)
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(0.9 * side, -2.0, 14.2), Vector3(0.5, 0.7, 1), FigureModel.BLACK, Finish.SKIN)
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(2.6 * side, -3.6, 9.0), Vector3(4.4 * side, -2.4, 11.0), 0.9, 0.8, IVORY, Finish.SHELL)
		_m.limb(Vector3(4.4 * side, -2.4, 11.0), Vector3(4.8 * side, 1.4, 11.6), 0.8, 0.25, IVORY, Finish.SHELL, Join.SOFT, 0.3)
		_m.limb(Vector3(3.4 * side, 4.4, -1.6), Vector3(5.6 * side, 9.4, -1.0), 2.0, 0.6, _color.darkened(0.2), Finish.HAIR)
		_bead(Vector3(3.4 * side, 2.0, 5.0), 1.0, Vector3(0.6 * side, 0.1, 0.8))


## Dressed for a funeral at any time.
func _add_penguin() -> void:
	var tilt: float = _stride() * 0.16 + sin(_idle) * 0.02
	var black: Color = Color(0.10, 0.11, 0.14)
	for side: float in [-1.0, 1.0]:
		var lift: float = maxf(0.0, _stride() * side) * 1.4
		_m.ball(Vector3(2.8 * side, 0.9 + lift, 2.2 + lift), Vector3(2.0, 0.9, 3.4), Color(0.92, 0.56, 0.14), Finish.SKIN)
	_m.frame = _m.frame.rotated_local(Vector3.BACK, tilt)
	_m.ball(Vector3(0, 10.6, 0), Vector3(6.6, 10.0, 6.2), black, Finish.SHELL)
	_m.paint_ball(Vector3(0, 9.6, 5.6), Vector3(4.8, 8.4, 4.6), PAPER, Finish.HAIR)
	_m.limb(Vector3(0, 3, -4), Vector3(0, 1.4, -8), 2.0, 0.6, black, Finish.SHELL, Join.SOFT, 1.0)
	_m.ball(Vector3(0, 23.0, 0.6), Vector3(4.6, 4.6, 4.9), black, Finish.SHELL)
	_m.limb(Vector3(0, 17, 0), Vector3(0, 21, 0.4), 4.6, 4.0, black, Finish.SHELL, Join.SOFT, 1.5)
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(3.8 * side, 22.6, 1.4), Vector3(1.7, 2.2, 2.4), Color(0.95, 0.74, 0.28), Finish.HAIR)
		_m.paint_ball(Vector3(2.6 * side, 24.0, 4.2), Vector3(1.3, 1.2, 1.8), PAPER, Finish.HAIR)
		_bead(Vector3(2.4 * side, 24.0, 4.4), 0.7, Vector3(0.45 * side, 0, 0.9))
	_m.limb(Vector3(0, 22.6, 4.6), Vector3(0, 22.0, 9.4), 1.3, 0.4, Color(0.93, 0.60, 0.16), Finish.SHELL)
	# Bow tie, black armband.
	for side: float in [-1.0, 1.0]:
		_m.limb(Vector3(0.2 * side, 17.4, 5.8), Vector3(2.2 * side, 17.4, 5.5), 0.5, 1.2, Color(0.62, 0.12, 0.14), Finish.CLOTH)
		var tip: Vector3 = Vector3(8.6 * side + _hit * side * 3.0, 7.0 + absf(tilt) * 12.0 + _hit * 8.0, 0.4 + _hit * 3.0)
		_m.limb(Vector3(5.6 * side, 15.0, 0), tip, 1.8, 1.0, black.lightened(0.05), Finish.SHELL)


func _add_croc() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var shift: float = 0.0 if x * z > 0.0 else PI
			var foot: Vector3 = Vector3(9.4 * x, 1.0 + _lift(shift) * 1.4, 8.4 * z + _stride(shift) * 3.4)
			_leg(Vector3(5.0 * x, 5.6, 8.0 * z), foot, 2.4, 1.6, Vector3(2.0 * x, 1.4, 0), _color.darkened(0.15), Finish.LEATHER)
			_m.ball(foot + Vector3(0, -0.2, 1.4), Vector3(1.9, 0.9, 2.4), _color.darkened(0.2), Finish.LEATHER)
	var sway: float = sin(_idle) * 2.4 + _stride() * 2.0
	_m.ball(Vector3(0, 6.4, 0), Vector3(7.0, 5.0, 13.6), _color, Finish.LEATHER)
	_m.limb(Vector3(0, 6.0, -10), Vector3(sway * 0.5, 4.4, -20), 4.6, 2.8, _color, Finish.LEATHER, Join.SOFT, 2.0)
	_m.limb(Vector3(sway * 0.5, 4.4, -20), Vector3(sway * 1.8, 2.6, -31), 2.8, 0.8, _color, Finish.LEATHER, Join.SOFT, 1.0)
	_m.paint_ball(Vector3(0, 2.0, 0), Vector3(8, 3.0, 26), _color.lightened(0.3), Finish.LEATHER)
	for i: int in 9:
		for side: float in [-1.0, 1.0]:
			var z: float = 9.0 - i * 3.4
			var high: float = 10.6 - maxf(0.0, i - 5.0) * 1.3
			_m.limb(Vector3(1.8 * side, high, z), Vector3(2.2 * side, high + 2.0, z - 0.8), 1.2, 0.3, _color.darkened(0.35), Finish.LEATHER)
	var gape: float = 0.10 + _hit * 0.55 + maxf(0.0, sin(_idle)) * 0.08
	_m.frame = _m.frame.translated_local(Vector3(0, 7.4, 13.0 + _hit * 3.0))
	_m.ball(Vector3(0, 0.6, 1.0), Vector3(5.4, 4.0, 5.6), _color, Finish.LEATHER)
	var base: Transform3D = _m.frame
	_m.frame = base.rotated_local(Vector3.RIGHT, gape * 0.5)
	_m.block(Vector3(0, -2.0, 11.0), Vector3(3.2, 0.9, 9.0), 0.8, _color.lightened(0.2), Finish.LEATHER)
	_m.block(Vector3(0, -1.0, 11.0), Vector3(2.4, 0.4, 8.2), 0.3, Color(0.70, 0.32, 0.32), Finish.SKIN)
	_m.frame = base.rotated_local(Vector3.RIGHT, -gape)
	_m.block(Vector3(0, 0.8, 11.0), Vector3(3.4, 1.2, 9.4), 1.1, _color, Finish.LEATHER)
	_m.ball(Vector3(0, 1.8, 19.4), Vector3(2.2, 1.2, 1.8), _color.darkened(0.15), Finish.LEATHER, Join.SOFT, 0.8)
	for i: int in 5:
		for side: float in [-1.0, 1.0]:
			_m.limb(Vector3(3.0 * side, 0.0, 6.0 + i * 3.0), Vector3(3.1 * side, -2.0, 6.0 + i * 3.0), 0.7, 0.2, IVORY, Finish.SHELL)
	_m.frame = base
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(2.8 * side, 3.8, 3.4), Vector3(1.8, 1.8, 2.0), _color.lightened(0.05), Finish.LEATHER)
		_m.ball(Vector3(3.2 * side, 4.4, 4.8), Vector3.ONE * 1.1, _glow() if _angry else Color(0.92, 0.80, 0.24), Finish.GLOW)
		_m.mark(Vector3(3.2 * side, 4.4, 5.8), Vector3(0.4 * side, 0, 0.9), Vector2(1, 1), _glow() if _angry else Color(0.92, 0.80, 0.24))


## Lives on paper. This one has read a whole library.
func _add_silverfish() -> void:
	for i: int in range(8, -1, -1):
		var share: float = i / 8.0
		var middle: Vector3 = Vector3(sin(_idle + _walk - i * 0.7) * 1.6, 5.4 - share * 2.0, 11.0 - i * 3.4)
		var wide: float = 6.4 - share * 4.4
		_m.ball(middle, Vector3(wide, 4.6 - share * 2.8, 3.0), _color.darkened(0.12 * (i % 2)), Finish.METAL)
		if i < 7:
			for side: float in [-1.0, 1.0]:
				var swing: float = sin(_walk + i * 1.3 + side) * 1.6 if _walking else 0.0
				_m.limb(middle + Vector3(wide * 0.7 * side, -1.6, 0), middle + Vector3((wide + 3.4) * side, 0.6 - middle.y, swing - 1.0), 0.6, 0.3, _color.darkened(0.4), Finish.SHELL)
	var head: Vector3 = Vector3(sin(_idle + _walk) * 1.6, 5.8, 13.6 + _hit * 3.0)
	_m.ball(head, Vector3(4.4, 3.4, 3.2), _color.lightened(0.10), Finish.METAL)
	for side: float in [-1.0, 1.0]:
		var wave: float = sin(_idle + side) * 1.8
		_m.limb(head + Vector3(1.6 * side, 1.4, 2.0), head + Vector3(5.0 * side + wave, 7.0, 9.0), 0.5, 0.4, _color.lightened(0.2), Finish.SHELL)
		_m.limb(head + Vector3(5.0 * side + wave, 7.0, 9.0), head + Vector3(9.0 * side + wave * 1.6, 5.0, 16.0 + _hit * 3.0), 0.4, 0.2, _color.lightened(0.2), Finish.SHELL)
		_m.limb(Vector3(1.0 * side, 3.4, -17), Vector3(6.0 * side + wave, 2.6, -28), 0.5, 0.2, _color.lightened(0.1), Finish.SHELL)
		_m.limb(head + Vector3(1.2 * side, -1.4, 2.6), head + Vector3(0.4 * side, -2.4, 4.4), 0.7, 0.3, FigureModel.BLACK, Finish.SHELL)
		_eye(head + Vector3(2.2 * side, 1.2, 2.2), 0.9, Vector3(0.5 * side, 0, 0.8))
	_m.limb(Vector3(0, 3.4, -17), Vector3(0, 2.6, -30), 0.5, 0.2, _color.lightened(0.1), Finish.SHELL)


## A column of water that would like to be a woman.
func _add_nymph() -> void:
	var water: Color = _color.lightened(0.12)
	var sway: Array[Vector3] = []
	for i: int in 6:
		sway.append(Vector3(sin(_idle + i * 0.8) * 1.2, 0, cos(_idle + i * 0.6) * 0.7))
	_m.skirt(Vector3(0, 10.0, 0), 13.0, 10.0, 5.0, 1.1, water, Finish.WATER)
	for i: int in 7:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 7.0 + _idle * 0.2) * Vector3(0, 0, 1)
		_m.limb(way * 6.0 + Vector3(0, 13, 0), way * 14.5 + Vector3(0, 1.0, 0), 2.6, 1.4, water, Finish.WATER, Join.SOFT, 2.5)
	_m.ball(Vector3(0, 21.0, 0) + sway[1], Vector3(5.6, 4.4, 4.6), water, Finish.WATER, Join.SOFT, 3.0)
	_m.limb(Vector3(0, 23, 0) + sway[1], Vector3(0, 31, 0) + sway[2], 3.4, 4.0, water, Finish.WATER, Join.SOFT, 2.0)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(2.0 * side, 33.0, 2.2) + sway[2], Vector3(2.2, 2.2, 1.9), water, Finish.WATER, Join.SOFT, 1.2)
	_m.limb(Vector3(-4.8, 37, 0) + sway[3], Vector3(4.8, 37, 0) + sway[3], 2.0, 2.0, water, Finish.WATER, Join.SOFT, 2.0)
	_m.limb(Vector3(0, 37, 0) + sway[3], Vector3(0, 42, 0.4) + sway[4], 1.7, 1.6, water, Finish.WATER, Join.SOFT, 1.0)
	for side: float in [-1.0, 1.0]:
		var hand: Vector3 = Vector3(10.0 * side, 24.0, 6.0) + sway[4]
		if side > 0.0:
			hand = hand.lerp(Vector3(5.0, 40.0, 14.0), _hit)
		_m.limb(Vector3(6.0 * side, 36, 0) + sway[3], Vector3(9.6 * side, 29, 0.6), 1.8, 1.5, water, Finish.WATER, Join.SOFT, 1.2)
		_m.limb(Vector3(9.6 * side, 29, 0.6), hand, 1.5, 1.2, water, Finish.WATER, Join.SOFT, 0.8)
	_m.frame = _m.frame.translated_local(Vector3(0, 48.6, 0.8) + sway[5])
	_m.ball(Vector3.ZERO, Vector3(4.6, 5.6, 5.0), water.lightened(0.25), Finish.WATER)
	var head: int = _m.group()
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(1.8 * side, 0.4, 4.4), Vector3(1.0, 0.8, 1.6), Color(0.04, 0.14, 0.22), Finish.GLASS)
		_m.mark(Vector3(1.8 * side, 0.4, 4.6), Vector3(0.3 * side, 0, 0.95), Vector2(1, 2), _glow() if _angry else Color(0.03, 0.12, 0.20))
	for side: float in [-1.0, 1.0]:
		_m.paint_ball(Vector3(1.8 * side, 0.4, 4.5), Vector3(0.35, 0.35, 1.8), Color(0.72, 1.0, 0.88), Finish.GLOW)
		_m.paint_limb(Vector3(0, -2.9, 4.4), Vector3(1.6 * side, -2.4, 4.0), 0.35, Color(0.05, 0.20, 0.30), Finish.SKIN)
	if float(_pose.get("mouth", 0.0)) > 0.0:
		_m.paint_ball(Vector3(0, -3.0, 4.4), Vector3(1.2, 0.8 * float(_pose["mouth"]), 1.6), Color(0.03, 0.10, 0.14), Finish.GLASS)
	# Weed for hair, down to the hips.
	var weed: Color = Color(0.20, 0.42, 0.26)
	_m.ball(Vector3(0, 1.8, -1.2), Vector3(5.2, 5.4, 5.2), weed, Finish.HAIR)
	_m.ball(Vector3(0, -1.6, 5.4), Vector3(4.2, 6.0, 4.6), weed, Finish.HAIR, Join.CUT, 0.4)
	_m.block(Vector3(0, -9.4, 0), Vector3(9, 6.6, 9), 0.1, weed, Finish.HAIR, Join.CUT, 0.4)
	for i: int in 9:
		var turn: float = PI * 0.32 + i * PI * 1.36 / 8.0
		var way: Vector3 = Vector3(sin(turn), 0, cos(turn))
		_m.limb(way * 4.2 + Vector3(0, 0.6, -1.0), way * 6.4 + Vector3(sin(_idle + i) * 1.4, -17.0 - i % 3 * 3.0, -2.0), 1.4, 0.7, weed.darkened(0.15 * (i % 2)), Finish.HAIR)
	for i: int in 3:
		_m.ball(Vector3(3.6 - i * 0.4, 4.6 - i * 0.4, 1.8 - i * 2.0), Vector3(1.6, 1.0, 1.6), [Color(0.96, 0.94, 0.96), Color(0.94, 0.70, 0.80), Color(0.96, 0.94, 0.96)][i], Finish.CLOTH)
	_m.use_group(head)


## Blind, pale and very long. Has been smiling in the dark since before there were people.
func _add_olm() -> void:
	var gills: Color = Color(0.78, 0.22, 0.26)
	for z: float in [9.0, -9.0]:
		for side: float in [-1.0, 1.0]:
			var shift: float = 0.0 if z * side > 0.0 else PI
			var foot: Vector3 = Vector3(8.6 * side, 0.9 + _lift(shift) * 1.2, z + _stride(shift) * 3.0)
			_leg(Vector3(4.0 * side, 5.0, z), foot, 1.6, 1.1, Vector3(2.4 * side, 1.8, 0), _color, Finish.SKIN)
			for toe: float in [-1.0, 0.0, 1.0]:
				_m.limb(foot, foot + Vector3(1.6 * side + toe * 0.4, -0.4, 1.6 + toe), 0.5, 0.35, _color.darkened(0.08), Finish.SKIN)
	var last: Vector3 = Vector3(0, 6.0, 12.0)
	for i: int in 8:
		var next: Vector3 = Vector3(sin(_idle + _walk * 0.5 - i * 0.8) * 0.5 * i, 6.0 - i * 0.42, 12.0 - (i + 1) * 5.4)
		_m.limb(last, next, 5.4 - i * 0.52, 5.4 - (i + 1) * 0.52, _color, Finish.SKIN, Join.NEW if i == 0 else Join.SOFT, 1.4)
		last = next
	_m.block(last + Vector3(0, 1.6, 4.0), Vector3(0.4, 3.0, 7.0), 0.4, _color.lightened(0.12), Finish.SKIN)
	var head: Vector3 = Vector3(0, 7.2, 18.0 + _hit * 4.0)
	_m.ball(head, Vector3(5.8, 4.0, 6.6), _color.lightened(0.05), Finish.SKIN)
	_m.ball(head + Vector3(0, 0.2, 5.4), Vector3(4.6, 2.8, 3.8), _color.lightened(0.05), Finish.SKIN, Join.SOFT, 2.0)
	var gape: float = 0.5 + _hit * 2.4 + float(_pose.get("mouth", 0.0)) * 1.2
	_m.paint_ball(head + Vector3(0, -1.0, 7.6), Vector3(4.2, gape, 3.0), Color(0.30, 0.05, 0.08), Finish.SKIN)
	for side: float in [-1.0, 1.0]:
		_m.paint_limb(head + Vector3(3.6 * side, -0.8, 6.0), head + Vector3(4.8 * side, 0.8, 3.6), 0.35, Color(0.45, 0.16, 0.18), Finish.SKIN)
		_m.paint_ball(head + Vector3(3.4 * side, 1.8, 3.8), Vector3(0.7, 0.7, 1.4), _color.darkened(0.2), Finish.SKIN)
		for i: int in 3:
			var wave: float = sin(_idle + i + side) * 0.8
			var root: Vector3 = head + Vector3(4.6 * side, 1.4, -2.6 - i * 1.4)
			var tip: Vector3 = root + Vector3((6.6 - i) * side, 5.4 - i * 2.4 + wave, -2.4 - i)
			_m.limb(root, tip, 0.9, 0.5, gills, Finish.SKIN)
			for twig: int in 3:
				var knot: Vector3 = root.lerp(tip, 0.4 + twig * 0.28)
				_m.limb(knot, knot + Vector3(1.0 * side, 2.6, -1.2), 0.6, 0.25, gills.lightened(0.15), Finish.SKIN)


## A professor, reduced to the essential part. Rolls to the lecture hall on a tea trolley.
func _add_brain() -> void:
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_wheel(Vector3(5.6 * x, 2.2, 5.0 * z), 2.2, 0.6)
			_m.limb(Vector3(5.6 * x, 3.0, 5.0 * z), Vector3(5.6 * x, 21.0, 5.0 * z), 0.5, 0.5, FigureModel.STEEL, Finish.METAL)
	_m.block(Vector3(0, 8.0, 0), Vector3(7.0, 0.6, 6.4), 0.4, Color(0.45, 0.30, 0.17), Finish.WOOD)
	_m.block(Vector3(0, 9.8, 0), Vector3(4.4, 1.2, 3.4), 0.3, _color, Finish.LEATHER)
	_m.block(Vector3(0, 21.0, 0), Vector3(7.0, 0.6, 6.4), 0.4, Color(0.45, 0.30, 0.17), Finish.WOOD)
	_m.disc(Vector3(0, 23.6, 0), 6.4, 2.0, 0.6, Color(0.55, 0.76, 0.74), Finish.GLASS)
	_m.disc(Vector3(0, 25.6, 0), 6.6, 0.4, 0.3, FigureModel.STEEL, Finish.METAL)
	var pulse: float = 1.0 + sin(_idle) * 0.02 + float(_pose.get("mouth", 0.0)) * 0.05
	var flesh: Color = Color(0.86, 0.60, 0.60)
	for side: float in [-1.0, 1.0]:
		_m.ball(Vector3(2.7 * side, 31.0, 0), Vector3(3.6, 5.0, 6.0) * pulse, flesh, Finish.SKIN, Join.NEW if side < 0.0 else Join.SOFT, 0.4)
		for i: int in 5:
			var z: float = -4.0 + i * 2.0
			_m.paint_limb(Vector3(0.6 * side, 35.6 - absf(z) * 0.3, z), Vector3(5.8 * side, 30.0 + (i % 2) * 1.6, z + 1.2 * (i % 2)), 0.5, flesh.darkened(0.35), Finish.SKIN)
		var eye: Vector3 = Vector3(3.0 * side + sin(_idle + side) * 0.5, 30.0, 9.6 + _hit * 3.0)
		_m.limb(Vector3(2.4 * side, 29.0, 5.0), eye, 0.5, 0.4, flesh.darkened(0.15), Finish.SKIN)
		_m.ball(eye, Vector3.ONE * 1.7, PAPER, Finish.SHELL)
		_m.mark(eye + Vector3(0, 0, 1.7), Vector3(0, 0, 1), Vector2(1, 1), _glow() if _angry else FigureModel.BLACK)
		_m.ring(eye + Vector3(0, 0, 0.8), 2.0, 0.25, Color(0.75, 0.60, 0.25), Finish.METAL, Join.NEW, UPRIGHT)
	_m.block(Vector3(0, 37.0, -0.4), Vector3(6.0, 0.4, 6.0), 0.2, FigureModel.BLACK, Finish.CLOTH, Join.NEW, 0.0, Basis(Vector3.UP, PI / 4.0))
	_m.disc(Vector3(0, 35.8, -0.4), 3.6, 1.0, 0.3, FigureModel.BLACK, Finish.CLOTH)
	_m.limb(Vector3(0, 37.6, -0.4), Vector3(6.4, 36.0 + sin(_idle) * 0.4, 1.0), 0.3, 0.3, _color.lightened(0.2), Finish.CLOTH)


## Sourdough that nobody has fed for a while. It has helped itself.
func _add_dough() -> void:
	var breath: float = sin(_idle) * 0.5
	for i: int in 7:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 7.0 + 0.3) * Vector3(0, 0, 1)
		_m.ball(way * (8.4 + _stride(i) * 0.8) + Vector3(0, 2.6, 0), Vector3(5.0, 3.0, 5.0), _color.darkened(0.06), Finish.SKIN, Join.NEW if i == 0 else Join.SOFT, 2.6)
	_m.ball(Vector3(0, 9.0 + breath, 0), Vector3(9.4 - breath * 0.4, 9.6 + breath, 8.8), _color, Finish.SKIN, Join.SOFT, 3.0)
	_m.ball(Vector3(0.8, 19.0 + breath * 1.6, 0.6), Vector3(6.6, 6.0, 6.2), _color.lightened(0.05), Finish.SKIN, Join.SOFT, 3.0)
	for side: float in [-1.0, 1.0]:
		var hand: Vector3 = Vector3(14.0 * side, 9.0 + breath * 2.0, 5.0).lerp(Vector3(5.0 * side, 17.0, 17.0), _hit)
		_m.limb(Vector3(7.6 * side, 12.0, 1.0), hand, 2.8, 1.9, _color, Finish.SKIN, Join.SOFT, 2.4)
		_m.ball(Vector3(2.6 * side + 0.8, 20.6 + breath * 1.6, 5.8), Vector3(1.7, 2.0, 1.2), PAPER, Finish.SHELL)
		_m.mark(Vector3(2.6 * side + 0.8, 20.6 + breath * 1.6, 7.0), Vector3(0.2 * side, 0, 0.95), Vector2(1, 2), _glow() if _angry else FigureModel.BLACK)
	var mouth: float = 0.5 + float(_pose.get("mouth", 0.0)) * 1.6 + _hit * 2.0
	_m.paint_ball(Vector3(0.8, 16.6 + breath * 1.6, 6.4), Vector3(3.2, mouth, 2.4), Color(0.36, 0.20, 0.12), Finish.SKIN)
	for i: int in 9:
		var spot: Vector3 = Basis(Vector3.UP, i * 2.4) * Vector3(0, 5.0 + (i % 4) * 2.8, 8.6 - (i % 4) * 0.5)
		_m.ball(spot, Vector3.ONE * (0.8 + 0.4 * (i % 3) + breath * 0.2), _color.lightened(0.14), Finish.SKIN)
	# Somebody's name badge. He used to be on guard here.
	_m.block(Vector3(-3.4, 11.4, 8.6), Vector3(2.0, 1.1, 0.3), 0.2, Color(0.24, 0.34, 0.50), Finish.SHELL)


# --- What SPATZ made of people ------------------------------------------------

## Three tenants in one body. "lost" heads hang down and are no longer part of the discussion.
func _add_merged() -> void:
	var lost: int = int(_look.get("lost", 0))
	var cloth: Array[Color] = [Color(0.45, 0.30, 0.24), Color(0.28, 0.36, 0.44), Color(0.50, 0.46, 0.30)]
	var skin: Array[Color] = [Color(0.86, 0.68, 0.56), Color(0.66, 0.46, 0.34), Color(0.90, 0.78, 0.70)]
	for i: int in 5:
		var way: Vector3 = Basis(Vector3.UP, i * TAU / 5.0 + 0.3) * Vector3(0, 0, 1)
		var shift: float = i * TAU / 2.5
		var foot: Vector3 = way * 8.4 + Vector3(0, 1.2 + _lift(shift) * 2.4, _stride(shift) * 3.4)
		_leg(way * 4.6 + Vector3(0, 19.0, 0), foot, 2.9, 1.9, way * 1.4, cloth[i % 3].darkened(0.25), Finish.CLOTH)
		_m.ball(foot + Vector3(0, 0, 1.4), Vector3(2.0, 1.4, 3.0), [FigureModel.BLACK, skin[1], FigureModel.LEATHER][i % 3], Finish.LEATHER)
	var breath: float = sin(_idle) * 0.4
	_m.ball(Vector3(0, 21.0, 0), Vector3(9.8, 5.6, 7.4), cloth[0].darkened(0.1), Finish.CLOTH)
	_m.ball(Vector3(-4.6, 29.0 + breath, 0), Vector3(7.0, 8.2, 6.4), cloth[0], Finish.CLOTH, Join.SOFT, 2.0)
	_m.ball(Vector3(5.0, 28.0 - breath, 0.6), Vector3(6.8, 7.6, 6.6), cloth[1], Finish.CLOTH, Join.SOFT, 2.0)
	_m.ball(Vector3(0.4, 32.0, -1.6), Vector3(5.8, 7.8, 5.6), cloth[2], Finish.CLOTH, Join.SOFT, 2.0)
	# The seam. Somebody was in a hurry.
	for i: int in 6:
		var y: float = 19.0 + i * 2.8
		_m.paint_limb(Vector3(-1.4, y, 6.0), Vector3(1.8, y + 0.9, 6.0), 0.42, Color(0.20, 0.10, 0.08), Finish.LEATHER)
	_m.paint_limb(Vector3(0.2, 17.0, 6.6), Vector3(0.4, 36.0, 5.4), 0.5, Color(0.55, 0.16, 0.14), Finish.SKIN)
	for i: int in 4:
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var high: float = 33.0 if i < 2 else 26.0
		var rest: Vector3 = Vector3((15.0 - i) * side, 18.0 + i * 3.0 + sin(_idle + i) * 1.2, 4.0 + i)
		var hand: Vector3 = rest.lerp(Vector3(3.6 * side, 30.0 - i * 2.0, 17.0), _hit)
		var elbow: Vector3 = Vector3(13.6 * side, high - 7.0, 0.5 + _hit * 5.0)
		_m.limb(Vector3(8.6 * side, high, 0), elbow, 2.6, 2.1, cloth[(i + 1) % 3], Finish.CLOTH)
		_m.limb(elbow, hand, 2.0, 1.4, skin[i % 3], Finish.SKIN)
		_m.ball(hand, Vector3(1.8, 2.0, 1.7), skin[i % 3], Finish.SKIN, Join.SOFT, 0.6)
	var spots: Array[Vector3] = [Vector3(-7.4, 41.5, 1.0), Vector3(7.8, 40.0, 1.4), Vector3(0.4, 46.0, -0.4)]
	var hair: Array[Color] = [Color(0.36, 0.22, 0.14), Color(0.14, 0.12, 0.12), Color(0.74, 0.72, 0.68)]
	for i: int in 3:
		var gone: bool = i < lost
		var root: Vector3 = Vector3(spots[i].x * 0.72, 35.0, spots[i].z)
		var at: Vector3 = spots[i] + Vector3(sin(_idle + i * 2.0) * 0.7, cos(_idle * 1.3 + i) * 0.4, _hit * 1.6)
		if gone:
			at = Vector3(spots[i].x * 1.15, 33.5, 8.4)
		_m.limb(root, at, 2.2, 1.9, skin[i], Finish.SKIN)
		var tint: Color = skin[i].lerp(Color(0.52, 0.56, 0.50), 0.55) if gone else skin[i]
		_m.ball(at + Vector3(0, 0.8, 0.4), Vector3(4.0, 4.8, 4.4), tint, Finish.SKIN)
		for side: float in [-1.0, 1.0]:
			var eye: Vector3 = at + Vector3(1.6 * side, 1.4, 4.3)
			if gone:
				_m.paint_limb(eye + Vector3(-0.6, 0.6, 0), eye + Vector3(0.6, -0.6, 0), 0.28, FigureModel.BLACK, Finish.SKIN)
				_m.paint_limb(eye + Vector3(-0.6, -0.6, 0), eye + Vector3(0.6, 0.6, 0), 0.28, FigureModel.BLACK, Finish.SKIN)
			else:
				_m.paint_ball(eye, Vector3(1.0, 0.85, 1.0), PAPER, Finish.SHELL)
				_m.paint_ball(eye + Vector3(0.3 * (i - 1), 0, 0.2), Vector3(0.45, 0.5, 1.1), Color(0.7, 0.06, 0.04) if _angry else FigureModel.BLACK, Finish.GLASS)
		var mouth: float = 0.3 if gone else 0.6 + _hit * 1.0 + (float(_pose.get("mouth", 0.0)) * 1.2 if i == lost else 0.0)
		_m.paint_ball(at + Vector3(0.2, -1.8, 4.0), Vector3(1.5, mouth, 1.4), Color(0.28, 0.05, 0.05), Finish.SKIN)
		_m.ball(at + Vector3(0, 3.0 if i != 2 else 3.8, -1.0), Vector3(4.3, 3.2 if i != 1 else 4.0, 4.4), hair[i], Finish.HAIR)
	if lost < 2:
		_m.ring(spots[2] + Vector3(1.6, 1.4, 4.6), 1.1, 0.2, Color(0.75, 0.60, 0.25), Finish.METAL, Join.NEW, UPRIGHT)


## Lies in the water with only its back and its hunger above the surface. There is a sign in it.
func _add_catfish() -> void:
	var belly: Color = Color(0.70, 0.66, 0.54)
	var gape: float = 1.4 + _hit * 5.2 + float(_pose.get("mouth", 0.0)) * 2.4
	var rise: float = _hit * 5.0
	var last: Vector3 = Vector3(0, 6.5, 2.0)
	for i: int in 6:
		var next: Vector3 = Vector3(sin(_idle + _walk * 0.5 - i * 0.7) * 1.0 * i, 6.0 - i * 0.7, 2.0 - (i + 1) * 6.2)
		_m.limb(last, next, 9.6 - i * 1.2, 9.6 - (i + 1) * 1.2, _color, Finish.SKIN, Join.NEW if i == 0 else Join.SOFT, 2.0)
		last = next
	_m.block(last + Vector3(0, 4.0, -2.0), Vector3(0.6, 6.0, 4.0), 0.6, _color.darkened(0.2), Finish.SKIN, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.5))
	_m.block(Vector3(0, 16.0, -10.0), Vector3(0.6, 3.4, 3.0), 0.5, _color.darkened(0.2), Finish.SKIN, Join.NEW, 0.0, Basis(Vector3.RIGHT, -0.4))
	var head: Vector3 = Vector3(0, 9.0 + rise, 12.0 + _hit * 5.0)
	_m.ball(head, Vector3(13.0, 7.6, 12.0), _color, Finish.SKIN)
	_m.ball(head + Vector3(0, -3.8 - gape * 0.4, 3.0), Vector3(12.0, 4.6, 11.0), belly, Finish.SKIN, Join.SOFT, 1.6)
	_m.paint_ball(head + Vector3(0, -1.6, 9.6), Vector3(10.4, gape, 7.0), Color(0.34, 0.06, 0.09), Finish.SKIN)
	for i: int in 9:
		var x: float = -8.0 + i * 2.0
		_m.paint_ball(head + Vector3(x, -1.6 + gape * 0.8, 10.2 - absf(x) * 0.3), Vector3(0.5, 0.8, 4.0), IVORY, Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_bead(head + Vector3(8.6 * side, 4.6, 5.4), 1.5, Vector3(0.6 * side, 0.4, 0.7).normalized())
		var root: Vector3 = head + Vector3(8.8 * side, 0.6, 9.0)
		var bend: Vector3 = root + Vector3(9.0 * side, 7.0 + sin(_idle + side) * 2.0, 5.0 + _hit * 8.0)
		_m.limb(root, bend, 1.1, 0.8, _color.lightened(0.12), Finish.SKIN)
		_m.limb(bend, bend + Vector3(5.0 * side - _hit * 8.0 * side, -6.0 + sin(_idle * 1.4) * 2.0, 6.0), 0.8, 0.4, _color.lightened(0.12), Finish.SKIN, Join.SOFT, 0.4)
		_m.limb(head + Vector3(3.6 * side, -5.4, 11.0), head + Vector3(5.0 * side, -9.0, 15.0), 0.6, 0.3, belly.darkened(0.15), Finish.SKIN)
		_m.block(Vector3(12.0 * side, 4.0, 4.0), Vector3(4.6, 0.6, 3.0), 0.5, _color.darkened(0.15), Finish.SKIN, Join.NEW, 0.0, Basis(Vector3.BACK, -0.4 * side))
	for i: int in 7:
		_m.paint_ball(Vector3((i % 3 - 1) * 4.0, 15.0 - (i % 2), 2.0 - i * 4.0), Vector3(1.6, 3.0, 2.0), _color.lightened(0.10), Finish.SKIN)
	# "Baden verboten". It did not read it, it ate it.
	_m.limb(Vector3(4.0, 13.0, -6.0), Vector3(6.6, 25.0, -8.0), 0.5, 0.5, FigureModel.STEEL, Finish.METAL)
	_m.block(Vector3(6.8, 26.0, -7.6), Vector3(4.6, 2.6, 0.4), 0.3, PAPER, Finish.SHELL)
	_m.paint_limb(Vector3(3.0, 24.4, -7.2), Vector3(10.6, 27.6, -7.2), 0.5, Color(0.75, 0.12, 0.10), Finish.SHELL)
	_m.ring(Vector3(0, 2.0, 0.0), 15.5, 0.7, Color(0.75, 0.86, 0.88), Finish.WATER, Join.NEW, Basis.IDENTITY)


## A spare organ that nobody has collected. It has learned to walk and has high hopes.
func _add_organ() -> void:
	var beat: float = 1.0 + sin(_idle * 2.0) * 0.06
	var kind: int = int(_look.get("sort", 0))
	var middle: Vector3 = Vector3(0, 7.0 + absf(_stride()) * 1.6 + _hit * 3.0, _hit * 6.0)
	var vein: Color = _color.darkened(0.35)
	for i: int in 6:
		var way: Vector3 = Basis(Vector3.UP, (i + 0.5) * TAU / 6.0) * Vector3(0, 0, 1)
		_leg(middle + way * 2.6 - Vector3(0, 1.4, 0), way * 7.6 + Vector3(0, 0.5 + _lift(i * PI) * 1.8, _stride(i * PI) * 2.0), 0.9, 0.5, Vector3(0, 3.0, 0), vein, Finish.SKIN)
	if kind == 1:
		for side: float in [-1.0, 1.0]:
			_m.ball(middle + Vector3(2.8 * side, 0.8, 0), Vector3(3.0, 5.2, 3.6) * beat, _color, Finish.SKIN, Join.NEW if side < 0.0 else Join.SOFT, 0.8)
		_m.limb(middle + Vector3(0, 3.4, 0), middle + Vector3(0, 9.6, -0.6), 1.2, 1.4, PAPER.darkened(0.1), Finish.SKIN)
	else:
		_m.ball(middle, Vector3(4.6, 4.8, 4.2) * beat, _color, Finish.SKIN)
		_m.ball(middle + Vector3(1.6, -2.4, 0.6), Vector3(3.2, 3.6, 3.2) * beat, _color.darkened(0.08), Finish.SKIN, Join.SOFT, 1.6)
		for i: int in 3:
			_m.limb(middle + Vector3(-1.8 + i * 1.8, 3.4, 0), middle + Vector3(-3.4 + i * 3.2, 8.0 + sin(_idle + i) * 0.6, -0.8), 1.2, 0.9, [Color(0.30, 0.34, 0.55), _color.lightened(0.15), vein][i], Finish.SKIN)
	for i: int in 3:
		_m.paint_limb(middle + Vector3(-3.4 + i * 2.0, 3.0, 3.4), middle + Vector3(-1.0 + i * 1.6, -3.0, 3.6), 0.4, vein, Finish.SKIN)
	var eye: Vector3 = middle + Vector3(0.4, 1.2, 4.2)
	_m.ball(eye, Vector3.ONE * 1.8, PAPER, Finish.SHELL)
	_m.paint_ball(eye + Vector3(0, 0, 1.6), Vector3(0.9, 0.9, 0.8), Color(0.75, 0.10, 0.06) if _angry else Color(0.20, 0.36, 0.42), Finish.GLASS)
	_m.mark(eye + Vector3(0, 0, 1.8), Vector3(0, 0, 1), Vector2(1, 2), FigureModel.BLACK)
	# The tag it was stored with.
	_m.limb(middle + Vector3(-3.6, 0, 1.6), middle + Vector3(-6.0, -3.0, 2.6), 0.2, 0.2, PAPER, Finish.CLOTH)
	_m.block(middle + Vector3(-6.4, -4.4, 2.8), Vector3(1.5, 1.7, 0.2), 0.1, IVORY, Finish.CLOTH, Join.NEW, 0.0, Basis(Vector3.BACK, 0.2 + sin(_idle) * 0.1))


## Was asked to finish the minster. Nobody said where the material should come from. "bare" is without the scaffold.
func _add_builder() -> void:
	var bare: bool = bool(_look.get("bare", false))
	var bone: Color = Color(0.82, 0.77, 0.64)
	var sway: float = sin(_idle) * 0.5
	for side: float in [-1.0, 1.0]:
		var shift: float = 0.0 if side > 0.0 else PI
		var foot: Vector3 = Vector3(9.6 * side, 3.0 + _lift(shift) * 3.4, _stride(shift) * 7.0)
		_m.block(foot, Vector3(5.0, 3.0, 6.4), 0.7, _color.darkened(0.12), Finish.SHELL)
		_m.block(foot * Vector3(1, 0, 0.6) + Vector3(0, 12.0 + _lift(shift) * 2.0, 0), Vector3(3.6, 6.0, 3.8), 0.7, _color, Finish.SHELL)
		_m.limb(foot * Vector3(1, 0, 0.3) + Vector3(0, 18.0, 0), Vector3(7.4 * side, 31.0, 0), 2.0, 2.4, bone, Finish.SHELL)
		_m.ball(foot * Vector3(1, 0, 0.3) + Vector3(0, 19.0, 1.0), Vector3(3.0, 2.6, 3.0), bone, Finish.SHELL)
	_m.block(Vector3(0, 34.0, 0), Vector3(11.0, 4.0, 7.0), 0.8, _color.darkened(0.08), Finish.SHELL)
	_m.block(Vector3(sway * 0.3, 47.0, 0), Vector3(13.6, 9.6, 8.0), 0.8, _color, Finish.SHELL)
	for y: int in 3:
		_m.paint_block(Vector3(0, 40.8 + y * 5.0, 8.0), Vector3(14, 0.35, 1.2), _color.darkened(0.45), Finish.SHELL)
		_m.paint_block(Vector3(-7.0 + (y % 2) * 6.0, 43.3 + y * 5.0, 8.0), Vector3(0.35, 2.4, 1.2), _color.darkened(0.45), Finish.SHELL)
	# A pointed window where other people keep a heart. Somebody is still in there.
	_m.paint_ball(Vector3(sway * 0.3, 47.6, 8.0), Vector3(4.4, 7.2, 1.6), FigureModel.BLACK, Finish.GLASS)
	for i: int in 4:
		for side: float in [-1.0, 1.0]:
			_m.limb(Vector3(0.6 * side + sway * 0.3, 43.0 + i * 2.6, 8.4), Vector3(3.6 * side + sway * 0.3, 43.8 + i * 2.6, 7.6), 0.6, 0.5, bone, Finish.SHELL)
	_m.ball(Vector3(sway * 0.3, 47.0, 7.8), Vector3(1.6, 1.8, 1.0), Color(1.0, 0.45, 0.16), Finish.GLOW)
	for side: float in [-1.0, 1.0]:
		var rest: Vector3 = Vector3(21.0 * side, 24.0 + sway * 2.0, 6.0)
		var hand: Vector3 = rest.lerp(Vector3(7.0 * side, 42.0 + side * 4.0, 24.0), _hit)
		var elbow: Vector3 = Vector3(20.0 * side, 41.0, -1.0 + _hit * 8.0)
		_m.block(Vector3(16.0 * side, 55.0, 0), Vector3(4.4, 4.0, 5.4), 0.8, _color.lightened(0.06), Finish.SHELL)
		_m.limb(Vector3(17.0 * side, 53.0, 0), elbow, 2.6, 2.2, bone, Finish.SHELL)
		_m.limb(elbow, hand, 2.8, 2.4, bone.darkened(0.08), Finish.SHELL)
		if side > 0.0:
			_m.block(hand + Vector3(0, -2.0, 6.0), Vector3(4.4, 0.6, 5.6), 0.3, FigureModel.STEEL, Finish.METAL)
			_m.limb(hand, hand + Vector3(0, -1.0, 3.0), 1.4, 1.2, FigureModel.WOOD, Finish.WOOD)
			_m.paint_ball(hand + Vector3(1.0, -1.6, 8.0), Vector3(3.4, 1.4, 3.4), FigureModel.BLOOD)
		else:
			_m.block(hand + Vector3(0, -2.0, 1.6), Vector3(4.4, 4.0, 4.0), 0.7, _color.darkened(0.1), Finish.SHELL)
	var head: Vector3 = Vector3(sway, 65.0, 3.0 + _hit * 3.0)
	_m.limb(Vector3(0, 57.0, 0), head, 4.0, 3.4, bone, Finish.SHELL)
	_m.block(head, Vector3(5.2, 4.6, 5.4), 1.2, _color.lightened(0.10), Finish.SHELL)
	_m.block(head + Vector3(0, -3.2 - float(_pose.get("mouth", 0.0)) * 1.4 - _hit * 1.4, 4.0), Vector3(4.0, 1.4, 4.2), 0.8, _color.darkened(0.05), Finish.SHELL)
	for side: float in [-1.0, 1.0]:
		_eye(head + Vector3(2.4 * side, 1.2, 5.6), 1.0)
		_m.limb(head + Vector3(3.6 * side, 4.0, -1.0), head + Vector3(6.0 * side, 9.6, -3.0), 1.4, 0.5, _color, Finish.SHELL)
	# He carries what is still missing up there.
	_m.block(head + Vector3(0, 7.4, -1.0), Vector3(3.2, 3.0, 3.2), 0.6, _color.lightened(0.04), Finish.SHELL)
	_m.limb(head + Vector3(0, 9.0, -1.0), head + Vector3(0, 21.0, -1.0), 2.8, 0.5, _color.lightened(0.04), Finish.SHELL)
	if bare:
		return
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			_m.limb(Vector3(15.6 * x, 30.0, 9.8 * z), Vector3(15.6 * x, 66.0, 9.8 * z), 0.6, 0.6, FigureModel.STEEL, Finish.METAL)
		for y: float in [33.0, 58.0]:
			_m.limb(Vector3(15.6 * x, y, -11.0), Vector3(15.6 * x, y, 11.0), 0.6, 0.6, FigureModel.STEEL, Finish.METAL)
	for y: float in [33.0, 58.0]:
		_m.limb(Vector3(-17.0, y, 9.8), Vector3(17.0, y, 9.8), 0.6, 0.6, FigureModel.STEEL, Finish.METAL)
		_m.block(Vector3(0, y + 0.8, -11.4), Vector3(17.0, 0.5, 2.6), 0.2, FigureModel.WOOD, Finish.WOOD)
	_m.limb(Vector3(-15.6, 34.0, 10.2), Vector3(15.6, 57.0, 10.2), 0.5, 0.5, FigureModel.STEEL, Finish.METAL)
