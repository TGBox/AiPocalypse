extends RefCounted

## Aiming at a body part has to offer every part with its own chance.


func test_every_part_can_be_aimed_at() -> bool:
	for part: String in Rules.BODY_PARTS:
		if not part in TargetWindow.PARTS or not TargetWindow.SPOTS.has(part) or not TargetWindow.EFFECTS.has(part):
			print("  missing part: ", part)
			return false
	return TargetWindow.PARTS.size() == Rules.BODY_PARTS.size()


func test_next_target_goes_around() -> bool:
	var map: HexMap = HexMap.new("burg", Content.map("burg").duplicate(true))
	var hero: Unit = Unit.from_type("maier")
	var targets: Array[Unit] = [Unit.from_type("maier"), Unit.from_type("maier")]
	var fighters: Array[Unit] = [hero, targets[0], targets[1]]
	for index: int in fighters.size():
		fighters[index].cell = map.free_cell_near(HexMap.to_cell(map.def["entries"]["start"]) + Vector2i(index, 0), [])
	var none: Array[Unit] = []
	var window: TargetWindow = TargetWindow.new(Battle.new(map, hero, fighters, none), hero, targets, targets[0])
	window.next_target()
	var second: bool = window._target == targets[1]
	window.next_target()
	var first: bool = window._target == targets[0]
	window.free()
	return second and first
