class_name Ground
extends Node2D

## Draws the floor of a map once. The renderer keeps the result until the map changes.

const COLORS: Dictionary = {
	"slab": Color(0.36, 0.33, 0.28), "wood": Color(0.36, 0.25, 0.16), "dirt": Color(0.31, 0.25, 0.18),
	"cobble": Color(0.37, 0.34, 0.30), "tile": Color(0.42, 0.42, 0.36), "marble": Color(0.52, 0.53, 0.51),
	"stone": Color(0.33, 0.31, 0.33), "metal": Color(0.25, 0.28, 0.31), "asphalt": Color(0.24, 0.23, 0.22),
	"grass": Color(0.27, 0.29, 0.16),
}

## Time per frame for painting ahead.
const AHEAD_USEC: int = 1500

var map: HexMap = null
var _brush: Brush = null
## Finished floors by the turn of the camera, so that turning back costs nothing.
var _floors: Dictionary = {}
var _rows: Dictionary = {}
var _stains: FastNoiseLite = FastNoiseLite.new()


func _init() -> void:
	set_process(false)
	_stains.seed = 2071
	_stains.frequency = 0.012
	_stains.fractal_octaves = 5


func show_map(new_map: HexMap) -> void:
	map = new_map
	_floors.clear()
	_rows.clear()
	queue_redraw()
	set_process(true)


func _draw() -> void:
	if map == null:
		return
	var started: int = PerfProbe.begin()
	while not _finished(HexGrid.turn):
		_paint_row(HexGrid.turn)
	(_floors[HexGrid.turn] as Brush).paint(self)
	PerfProbe.end("ground", started)


## The other sides of the floor are painted ahead, a few rows per frame, so that turning does not stutter.
func _process(_delta: float) -> void:
	var since: int = Time.get_ticks_usec()
	var now: int = HexGrid.turn
	for step: int in [1, 3, 2]:
		var turn: int = (now + step) % 4
		while not _finished(turn):
			if Time.get_ticks_usec() - since > AHEAD_USEC:
				return
			HexGrid.turn = turn
			_paint_row(turn)
			HexGrid.turn = now
	set_process(false)


func _finished(turn: int) -> bool:
	return int(_rows.get(turn, 0)) > map.size.y


## The last row is followed by the exits, which lie on top of everything.
func _paint_row(turn: int) -> void:
	var y: int = int(_rows.get(turn, 0))
	if y == 0:
		_floors[turn] = Brush.new()
	_brush = _floors[turn]
	_rows[turn] = y + 1
	if y == map.size.y:
		for raw: Variant in map.def.get("exits", []):
			_draw_exit(raw as Dictionary)
		return
	for x: int in map.size.x:
		var cell: Vector2i = Vector2i(x, y)
		if map.symbol(cell) != " ":
			_draw_cell(cell)


