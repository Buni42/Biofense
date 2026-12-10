@tool
extends CanvasLayer
## VISUALIZATION: the circle wipe between screens. It opens and closes around the screen position it is given.

signal fade_finished

const SCREEN_SIZE := Vector2(1920, 1080)

@export var center: Vector2 = Vector2(0.5, 0.5): set = set_center
@export var percent = 0.0: set = set_percent

func _ready()->void:
	$Fill.material.set_shader_parameter("tex_size", get_viewport().get_visible_rect().size)
	$Fill.material.set_shader_parameter("pos", center)
	$Fill.material.set_shader_parameter("percent", percent)

func set_center(pos: Vector2)->void:
	center.x = clamp(pos.x, 0.0, 1.0)
	center.y = clamp(pos.y, 0.0, 1.0)
	$Fill.material.set_shader_parameter("pos", center)

func set_percent(pos: float)->void:
	percent = pos
	$Fill.material.set_shader_parameter("percent", center)

## screen_position: where on the screen the wipe starts (in pixels of the 1920x1080 screen)
func fade_in(screen_position: Vector2):
	set_center(screen_position / SCREEN_SIZE)
	$AnimationPlayer.play("fade_in")

func fade_out(screen_position: Vector2):
	set_center(screen_position / SCREEN_SIZE)
	$AnimationPlayer.play("fade_out")


func _on_AnimationPlayer_animation_finished(anim_name: String) -> void:
	if anim_name == "fade_in":
		emit_signal("fade_finished")
