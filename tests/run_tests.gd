extends SceneTree

## Lightweight headless test runner executing all test_* methods without external addons.
## A test passes if it returns true. Script errors return null and count as failures.

const TEST_SCRIPTS: Array[String] = [
	"res://tests/test_rules.gd",
	"res://tests/test_stat_sheet.gd",
	"res://tests/test_locks.gd",
	"res://tests/test_law.gd",
	"res://tests/test_fate.gd",
	"res://tests/test_finds.gd",
	"res://tests/test_chance.gd",
	"res://tests/test_interlude.gd",
	"res://tests/test_hex_map.gd",
	"res://tests/test_battle.gd",
	"res://tests/test_monster.gd",
	"res://tests/test_game_state.gd",
	"res://tests/test_content.gd",
	"res://tests/test_sound.gd",
	"res://tests/test_ui_lists.gd",
	"res://tests/test_quest_guide.gd",
	"res://tests/test_travel.gd",
	"res://tests/test_factions.gd",
	"res://tests/test_company.gd",
	"res://tests/test_wounds.gd",
	"res://tests/test_atmosphere.gd",
	"res://tests/test_appearance.gd",
	"res://tests/test_wide_layout.gd",
	"res://tests/test_wall_sight.gd",
	"res://tests/test_lessons.gd",
	"res://tests/test_key_map.gd",
	"res://tests/test_text_size.gd",
	"res://tests/test_gamepad.gd",
	"res://tests/test_routine.gd",
	"res://tests/test_meanwhile.gd",
	"res://tests/test_balance.gd",
	"res://tests/test_feedback.gd",
	"res://tests/test_voice.gd",
	"res://tests/test_target_window.gd",
	"res://tests/test_perf_log.gd",
	"res://tests/test_camera.gd",
	"res://tests/test_figures.gd",
	"res://tests/test_caution.gd",
	"res://tests/test_home.gd",
	"res://tests/test_succession.gd",
	"res://tests/test_jobs.gd",
	"res://tests/test_stuttgart.gd",
	"res://tests/test_ancestry.gd",
	"res://tests/test_language.gd",
]


func _initialize() -> void:
	var passed: int = 0
	var failed: int = 0

	for script_path: String in TEST_SCRIPTS:
		var test_script: GDScript = load(script_path) as GDScript
		if test_script == null or not test_script.can_instantiate():
			push_error("Test-Skript konnte nicht geladen werden: %s" % script_path)
			failed += 1
			continue

		var instance: Object = test_script.new()
		for method_info: Dictionary in instance.get_method_list():
			var method_name: String = str(method_info.get("name", ""))
			if not method_name.begins_with("test_"):
				continue

			var result: Variant = instance.call(method_name)
			if result is bool and result:
				print("[OK] %s::%s" % [script_path, method_name])
				passed += 1
			else:
				push_error("[FEHLER] %s::%s" % [script_path, method_name])
				failed += 1

	print("Ergebnis: %d bestanden, %d fehlgeschlagen" % [passed, failed])
	quit(0 if failed == 0 else 1)
