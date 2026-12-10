extends CharacterBody2D
class_name ShotgunBullet
## VISUALIZATION + movement of a shotgun pellet. Carries the damage of the tower that fired it.

@export var speed = 300
@export var spread_angles: = [-45.0, -22.5, 0.0, 22.5, 45.0] # (Array, float)
var damage := 0.0

func _physics_process(delta: float) -> void:
	position += Vector2(speed * delta, 0).rotated(rotation)

func _on_VisibilityNotifier2D_screen_exited() -> void:
	queue_free()
