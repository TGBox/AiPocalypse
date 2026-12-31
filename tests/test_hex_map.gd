extends RefCounted


func _nobody() -> Array[Vector2i]:
	return []


func _map(rows: Array, objects: Array = []) -> HexMap:
	return HexMap.new("test", {"rows": rows, "objects": objects})


func test_neighbors_are_one_step_away() -> bool:
	var around: Array[Vector2i] = HexGrid.neighbors(Vector2i(4, 4))
	return around.size() == 6 and around.all(func(cell: Vector2i) -> bool: return HexGrid.distance(cell, Vector2i(4, 4)) == 1)


func test_pixels_lead_back_to_their_cell() -> bool:
	for y: int in 12:
		for x: int in 12:
			if HexGrid.to_cell(HexGrid.to_pixel(Vector2(x, y))) != Vector2i(x, y):
				return false
	return true


func test_paths_walk_around_walls() -> bool:
	var map: HexMap = _map([".....", ".###.", "....."])
	var route: Array[Vector2i] = map.path(Vector2i(2, 0), Vector2i(2, 2), _nobody())
	return route.size() > 2 and route.all(func(cell: Vector2i) -> bool: return not map.blocked(cell))


func test_paths_respect_people() -> bool:
	var map: HexMap = _map(["...", "###"])
	var crowd: Array[Vector2i] = [Vector2i(1, 0)]
	return map.path(Vector2i(0, 0), Vector2i(2, 0), crowd).is_empty()


func test_walls_block_sight() -> bool:
	var map: HexMap = _map([".....", "..#..", "....."])
	return not map.sees(Vector2i(0, 1), Vector2i(4, 1)) and map.sees(Vector2i(0, 0), Vector2i(4, 0))


func test_open_doors_can_be_seen_through() -> bool:
	var map: HexMap = _map(["##.##"], [{"id": "door", "at": [2, 0], "prop": "door", "name": "Tür"}])
	var door: Dictionary = map.object_by_id("door")
	var closed: bool = map.opaque(Vector2i(2, 0))
	map.set_open(door, true)
	return closed and not map.opaque(Vector2i(2, 0)) and not map.blocked(Vector2i(2, 0))


## Turning the camera must not change where a click lands, nor what a map looks like to its people.
func test_cells_are_found_from_every_side() -> bool:
	var ok: bool = true
	for turn: int in 4:
		HexGrid.turn = turn
		for x: int in range(-6, 7):
			for y: int in range(-6, 7):
				var cell: Vector2i = Vector2i(x, y)
				if HexGrid.to_cell(HexGrid.to_pixel(Vector2(cell))) != cell:
					ok = false
		if HexGrid.to_pixel(Vector2(HexGrid.seen_as(Vector2i(1, 0)))) != Vector2(16, 12):
			ok = false
	HexGrid.turn = 0
	return ok


func test_four_quarters_make_a_full_turn() -> bool:
	var cell: Vector2 = Vector2(3, -5)
	return HexGrid.turned(HexGrid.turned(cell, 1), 3) == cell and HexGrid.turned(cell, 4) == cell and HexGrid.turned(cell, -1) == HexGrid.turned(cell, 3)


## Things that turn up later stand in the way like all others, and leave a free cell behind.
func test_things_can_come_and_go() -> bool:
	var map: HexMap = _map([".....", ".....", "....."])
	map.place_object({"id": "tor", "at": [2, 1], "prop": "crate", "name": "", "text": ""})
	if map.object_at(Vector2i(2, 1)).is_empty() or not map.blocked(Vector2i(2, 1)):
		return false
	map.remove_object(map.object_at(Vector2i(2, 1)))
	return map.object_at(Vector2i(2, 1)).is_empty() and not map.blocked(Vector2i(2, 1))


## Wherever somebody is put down, there has to be a way out that needs no key and no skill.
func test_nobody_is_locked_in() -> bool:
	var trapped: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/maps"):
		var id: String = file.get_basename()
		var map: HexMap = HexMap.new(id)
		for entry: String in map.def["entries"]:
			if not _gets_out(map, HexMap.to_cell(map.def["entries"][entry])):
				trapped.append("%s/%s" % [id, entry])
	if not trapped.is_empty():
		print("Eingesperrt: ", trapped)
	return trapped.is_empty()


func _gets_out(map: HexMap, start: Vector2i) -> bool:
	var seen: Dictionary = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		if not map.exit_at(cell).is_empty():
			return true
		for next: Vector2i in HexGrid.neighbors(cell):
			var object: Dictionary = map.object_at(next)
			if object.has("way") or object.has("exit") and not object.has("lock"):
				return true
			var shut: bool = object.has("lock") and not HexMap.is_inside(object["lock"], cell)
			if map.contains(next) and not seen.has(next) and not shut and (map.is_door(object) or not map.blocked(next)):
				seen[next] = true
				queue.append(next)
	return false
