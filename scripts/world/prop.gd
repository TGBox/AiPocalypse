class_name Prop
extends Node2D

## One fixed thing on the map: wall, furniture or usable object. Drawn once,
## apart from the few kinds that blink.

const WALL_HEIGHT: float = 50.0
const HOUSE_HEIGHT: float = 78.0
const ROOF_STEP: float = 9.0
## Plaster and roof of the town houses, by map symbol.
const PLASTER: Dictionary = {
	"1": [Color(0.70, 0.58, 0.36), Color(0.45, 0.20, 0.13)], "2": [Color(0.58, 0.40, 0.34), Color(0.34, 0.17, 0.13)],
	"3": [Color(0.50, 0.56, 0.46), Color(0.42, 0.22, 0.14)], "4": [Color(0.46, 0.53, 0.58), Color(0.27, 0.24, 0.25)],
	"5": [Color(0.72, 0.67, 0.57), Color(0.49, 0.25, 0.15)],
}
const TALL: Array[String] = ["house", "brick", "train", "wall", "timber", "white", "gothic", "pillar", "shelf", "server", "vending", "tree", "door", "gate", "portal", "stall", "lift", "mast", "bunk"]
## What gets cut down to its foundations, with the color of the cut.
const WALLS: Dictionary = {
	"wall": Color(0.40, 0.33, 0.26), "timber": Color(0.62, 0.55, 0.42), "white": Color(0.74, 0.74, 0.70), "brick": Color(0.50, 0.25, 0.18),
	"gothic": Color(0.42, 0.39, 0.37), "pillar": Color(0.45, 0.43, 0.44), "train": Color(0.55, 0.14, 0.11), "house": Color.WHITE,
}
const STUMP_HEIGHT: float = 7.0
## Things with a long side. They are mirrored when the camera looks along the other axis.
const TURNING: Array[String] = ["pew", "goal", "chair", "bed", "fence", "sandbags", "stairs", "boat", "glider", "wreck", "shelf", "server", "vending", "locker", "altar", "socket", "corpse", "dogwreck", "clock", "van", "coffin", "bunk", "workbench", "optable"]
const ANIMATED: Array[String] = ["candles", "server", "terminal", "socket", "altar", "lamp", "clock", "display", "radio", "ticket", "mast", "hearth", "cauldron", "grindstone"]
const LIGHTS: Dictionary = {
	"lamp": Color(1.0, 0.82, 0.5), "candles": Color(1.0, 0.7, 0.35), "terminal": Color(0.4, 1.0, 0.5),
	"server": Color(0.35, 0.7, 1.0), "socket": Color(0.5, 0.7, 1.0), "altar": Color(1.0, 0.7, 0.4),
	"hearth": Color(1.0, 0.6, 0.25), "cauldron": Color(1.0, 0.6, 0.25), "display": Color(1.0, 0.4, 0.25), "lift": Color(0.8, 0.9, 1.0), "vending": Color(0.9, 0.5, 0.4),
}

static var windows_lit: bool = false
## Part of the map in the picture, with some room around it. Nothing outside needs to move.
static var sight: Rect2 = Rect2()
## Walls show only their foundations.
static var flat: bool = false

var kind: String = ""
var cell: Vector2i = Vector2i.ZERO
var object: Dictionary = {}
var map: HexMap = null

var _time: float = 0.0
var _tick: float = 0.0


static func create(prop_kind: String, at: Vector2i, on_map: HexMap, data: Dictionary = {}) -> Prop:
	var prop: Prop = Prop.new()
	prop.kind = prop_kind
	prop.cell = at
	prop.map = on_map
	prop.object = data
	prop.position = HexGrid.to_pixel(Vector2(at))
	prop._tick = Painter.noise(at, 77) * 0.15 # Otherwise all of them would be drawn in the same frame.
	return prop


## Godot switches the processing on when the node enters the tree, so it can only be switched off here.
func _ready() -> void:
	set_process(kind in ANIMATED)


func is_tall() -> bool:
	return kind in TALL


## Usable things are never cut, even if they look like a wall.
func is_wall() -> bool:
	return WALLS.has(kind) and object.is_empty()


## Tall furniture without a use turns transparent while the walls are flat.
func gives_way() -> bool:
	return is_tall() and object.is_empty() and not is_wall()


func _process(delta: float) -> void:
	_time += delta
	_tick += delta
	if _tick > 0.15 and sight.has_point(position):
		_tick = 0.0
		queue_redraw()


func _same_kind(offset: Vector2i) -> bool:
	return map.tile(cell + offset).get("prop", "") == kind


## True if the side that faces this way on the map cannot be seen.
func _hidden(side: Vector2i) -> bool:
	return HexGrid.to_pixel(Vector2(side)).y < 0.0


func _draw() -> void:
	var started: int = PerfProbe.begin()
	_draw_all()
	PerfProbe.end("props", started)


func _draw_all() -> void:
	var tone: float = Painter.noise(cell)
	var base: Vector2 = Vector2.ZERO
	if flat and is_wall():
		_draw_stump(tone)
		return
	Painter.mirrored = kind in TURNING and HexGrid.turn % 2 == 1 and not object.get("sleeping", false)
	if Painter.mirrored:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
	_draw_kind(tone, base)
	Painter.mirrored = false


