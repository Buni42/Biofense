extends GutTest
## BuildGrid reads the tile map of a level. These tests build tiny tile maps in memory, no art needed.

const FLOOR_SOURCE := 0

func _tile_set(extra_source_id := -1) -> TileSet:
	var tile_set := TileSet.new()
	tile_set.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	tile_set.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	tile_set.tile_size = Vector2i(64, 32)
	var ids := [FLOOR_SOURCE]
	if extra_source_id >= 0:
		ids.append(extra_source_id)
	for id in ids:
		var source := TileSetAtlasSource.new()
		source.texture = ImageTexture.create_from_image(Image.create(64, 32, false, Image.FORMAT_RGBA8))
		source.texture_region_size = Vector2i(64, 32)
		source.create_tile(Vector2i.ZERO)
		tile_set.add_source(source, id)
	return tile_set

## a level with only a floor layer (Godot 4 levels like level1)
func _floor_level(floor_cells: Array) -> Node2D:
	var level: Node2D = autofree(Node2D.new())
	var layer := TileMapLayer.new()
	layer.tile_set = _tile_set()
	for cell in floor_cells:
		layer.set_cell(cell, FLOOR_SOURCE, Vector2i.ZERO)
	level.add_child(layer)
	return level

## a level with a "wall" TileMap (old levels like level2)
func _wall_level(wall_cells: Array) -> Node2D:
	var level: Node2D = autofree(Node2D.new())
	var wall := TileMap.new()
	wall.name = "wall"
	wall.tile_set = _tile_set(BuildGrid.BUILT_TILE_SOURCE)
	for cell in wall_cells:
		wall.set_cell(0, cell, FLOOR_SOURCE, Vector2i.ZERO)
	level.add_child(wall)
	return level

func test_a_level_without_any_tile_map_has_no_grid() -> void:
	assert_null(BuildGrid.for_level(autofree(Node2D.new())))

func test_floor_layer_is_buildable_only_where_it_has_a_tile() -> void:
	var grid := BuildGrid.for_level(_floor_level([Vector2i(2, 3)]))
	assert_true(grid.is_buildable(Vector2i(2, 3)))
	assert_false(grid.is_buildable(Vector2i(9, 9)))

func test_wall_layer_is_buildable_only_where_it_has_no_wall() -> void:
	var grid := BuildGrid.for_level(_wall_level([Vector2i(1, 1)]))
	assert_false(grid.is_buildable(Vector2i(1, 1)), "a wall is in the way")
	assert_true(grid.is_buildable(Vector2i(5, 5)))

func test_the_wall_layer_wins_when_a_level_has_both() -> void:
	var level := _wall_level([])
	var floor_layer := TileMapLayer.new()
	level.add_child(floor_layer)
	var grid := BuildGrid.for_level(level)
	assert_true(grid.is_buildable(Vector2i(50, 50)), "wall rules: free where there is no wall tile")

func test_building_marks_the_cell_taken_on_a_wall_layer() -> void:
	var grid := BuildGrid.for_level(_wall_level([]))
	assert_true(grid.is_buildable(Vector2i(4, 4)))
	grid.mark_taken(Vector2i(4, 4))
	assert_false(grid.is_buildable(Vector2i(4, 4)))

func test_marking_does_nothing_to_a_floor_layer() -> void:
	var grid := BuildGrid.for_level(_floor_level([Vector2i(4, 4)]))
	grid.mark_taken(Vector2i(4, 4))
	assert_true(grid.is_buildable(Vector2i(4, 4)), "the floor stays buildable, the LevelModel tracks taken cells")

func test_a_cell_center_belongs_to_the_same_cell() -> void:
	var grid := BuildGrid.for_level(_floor_level([Vector2i(7, -2)]))
	for cell in [Vector2i(7, -2), Vector2i(0, 0), Vector2i(-3, 5)]:
		assert_eq(grid.cell_at(grid.center_of(cell)), cell)
