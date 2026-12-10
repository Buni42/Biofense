extends Sprite2D

var amount_blue = .1
func _process(delta: float) -> void:
	material.set_shader_parameter("blue", amount_blue)