func _draw_kind(tone: float, base: Vector2) -> void:
	match kind:
		"wall": _draw_wall(tone)
		"timber": _draw_timber(tone)
		"white": _draw_white()
		"house": _draw_house(tone)
		"brick": _draw_brick(tone)
		"train": _draw_train()
		"gothic": _draw_gothic(tone)
		"pillar":
			Painter.box(self, base, Vector2(0.9, 0.9), 5, Color(0.42, 0.40, 0.40))
			Painter.box(self, base, Vector2(0.6, 0.6), 66, Color(0.45, 0.43, 0.44))
			Painter.box(self, base + Vector2(0, -62), Vector2(0.9, 0.9), 6, Color(0.48, 0.46, 0.46))
		"rubble":
			for i: int in 6:
				var spot: Vector2 = Vector2(Painter.noise(cell, i) * 22 - 11, Painter.noise(cell, i + 6) * 12 - 5)
				Painter.box(self, spot, Vector2.ONE * (0.25 + Painter.noise(cell, i + 12) * 0.25), 4 + Painter.noise(cell, i + 3) * 11, Color(0.42, 0.37, 0.32).darkened(tone * 0.2))
		"crate", "chest": _draw_crate(tone)
		"barrel": _draw_barrel(tone)
		"table", "desk", "counter": _draw_table()
		"chair":
			if not _hidden(Vector2i(-1, 0)):
				Painter.box(self, base + Vector2(0, 2), Vector2(0.4, 0.4), 8, Color(0.40, 0.29, 0.18))
				Painter.box(self, base + Vector2(4, 5), Vector2(0.4, 0.1), 19, Color(0.37, 0.26, 0.16))
				return
			Painter.box(self, base + Vector2(0, 2), Vector2(0.4, 0.4), 8, Color(0.40, 0.29, 0.18))
			Painter.box(self, base + Vector2(-4, -1), Vector2(0.4, 0.1), 19, Color(0.37, 0.26, 0.16))
		"tree": _draw_tree(tone)
		"lamp": _draw_lamp()
		"shelf": _draw_shelf(tone)
		"stall": _draw_stall(tone)
		"wreck":
			Painter.box(self, base, Vector2(1.0, 1.0), 14, Color(0.42, 0.26, 0.18).lerp(Color(0.30, 0.36, 0.38), tone))
			Painter.box(self, base + Vector2(0, -14), Vector2(0.8, 0.8), 9, Color(0.20, 0.22, 0.23))
			Painter.panel(self, base, true, 0.1, 0.4, 2, 9, Color(0.10, 0.09, 0.08))
		"fence":
			for i: int in 4:
				var post: Vector2 = Vector2(-12, -9) + Vector2(8, 6) * i
				Painter.limb(self, post, post + Vector2(0, -15), 1.0, Color(0.45, 0.36, 0.25))
			draw_line(Vector2(-14, -20), Vector2(14, 1), Color(0.50, 0.40, 0.28), 2.0)
		"server": _draw_server()
		"sandbags":
			for i: int in 3:
				Painter.box(self, base + Vector2(0, 2 - i * 5.0), Vector2(1.0, 0.8 - i * 0.15), 5, Color(0.50, 0.44, 0.31).darkened(i * 0.05))
		"pew":
			Painter.box(self, base + Vector2(0, 2), Vector2(1.0, 0.5), 9, Color(0.34, 0.22, 0.13))
			Painter.box(self, base + (Vector2(4, -3) if _hidden(Vector2i(0, -1)) else Vector2(-4, 5)), Vector2(1.0, 0.12), 20, Color(0.30, 0.19, 0.11))
		"litter":
			for i: int in 9:
				var leaf: Vector2 = Vector2(Painter.noise(cell, i) * 24 - 12, Painter.noise(cell, i + 20) * 12 - 6)
				draw_colored_polygon(Painter.diamond(leaf, 0.2), Color(0.55, 0.33, 0.12).lerp(Color(0.68, 0.62, 0.48), Painter.noise(cell, i + 40)))
		"candles": _draw_candles()
		"vending":
			Painter.box(self, base, Vector2(0.9, 0.8), 40, Color(0.55, 0.18, 0.14))
			if _hidden(Vector2i(0, 1)):
				return
			Painter.panel(self, base, true, 0.15, 0.7, 14, 34, Color(0.75, 0.70, 0.45))
			Painter.panel(self, base, true, 0.15, 0.85, 4, 9, Color(0.10, 0.08, 0.08))
		"fountain":
			Painter.box(self, base, Vector2(1.5, 1.5), 9, Color(0.46, 0.44, 0.40))
			draw_colored_polygon(Painter.diamond(Vector2(0, -9), 1.2), Color(0.14, 0.17, 0.15))
			Painter.box(self, base + Vector2(0, -8), Vector2(0.35, 0.35), 24, Color(0.50, 0.48, 0.43))
			draw_circle(Vector2(0, -35), 4, Color(0.55, 0.45, 0.22))
		"bed":
			Painter.box(self, base, Vector2(0.8, 1.2), 7, Color(0.33, 0.25, 0.17))
			Painter.box(self, base + Vector2(0, -7), Vector2(0.72, 1.1), 3, Color(0.45, 0.47, 0.40))
			Painter.box(self, base + (Vector2(6, -14) if _hidden(Vector2i(0, -1)) or object.get("sleeping", false) else Vector2(-6, -5)), Vector2(0.6, 0.3), 2, Color(0.72, 0.70, 0.62))
			if object.get("sleeping", false):
				_draw_sleeper(tone)
		"coffin":
			Painter.box(self, base, Vector2(0.75, 1.55), 4, Color(0.30, 0.31, 0.32))
			Painter.box(self, base + Vector2(0, -4), Vector2(0.62, 1.4), 11, Color(0.44, 0.28, 0.16))
			draw_set_transform(base + Vector2(0, -15))
			draw_colored_polygon(PackedVector2Array([Vector2(8, -6), Vector2(13, -2), Vector2(-9, 13), Vector2(-14, 9)]), Color(0.80, 0.76, 0.68))
			draw_colored_polygon(PackedVector2Array([Vector2(7, -4), Vector2(11, -1), Vector2(6, 3), Vector2(2, 0)]), Color(0.93, 0.92, 0.88))
			draw_set_transform(Vector2.ZERO)
		"door", "gate": _draw_door()
		"locker":
			Painter.box(self, base, Vector2(0.7, 0.8), 38, Color(0.33, 0.40, 0.38))
			if _hidden(Vector2i(0, 1)):
				return
			Painter.panel(self, base, true, 0.47, 0.51, 4, 35, Color(0.12, 0.14, 0.14))
			Painter.panel(self, base, true, 0.2, 0.4, 26, 31, Color(0.22, 0.27, 0.26))
		"board":
			Painter.limb(self, Vector2(-9, 0), Vector2(-9, -34), 2.0, Color(0.38, 0.27, 0.17))
			Painter.limb(self, Vector2(9, 0), Vector2(9, -34), 2.0, Color(0.38, 0.27, 0.17))
			draw_rect(Rect2(-13, -38, 26, 20), Color(0.30, 0.21, 0.13))
			draw_rect(Rect2(-11, -36, 10, 12), Color(0.80, 0.77, 0.66))
			draw_rect(Rect2(1, -35, 9, 7), Color(0.75, 0.68, 0.45))
			draw_rect(Rect2(2, -26, 8, 6), Color(0.78, 0.76, 0.70))
		"sign":
			Painter.limb(self, Vector2(0, 0), Vector2(0, -28), 2.0, Color(0.42, 0.42, 0.40))
			draw_rect(Rect2(-13, -38, 26, 13), Painter.OUTLINE)
			draw_rect(Rect2(-12, -37, 24, 11), Color(0.78, 0.66, 0.24))
			for i: int in 3:
				draw_line(Vector2(-9, -34 + i * 3), Vector2(8 - i * 3, -34 + i * 3), Color(0.2, 0.17, 0.1), 1.0)
		"pump":
			Painter.box(self, base, Vector2(1.1, 0.9), 16, Color(0.24, 0.38, 0.34))
			Painter.box(self, base + Vector2(-5, -14), Vector2(0.4, 0.4), 22, Color(0.28, 0.44, 0.40))
			draw_circle(Vector2(7, -22), 6, Painter.OUTLINE)
			draw_circle(Vector2(7, -22), 5, Color(0.82, 0.80, 0.70))
			draw_line(Vector2(7, -22), Vector2(4, -20), Color(0.7, 0.1, 0.1), 1.0)
		"hatch":
			draw_colored_polygon(Painter.diamond(base, 1.0), Color(0.40, 0.36, 0.28))
			draw_colored_polygon(Painter.diamond(base, 0.8), Color(0.04, 0.04, 0.04))
			for i: int in 3:
				draw_line(Vector2(-6 + i, -4 + i * 4), Vector2(5 + i, -4 + i * 4), Color(0.45, 0.42, 0.36).darkened(i * 0.2), 1.0)
		"corpse":
			Painter.limb(self, Vector2(-9, 1), Vector2(2, -2), 5.0, Color(0.72, 0.47, 0.16))
			Painter.limb(self, Vector2(3, -1), Vector2(12, 4), 2.0, Color(0.74, 0.70, 0.60))
			draw_circle(Vector2(-12, 0), 4, Color(0.80, 0.77, 0.66))
			draw_rect(Rect2(-14, -1, 1, 2), Color.BLACK)
		"portal", "lift": _draw_portal()
		"plinth":
			Painter.box(self, base, Vector2(0.9, 0.9), 6, Color(0.45, 0.43, 0.40))
			Painter.box(self, base + Vector2(0, -6), Vector2(0.65, 0.65), 20, Color(0.50, 0.48, 0.44))
			Painter.panel(self, base + Vector2(0, -4), true, 0.35, 0.8, 5, 14, Color(0.55, 0.42, 0.18))
		"planter":
			Painter.box(self, base, Vector2(0.85, 0.85), 14, Color(0.52, 0.34, 0.25))
			Painter.box(self, base + Vector2(0, -12), Vector2(0.7, 0.7), 2, Color(0.20, 0.14, 0.10))
			for i: int in 7:
				var stem: Vector2 = base + Vector2(-15 + i * 5, -15 + (i % 3) * 2)
				draw_line(stem, stem + Vector2(-3 + (i * 5) % 7, -9 - i % 3 * 4), Color(0.42, 0.34, 0.18), 1.5)
				draw_circle(stem + Vector2(-3 + (i * 5) % 7, -9 - i % 3 * 4), 1.8, Color(0.50, 0.20, 0.16))
		"mailbox":
			Painter.box(self, base, Vector2(0.5, 0.5), 28, Color(0.74, 0.58, 0.14))
			Painter.panel(self, base + Vector2(0, -3), true, 0.35, 0.68, 14, 16, Color(0.1, 0.1, 0.1))
		"altar": _draw_altar()
		"site", "workbench", "grindstone", "crops", "bunk", "cauldron", "bell", "optable", "grave": HomeProps.draw(self)
		"stairs":
			for i: int in 6:
				Painter.box(self, base + Vector2(5 - i * 2.0, 5 - i * 1.6), Vector2(0.9, 0.22), 6 + i * 6.0, Color(0.46, 0.44, 0.44))
		"ticket":
			Painter.box(self, base, Vector2(0.45, 0.45), 27, Color(0.60, 0.22, 0.16))
			draw_rect(Rect2(-6, -25, 6, 5), Color(0.3, 0.9, 0.4) if fmod(_time, 1.0) < 0.5 else Color(0.1, 0.3, 0.15))
			draw_rect(Rect2(-6, -16, 5, 4), Color(0.88, 0.86, 0.78))
		"display":
			Painter.limb(self, Vector2(-10, 0), Vector2(-10, -30), 2.0, Color(0.3, 0.3, 0.3))
			Painter.limb(self, Vector2(10, 0), Vector2(10, -30), 2.0, Color(0.3, 0.3, 0.3))
			draw_rect(Rect2(-18, -52, 36, 22), Painter.OUTLINE)
			draw_rect(Rect2(-16, -50, 32, 18), Color(0.12, 0.05, 0.04))
			var red: Color = Color(1.0, 0.25, 0.12, 0.75 + 0.25 * sin(_time * 5.0))
			draw_string(UiKit.head_font(), Vector2(-16, -34), str(object.get("shows", "17")), HORIZONTAL_ALIGNMENT_CENTER, 32, 18, red)
		"vitrine": _draw_vitrine(base)
		"goal": _draw_goal()
		"hearth": _draw_hearth()
		"clock":
			Painter.box(self, base, Vector2(0.9, 0.5), 60, Color(0.38, 0.26, 0.20))
			draw_circle(Vector2(-5, -44), 11, Color(0.70, 0.55, 0.20))
			draw_circle(Vector2(-5, -44), 9, Color(0.16, 0.24, 0.42))
			draw_line(Vector2(-5, -44), Vector2(-5, -44) + Vector2.from_angle(_time * 0.4) * 7.0, Color(0.95, 0.85, 0.5), 1.0)
			draw_line(Vector2(-5, -44), Vector2(-5, -44) + Vector2.from_angle(-_time * 0.1) * 5.0, Color(0.95, 0.85, 0.5), 1.0)
		"radio":
			Painter.box(self, base, Vector2(0.9, 0.6), 14, Color(0.36, 0.25, 0.16))
			Painter.box(self, base + Vector2(0, -14), Vector2(0.7, 0.45), 12, Color(0.28, 0.32, 0.28))
			draw_rect(Rect2(-7, -20, 5, 3), Color(1.0, 0.7, 0.3, 0.6 + 0.4 * sin(_time * 8.0)))
			draw_line(Vector2(4, -26), Vector2(11, -46), Color(0.6, 0.6, 0.6), 1.0)
		"mast": _draw_mast()
		"van": _draw_van()
		"glider":
			Painter.shadow(self, Vector2(0, 6), 20)
			for side: float in [-1.0, 1.0]:
				draw_line(Vector2(0, -16), Vector2(28 * side, -26 + 6 * side), Color(0.50, 0.38, 0.22), 2.0)
				draw_line(Vector2(0, -12), Vector2(24 * side, -10 + 6 * side), Color(0.50, 0.38, 0.22), 1.0)
			Painter.limb(self, Vector2(-4, 4), Vector2(2, -22), 3.0, Color(0.42, 0.30, 0.18))
		"dogwreck":
			Painter.shadow(self, Vector2(0, 2), 13)
			Painter.limb(self, Vector2(-9, -2), Vector2(9, -2), 7.0, Color(0.42, 0.28, 0.17))
			Painter.limb(self, Vector2(10, 0), Vector2(15, 4), 5.0, Color(0.46, 0.31, 0.19))
		"boat":
			draw_colored_polygon(PackedVector2Array([Vector2(-30, -8), Vector2(20, -24), Vector2(34, -14), Vector2(-8, 8)]), Color(0.33, 0.23, 0.14))
			draw_colored_polygon(PackedVector2Array([Vector2(-22, -8), Vector2(18, -20), Vector2(26, -14), Vector2(-8, 3)]), Color(0.20, 0.14, 0.09))
			Painter.box(self, Vector2(4, -10), Vector2(0.7, 0.5), 14, Color(0.72, 0.70, 0.64))
		"terminal":
			Painter.box(self, base, Vector2(0.7, 0.6), 18, Color(0.30, 0.34, 0.33))
			Painter.box(self, base + Vector2(0, -18), Vector2(0.5, 0.45), 15, Color(0.45, 0.45, 0.38))
			var glow: Color = Color(0.3, 1.0, 0.45, 0.7 + 0.3 * sin(_time * 3.0))
			Painter.panel(self, base + Vector2(4, -21), true, 0.1, 0.6, 1, 11, Color(0.03, 0.12, 0.05))
			for i: int in 3:
				draw_line(Vector2(-9, -28 + i * 3), Vector2(-4, -25 + i * 3), glow, 1.0)
		"socket":
			Painter.box(self, base, Vector2(1.6, 0.6), 34, Color(0.78, 0.77, 0.72))
			var centre: Vector2 = Vector2(-6, -16)
			draw_circle(centre, 11, Color(0.60, 0.60, 0.56))
			draw_circle(centre, 9, Color(0.20, 0.20, 0.20))
			draw_circle(centre + Vector2(-4, -1), 2, Color(0.4, 0.6, 1.0, 0.5 + 0.5 * sin(_time * 9.0)))
			draw_circle(centre + Vector2(4, 1), 2, Color(0.4, 0.6, 1.0, 0.5 + 0.5 * sin(_time * 9.0)))


