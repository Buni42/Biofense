extends Path2D

@export var speed = 300

func _physics_process(delta):
	$PathFollow2D.set_offset($PathFollow2D.get_offset() + speed * delta)
