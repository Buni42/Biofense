class_name VehicleModel
extends RefCounted
## MODEL: motion of the level-select vehicle: it accelerates toward the wanted direction and turns to face it.
## The vehicle node moves its body with "velocity" (and reports what collisions did to it) and draws "heading".

const SPEED := 200.0
const ACCELERATION := 5.0
const TURN_SPEED := 10.0 # how fast the vehicle turns toward the driving direction
const FORWARD_OFFSET := PI / 2 # the model faces down in its texture

## wanted direction, set from the input layer
var input_direction := Vector2.ZERO
var velocity := Vector2.ZERO
## heading in radians, to draw the model with
var heading := 0.0

func set_input_direction(direction: Vector2) -> void:
	input_direction = direction

func tick(delta: float) -> void:
	velocity = velocity.lerp(input_direction * SPEED, ACCELERATION * delta)
	if input_direction != Vector2.ZERO:
		heading = lerp_angle(heading, input_direction.angle() - FORWARD_OFFSET, clampf(TURN_SPEED * delta, 0.0, 1.0))