## A delivery van with a cooling unit. It has been humming for seventy-seven years.
func _draw_van() -> void:
	Painter.shadow(self, Vector2(0, 6), 30)
	Painter.box(self, Vector2(-2, 4), Vector2(1.9, 1.0), 5, Color(0.12, 0.13, 0.14))
	Painter.box(self, Vector2(-2, -1), Vector2(1.9, 1.0), 30, Color(0.80, 0.86, 0.88))
	Painter.box(self, Vector2(-8, -31), Vector2(0.6, 0.5), 6, Color(0.55, 0.62, 0.66))
	Painter.panel(self, Vector2(-2, -1), true, 0.08, 0.92, 9, 14, Color(0.16, 0.56, 0.62))
	Painter.panel(self, Vector2(-2, -1), true, 0.12, 0.40, 17, 26, Color(0.60, 0.78, 0.86))
	Painter.panel(self, Vector2(-2, -1), false, 0.15, 0.85, 4, 27, Color(0.70, 0.77, 0.80))
	for i: int in 7:
		var at: float = 0.06 + i * 0.14
		var top: Vector2 = Painter.face(Vector2(-2, -1), true, at, 30)
		draw_line(top, top + Vector2(0, 3.0 + Painter.noise(cell, i) * 6.0), Color(0.90, 0.97, 1.0, 0.9), 1.5)


