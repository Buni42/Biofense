extends Node2D

@onready var TweenNode = get_node("Tween")
@export var speed = 1000


# warning-ignore:unused_argument
func _physics_process(delta: float) -> void:
	var MousePos = get_global_mouse_position()
	var distance = self.position.distance_to(MousePos)
	var duration = distance/speed

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		TweenNode.interpolate_property(self, "position", position, MousePos, duration, Tween.TRANS_ELASTIC, Tween.EASE_IN_OUT)
		TweenNode.start()

