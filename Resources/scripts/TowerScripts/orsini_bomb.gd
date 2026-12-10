extends CharacterBody2D
## VISUALIZATION + body of the Orsini bomb prototype: moves with the velocity of its BombModel.
## The click that sets the target comes from an ActionInput; this scene's root wires it to the model.

@export var speed: int = 200

var model := BombModel.new()

func _ready() -> void:
	model.speed = speed
	var input := ActionInput.new()
	input.action = "click"
	add_child(input)
	input.triggered.connect(model.set_target)

func _physics_process(_delta):
	if model.has_arrived(position):
		return
	velocity = model.velocity_from(position)
	move_and_slide()