## Foundations of a wall. The cut is lighter than the sides, so the ground plan can be read.
func _draw_stump(tone: float) -> void:
	var color: Color = PLASTER[map.symbol(cell)][0] if kind == "house" else WALLS[kind]
	color = color.darkened(0.12 + tone * 0.08)
	if kind == "pillar":
		Painter.box(self, Vector2.ZERO, Vector2(0.9, 0.9), STUMP_HEIGHT, color)
		return
	Painter.box(self, Vector2.ZERO, Vector2.ONE, STUMP_HEIGHT, color)


func _draw_wall(tone: float) -> void:
	var height: float = WALL_HEIGHT - floorf(tone * 7.0)
	var color: Color = Color(0.40, 0.33, 0.26)
	Painter.box(self, Vector2.ZERO, Vector2.ONE, height, color)
	for side: int in 2:
		var on_left: bool = side == 0
		for row: int in 6:
			var h: float = 4.0 + row * 8.0
			if h > height - 2:
				break
			draw_line(Painter.face(Vector2.ZERO, on_left, 0, h), Painter.face(Vector2.ZERO, on_left, 1, h), color.darkened(0.42 if on_left else 0.62), 1.0)
			var joint: float = 0.25 if row % 2 == 0 else 0.75
			draw_line(Painter.face(Vector2.ZERO, on_left, joint, h), Painter.face(Vector2.ZERO, on_left, joint, h + 7), color.darkened(0.42 if on_left else 0.62), 1.0)
	if tone > 0.8:
		Painter.panel(self, Vector2.ZERO, true, 0.2, 0.7, 10, 24, Color(0.55, 0.50, 0.42))


func _draw_timber(tone: float) -> void:
	Painter.box(self, Vector2.ZERO, Vector2.ONE, WALL_HEIGHT, Color(0.72, 0.65, 0.50).darkened(tone * 0.12))
	for side: int in 2:
		var on_left: bool = side == 0
		var beam: Color = Color(0.25, 0.15, 0.09).darkened(0.0 if on_left else 0.25)
		for h: float in [2.0, 25.0, 48.0]:
			draw_line(Painter.face(Vector2.ZERO, on_left, 0, h), Painter.face(Vector2.ZERO, on_left, 1, h), beam, 3.0)
		draw_line(Painter.face(Vector2.ZERO, on_left, 0.02, 0), Painter.face(Vector2.ZERO, on_left, 0.02, 50), beam, 2.0)
		if (cell.x + cell.y) % 3 == 0:
			Painter.panel(self, Vector2.ZERO, on_left, 0.3, 0.75, 29, 43, Color(0.12, 0.15, 0.17) if tone > 0.4 else Color(0.85, 0.65, 0.30))
			draw_line(Painter.face(Vector2.ZERO, on_left, 0.52, 29), Painter.face(Vector2.ZERO, on_left, 0.52, 43), beam, 1.0)
		else:
			draw_line(Painter.face(Vector2.ZERO, on_left, 0.0, 3), Painter.face(Vector2.ZERO, on_left, 1.0, 25), beam, 2.0)


