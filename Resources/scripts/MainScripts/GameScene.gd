extends Node2D
## Composition root of a level. Creates the models (level, build, inventory), sends INPUT intents to the MODELS,
## connects MODEL signals to the VISUALIZATION, and spawns tower, enemy and bullet nodes.
## It is the only script that knows all three layers.

## the player chose "main menu" on the pause screen or the death screen
signal main_menu_requested

@export var GameSaveClass: Script

@onready var hud = $UI
@onready var gameplay_input: GameplayInput = $GameplayInput

var level_model: LevelModel
var build := BuildModel.new()
var inventory: InventoryModel
var level: Node2D
var grid: BuildGrid # null when the level has no tile map to build on
var main_tower: Node2D
var menu_input := MenuInput.new()
var pause_screen: PauseScreen

func _ready():
	level_model = LevelModel.new(GameData.session.level_name)
	level = load("res://Scenes/Levels/" + GameData.session.level_name + ".tscn").instantiate()
	$levelContainer.add_child(level)
	main_tower = _find_main_tower()
	grid = BuildGrid.for_level(level)
	if grid == null:
		push_warning(GameData.session.level_name + " has no tile map to build on, towers cannot be built here")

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

	# inventory: input -> model -> visualization
	var inventory_view: InventoryView = hud.inventory_view()
	inventory = InventoryModel.new(inventory_view.initial_layout())
	inventory_view.bind(inventory)
	var inventory_input := InventoryInput.new()
	add_child(inventory_input)
	inventory_input.bind(inventory_view)
	inventory_input.slot_clicked.connect(inventory.click_slot)
	inventory_input.drop_held_requested.connect(inventory.drop_held)
	inventory_input.pointer_moved.connect(inventory_view.move_held_to)

	# pause screen and death screen buttons: input -> what happens next
	add_child(menu_input)
	menu_input.resume_requested.connect(_on_resume_requested)
	menu_input.options_requested.connect(_on_options_requested)
	menu_input.main_menu_requested.connect(main_menu_requested.emit)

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
		_update_build_target(gameplay_input.pointer_world_position())

func _find_main_tower() -> Node2D:
	for node in get_tree().get_nodes_in_group("maintower"):
		if level.is_ancestor_of(node):
			return node
	push_warning(GameData.session.level_name + " has no main tower")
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
		push_warning(GameData.session.level_name + " has no Enemies node with spawn points, no enemies will spawn")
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
	if not level_model.is_playing() or grid == null:
		return
	_cancel_build()
	build.start(tower_type)
	hud.show_tower_preview(tower_type, build.facing)
	_update_build_target(gameplay_input.pointer_world_position())

func _on_rotate_requested():
	if build.active:
		build.rotate()
		hud.update_tower_preview(build.position, build.cell_free, build.facing)

func _update_build_target(mouse_position: Vector2):
	var cell := grid.cell_at(mouse_position)
	# towers stand on the center of the tile under the cursor, one tower per cell
	var cell_free := grid.is_buildable(cell) and not level_model.is_cell_occupied(cell)
	build.set_target(cell, grid.center_of(cell), cell_free)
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
	tower.setup(TowerModel.new(tower_type, facing))
	tower.fire.connect(spawn_bullets)
	if tower.has_signal("zapped"):
		tower.zapped.connect($AudioStreamPlayer.play)
	_tower_parent().add_child(tower_scene)
	tower.global_position = tower_position
	_sort_against_main_tower(tower)
	level_model.occupy_cell(cell)
	grid.mark_taken(cell)

## Where built towers go: the level's tower group, or the level itself when it has none.
func _tower_parent() -> Node:
	for path in ["Towers/Node2D", "Towers"]:
		var node := level.get_node_or_null(path)
		if node != null:
			return node
	return level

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
	GameData.session.new_game = true
	if main_tower:
		main_tower.destruction_finished.connect(_on_destruction_finished, CONNECT_ONE_SHOT)
		main_tower.play_destroyed()

## The death screen is showing: freeze the level and let its button take the player back to the menu.
func _on_destruction_finished():
	get_tree().paused = true
	menu_input.bind_death_screen(main_tower.death_screen)

func _on_pause_requested():
	saveGame()
	get_tree().paused = true
	pause_screen = hud.show_pause_screen()
	menu_input.bind_pause_screen(pause_screen)

func _on_resume_requested():
	get_tree().paused = false
	pause_screen.queue_free()

## The options screen opens over the pause screen; the level stays paused when it closes.
func _on_options_requested():
	var options: OptionsScreen = load("res://Scenes/UIScenes/Options.tscn").instantiate()
	pause_screen.add_child(options)

##
## Save and load (the model provides the data, this writes the file)
##
func saveGame():
	var new_save = GameSaveClass.new()
	level_model.write_save(new_save)
	DirAccess.make_dir_recursive_absolute(GameConfig.SAVE_DIR)
	ResourceSaver.save(new_save, GameConfig.SAVE_PATH)
	print("game saved")

func loadGame():
	if not FileAccess.file_exists(GameConfig.SAVE_PATH):
		return false
	var game_save = load(GameConfig.SAVE_PATH)
	if game_save == null or game_save.get("blood_currency") == null or game_save.get("mainTower_health") == null:
		return false
	level_model.read_save(game_save)
	print("game loaded")
	return true