func _draw_cell(cell: Vector2i) -> void:
	var center: Vector2 = HexGrid.to_pixel(Vector2(cell))
	if map.symbol(cell) == "~":
		_draw_water(cell, center)
		return
	var kind: String = map.floor_kind(cell)
	var base: Color = COLORS[kind]
	# Dirt and planks stay where they are on the map when the camera turns.
	var still: Vector2 = HexGrid.flat(Vector2(cell))
	var across: Vector2 = Vector2(-1, 1) if HexGrid.turn % 2 == 1 else Vector2.ONE
	base = base.darkened(clampf(0.12 + _stains.get_noise_2d(still.x, still.y * 1.3) * 0.7, 0.0, 0.5))
	base = base.lightened(Painter.noise(cell) * 0.05)
	_brush.polygon(Painter.diamond(center, 1.03), base)
	var dark: Color = base.darkened(0.3)
	var light: Color = base.lightened(0.1)
	match kind:
		"cobble":
			for i: int in 4:
				for j: int in 4:
					var stone: Vector2 = center + Vector2((i - j) * 4.0, (i + j - 3) * 3.0)
					var tone: float = Painter.noise(cell * 4 + Vector2i(i, j), 3)
					_brush.polygon(Painter.diamond(stone, 0.21), base.lightened(tone * 0.13) if tone > 0.35 else dark)
		"slab", "stone", "marble", "tile":
			_brush.line(center + Vector2(-16, 0), center + Vector2(0, 12), dark, 1.0)
			_brush.line(center + Vector2(0, 12), center + Vector2(16, 0), dark, 1.0)
			_brush.line(center + Vector2(-15, 0), center + Vector2(0, -11), light, 1.0)
			if kind == "tile" and (cell.x + cell.y) % 2 == 0:
				_brush.polygon(Painter.diamond(center, 0.92), Color(0.30, 0.33, 0.29, 0.5))
			if kind == "marble" and Painter.noise(cell, 5) > 0.6:
				_brush.line(center + Vector2(-8, -2), center + Vector2(6, 4), light, 1.0)
		"wood":
			for i: int in 3:
				var shift: Vector2 = Vector2(-16, 12) * across * (i / 3.0 - 0.5)
				_brush.line(center + shift - Vector2(8, 6) * across, center + shift + Vector2(8, 6) * across, dark, 1.0)
			if Painter.noise(cell, 2) > 0.6:
				_brush.rect(Rect2(center + Vector2(-2, -1), Vector2(1, 1)), dark.darkened(0.4))
		"metal":
			_brush.line(center + Vector2(-16, 0), center + Vector2(0, 12), dark, 1.0)
			_brush.line(center + Vector2(0, 12), center + Vector2(16, 0), light, 1.0)
			for corner: Vector2 in [Vector2(0, -9), Vector2(12, 0), Vector2(0, 9), Vector2(-12, 0)]:
				_brush.rect(Rect2(center + corner, Vector2(1, 1)), light)
		"asphalt", "dirt":
			for i: int in 5:
				var spot: Vector2 = Vector2(Painter.noise(cell, i) * 22.0 - 11.0, Painter.noise(cell, i + 9) * 12.0 - 6.0)
				_brush.rect(Rect2(center + spot, Vector2(1, 1)), light if i % 2 == 0 else dark)
		"grass":
			for i: int in 6:
				var root: Vector2 = center + Vector2(Painter.noise(cell, i) * 26.0 - 13.0, Painter.noise(cell, i + 9) * 14.0 - 7.0)
				_brush.line(root, root + Vector2(i % 3 - 1, -3 - i % 3), light.lightened(0.12) if i % 2 == 0 else dark, 1.0)
	if map.symbol(cell) == "=":
		_brush.polygon(Painter.diamond(center, 1.0), Color(0.40, 0.30, 0.20))
		for i: int in 4:
			var offset: Vector2 = Vector2(16, 12) * across * (i / 4.0 - 0.4)
			_brush.line(center + offset + Vector2(8, -6) * across, center + offset - Vector2(8, -6) * across, Color(0.24, 0.17, 0.11), 1.0)
	_draw_dirt(cell, center, kind)


func _draw_dirt(cell: Vector2i, center: Vector2, kind: String) -> void:
	var roll: float = Painter.noise(cell, 21)
	if roll > 0.93:
		var crack: Color = Color(0, 0, 0, 0.45)
		_brush.path(PackedVector2Array([center + Vector2(-10, -3), center + Vector2(-3, 0), center + Vector2(1, 5), center + Vector2(9, 3)]), crack, 1.0)
	elif roll < 0.05 and kind in ["cobble", "slab", "dirt", "asphalt"]:
		for i: int in 5:
			var foot: Vector2 = center + Vector2(i * 3.0 - 6.0, float(i % 2) * 2.0)
			_brush.line(foot, foot + Vector2(i - 2, -5 - i % 3), Color(0.36, 0.38, 0.20), 1.0)
	elif roll > 0.88:
		_brush.rect(Rect2(center + Vector2(-3, -1), Vector2(4, 2)), Color(0.72, 0.70, 0.62, 0.7))


func _draw_water(cell: Vector2i, center: Vector2) -> void:
	var tone: float = Painter.noise(cell, 1) * 0.06
	_brush.polygon(Painter.diamond(center, 1.03), Color(str(map.def.get("water", "#1a2b2b"))).lightened(tone))
	if tone > 0.03:
		_brush.line(center + Vector2(-8, 0), center + Vector2(2, 0), Color(0.28, 0.38, 0.36, 0.6), 1.0)


func _draw_exit(zone: Dictionary) -> void:
	var area: Array = zone["rect"]
	for y: int in range(int(area[1]), int(area[1]) + int(area[3])):
		for x: int in range(int(area[0]), int(area[0]) + int(area[2])):
			var cell: Vector2i = Vector2i(x, y)
			if not map.blocked(cell):
				var ring: PackedVector2Array = HexGrid.ring_polygon(cell, 0.8)
				_brush.polygon(ring, Color(0.25, 0.75, 0.30, 0.25))
				ring.append(ring[0])
				_brush.path(ring, Color(0.45, 0.95, 0.45, 0.8), 1.0)