## Rows of cells between this one and the edge of the house, up to three.
func _depth() -> int:
	for ring: int in range(1, 4):
		for offset: Vector2i in [Vector2i(ring, 0), Vector2i(-ring, 0), Vector2i(0, ring), Vector2i(0, -ring)]:
			if map.symbol(cell + offset) != map.symbol(cell):
				return ring - 1
	return 3


func _open_side(on_left: bool) -> bool:
	return not map.tile(cell + HexGrid.seen_as(Vector2i(0, 1) if on_left else Vector2i(1, 0))).get("opaque", false)


## Town house: shop windows below, two rows of windows above, a tiled roof in steps.
func _draw_house(tone: float) -> void:
	var colors: Array = PLASTER[map.symbol(cell)]
	var plaster: Color = colors[0]
	var roof: Color = (colors[1] as Color).darkened(tone * 0.18)
	var depth: int = _depth()
	if depth > 0:
		Painter.box(self, Vector2.ZERO, Vector2.ONE, HOUSE_HEIGHT + depth * ROOF_STEP, roof)
		for i: int in 2:
			var top: Vector2 = Vector2(0, -HOUSE_HEIGHT - depth * ROOF_STEP)
			draw_line(top + Vector2(-12 + i * 8, 3 + i * 6), top + Vector2(4 + i * 8, -9 + i * 6), roof.darkened(0.25), 1.0)
		if depth == 2 and tone > 0.86:
			Painter.box(self, Vector2(0, -HOUSE_HEIGHT - depth * ROOF_STEP), Vector2(0.4, 0.4), 16, Color(0.36, 0.22, 0.17))
		return
	Painter.box(self, Vector2.ZERO, Vector2.ONE, HOUSE_HEIGHT, plaster.darkened(tone * 0.07))
	var spot: Vector2i = Vector2i(HexGrid.turned(Vector2(cell), HexGrid.turn))
	for side: int in 2:
		var on_left: bool = side == 0
		if not _open_side(on_left):
			continue
		var shade: float = 0.0 if on_left else 0.3
		var trim: Color = plaster.darkened(0.45 + shade * 0.5)
		var along: int = spot.x if on_left else spot.y
		draw_line(Painter.face(Vector2.ZERO, on_left, 0, 27), Painter.face(Vector2.ZERO, on_left, 1, 27), trim, 2.0)
		draw_line(Painter.face(Vector2.ZERO, on_left, 0, HOUSE_HEIGHT - 2), Painter.face(Vector2.ZERO, on_left, 1, HOUSE_HEIGHT - 2), roof.darkened(shade), 3.0)
		for floor_height: float in [33.0, 54.0]:
			if along % 2 == 0:
				var roll: float = Painter.noise(cell, int(floor_height) + side)
				var glass: Color = Color(0.09, 0.11, 0.13)
				if roll > 0.86 or windows_lit and roll > 0.62:
					glass = Color(2.6, 1.7, 0.75) if windows_lit else Color(0.93, 0.70, 0.32)
				Painter.panel(self, Vector2.ZERO, on_left, 0.18, 0.82, floor_height - 1, floor_height + 16, trim)
				Painter.panel(self, Vector2.ZERO, on_left, 0.25, 0.75, floor_height + 1, floor_height + 14, glass.darkened(shade * 0.6))
				draw_line(Painter.face(Vector2.ZERO, on_left, 0.5, floor_height), Painter.face(Vector2.ZERO, on_left, 0.5, floor_height + 14), trim, 1.0)
				if roll < 0.25:
					draw_line(Painter.face(Vector2.ZERO, on_left, 0.2, floor_height + 3), Painter.face(Vector2.ZERO, on_left, 0.8, floor_height + 12), Color(0.42, 0.31, 0.19).darkened(shade), 3.0)
		if along % 3 != 0:
			Painter.panel(self, Vector2.ZERO, on_left, 0.06, 0.94, 4, 21, Color(0.10, 0.12, 0.13))
			draw_line(Painter.face(Vector2.ZERO, on_left, 0.2, 7), Painter.face(Vector2.ZERO, on_left, 0.6, 18), Color(0.30, 0.35, 0.36), 1.0)
			var awning: Color = (Color(0.55, 0.20, 0.16) if posmod(along, 4) < 2 else Color(0.68, 0.60, 0.42)).darkened(shade)
			Painter.panel(self, Vector2.ZERO, on_left, 0.0, 1.0, 21, 26, awning)
		if tone > 0.7:
			Painter.panel(self, Vector2.ZERO, on_left, 0.1, 0.45, 26, 31, Color(0.46, 0.27, 0.20).darkened(shade))


func _draw_brick(tone: float) -> void:
	var color: Color = Color(0.50, 0.25, 0.18).darkened(tone * 0.1)
	Painter.box(self, Vector2.ZERO, Vector2.ONE, WALL_HEIGHT + 8, color)
	for side: int in 2:
		var on_left: bool = side == 0
		for row: int in 9:
			var h: float = 4.0 + row * 6.0
			draw_line(Painter.face(Vector2.ZERO, on_left, 0, h), Painter.face(Vector2.ZERO, on_left, 1, h), color.darkened(0.36 if on_left else 0.56), 1.0)
		if (cell.x + cell.y) % 3 == 0:
			Painter.panel(self, Vector2.ZERO, on_left, 0.25, 0.75, 20, 42, Color(0.62, 0.56, 0.45).darkened(0.0 if on_left else 0.3))
			Painter.panel(self, Vector2.ZERO, on_left, 0.32, 0.68, 22, 39, Color(0.13, 0.17, 0.20))
			for t: float in [0.44, 0.56]:
				draw_line(Painter.face(Vector2.ZERO, on_left, t, 22), Painter.face(Vector2.ZERO, on_left, t, 39), Color(0.35, 0.35, 0.34), 1.0)
		Painter.panel(self, Vector2.ZERO, on_left, 0.0, 1.0, 51, 55, Color(0.20, 0.36, 0.55).darkened(0.0 if on_left else 0.3))


