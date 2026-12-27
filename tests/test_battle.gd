extends RefCounted


func _unit(cell: Vector2i, side: Unit.Team) -> Unit:
	var unit: Unit = Unit.from_type("pluenderer")
	unit.cell = cell
	unit.side = side
	return unit


func _battle(distance: int = 3) -> Battle:
	var rows: Array = []
	for y: int in 9:
		rows.append(".".repeat(16))
	var hero: Unit = _unit(Vector2i(1, 4), Unit.Team.PARTY)
	hero.is_hero = true
	var enemy: Unit = _unit(Vector2i(1 + distance, 4), Unit.Team.HOSTILE)
	var fighting: Array[Unit] = [hero, enemy]
	var watching: Array[Unit] = []
	var battle: Battle = Battle.new(HexMap.new("test", {"rows": rows}), hero, fighting, watching)
	battle.rng.seed = 7
	battle.start(hero)
	return battle


func test_first_attacker_acts_first() -> bool:
	var battle: Battle = _battle()
	return battle.active() == battle.hero


func test_attacks_cost_points_and_ammo() -> bool:
	var battle: Battle = _battle()
	var enemy: Unit = battle.enemies_of(battle.hero)[0]
	var ap: int = battle.hero.ap
	var loaded: int = battle.hero.loaded
	battle.attack(battle.hero, enemy)
	return battle.hero.ap <= ap - 4 and battle.hero.loaded == loaded - 1


func test_empty_magazine_prevents_the_shot() -> bool:
	var battle: Battle = _battle()
	battle.hero.loaded = 0
	return battle.why_not(battle.hero, battle.enemies_of(battle.hero)[0]) != ""


func test_called_shots_are_harder() -> bool:
	var battle: Battle = _battle()
	var enemy: Unit = battle.enemies_of(battle.hero)[0]
	battle.hero.guns = 80
	return battle.chance(battle.hero, enemy, "head") < battle.chance(battle.hero, enemy)


func test_crippled_legs_slow_down() -> bool:
	var unit: Unit = _unit(Vector2i.ZERO, Unit.Team.HOSTILE)
	var before: int = unit.step_cost()
	unit.legs_crippled = true
	return unit.step_cost() > before


func test_provoked_bystanders_join_in() -> bool:
	var battle: Battle = _battle()
	var guest: Unit = _unit(Vector2i(8, 8), Unit.Team.NEUTRAL)
	battle.bystanders.append(guest)
	battle.provoke(guest)
	return guest in battle.enemies_of(battle.hero) and guest in battle.order


func test_every_battle_ends() -> bool:
	for run: int in 10:
		var battle: Battle = _battle(8)
		battle.rng.seed = run
		var actions: int = 0
		while not battle.finished() and actions < 2000:
			actions += 1
			var unit: Unit = battle.active()
			var next: Dictionary = battle.decide(unit)
			match next["do"]:
				"move":
					battle.step(unit, next["to"])
				"attack":
					battle.attack(unit, next["target"], "", next["burst"])
				"reload":
					battle.reload(unit, 99)
				_:
					battle.end_turn()
		if not battle.finished():
			return false
	return true
