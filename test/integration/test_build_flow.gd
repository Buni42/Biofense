extends GutTest
## Building towers through the real GameScene: input intent -> BuildModel/LevelModel -> tower node.
## Never pauses or ends the game, so the player's save file is only read, never written.

func _start(level_name: String) -> Node:
	get_node("/root/GameData").session.level_name = level_name
	var game: Node = load("res://Scenes/MainScenes/GameScene.tscn").instantiate()
	add_child_autofree(game)
	await wait_process_frames(3)
	return game

func _first_floor_cell(game: Node) -> Vector2i:
	var layers: Array = game.level.find_children("*", "TileMapLayer", true, false)
	return layers[0].get_used_cells()[0]

func test_tower_can_be_built_on_a_godot_4_level_without_a_wall_layer() -> void:
	var game := await _start("level1")
	assert_null(game.level.get_node_or_null("wall"), "level1 has no wall layer")
	assert_not_null(game.grid)
	var cell := _first_floor_cell(game)
	var intents: GameplayInput = game.get_node("GameplayInput")
	var towers: Node = game._tower_parent()
	var before := towers.get_child_count()

	intents.build_requested.emit("Turret_one")
	game._update_build_target(game.grid.center_of(cell))
	assert_true(game.build.cell_free, "a floor cell is free")
	intents.build_confirmed.emit()

	assert_eq(towers.get_child_count(), before + 1, "the tower was added")
	assert_true(game.level_model.is_cell_occupied(cell))
	assert_false(game.build.active, "build mode ends after placing")

func test_second_tower_cannot_go_on_the_same_cell() -> void:
	var game := await _start("level1")
	var cell := _first_floor_cell(game)
	var intents: GameplayInput = game.get_node("GameplayInput")
	intents.build_requested.emit("Turret_one")
	game._update_build_target(game.grid.center_of(cell))
	intents.build_confirmed.emit()

	intents.build_requested.emit("Turret_one")
	game._update_build_target(game.grid.center_of(cell))
	assert_false(game.build.cell_free)
	var towers: Node = game._tower_parent()
	var before := towers.get_child_count()
	intents.build_confirmed.emit()
	assert_eq(towers.get_child_count(), before, "nothing was placed")

func test_tower_cannot_go_where_the_floor_has_no_tile() -> void:
	var game := await _start("level1")
	var intents: GameplayInput = game.get_node("GameplayInput")
	intents.build_requested.emit("Turret_one")
	game._update_build_target(game.grid.center_of(Vector2i(-500, -500)))
	assert_false(game.build.cell_free)

func test_a_level_without_a_tile_map_refuses_to_build_instead_of_crashing() -> void:
	var game := await _start("level4") # an empty level
	assert_null(game.grid)
	var intents: GameplayInput = game.get_node("GameplayInput")
	intents.build_requested.emit("Turret_one")
	await wait_process_frames(3)
	assert_false(game.build.active)
