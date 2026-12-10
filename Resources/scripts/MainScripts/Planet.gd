extends Sprite2D

@export var speed: int

func _physics_process(delta):
	if get_parent().is_class("PathFollow2D"):
		get_parent().progress += speed * delta