func _draw_train() -> void:
	var red: Color = Color(0.55, 0.14, 0.11)
	Painter.box(self, Vector2.ZERO, Vector2.ONE, 8, Color(0.15, 0.14, 0.14))
	Painter.box(self, Vector2(0, -8), Vector2.ONE, 40, red)
	Painter.box(self, Vector2(0, -48), Vector2(0.96, 0.96), 4, Color(0.42, 0.42, 0.42))
	for side: int in 2:
		var on_left: bool = side == 0
		if _open_side(on_left):
			Painter.panel(self, Vector2.ZERO, on_left, 0.0, 1.0, 17, 19, Color(0.80, 0.76, 0.68).darkened(0.0 if on_left else 0.3))
			if (cell.x + cell.y) % 5 != 0:
				Painter.panel(self, Vector2.ZERO, on_left, 0.1, 0.9, 25, 41, Color(0.10, 0.12, 0.13))
			else:
				Painter.panel(self, Vector2.ZERO, on_left, 0.15, 0.85, 9, 42, Color(0.40, 0.10, 0.08))
			if Painter.noise(cell, 8) > 0.6:
				draw_circle(Painter.face(Vector2.ZERO, on_left, 0.5, 30), 3.0, Color(0.78, 0.75, 0.65))


func _draw_white() -> void:
	Painter.box(self, Vector2.ZERO, Vector2.ONE, WALL_HEIGHT + 6, Color(0.80, 0.80, 0.76))
	for side: int in 2:
		var on_left: bool = side == 0
		for h: float in [18.0, 37.0]:
			draw_line(Painter.face(Vector2.ZERO, on_left, 0, h), Painter.face(Vector2.ZERO, on_left, 1, h), Color(0.35, 0.37, 0.38, 0.7), 1.0)
		if (cell.x + cell.y) % 2 == 0:
			Painter.panel(self, Vector2.ZERO, on_left, 0.1, 0.9, 21, 35, Color(0.18, 0.25, 0.28))


func _draw_gothic(tone: float) -> void:
	var height: float = 74.0
	Painter.box(self, Vector2.ZERO, Vector2.ONE, height, Color(0.42, 0.39, 0.37).darkened(tone * 0.08))
	for side: int in 2:
		var on_left: bool = side == 0
		var line: Color = Color(0.20, 0.18, 0.18)
		if (cell.x + cell.y) % 2 == 0:
			var glass: Color = [Color(0.45, 0.18, 0.15), Color(0.16, 0.24, 0.42), Color(0.50, 0.38, 0.12)][absi(cell.x * 3 + cell.y) % 3]
			Painter.panel(self, Vector2.ZERO, on_left, 0.28, 0.72, 20, 52, glass.darkened(0.0 if on_left else 0.3))
			draw_colored_polygon(PackedVector2Array([
				Painter.face(Vector2.ZERO, on_left, 0.28, 52), Painter.face(Vector2.ZERO, on_left, 0.72, 52), Painter.face(Vector2.ZERO, on_left, 0.5, 64),
			]), glass.darkened(0.1))
			draw_line(Painter.face(Vector2.ZERO, on_left, 0.5, 20), Painter.face(Vector2.ZERO, on_left, 0.5, 62), line, 1.0)
			draw_line(Painter.face(Vector2.ZERO, on_left, 0.28, 36), Painter.face(Vector2.ZERO, on_left, 0.72, 36), line, 1.0)
		else:
			for h: float in [16.0, 32.0, 48.0, 62.0]:
				draw_line(Painter.face(Vector2.ZERO, on_left, 0, h), Painter.face(Vector2.ZERO, on_left, 1, h), line, 1.0)
	draw_line(Vector2(0, -height + 6), Vector2(0, -height - 10), Color(0.40, 0.37, 0.35), 3.0)


func _draw_crate(tone: float) -> void:
	var is_chest: bool = kind == "chest"
	var color: Color = Color(0.30, 0.36, 0.26) if is_chest else Color(0.46, 0.34, 0.20).darkened(tone * 0.15)
	Painter.box(self, Vector2.ZERO, Vector2(0.85, 0.7) if is_chest else Vector2(0.8, 0.8), 15 if is_chest else 20, color)
	draw_line(Vector2(-11, -6), Vector2(-1, 1), color.darkened(0.45), 1.0)
	draw_line(Vector2(-11, -13), Vector2(-1, -6), color.darkened(0.45), 1.0)
	if is_chest:
		draw_rect(Rect2(-7, -10, 4, 4), Color(0.75, 0.62, 0.25))


func _draw_barrel(tone: float) -> void:
	var color: Color = Color(0.24, 0.36, 0.40).lerp(Color(0.50, 0.24, 0.14), roundf(tone))
	draw_rect(Rect2(-9, -24, 18, 25), Painter.OUTLINE)
	draw_rect(Rect2(-8, -23, 16, 23), color.darkened(0.15))
	draw_rect(Rect2(-8, -23, 5, 23), color.lightened(0.12))
	draw_rect(Rect2(4, -23, 4, 23), color.darkened(0.45))
	for h: float in [-17.0, -8.0]:
		draw_line(Vector2(-9, h), Vector2(9, h), color.darkened(0.5), 1.0)
	draw_set_transform(Vector2(0, -23), 0.0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, 8, color.lightened(0.18))
	draw_circle(Vector2.ZERO, 6, color.darkened(0.3))
	draw_set_transform(Vector2.ZERO)


func _draw_table() -> void:
	var color: Color = Color(0.42, 0.29, 0.18)
	if kind == "counter":
		color = Color(0.36, 0.30, 0.24)
	Painter.box(self, Vector2.ZERO, Vector2(1.0, 1.0) if kind == "counter" else Vector2(0.95, 0.85), 16, color)
	if kind != "counter" or Painter.noise(cell, 3) > 0.5:
		draw_colored_polygon(Painter.diamond(Vector2(-3, -17), 0.28), Color(0.82, 0.79, 0.68))
	if kind == "desk":
		draw_line(Vector2(5, -18), Vector2(8, -28), Color(0.3, 0.3, 0.3), 1.0)
		draw_circle(Vector2(6, -28), 3, Color(0.35, 0.5, 0.3))


func _draw_tree(tone: float) -> void:
	Painter.shadow(self, Vector2.ZERO, 12)
	var bark: Color = Color(0.24, 0.19, 0.15)
	Painter.limb(self, Vector2(0, 0), Vector2(-1, -28), 5.0, bark)
	for i: int in 7:
		var from: Vector2 = Vector2(-1, -20 - i * 3)
		var angle: float = -PI / 2 + (Painter.noise(cell, i) - 0.5) * 2.4
		var tip: Vector2 = from + Vector2.from_angle(angle) * (14 + Painter.noise(cell, i + 7) * 16)
		Painter.limb(self, from, tip, 2.0, bark)
		if tone > 0.5:
			draw_circle(tip, 3, Color(0.42, 0.27, 0.10))


