extends Node2D
## Composition root of a level. Creates the LevelModel, sends INPUT intents to the MODEL,
## connects MODEL signals to the VISUALIZATION, and spawns tower, enemy and bullet nodes.
## It is the only script that knows all three layers.

const SAVE_DIR := "user://saves/"
const SAVE_PATH := "user://saves/save_01.tres"
const BUILT_TILE_SOURCE := 16 # wall tile placed under a built tower (marks the cell as taken)

@export var GameSaveClass: Script

@onready var hud = $UI
@onready var gameplay_input: GameplayInput = $GameplayInput

var level_model: LevelModel
var build := BuildModel.new()
var level: Node2D
var main_tower: Node2D

func _ready():
	level_model = LevelModel.new(GameData.level_name)
	level = load("res://Scenes/Levels/" + GameData.level_name + ".tscn").instantiate()
	$levelContainer.add_child(level)
	main_tower = _find_main_tower()

	# model -> visualization
	hud.bind(level_model)
	level_model.main_tower_destroyed.connect(_on_main_tower_destroyed)

	# input -> model
	gameplay_input.build_requested.connect(_on_build_requested)
	gameplay_input.build_confirmed.connect(_on_build_confirmed)
	gameplay_input.build_cancelled.connect(_cancel_build)
	gameplay_input.rotate_requested.connect(_on_rotate_requested)
	gameplay_input.inventory_toggled.connect(hud.toggle_inventory)
	gameplay_input.pause_requested.connect(_on_pause_requested)

	# world sensors -> model
	if main_tower:
		main_tower.enemy_entered.connect(func(enemy): level_model.enemy_reached_main_tower(enemy.model))
		main_tower.enemy_exited.connect(func(enemy): level_model.enemy_left_main_tower(enemy.model))

	loadGame()
	start_next_wave()

func _physics_process(delta: float) -> void:
	level_model.tick(delta)

func _process(_delta):
	if build.active:
		_update_build_target(get_global_mouse_position())

func _find_main_tower() -> Node2D:
	for node in get_tree().get_nodes_in_group("maintower"):
		if level.is_ancestor_of(node):
			return node
	push_warning(GameData.level_name + " has no main tower")
	return null

##
## Waves
##
func start_next_wave():
	if not level_model.is_playing():
		return
	var plan = level_model.next_wave_plan()
	print("current_wave :", level_model.wave)
	$Timer.start(GameConfig.SECONDS_BETWEEN_WAVES); await $Timer.timeout
	spawn_wave(plan)

func spawn_wave(plan: Array):
	if not level.has_node("Enemies"):
		push_warning(GameData.level_name + " has no Enemies node with spawn points, no enemies will spawn")
		return
	for entry in plan:
		for spawnpoint in level.get_node("Enemies").get_children():
			_spawn_enemy(entry["type"], spawnpoint)
		$Timer.start(entry["delay"]); await $Timer.timeout
	start_next_wave()

func _spawn_enemy(enemy_type: String, spawnpoint: Node) -> void:
	var enemy = load("res://Scenes/Enemies/" + enemy_type + ".tscn").instantiate()
	var model := EnemyModel.new(enemy.type)
	model.died.connect(level_model.on_enemy_killed.bind(model))
	enemy.setup(model, main_tower.global_position if main_tower else Vector2.ZERO)
	spawnpoint.add_child(enemy, true)
	level_model.on_enemy_spawned(model)

##
## Tower building
##
func _on_build_requested(tower_type: String):
	if not level_model.is_playing():
		return
	_cancel_build()
	build.start(tower_type)
	hud.show_tower_preview(tower_type, build.facing)
	_update_build_target(get_global_mouse_position())

func _on_rotate_requested():
	if build.active:
		build.rotate()
		hud.update_tower_preview(build.position, build.cell_free, build.facing)

func _update_build_target(mouse_position: Vector2):
	var wall = level.get_node("wall")
	var cell = wall.local_to_map(wall.to_local(mouse_position))
	# towers stand on the center of the tile under the cursor
	var tile_position = wall.to_global(wall.map_to_local(cell))
	build.set_target(cell, tile_position, wall.get_cell_source_id(0, cell) == -1)
	hud.update_tower_preview(build.position, build.cell_free, build.facing)

func _on_build_confirmed():
	if not build.active:
		return
	if build.cell_free:
		if level_model.buy_tower(build.tower_type):
			_place_tower(build.tower_type, build.cell, build.position, build.facing)
		else:
			push_warning("not enough blood")
	_cancel_build()

func _cancel_build():
	build.stop()
	hud.hide_tower_preview()

func _place_tower(tower_type: String, cell: Vector2i, tower_position: Vector2, facing: int) -> void:
	var tower_scene = load("res://Scenes/TowerScenes/" + tower_type + ".tscn").instantiate()
	var tower = tower_scene.get_child(0)
	tower.position = tower_position
	tower.setup(TowerModel.new(tower_type, facing))
	tower.fire.connect(spawn_bullets)
	if tower.has_signal("zapped"):
		tower.zapped.connect($AudioStreamPlayer.play)
	level.get_node("Towers/Node2D").add_child(tower_scene)
	_sort_against_main_tower(tower)
	level.get_node("wall").set_cell(0, cell, BUILT_TILE_SOURCE, Vector2i(0, 0))

## Draw order of a new tower next to the tall main tower (main tower model z_index = 1):
## towers in front of it are drawn over it, towers behind it are hidden by it.
func _sort_against_main_tower(tower: Node2D) -> void:
	if main_tower == null or not tower.has_node("Model"):
		return
	tower.get_node("Model").z_index = 2 if tower.global_position.y > main_tower.global_position.y else 0

##
## Bullets (visualization of a tower shot)
##
func spawn_bullets(bullet_scene: PackedScene, target: Vector2, origin: Vector2, damage: float):
	if bullet_scene == null:
		return
	var direction = Vector2(1, 0).angle_to((target - origin).normalized())
	var probe = bullet_scene.instantiate()
	var angles = probe.spread_angles if probe is ShotgunBullet else [0.0]
	probe.free()
	for angle in angles:
		var bullet = bullet_scene.instantiate()
		bullet.position = origin
		bullet.rotation = direction + deg_to_rad(angle)
		bullet.damage = damage
		$BulletContainer.add_child(bullet)

##
## Level over / pause
##
func _on_main_tower_destroyed():
	_cancel_build()
	saveGame()
	GameData.new_game = true
	if main_tower:
		main_tower.play_destroyed()

func _on_pause_requested():
	saveGame()
	get_tree().paused = true
	hud.show_pause_screen()

##
## Save and load (the model provides the data, this writes the file)
##
func saveGame():
	var new_save = GameSaveClass.new()
	level_model.write_save(new_save)
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	ResourceSaver.save(new_save, SAVE_PATH)
	print("game saved")

func loadGame():
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var game_save = load(SAVE_PATH)
	if game_save == null or game_save.get("blood_currency") == null or game_save.get("mainTower_health") == null:
		return false
	level_model.read_save(game_save)
	print("game loaded")
	return true
