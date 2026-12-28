extends RefCounted

## High walls may hide corners, but only as long as the player lets them.


func test_walls_fall_only_when_wanted() -> bool:
	var before: String = WallSight.mode
	WallSight.choose(WallSight.NEAR)
	var ok: bool = not WallSight.is_flat(false) and not WallSight.is_flat(true)
	WallSight.choose(WallSight.HOLD)
	ok = ok and not WallSight.is_flat(false) and WallSight.is_flat(true)
	WallSight.choose(WallSight.ALWAYS)
	ok = ok and WallSight.is_flat(false) and WallSight.is_flat(true)
	WallSight.choose(before)
	return ok


func test_key_returns_to_the_choice_before() -> bool:
	var before: String = WallSight.mode
	WallSight.choose(WallSight.NEAR)
	WallSight.toggle()
	var ok: bool = WallSight.mode == WallSight.ALWAYS
	WallSight.toggle()
	ok = ok and WallSight.mode == WallSight.NEAR
	WallSight.choose("quatsch")
	ok = ok and WallSight.mode == WallSight.NEAR
	WallSight.choose(before)
	return ok


## Things somebody can use must never disappear together with the walls.
func test_only_walls_are_cut() -> bool:
	var map: HexMap = HexMap.new("burg", Content.map("burg").duplicate(true))
	var wall: Prop = Prop.create("wall", Vector2i.ZERO, map)
	var door: Prop = Prop.create("door", Vector2i.ZERO, map, {"id": "tuer"})
	var shelf: Prop = Prop.create("shelf", Vector2i.ZERO, map, {"id": "regal"})
	var full: Prop = Prop.create("shelf", Vector2i.ZERO, map)
	var ok: bool = wall.is_wall() and not door.is_wall() and not shelf.gives_way() and full.gives_way()
	for prop: Prop in [wall, door, shelf, full]:
		prop.free()
	return ok