func _draw_lamp() -> void:
	Painter.limb(self, Vector2.ZERO, Vector2(0, -56), 2.0, Color(0.22, 0.24, 0.23))
	draw_line(Vector2(0, -56), Vector2(8, -60), Color(0.22, 0.24, 0.23), 2.0)
	var flicker: float = 0.4 if sin(_time * 13.0 + cell.x) > 0.93 else 1.0
	draw_circle(Vector2(9, -57), 4, Color(1.0, 0.86, 0.55) * flicker)


func _draw_shelf(tone: float) -> void:
	Painter.box(self, Vector2.ZERO, Vector2.ONE, 44, Color(0.33, 0.23, 0.14))
	if _hidden(Vector2i(0, 1)):
		return
	for row: int in 3:
		var h: float = 4.0 + row * 13.0
		Painter.panel(self, Vector2.ZERO, true, 0.06, 0.94, h, h + 11, Color(0.10, 0.07, 0.05))
		for i: int in 6:
			var book: Color = [Color(0.55, 0.20, 0.15), Color(0.25, 0.33, 0.24), Color(0.70, 0.62, 0.42), Color(0.24, 0.28, 0.42)][int(Painter.noise(cell, row * 7 + i) * 3.99)]
			Painter.panel(self, Vector2.ZERO, true, 0.1 + i * 0.14, 0.2 + i * 0.14, h, h + 6 + Painter.noise(cell, i + row) * 4 * tone, book)


func _draw_stall(tone: float) -> void:
	Painter.box(self, Vector2(0, 2), Vector2(1.5, 1.1), 14, Color(0.44, 0.32, 0.20))
	for spot: Vector2 in [Vector2(-18, -2), Vector2(16, -4), Vector2(0, 12)]:
		draw_line(spot, spot + Vector2(0, -42), Color(0.30, 0.22, 0.14), 2.0)
	var cloth: Color = Color(0.60, 0.20, 0.16) if tone > 0.5 else Color(0.24, 0.38, 0.44)
	draw_colored_polygon(PackedVector2Array([Vector2(-23, -40), Vector2(2, -26), Vector2(4, -44), Vector2(-14, -54)]), cloth)
	draw_colored_polygon(PackedVector2Array([Vector2(2, -26), Vector2(23, -40), Vector2(12, -54), Vector2(4, -44)]), cloth.darkened(0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(-14, -36), Vector2(-7, -32), Vector2(-3, -48), Vector2(-8, -50)]), Color(0.78, 0.74, 0.62))
	for i: int in 5:
		draw_circle(Vector2(-10 + i * 4, -13 + i * 1.5), 2.5, Color(0.65, 0.45, 0.18).lerp(Color(0.35, 0.45, 0.25), Painter.noise(cell, i)))


## Somebody under a blanket, seen from above: head on the pillow, feet towards the camera.
func _draw_sleeper(tone: float) -> void:
	var skin: Color = Color(0.86, 0.69, 0.55).lerp(Color(0.62, 0.45, 0.33), tone * 0.7)
	var hair: Color = Color(0.25, 0.18, 0.13).lerp(Color(0.75, 0.72, 0.68), tone)
	draw_circle(Vector2(7, -21), 5.5, hair)
	draw_circle(Vector2(6, -19), 4.5, skin)
	draw_line(Vector2(3.5, -19), Vector2(5.5, -18.5), Color(0.2, 0.12, 0.1), 1.0)
	var blanket: Color = Color(0.62, 0.72, 0.76)
	draw_colored_polygon(PackedVector2Array([Vector2(3, -20), Vector2(13, -14), Vector2(-6, -3), Vector2(-17, -9)]), blanket)
	draw_colored_polygon(PackedVector2Array([Vector2(13, -14), Vector2(13, -10), Vector2(-6, 1), Vector2(-6, -3)]), blanket.darkened(0.25))
	draw_line(Vector2(1, -18), Vector2(11, -12.5), blanket.lightened(0.3), 2.0)


## Transmitter on a hill. The light on top tells aeroplanes where not to fly.
func _draw_mast() -> void:
	var steel: Color = Color(0.50, 0.30, 0.24)
	Painter.box(self, Vector2(0, 4), Vector2(1.9, 1.9), 9, Color(0.42, 0.43, 0.42))
	for step: int in 12:
		var low: float = -5.0 - step * 17.0
		var wide: float = 13.0 - step
		var tone: Color = steel if step % 2 == 0 else Color(0.72, 0.70, 0.66)
		for side: float in [-1.0, 1.0]:
			draw_line(Vector2(wide * side, low), Vector2((wide - 1.0) * side, low - 17.0), tone, 2.0)
			draw_line(Vector2(wide * side, low), Vector2(-(wide - 1.0) * side, low - 17.0), tone.darkened(0.3), 1.0)
		draw_line(Vector2(-wide, low), Vector2(wide, low), tone, 1.0)
	draw_line(Vector2(0, -209), Vector2(0, -236), steel, 2.0)
	for dish: Vector2 in [Vector2(-9, -128), Vector2(10, -158)]:
		draw_circle(dish, 7.0, Color(0.68, 0.70, 0.68))
		draw_circle(dish, 4.0, Color(0.50, 0.52, 0.52))
	if fmod(_time, 1.6) < 0.8:
		draw_circle(Vector2(0, -237), 6.0, Color(1.0, 0.2, 0.1, 0.35))
		draw_circle(Vector2(0, -237), 3.0, Color(1.0, 0.3, 0.2))


func _draw_server() -> void:
	Painter.box(self, Vector2.ZERO, Vector2(1.0, 0.95), 46, Color(0.19, 0.22, 0.25))
	if _hidden(Vector2i(0, 1)):
		return
	for row: int in 5:
		var h: float = 5.0 + row * 8.0
		Painter.panel(self, Vector2.ZERO, true, 0.1, 0.9, h, h + 5, Color(0.08, 0.10, 0.12))
		for i: int in 4:
			var on: bool = sin(_time * (2.0 + Painter.noise(cell, row * 4 + i) * 7.0) + i * 2.0 + row) > 0.0
			var spot: Vector2 = Painter.face(Vector2.ZERO, true, 0.2 + i * 0.17, h + 2.5)
			draw_rect(Rect2(spot, Vector2(1, 1)), Color(0.35, 0.95, 0.55) if on else Color(0.55, 0.18, 0.10))


