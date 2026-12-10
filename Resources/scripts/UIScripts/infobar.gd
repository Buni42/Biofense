extends ColorRect

@export var fade_time: int = 5

func _ready() -> void:
	fade_out()

func _on_infobar_mouse_entered() -> void:
	modulate = Color("ffffff")
	fade_out()

func fade_out():
	$Timer.start(fade_time); await $Timer.timeout
	$AnimationPlayer.play("fade")
