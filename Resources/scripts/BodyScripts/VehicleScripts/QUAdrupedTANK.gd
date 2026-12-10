extends CharacterBody2D
## Level-select vehicle: drives with the up/down/left/right actions (WASD, rebindable in Options). The sprite-stacked Tank only shows the heading.

const SPEED = 200
const ACCELERATION = 5
const TURN_SPEED = 10.0 # how fast the tank turns toward the driving direction
const SPRITE_FORWARD_OFFSET = deg_to_rad(90) # the model faces down in the texture

var heading := 0.0

func _physics_process(delta):
	var input = Vector2.ZERO
	input.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	input.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	velocity = lerp(velocity, input * SPEED, ACCELERATION * delta)
	move_and_slide()
	if input != Vector2.ZERO:
		heading = lerp_angle(heading, input.angle() - SPRITE_FORWARD_OFFSET, clampf(TURN_SPEED * delta, 0.0, 1.0))
		$Tank.stack_rotation = heading
