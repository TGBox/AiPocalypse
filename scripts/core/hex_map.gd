class_name HexMap
extends RefCounted

## One location: collision, paths, line of sight and cover. Knows nothing about drawing.

## Symbols of the text map. "solid" blocks movement, "opaque" blocks sight,
## "cover" protects whoever stands directly behind it.
const TILES: Dictionary = {
	".": {},
	"=": {"prop": "planks"},
	" ": {"solid": true, "opaque": true, "prop": "void"},
	"~": {"solid": true, "prop": "water"},
	"#": {"solid": true, "opaque": true, "prop": "wall"},
	"H": {"solid": true, "opaque": true, "prop": "timber"},
	"W": {"solid": true, "opaque": true, "prop": "white"},
	"G": {"solid": true, "opaque": true, "prop": "gothic"},
	"P": {"solid": true, "opaque": true, "prop": "pillar"},
	"w": {"solid": true, "cover": 20, "prop": "rubble"},
	"c": {"solid": true, "cover": 20, "prop": "crate"},
	"b": {"solid": true, "cover": 20, "prop": "barrel"},
	"t": {"solid": true, "cover": 20, "prop": "table"},
	"s": {"prop": "chair"},
	"T": {"solid": true, "cover": 20, "prop": "tree"},
	"L": {"solid": true, "prop": "lamp"},
	"k": {"solid": true, "opaque": true, "prop": "shelf"},
	"m": {"solid": true, "cover": 20, "prop": "stall"},
	"a": {"solid": true, "cover": 40, "prop": "wreck"},
	"f": {"solid": true, "prop": "fence"},
	"n": {"solid": true, "cover": 20, "prop": "counter"},
	"r": {"solid": true, "opaque": true, "prop": "server"},
	"x": {"solid": true, "cover": 40, "prop": "sandbags"},
	"p": {"solid": true, "cover": 20, "prop": "pew"},
	"u": {"prop": "litter"},
	"g": {"solid": true, "prop": "candles"},
	"v": {"solid": true, "opaque": true, "prop": "vending"},
	"o": {"solid": true, "cover": 20, "prop": "fountain"},
	"1": {"solid": true, "opaque": true, "prop": "house"},
	"2": {"solid": true, "opaque": true, "prop": "house"},
	"3": {"solid": true, "opaque": true, "prop": "house"},
	"4": {"solid": true, "opaque": true, "prop": "house"},
	"5": {"solid": true, "opaque": true, "prop": "house"},
	"q": {"solid": true, "opaque": true, "prop": "brick"},
	"z": {"solid": true, "opaque": true, "prop": "train"},
	"B": {"solid": true, "cover": 20, "prop": "bed"},
}

var id: String = ""
var def: Dictionary = {}
var size: Vector2i = Vector2i.ZERO
var objects: Array[Dictionary] = []

var _rows: Array[String] = []
var _objects_by_cell: Dictionary = {}
var _graph: AStar2D = AStar2D.new()


func _init(map_id: String, definition: Dictionary = {}) -> void:
	id = map_id
	def = definition if not definition.is_empty() else Content.map(map_id)
	for row: Variant in def.get("rows", []):
		_rows.append(str(row))
	size = Vector2i(_rows[0].length(), _rows.size())
	for raw: Variant in def.get("objects", []):
		add_object(raw as Dictionary)
	_build_graph()


func add_object(object: Dictionary) -> void:
	objects.append(object)
	_objects_by_cell[to_cell(object["at"])] = object


## For something that turns up while the hero is already here.
func place_object(object: Dictionary) -> void:
	add_object(object)
	_refresh_point(to_cell(object["at"]))


func remove_object(object: Dictionary) -> void:
	objects.erase(object)
	_objects_by_cell.erase(to_cell(object["at"]))
	_refresh_point(to_cell(object["at"]))


static func to_cell(pair: Variant) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))


func is_water(cell: Vector2i) -> bool:
	return symbol(cell) == "~" and object_at(cell).is_empty()


