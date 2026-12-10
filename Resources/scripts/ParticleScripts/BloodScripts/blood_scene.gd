extends Node2D

@export var blood: PackedScene

func _physics_process(_delta: float) -> void:
	if(Input.is_action_just_pressed("bloodsplash")):
# warning-ignore:unused_variable
		for i in range(20):
			var blood_instance : Area2D = blood.instantiate()
			blood_instance.global_position = get_global_mouse_position()
			add_child(blood_instance)
