class_name BuildGrid
extends RefCounted
## WORLD ADAPTER: the isometric tile grid that towers snap to, read from a level's tile map.
## It only answers where cells are and whether the level lets a tower stand on one. Which cells are
## already taken is a rule of the LevelModel, not of this class.
##
## Two kinds of level are supported:
##  - old levels with a "wall" TileMap: a cell is buildable while it has no wall tile
##  - Godot 4 levels with only a floor TileMapLayer: a cell is buildable where the floor has a tile

const BUILT_TILE_SOURCE := 16 # wall tile placed under a built tower in old levels (marks the cell as taken)

var _layer: Node2D
var _is_wall_map: bool

## The grid of this level, or null when the level has no tile map to build on.
static func for_level(level: Node) -> BuildGrid:
	var layer: Node2D = level.get_node_or_null("wall")
	if layer == null:
		var layers := level.find_children("*", "TileMapLayer", true, false)
		if layers.is_empty():
			return null
		layer = layers[0]
	var grid := BuildGrid.new()
	grid._layer = layer
	grid._is_wall_map = layer is TileMap
	return grid

## The cell under a world position.
func cell_at(world_position: Vector2) -> Vector2i:
	return _layer.local_to_map(_layer.to_local(world_position))

## World position of the center of a cell: towers stand on the center of their tile.
func center_of(cell: Vector2i) -> Vector2:
	return _layer.to_global(_layer.map_to_local(cell))

func is_buildable(cell: Vector2i) -> bool:
	if _is_wall_map:
		return _layer.get_cell_source_id(0, cell) == -1
	return _layer.get_cell_source_id(cell) != -1

## Old levels also show the taken cell as a wall tile.
func mark_taken(cell: Vector2i) -> void:
	if _is_wall_map:
		_layer.set_cell(0, cell, BUILT_TILE_SOURCE, Vector2i.ZERO)
