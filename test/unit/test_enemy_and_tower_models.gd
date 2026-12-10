extends GutTest
## EnemyModel, TowerModel and BuildModel.

# --- EnemyModel ---

func test_enemy_takes_its_stats_from_the_config() -> void:
	var enemy := EnemyModel.new("Zombie01")
	var data: Dictionary = GameConfig.ENEMIES["Zombie01"]
	assert_eq(enemy.hp, float(data["hp"]))
	assert_eq(enemy.speed, float(data["speed"]))
	assert_eq(enemy.reward, float(data["blood"]))
	assert_false(enemy.is_dead())

func test_enemy_dies_once_when_hp_runs_out() -> void:
	var enemy := EnemyModel.new("Zombie01")
	watch_signals(enemy)
	enemy.take_damage(enemy.hp - 1)
	assert_false(enemy.is_dead())
	assert_signal_not_emitted(enemy, "died")
	enemy.take_damage(1)
	assert_true(enemy.is_dead())
	enemy.take_damage(100) # a corpse takes no more damage
	assert_signal_emit_count(enemy, "died", 1)

func test_enemy_attack_ticks_follow_the_interval() -> void:
	var enemy := EnemyModel.new("Zombie01") # 5 damage every 2 seconds
	assert_eq(enemy.attack_tick(0.1), 5, "first hit on contact")
	assert_eq(enemy.attack_tick(1.0), 0)
	assert_eq(enemy.attack_tick(1.0), 5)

func test_enemy_that_stops_attacking_hits_at_once_next_time() -> void:
	var enemy := EnemyModel.new("Zombie01")
	enemy.attack_tick(0.1)
	enemy.stop_attacking()
	assert_eq(enemy.attack_tick(0.1), 5)

# --- TowerModel ---

func test_tower_takes_its_stats_from_the_config() -> void:
	var tower := TowerModel.new("Turret_one", 2)
	assert_eq(tower.damage, float(GameConfig.TOWERS["Turret_one"]["damage"]))
	assert_eq(tower.fire_interval, float(GameConfig.TOWERS["Turret_one"]["rof"]))
	assert_eq(tower.facing, 2)

func test_facing_wraps_around_after_the_last_one() -> void:
	assert_eq(TowerModel.next_facing(0), 1)
	assert_eq(TowerModel.next_facing(TowerModel.FACINGS - 1), 0)

func test_tower_picks_the_enemy_farthest_from_it() -> void:
	var tower := TowerModel.new("Turret_one")
	var positions := [Vector2(10, 0), Vector2(100, 0), Vector2(50, 0)]
	assert_eq(tower.pick_target(Vector2.ZERO, positions), 1)

func test_tower_with_no_enemies_has_no_target() -> void:
	assert_eq(TowerModel.new("Turret_one").pick_target(Vector2.ZERO, []), -1)

func test_tower_reloads_between_shots() -> void:
	var tower := TowerModel.new("Turret_one") # 0.2 s between shots
	assert_true(tower.try_fire())
	assert_false(tower.try_fire(), "still reloading")
	tower.tick(0.1)
	assert_false(tower.try_fire())
	tower.tick(0.2)
	assert_true(tower.try_fire())

# --- BuildModel ---

func test_build_mode_start_and_stop() -> void:
	var build := BuildModel.new()
	assert_false(build.active)
	build.start("Turret_one")
	assert_true(build.active)
	assert_eq(build.tower_type, "Turret_one")
	build.stop()
	assert_false(build.active)
	assert_eq(build.tower_type, "")

func test_build_rotate_cycles_the_facing() -> void:
	var build := BuildModel.new()
	build.start("Turret_one")
	for i in TowerModel.FACINGS:
		build.rotate()
	assert_eq(build.facing, 0, "a full turn comes back to the start")

func test_build_starting_again_resets_facing_and_cell() -> void:
	var build := BuildModel.new()
	build.start("Turret_one")
	build.rotate()
	build.set_target(Vector2i(3, 4), Vector2(30, 40), true)
	build.start("TeslaCoil")
	assert_eq(build.facing, 0)
	assert_false(build.cell_free)
