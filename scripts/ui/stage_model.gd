class_name StageModel
extends RefCounted

## Builds the solid scenery of a picture beside a conversation: walls, furniture, vehicles.
## Takes the same places as ScenePainter, so y runs downwards and the floor is at 0. "z" is how
## far something stands towards whoever looks at it.

const Finish = FigureModel.Finish
const Join = FigureModel.Join
## Surfaces are made for figures, which are drawn about twice as large as they are.
const SCALE: float = 0.5
const FRONT: Basis = Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))
const SIDEWAYS: Basis = Basis(Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1))

var m: FigureModel = FigureModel.new()
## How the next shapes join the last one. "soft" rounds the seam.
var join: FigureModel.Join = Join.NEW
var soft: float = 0.0


func _init() -> void:
	m.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * SCALE), Vector3.ZERO)


## Returns the model of whatever "maker" puts on the stage.
static func build(maker: Callable) -> FigureModel:
	var stage: StageModel = StageModel.new()
	maker.call(stage)
	return stage.m


## Everything after this melts into the last shape.
func melt(seam: float = 1.0) -> void:
	join = Join.SOFT
	soft = seam


## Everything after this is taken away from the last shape.
func carve(seam: float = 0.2) -> void:
	join = Join.CUT
	soft = seam


## Everything after this only changes the colour of the last shape.
func stain() -> void:
	join = Join.PAINT
	soft = 0.0


func fresh() -> void:
	join = Join.NEW
	soft = 0.0


## A block with its upper left corner at x and y. Its front is at z.
func box(x: float, y: float, wide: float, high: float, z: float, deep: float, color: Color, finish: FigureModel.Finish = Finish.WOOD, edge: float = 1.0, turn: float = 0.0) -> void:
	var half: Vector3 = Vector3(wide, high, deep) / 2.0
	m.block(Vector3(x + half.x, -(y + half.y), z - half.z), half, minf(edge, minf(half.x, minf(half.y, half.z))), color, finish, join, soft, Basis(Vector3.BACK, -turn))


## A block around its middle, turned freely.
func slab(x: float, y: float, z: float, half: Vector3, color: Color, finish: FigureModel.Finish = Finish.WOOD, edge: float = 1.0, turn: Vector3 = Vector3.ZERO) -> void:
	m.block(Vector3(x, -y, z), half, minf(edge, minf(half.x, minf(half.y, half.z))), color, finish, join, soft, Basis.from_euler(turn))


func rod(x1: float, y1: float, x2: float, y2: float, z: float, thick: float, color: Color, finish: FigureModel.Finish = Finish.METAL, thin: float = -1.0, z2: float = NAN) -> void:
	m.limb(Vector3(x1, -y1, z), Vector3(x2, -y2, z if is_nan(z2) else z2), thick, thick if thin < 0.0 else thin, color, finish, join, soft)


func ball(x: float, y: float, z: float, radii: Vector3, color: Color, finish: FigureModel.Finish = Finish.CLOTH, turn: Vector3 = Vector3.ZERO) -> void:
	m.ball(Vector3(x, -y, z), radii, color, finish, join, soft, Basis.from_euler(turn))


## A round plate that faces whoever looks at it.
func plate(x: float, y: float, z: float, radius: float, half: float, color: Color, finish: FigureModel.Finish = Finish.METAL, edge: float = 0.6) -> void:
	m.disc(Vector3(x, -y, z), radius, half, minf(edge, half), color, finish, join, FRONT, soft)


func hoop(x: float, y: float, z: float, radius: float, thick: float, color: Color, finish: FigureModel.Finish = Finish.METAL) -> void:
	m.ring(Vector3(x, -y, z), radius, thick, color, finish, join, FRONT)


## A round plate or a barrel that stands upright.
func drum(x: float, y: float, z: float, radius: float, high: float, color: Color, finish: FigureModel.Finish = Finish.METAL, edge: float = 0.6) -> void:
	m.disc(Vector3(x, -(y + high / 2.0), z), radius, high / 2.0, minf(edge, high / 2.0), color, finish, join, Basis.IDENTITY, soft)


## A wheel seen from the front of its hub.
func wheel(x: float, y: float, z: float, radius: float, half: float, rim: Color = FigureModel.STEEL) -> void:
	plate(x, y, z, radius, half, FigureModel.RUBBER, Finish.LEATHER, 2.0)
	plate(x, y, z + 0.8, radius * 0.58, half, rim, Finish.METAL)
	plate(x, y, z + 1.6, radius * 0.18, half, FigureModel.DARK_STEEL, Finish.METAL)
	for i: int in 5:
		var way: Vector2 = Vector2.from_angle(i * TAU / 5.0 + 0.3) * radius * 0.38
		ball(x + way.x, y + way.y, z + half + 0.8, Vector3(1.0, 1.0, 0.7), FigureModel.DARK_STEEL, Finish.METAL)
