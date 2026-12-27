extends RefCounted

## Critical hits, bleeding, injuries that stay, explosions and difficulty.


func _unit(type: String, cell: Vector2i, side: Unit.Team) -> Unit:
	var unit: Unit = Unit.from_type(type)
	unit.cell = cell
	unit.side = side
	return unit


func _battle(enemy_type: String = "pluenderer") -> Battle:
	var rows: Array = []
	for y: int in 9:
		rows.append(".".repeat(16))
	var hero: Unit = _unit("pluenderer", Vector2i(3, 4), Unit.Team.PARTY)
	hero.is_hero = true
	var fighting: Array[Unit] = [hero, _unit(enemy_type, Vector2i(4, 4), Unit.Team.HOSTILE)]
	var battle: Battle = Battle.new(HexMap.new("test", {"rows": rows}), hero, fighting, [] as Array[Unit])
	battle.rng.seed = 3
	battle.start(hero)
	return battle


func test_every_body_part_has_wounds_in_order() -> bool:
	for part: String in Rules.BODY_PARTS:
		var last: int = 0
		for wound: Dictionary in Content.load_file("wounds")["parts"][part]:
			if int(wound["upto"]) <= last or str(wound["person"]) == "" or str(wound["machine"]) == "":
				return false
			last = int(wound["upto"])
		if last < 200:
			return false
	return true


func test_worst_wound_kills_strangers_but_not_important_people() -> bool:
	var wound: Dictionary = Wounds.pick("head", 500)
	var stranger: Unit = _unit("pluenderer", Vector2i.ZERO, Unit.Team.HOSTILE)
	var known: Unit = _unit("kerstin", Vector2i.ZERO, Unit.Team.PARTY)
	return Wounds.inflict(stranger, wound) and not Wounds.inflict(known, wound) and known.down and known.bleeding > 0


func test_bleeding_costs_life_every_turn() -> bool:
	var battle: Battle = _battle()
	var enemy: Unit = battle.enemies_of(battle.hero)[0]
	enemy.bleeding = 2
	var before: int = enemy.hp
	battle.end_turn()
	return enemy.hp == before - Wounds.BLEEDING_DAMAGE and enemy.bleeding == 1 and battle.events.size() == 1


func test_getting_up_costs_action_points() -> bool:
	var battle: Battle = _battle()
	var enemy: Unit = battle.enemies_of(battle.hero)[0]
	enemy.down = true
	battle.end_turn()
	return not enemy.down and enemy.ap == enemy.max_ap - Wounds.GETTING_UP


func test_disarmed_people_get_their_weapon_back_after_the_fight() -> bool:
	var unit: Unit = _unit("pluenderer", Vector2i.ZERO, Unit.Team.HOSTILE)
	var weapon: String = unit.weapon_id
	Wounds.inflict(unit, {"do": ["disarm"]})
	var bare: bool = unit.weapon_id == "fists"
	unit.reset_conditions()
	return bare and unit.weapon_id == weapon


func test_injuries_stay_until_treated() -> bool:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	var unit: Unit = state.make_hero_unit()
	unit.legs_crippled = true
	state.store_hero_unit(unit)
	var limping: bool = state.make_hero_unit().legs_crippled
	state.consume("wundspray")
	return limping and state.injuries.is_empty() and not state.make_hero_unit().legs_crippled


func test_bursting_machines_hurt_their_neighbours() -> bool:
	var battle: Battle = _battle("maeher")
	var mower: Unit = battle.enemies_of(battle.hero)[0]
	var before: int = battle.hero.hp
	mower.hp = 0
	return battle.blast(mower).size() == 1 and battle.hero.hp < before


func test_difficulty_changes_enemies_only() -> bool:
	var battle: Battle = _battle()
	var enemy: Unit = battle.enemies_of(battle.hero)[0]
	var mine: int = battle.chance(battle.hero, enemy)
	var theirs: int = battle.chance(enemy, battle.hero)
	battle.difficulty = "easy"
	var kinder: bool = battle.chance(enemy, battle.hero) < theirs and battle.chance(battle.hero, enemy) == mine
	var before: int = enemy.max_hp
	Rules.toughen(enemy, "hard")
	return kinder and enemy.max_hp > before


func test_difficulty_and_injuries_survive_saving() -> bool:
	var state: GameState = GameState.create(Content.load_file("heroes")["heroes"][0])
	state.difficulty = "hard"
	state.injuries = ["arms"]
	var loaded: GameState = GameState.from_dict(JSON.parse_string(JSON.stringify(state.to_dict())))
	return loaded.difficulty == "hard" and loaded.injuries == ["arms"]
