class_name InventoryInput
extends Node
## INPUT: turns clicks on the inventory slots, the pointer and the cancel key into intents.
## Holds no inventory state and draws nothing; InventoryModel decides what a click does.

signal slot_clicked(group: String, index: int)
signal drop_held_requested
signal pointer_moved(position: Vector2)

func bind(inventory: InventoryView) -> void:
	var groups := inventory.slot_groups()
	for group in groups.keys():
		var slots: Array = groups[group]
		for index in slots.size():
			slots[index].gui_input.connect(_on_slot_gui_input.bind(group, index))

func _on_slot_gui_input(event: InputEvent, group: String, index: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		slot_clicked.emit(group, index)

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		pointer_moved.emit(event.global_position)
	if event.is_action_pressed("build_cancel"):
		drop_held_requested.emit()
