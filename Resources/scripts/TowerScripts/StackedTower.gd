extends "res://Resources/scripts/MainScripts/Towers.gd"
## VISUALIZATION + sensing for a sprite-stacked tower (a VoxStack model on a SpriteStacking node "Model").
## Shows the facing by turning the model and turns the turret toward the enemy it shoots at.
## Which enemy, when to fire and the damage still come from its TowerModel.

## the models face down in their slice image (+y on screen) at stack_rotation 0, like the tank
const MODEL_FORWARD := PI / 2

## how fast the turret turns toward a target (radians per second)
@export var turn_speed := 6.0

var _heading := 0.0

func show_facing(facing: int) -> void:
	apply_range_facing(facing)
	_heading = _screen_direction_to_heading(facing_direction(facing))
	get_node("Model").stack_rotation = _heading

func aim_at(target_position: Vector2, delta: float) -> void:
	var wanted := _screen_direction_to_heading(target_position - global_position)
	_heading = rotate_toward(_heading, wanted, turn_speed * delta)
	get_node("Model").stack_rotation = _heading

## A direction on screen -> model heading. The model is squashed onto the isometric floor,
## so screen y is unsquashed first to get the direction on the ground.
func _screen_direction_to_heading(direction: Vector2) -> float:
	var squash: float = get_node("Model").ground_squash
	return Vector2(direction.x, direction.y / squash).angle() - MODEL_FORWARD
