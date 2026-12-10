class_name LevelModel
extends RefCounted
## MODEL: state and rules of one level session: blood currency, main tower health, waves, level over.
## Knows nothing about nodes, input or drawing. Views listen to its signals; GameScene calls its methods.

signal blood_changed(blood: float)
signal main_tower_health_changed(health: int, max_health: int)
signal main_tower_destroyed
signal wave_started(wave: int, plan: Array)

enum State { PLAYING, LEVEL_OVER }

var level_name: String
var tier: int
var state := State.PLAYING
var blood: float = GameConfig.STARTING_BLOOD
var main_tower_health: int = GameConfig.MAIN_TOWER_HEALTH
var wave := 0
var enemies_alive := 0
var _attackers: Array[EnemyModel] = []
var _occupied_cells := {} # Vector2i -> true, the cells with a tower on them
var _rng := RandomNumberGenerator.new()

func _init(p_level_name: String, rng_seed: int = -1) -> void:
	level_name = p_level_name
	tier = GameConfig.LEVEL_TIERS.get(level_name, 1)
	if rng_seed >= 0:
		_rng.seed = rng_seed
	else:
		_rng.randomize()

func is_playing() -> bool:
	return state == State.PLAYING

# --- economy ---

func tower_cost(tower_type: String) -> float:
	return GameConfig.TOWERS[tower_type]["cost"]

func can_afford(tower_type: String) -> bool:
	return blood >= tower_cost(tower_type)

## Pays for a tower. Returns false (and pays nothing) if there is not enough blood.
func buy_tower(tower_type: String) -> bool:
	if not is_playing() or not can_afford(tower_type):
		return false
	blood -= tower_cost(tower_type)
	blood_changed.emit(blood)
	return true

func add_blood(amount: float) -> void:
	blood += amount
	blood_changed.emit(blood)

# --- tower cells ---

func is_cell_occupied(cell: Vector2i) -> bool:
	return _occupied_cells.has(cell)

## A tower stands on this cell now.
func occupy_cell(cell: Vector2i) -> void:
	_occupied_cells[cell] = true

# --- waves and enemies ---

## Starts the next wave and returns its spawn plan: [{"type": String, "delay": float}, ...].
## Every entry spawns at every spawn point, then waits "delay" seconds.
func next_wave_plan() -> Array:
	wave += 1
	var plan := []
	var types: Array = GameConfig.WAVE_ENEMIES.get(tier, [])
	var delays: Array = GameConfig.WAVE_SPAWN_DELAYS.get(tier, [5, 8])
	if not types.is_empty():
		var count := _rng.randi_range(GameConfig.ENEMIES_PER_WAVE_MIN, GameConfig.ENEMIES_PER_WAVE_MAX)
		for i in count:
			plan.append({
				"type": types[_rng.randi_range(0, types.size() - 1)],
				"delay": float(_rng.randi_range(delays[0], delays[1])),
			})
	wave_started.emit(wave, plan)
	return plan

func on_enemy_spawned(_enemy: EnemyModel) -> void:
	enemies_alive += 1

func on_enemy_killed(enemy: EnemyModel) -> void:
	enemies_alive -= 1
	_attackers.erase(enemy)
	add_blood(enemy.reward)

# --- main tower ---

func enemy_reached_main_tower(enemy: EnemyModel) -> void:
	if not _attackers.has(enemy):
		_attackers.append(enemy)

func enemy_left_main_tower(enemy: EnemyModel) -> void:
	_attackers.erase(enemy)
	enemy.stop_attacking()

## Advances time: enemies touching the main tower damage it.
func tick(delta: float) -> void:
	for enemy in _attackers.duplicate():
		damage_main_tower(enemy.attack_tick(delta))

func damage_main_tower(amount: int) -> void:
	if amount <= 0 or not is_playing():
		return
	main_tower_health -= amount
	main_tower_health_changed.emit(main_tower_health, GameConfig.MAIN_TOWER_HEALTH)
	if main_tower_health <= 0:
		state = State.LEVEL_OVER
		main_tower_destroyed.emit()

# --- save data ---

func write_save(save: Resource) -> void:
	save.blood_currency = int(blood)
	save.mainTower_health = main_tower_health

func read_save(save: Resource) -> void:
	blood = save.blood_currency
	# a save written at game over has no health left: start the level with a full main tower
	main_tower_health = save.mainTower_health if save.mainTower_health > 0 else GameConfig.MAIN_TOWER_HEALTH
	blood_changed.emit(blood)
	main_tower_health_changed.emit(main_tower_health, GameConfig.MAIN_TOWER_HEALTH)
