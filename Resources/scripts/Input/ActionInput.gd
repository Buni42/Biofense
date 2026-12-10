class_name ActionInput
extends Node
## INPUT: reports every press of one input action, with the pointer position in the world.
## Holds no state and draws nothing. Used by small scenes that react to a single action.

signal triggered(pointer_position: Vector2)

@export var action := ""

func _input(event: InputEvent) -> void:
	if InputMap.has_action(action) and event.is_action_pressed(action):
		triggered.emit(Pointer.world_position(self))
