extends GutTest
## LevelModel: blood, waves, main tower health, level over, save data.

const GameSave := preload("res://Resources/scripts/MainScripts/game_save.gd")

var level: LevelModel

func before_each() -> void:
	level = LevelModel.new("level1", 1)

func test_starts_with_config_values() -> void:
	assert_eq(level.blood, GameConfig.STARTING_BLOOD)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH)
	assert_eq(level.wave, 0)
	assert_true(level.is_playing())

func test_tier_comes_from_the_level_name() -> void:
	assert_eq(LevelModel.new("level1").tier, 1)
	assert_eq(LevelModel.new("level10").tier, 3)
	assert_eq(LevelModel.new("not_a_level").tier, 1, "unknown levels fall back to tier 1")

func test_add_blood_emits_the_new_total() -> void:
	watch_signals(level)
	level.add_blood(25.0)
	assert_eq(level.blood, GameConfig.STARTING_BLOOD + 25.0)
	assert_signal_emitted_with_parameters(level, "blood_changed", [GameConfig.STARTING_BLOOD + 25.0])

func test_buy_tower_pays_its_cost() -> void:
	watch_signals(level)
	assert_true(level.buy_tower("Turret_one"))
	assert_eq(level.blood, GameConfig.STARTING_BLOOD - level.tower_cost("Turret_one"))
	assert_signal_emitted(level, "blood_changed")

func test_buy_tower_refused_when_level_is_over() -> void:
	level.damage_main_tower(GameConfig.MAIN_TOWER_HEALTH)
	var blood_before := level.blood
	assert_false(level.buy_tower("Turret_one"))
	assert_eq(level.blood, blood_before)

func test_cells_are_free_until_a_tower_stands_on_them() -> void:
	assert_false(level.is_cell_occupied(Vector2i(3, 4)))
	level.occupy_cell(Vector2i(3, 4))
	assert_true(level.is_cell_occupied(Vector2i(3, 4)))
	assert_false(level.is_cell_occupied(Vector2i(4, 3)), "only that cell")

func test_wave_plan_is_within_the_configured_limits() -> void:
	var plan := level.next_wave_plan()
	assert_eq(level.wave, 1)
	assert_between(plan.size(), GameConfig.ENEMIES_PER_WAVE_MIN, GameConfig.ENEMIES_PER_WAVE_MAX)
	var delays: Array = GameConfig.WAVE_SPAWN_DELAYS[1]
	for entry in plan:
		assert_true(GameConfig.WAVE_ENEMIES[1].has(entry["type"]), "enemy type allowed in tier 1")
		assert_between(entry["delay"], float(delays[0]), float(delays[1]))

func test_wave_plan_is_repeatable_with_the_same_seed() -> void:
	var a := LevelModel.new("level1", 42).next_wave_plan()
	var b := LevelModel.new("level1", 42).next_wave_plan()
	assert_eq(a, b)

func test_wave_plan_is_empty_for_a_tier_without_enemies() -> void:
	var empty_tier := LevelModel.new("level4", 1) # tier 2 has no enemies yet
	assert_eq(empty_tier.next_wave_plan(), [])

func test_wave_started_signal_carries_wave_and_plan() -> void:
	watch_signals(level)
	var plan := level.next_wave_plan()
	assert_signal_emitted_with_parameters(level, "wave_started", [1, plan])

func test_killing_an_enemy_pays_its_reward() -> void:
	var enemy := EnemyModel.new("Zombie01")
	level.on_enemy_spawned(enemy)
	assert_eq(level.enemies_alive, 1)
	level.on_enemy_killed(enemy)
	assert_eq(level.enemies_alive, 0)
	assert_eq(level.blood, GameConfig.STARTING_BLOOD + enemy.reward)

func test_enemy_at_the_main_tower_damages_it_on_contact_then_every_interval() -> void:
	var enemy := EnemyModel.new("Zombie01")
	level.enemy_reached_main_tower(enemy)
	level.tick(0.1)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH - enemy.damage, "hit on contact")
	level.tick(1.0)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH - enemy.damage, "not again before the interval")
	level.tick(1.0)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH - 2 * enemy.damage, "again after damage_interval")

func test_enemy_that_left_the_main_tower_stops_damaging_it() -> void:
	var enemy := EnemyModel.new("Zombie01")
	level.enemy_reached_main_tower(enemy)
	level.tick(0.1)
	var health := level.main_tower_health
	level.enemy_left_main_tower(enemy)
	level.tick(5.0)
	assert_eq(level.main_tower_health, health)

func test_main_tower_destroyed_ends_the_level_once() -> void:
	watch_signals(level)
	level.damage_main_tower(GameConfig.MAIN_TOWER_HEALTH)
	assert_false(level.is_playing())
	assert_signal_emit_count(level, "main_tower_destroyed", 1)
	level.damage_main_tower(10)
	assert_signal_emit_count(level, "main_tower_destroyed", 1)

func test_damage_of_zero_or_less_is_ignored() -> void:
	watch_signals(level)
	level.damage_main_tower(0)
	level.damage_main_tower(-5)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH)
	assert_signal_not_emitted(level, "main_tower_health_changed")

func test_save_round_trip() -> void:
	level.add_blood(50.0)
	level.damage_main_tower(100)
	var save := GameSave.new()
	level.write_save(save)
	var loaded := LevelModel.new("level1", 1)
	loaded.read_save(save)
	assert_eq(loaded.blood, 150.0)
	assert_eq(loaded.main_tower_health, GameConfig.MAIN_TOWER_HEALTH - 100)

func test_a_save_written_at_game_over_starts_with_a_full_main_tower() -> void:
	var save := GameSave.new()
	save.blood_currency = 10
	save.mainTower_health = -500
	level.read_save(save)
	assert_eq(level.main_tower_health, GameConfig.MAIN_TOWER_HEALTH)
