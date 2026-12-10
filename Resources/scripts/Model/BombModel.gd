class_name BombModel
extends RefCounted
## MODEL: where the bomb is heading and how fast. The bomb node moves its body with it.

const ARRIVED_DISTANCE := 5.0

var target := Vector2.ZERO
var speed := 200.0

func set_target(p_target: Vector2) -> void:
	target = p_target

func velocity_from(position: Vector2) -> Vector2:
	return position.direction_to(target) * speed

func has_arrived(position: Vector2) -> bool:
	return position.distance_to(target) <= ARRIVED_DISTANCE
