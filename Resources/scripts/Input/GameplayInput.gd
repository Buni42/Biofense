class_name GameplayInput
extends Node
## INPUT: turns device input (and the HUD build buttons) into gameplay intents.
## Holds no game state and draws nothing; GameScene decides what an intent does.

signal build_requested(tower_type: String)
signal build_confirmed
signal build_cancelled
signal rotate_requested
signal pause_requested
signal inventory_toggled

func _ready() -> void:
	for button in get_tree().get_nodes_in_group("build_buttons"):
		if owner == null or owner.is_ancestor_of(button):
			button.pressed.connect(_on_build_button_pressed.bind(button))

## Where the pointer is in the level (world position), for the build cursor.
func pointer_world_position() -> Vector2:
	return Pointer.world_position(self)

func _on_build_button_pressed(button: Node) -> void:
	build_requested.emit(button.selected_tower)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("build_cancel"):
		build_cancelled.emit()
	if event.is_action_pressed("build_accept"):
		build_confirmed.emit()
	if event.is_action_pressed("rotate_tower"):
		rotate_requested.emit()
	if event.is_action_pressed("inventory"):
		inventory_toggled.emit()
	if event.is_action_pressed("pause"):
		pause_requested.emit()
