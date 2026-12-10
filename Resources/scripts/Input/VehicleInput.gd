class_name VehicleInput
extends Node
## INPUT: reads the up/down/left/right actions (WASD, rebindable in Options) every physics frame
## and reports the wanted driving direction. Holds no vehicle state and draws nothing.

signal direction_changed(direction: Vector2)

func _ready() -> void:
	process_physics_priority = -1 # report before the vehicle moves, so it never drives on last frame's input

func _physics_process(_delta: float) -> void:
	direction_changed.emit(Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")))
