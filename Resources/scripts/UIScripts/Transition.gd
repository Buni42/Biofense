@tool
extends CanvasLayer

signal fade_finished

@export var center: Vector2 = Vector2(0.5, 0.5): set = set_center
@export var percent = 0.0: set = set_percent

func _ready()->void:
	$Fill.material.set_shader_parameter("tex_size", get_viewport().get_visible_rect().size)
	$Fill.material.set_shader_parameter("pos", center)
	$Fill.material.set_shader_parameter("percent", percent)

func set_center(pos: Vector2)->void:
	center.x = clamp(pos.x, 0.0, 1.0)
	print(center.x)
	center.y = clamp(pos.y, 0.0, 1.0)
	print(center.y)
	$Fill.material.set_shader_parameter("pos", center)

func set_percent(pos: float)->void: 
	percent = pos
	$Fill.material.set_shader_parameter("percent", center)

func fade_in():
	var centerx = GameData.mousepos.x / 1920
	var centery = GameData.mousepos.y / 1080
	var center = Vector2(centerx, centery)
	set_center(center)
	$AnimationPlayer.play("fade_in")
		
func fade_out():
	var centerx = GameData.mousepos.x / 1920
	var centery = GameData.mousepos.y / 1080
	var center = Vector2(centerx, centery)
	set_center(center)
	$AnimationPlayer.play("fade_out")


func _on_AnimationPlayer_animation_finished(anim_name: String) -> void:
	if anim_name == "fade_in":
		emit_signal("fade_finished")
		print("fade finished")
