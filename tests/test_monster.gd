extends RefCounted

## The habits of the creatures in core/monster.gd.


func _put(type: String, cell: Vector2i, side: Unit.Team = Unit.Team.HOSTILE) -> Unit:
	var unit: Unit = Unit.from_type(type)
	unit.id = type
	unit.cell = cell
	unit.side = side
	return unit


## Two rows of water at the bottom, everything else is dry.
func _battle(others: Array[Unit], at: Vector2i = Vector2i(1, 4)) -> Battle:
	var rows: Array = []
	for y: int in 9:
		rows.append(("~" if y > 5 else ".").repeat(16))
	var hero: Unit = _put("kerstin", at, Unit.Team.PARTY)
	hero.is_hero = true
	var fighting: Array[Unit] = [hero]
	fighting.append_array(others)
	var battle: Battle = Battle.new(HexMap.new("test", {"rows": rows}), hero, fighting, [] as Array[Unit])
	battle.rng.seed = 7
	battle.start(hero)
	return battle


func _kinds(battle: Battle) -> Array:
	return battle.events.map(func(event: Dictionary) -> String: return event["kind"])


func test_one_head_after_the_other() -> bool:
	var tenants: Unit = _put("zusammengelegt", Vector2i(3, 4))
	var battle: Battle = _battle([tenants])
	var weapons: Array[String] = [tenants.weapon_id]
	for i: int in 2:
		Monster.hurt(battle, tenants, 999)
		if not tenants.alive() or tenants.hp != tenants.max_hp:
			return false
		weapons.append(tenants.weapon_id)
	Monster.hurt(battle, tenants, 999)
	return not tenants.alive() and weapons[0] != weapons[1] and weapons[1] != weapons[2] and int(tenants.look["lost"]) == 2


func test_the_cheerful_die_late_unless_hit_in_the_head() -> bool:
	var first: Unit = _put("gutgelaunt", Vector2i(3, 4))
	var second: Unit = _put("gutgelaunte", Vector2i(4, 4))
	var battle: Battle = _battle([first, second])
	Monster.hurt(battle, first, 999, "torso")
	Monster.hurt(battle, second, 999, "head")
	var still_there: bool = first.alive() and not second.alive()
	Monster.end_turn(battle, first)
	return still_there and not first.alive() and _kinds(battle) == ["late", "notices"]


func test_the_catfish_stays_in_the_water() -> bool:
	var fish: Unit = _put("donauwels", Vector2i(8, 7))
	var battle: Battle = _battle([fish])
	return fish.is_under and Monster.can_enter(battle.map, fish, Vector2i(8, 6)) and not Monster.can_enter(battle.map, fish, Vector2i(8, 4)) \
		and not Monster.can_enter(battle.map, battle.hero, Vector2i(8, 6)) and battle.why_not(battle.hero, fish) != ""


func test_the_catfish_pulls_and_dives() -> bool:
	var fish: Unit = _put("donauwels", Vector2i(3, 7))
	var battle: Battle = _battle([fish], Vector2i(4, 3))
	var before: int = HexGrid.distance(battle.hero.cell, fish.cell)
	Monster.after_hit(battle, fish, battle.hero, {})
	var after: int = HexGrid.distance(battle.hero.cell, fish.cell)
	battle.hero.cell = Vector2i(15, 0)
	return after == before - 1 and not battle.map.blocked(battle.hero.cell) and Monster.decide(battle, fish, battle.hero)["do"] in ["move", "dive"]


func test_organs_move_into_the_dead_but_not_into_machines() -> bool:
	var heart: Unit = _put("organ_herz", Vector2i(3, 4))
	var body: Unit = _put("pluenderer", Vector2i(4, 4))
	var machine: Unit = _put("sauger", Vector2i(2, 4))
	var battle: Battle = _battle([heart, body, machine])
	machine.hp = 0
	if Monster.closest_body(battle, heart) != null:
		return false
	body.hp = 0
	heart.ap = heart.max_ap
	if Monster.decide(battle, heart, battle.hero).get("do", "") != "nest":
		return false
	var host: Unit = Monster.nest(battle, heart, body)
	return host.alive() and host.name.contains(body.name) and not heart.alive() and Monster.closest_body(battle, heart) == null


## Whoever got up once stays down. The figure of a fallen host is gone, there would be nothing to get up.
func test_no_organ_moves_into_a_fallen_host() -> bool:
	var heart: Unit = _put("organ_herz", Vector2i(3, 4))
	var lung: Unit = _put("organ_lunge", Vector2i(3, 5))
	var body: Unit = _put("pluenderer", Vector2i(4, 4))
	var battle: Battle = _battle([heart, lung, body])
	body.hp = 0
	var host: Unit = Monster.nest(battle, heart, body)
	host.hp = 0
	return Monster.closest_body(battle, lung) == null


func test_the_builder_mends_himself_and_loses_his_scaffold() -> bool:
	var builder: Unit = _put("muensterbauer", Vector2i(4, 4))
	var body: Unit = _put("eingemauert", Vector2i(5, 4))
	var battle: Battle = _battle([builder, body])
	Monster.hurt(battle, builder, ceili(builder.max_hp * 0.6))
	if not builder.is_bare or not builder.armor.is_empty():
		return false
	body.hp = 0
	builder.ap = builder.max_ap
	var before: int = builder.hp
	if Monster.decide(battle, builder, battle.hero).get("do", "") != "build":
		return false
	return Monster.build(builder, body) == builder.hp - before and builder.hp > before and Monster.closest_body(battle, builder) == null


func test_the_builder_throws_when_nobody_is_near() -> bool:
	var builder: Unit = _put("muensterbauer", Vector2i(9, 4))
	var battle: Battle = _battle([builder])
	Monster.decide(battle, builder, battle.hero)
	var far: String = builder.weapon_id
	builder.cell = Vector2i(2, 4)
	Monster.decide(battle, builder, battle.hero)
	return far == "bauer_stein" and builder.weapon_id == "bauer_kelle"


func test_every_habit_has_words() -> bool:
	var words: Dictionary = Content.load_file("texts")["monster"]
	for kind: String in ["head", "quarrel", "shed", "late", "notices", "pulled", "under", "nest", "build"]:
		if (words.get(kind, []) as Array).is_empty():
			return false
	return str(Content.unit("nestwirt")["name"]).contains("%s")


## The guest of a dead body once took the name of the innkeeper, and with it his job.
func test_the_innkeeper_is_not_a_monster() -> bool:
	var units: Dictionary = Content.load_file("units")
	for id: String in units:
		if units[id].get("nature", {}).has("nests") and units[units[id]["nature"]["nests"]].has("dialog"):
			return false
	return units["wirt"]["dialog"] == "wirt" and (units["wirt"]["name"] as String).find("%s") < 0