func contains(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(cell)


func symbol(cell: Vector2i) -> String:
	return _rows[cell.y][cell.x] if contains(cell) else " "


func tile(cell: Vector2i) -> Dictionary:
	return TILES.get(symbol(cell), {})


func object_at(cell: Vector2i) -> Dictionary:
	return _objects_by_cell.get(cell, {})


func object_by_id(object_id: String) -> Dictionary:
	for object: Dictionary in objects:
		if object.get("id", "") == object_id:
			return object
	return {}


func is_door(object: Dictionary) -> bool:
	return object.get("prop", "") == "door"


func set_open(object: Dictionary, open: bool) -> void:
	object["open"] = open
	_refresh_point(to_cell(object["at"]))


func blocked(cell: Vector2i) -> bool:
	if tile(cell).get("solid", false):
		return true
	var object: Dictionary = object_at(cell)
	if object.is_empty():
		return false
	if is_door(object):
		return object.has("lock") and not object.get("open", false)
	return object.get("solid", true)


func opaque(cell: Vector2i) -> bool:
	if tile(cell).get("opaque", false):
		return true
	var object: Dictionary = object_at(cell)
	if is_door(object):
		return not object.get("open", false)
	return object.get("opaque", false)


## Whether somebody stands on the side of a lock where it opens without a key: "inside" is [x, y, width, height].
static func is_inside(lock: Dictionary, cell: Vector2i) -> bool:
	if not lock.has("inside"):
		return false
	var area: Array = lock["inside"]
	return Rect2i(int(area[0]), int(area[1]), int(area[2]), int(area[3])).has_point(cell)


## Exit zone below a cell, empty if there is none.
func exit_at(cell: Vector2i) -> Dictionary:
	for raw: Variant in def.get("exits", []):
		var zone: Dictionary = raw as Dictionary
		var area: Array = zone["rect"]
		if Rect2i(int(area[0]), int(area[1]), int(area[2]), int(area[3])).has_point(cell):
			return zone
	return {}


## Path without the starting cell, empty if the target cannot be reached.
func path(from: Vector2i, to: Vector2i, occupied: Array[Vector2i]) -> Array[Vector2i]:
	if blocked(to) or to in occupied:
		return []
	var started: int = PerfProbe.begin()
	_occupy(occupied, from, true)
	var out: Array[Vector2i] = _query(from, to)
	_occupy(occupied, from, false)
	PerfProbe.end("path", started)
	return out


## Shortest path to any cell next to the target.
func path_beside(from: Vector2i, to: Vector2i, occupied: Array[Vector2i]) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	if HexGrid.distance(from, to) <= 1:
		return best
	var started: int = PerfProbe.begin()
	_occupy(occupied, from, true)
	for cell: Vector2i in HexGrid.neighbors(to):
		if blocked(cell) or cell in occupied:
			continue
		var candidate: Array[Vector2i] = _query(from, cell)
		if not candidate.is_empty() and (best.is_empty() or candidate.size() < best.size()):
			best = candidate
	_occupy(occupied, from, false)
	PerfProbe.end("path", started)
	return best


func sees(from: Vector2i, to: Vector2i) -> bool:
	for cell: Vector2i in HexGrid.line(from, to):
		if opaque(cell):
			return false
	return true


## Cover of a target against a shot from a given cell.
func cover(from: Vector2i, to: Vector2i) -> int:
	var cells: Array[Vector2i] = HexGrid.line(from, to)
	if cells.is_empty():
		return 0
	return int(tile(cells[cells.size() - 1]).get("cover", 0))


## Nearest free cell around a wanted one.
func free_cell_near(cell: Vector2i, occupied: Array[Vector2i]) -> Vector2i:
	for radius: int in 8:
		for y: int in range(cell.y - radius, cell.y + radius + 1):
			for x: int in range(cell.x - radius, cell.x + radius + 1):
				var candidate: Vector2i = Vector2i(x, y)
				if HexGrid.distance(cell, candidate) != radius:
					continue
				if contains(candidate) and not blocked(candidate) and not candidate in occupied:
					return candidate
	return cell


func _point(cell: Vector2i) -> int:
	return cell.y * size.x + cell.x


func _build_graph() -> void:
	for y: int in size.y:
		for x: int in size.x:
			var cell: Vector2i = Vector2i(x, y)
			var place: Vector2 = Vector2((x - y) * 0.5, (x + y) * 0.866)
			_graph.add_point(_point(cell), place)
	for y: int in size.y:
		for x: int in size.x:
			for direction: Vector2i in HexGrid.DIRECTIONS.slice(0, 3):
				var other: Vector2i = Vector2i(x, y) + direction
				if contains(other):
					_graph.connect_points(_point(Vector2i(x, y)), _point(other))
			_refresh_point(Vector2i(x, y))


func _refresh_point(cell: Vector2i) -> void:
	if _graph.has_point(_point(cell)):
		_graph.set_point_disabled(_point(cell), blocked(cell))


func _occupy(cells: Array[Vector2i], except: Vector2i, taken: bool) -> void:
	for cell: Vector2i in cells:
		if cell != except and contains(cell):
			_graph.set_point_disabled(_point(cell), taken or blocked(cell))


func _query(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not contains(from) or not contains(to):
		return out
	for point: int in _graph.get_id_path(_point(from), _point(to)):
		out.append(Vector2i(point % size.x, floori(float(point) / size.x)))
	if not out.is_empty():
		out.remove_at(0)
	return out


## Name of the floor below a cell, for drawing and for the sound of footsteps.
func is_outside() -> bool:
	return def.get("sky", false)


func lamps() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y: int in size.y:
		for x: int in size.x:
			if symbol(Vector2i(x, y)) == "L":
				out.append(Vector2i(x, y))
	return out


func floor_kind(cell: Vector2i) -> String:
	var kind: String = def.get("floor", "slab")
	for raw: Variant in def.get("floors", []):
		var area: Array = raw["rect"]
		if Rect2i(int(area[0]), int(area[1]), int(area[2]), int(area[3])).has_point(cell):
			kind = raw["kind"]
	return "wood" if symbol(cell) == "=" else kind
