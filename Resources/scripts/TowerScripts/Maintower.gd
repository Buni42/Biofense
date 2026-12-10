extends StaticBody2D
## VISUALIZATION + sensing for the main tower: reports enemies touching it and plays the destruction effect.
## Its health lives in LevelModel.

signal enemy_entered(enemy: Enemy)
signal enemy_exited(enemy: Enemy)
## the destruction animation is over and the death screen is showing
signal destruction_finished

@onready var death_screen: DeathScreen = $CanvasLayer/deathscreen

func play_destroyed() -> void:
	$CanvasLayer/shockwave/AnimationPlayer.play("explosion")

func _on_shockwave_animation_finished(_anim_name: StringName) -> void:
	destruction_finished.emit()

func _process(_delta: float) -> void:
	$CanvasLayer/shockwave.material.set_shader_parameter("global_position", get_global_position())

func _on_Area2D_body_entered(body: Node) -> void:
	if body is Enemy:
		enemy_entered.emit(body)

func _on_Area2D_body_exited(body: Node) -> void:
	if body is Enemy:
		enemy_exited.emit(body)