## A glass case on a plinth. "holds" names what lies in it.
func _draw_vitrine(base: Vector2) -> void:
	Painter.box(self, base, Vector2(0.8, 0.8), 16, Color(0.36, 0.24, 0.15))
	Painter.box(self, base + Vector2(0, -16), Vector2(0.7, 0.7), 1, Color(0.52, 0.14, 0.12))
	match str(object.get("holds", "")):
		"bread":
			Painter.limb(self, Vector2(-5, -21), Vector2(5, -21), 7.0, Color(0.68, 0.42, 0.18))
			for i: int in 3:
				draw_line(Vector2(-4 + i * 4, -24), Vector2(-3 + i * 4, -20), Color(0.92, 0.80, 0.58), 1.0)
		"ivory": Painter.limb(self, Vector2(-3, -19), Vector2(4, -22), 3.0, Color(0.90, 0.84, 0.68))
		"wafers":
			for i: int in 3:
				draw_circle(Vector2(-4 + i * 4, -20), 2.0, Color(0.94, 0.92, 0.86))
	var glass: Color = Color(0.75, 0.90, 0.95, 0.75)
	draw_rect(Rect2(-11, -37, 22, 20), Color(glass, 0.12))
	draw_rect(Rect2(-11, -37, 22, 20), glass, false, 1.0)
	draw_line(Vector2(-8, -34), Vector2(-3, -26), Color(1, 1, 1, 0.5), 1.0)


func _draw_goal() -> void:
	var white: Color = Color(0.86, 0.84, 0.78)
	var posts: Array[Vector2] = [Vector2(30, -22), Vector2(-30, 23)]
	for i: int in 7:
		var foot: Vector2 = posts[0].lerp(posts[1], i / 6.0)
		draw_line(foot + Vector2(0, -34), foot + Vector2(13, 4), Color(white, 0.35), 1.0)
	for i: int in 4:
		var low: Vector2 = Vector2(3.0 * i, -34 + 10.0 * i)
		draw_line(posts[0] + low, posts[1] + low, Color(white, 0.35), 1.0)
	for foot: Vector2 in posts:
		Painter.limb(self, foot, foot + Vector2(0, -34), 3.0, white)
	Painter.limb(self, posts[0] + Vector2(0, -34), posts[1] + Vector2(0, -34), 3.0, white)


## Two sticks and ash, until somebody helps.
func _draw_hearth() -> void:
	draw_colored_polygon(Painter.diamond(Vector2(0, 2), 0.7), Color(0.13, 0.12, 0.11))
	for i: int in 7:
		var way: Vector2 = Vector2.from_angle(TAU * i / 7.0) * Vector2(12, 7)
		draw_circle(way + Vector2(0, 2), 3.0, Color(0.40, 0.38, 0.35).darkened(i % 3 * 0.12))
	Painter.limb(self, Vector2(-7, 3), Vector2(6, -2), 2.0, Color(0.45, 0.30, 0.17))
	Painter.limb(self, Vector2(-5, -2), Vector2(7, 4), 2.0, Color(0.38, 0.25, 0.14))
	if object.get("lit", false):
		for i: int in 3:
			var high: float = 15.0 - i * 4.0 + 3.0 * sin(_time * 9.0 + i * 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(-7 + i * 2, 2), Vector2(sin(_time * 6.0 + i) * 2.0, -high), Vector2(7 - i * 2, 2)]), [Color(0.85, 0.28, 0.10), Color(1.0, 0.58, 0.16), Color(1.0, 0.88, 0.45)][i])


func _draw_candles() -> void:
	for i: int in 5:
		var foot: Vector2 = Vector2(i * 5 - 10, absf(i - 2) * -2.0 + 2.0)
		var height: float = 8.0 + Painter.noise(cell, i) * 12.0
		draw_line(foot, foot + Vector2(0, -height), Color(0.85, 0.82, 0.70), 2.0)
		draw_circle(foot + Vector2(sin(_time * 9.0 + i) * 0.6, -height - 2), 1.6, Color(1.0, 0.72, 0.25))


func _draw_door() -> void:
	var open: bool = object.get("open", false)
	var iron: bool = kind == "gate" or object.has("lock")
	var color: Color = Color(0.32, 0.35, 0.36) if iron else Color(0.42, 0.28, 0.15)
	var aside: Vector2i = HexGrid.seen_as(Vector2i(1, 0))
	var along_x: bool = map.tile(cell + aside).get("opaque", false) or map.tile(cell - aside).get("opaque", false)
	var size: Vector2 = Vector2(1.0, 0.18) if along_x else Vector2(0.18, 1.0)
	if open:
		var shift: Vector2 = Vector2(-7, -5) if along_x else Vector2(7, -5)
		Painter.box(self, shift, Vector2(0.18, 0.18), 42, color)
		return
	Painter.box(self, Vector2.ZERO, size, 42, color)
	var knob: Vector2 = Vector2(6, -14) if along_x else Vector2(-6, -14)
	draw_rect(Rect2(knob, Vector2(2, 2)), Color(0.82, 0.70, 0.35))


func _draw_portal() -> void:
	var metal: bool = kind == "lift"
	var frame: Color = Color(0.42, 0.46, 0.48) if metal else Color(0.36, 0.30, 0.24)
	Painter.box(self, Vector2.ZERO, Vector2.ONE, 52, frame)
	for side: int in 2:
		var on_left: bool = side == 0
		Painter.panel(self, Vector2.ZERO, on_left, 0.12, 0.88, 0, 42, Color(0.07, 0.06, 0.06) if not metal else Color(0.60, 0.64, 0.66))
		draw_line(Painter.face(Vector2.ZERO, on_left, 0.5, 0), Painter.face(Vector2.ZERO, on_left, 0.5, 42), frame.lightened(0.15), 1.0)
		draw_line(Painter.face(Vector2.ZERO, on_left, 0.12, 42), Painter.face(Vector2.ZERO, on_left, 0.88, 42), Color(0.85, 0.65, 0.25), 1.0)


func _draw_altar() -> void:
	Painter.box(self, Vector2.ZERO, Vector2(2.0, 1.0), 18, Color(0.24, 0.26, 0.29))
	draw_colored_polygon(Painter.diamond(Vector2(0, -19), 0.7), Color(0.55, 0.20, 0.16))
	Painter.box(self, Vector2(0, -20), Vector2(0.35, 0.35), 8, Color(0.80, 0.78, 0.72))
	draw_line(Vector2(-3, -30), Vector2(-3, -36), Color(0.75, 0.70, 0.55), 2.0)
	draw_line(Vector2(3, -30), Vector2(3, -36), Color(0.75, 0.70, 0.55), 2.0)
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(20 * side, -8 + 6 * side), Vector2(20 * side, -20 + 6 * side), Color(0.85, 0.82, 0.70), 2.0)
		draw_circle(Vector2(20 * side + sin(_time * 8.0), -22 + 6 * side), 2, Color(1.0, 0.7, 0.25))
