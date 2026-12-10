extends CharacterBody2D
## VISUALIZATION + body of the level-select vehicle: moves with the velocity of its VehicleModel and shows its heading
## on the sprite-stacked Tank. Where it wants to go comes from VehicleInput, how it accelerates and turns from the model.

var model: VehicleModel
var _shown_heading := NAN

func setup(p_model: VehicleModel) -> void:
	model = p_model

func _physics_process(delta):
	if model == null:
		return
	model.velocity = velocity # collisions may have changed it since last frame
	model.tick(delta)
	velocity = model.velocity
	move_and_slide()
	if model.heading != _shown_heading:
		_shown_heading = model.heading
		$Tank.stack_rotation = model.heading
