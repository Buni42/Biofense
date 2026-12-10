extends CharacterBody2D
class_name Bullet
## VISUALIZATION + movement of a bullet. Carries the damage of the tower that fired it.

@export var speed = 400
var damage := 0.0

func _physics_process(delta: float) -> void:
	position += Vector2(speed * delta, 0).rotated(rotation)

func _on_VisibilityNotifier2D_screen_exited() -> void:
	queue_free()
