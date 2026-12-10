class_name InventoryView
extends Control
## VISUALIZATION: the inventory panel. Shows InventoryModel through its signals: an item node in every
## slot and the held item following the pointer. It never changes the model; clicks are read by InventoryInput.

@onready var _groups := {
	"towers": $TextureRect/inventory_slots_towers,
	"bombs": $TextureRect/inventory_slots_bombs,
}

var _item_scenes := {} # item name -> scene, collected from the items the slots start with
var _held: Node2D = null
var _pointer := Vector2.ZERO

## group name -> its InventorySlot nodes (InventoryInput listens to their clicks)
func slot_groups() -> Dictionary:
	var groups := {}
	for group in _groups.keys():
		groups[group] = _groups[group].get_children()
	return groups

## The items the slots start with, as the editor set them: {group: [item name or "", ...]}.
## The composition root gives this to InventoryModel.
func initial_layout() -> Dictionary:
	var layout := {}
	for group in _groups.keys():
		layout[group] = []
		for slot: InventorySlot in _groups[group].get_children():
			var item_name := slot.starting_item_name()
			layout[group].append(item_name)
			if item_name != "":
				_item_scenes[item_name] = slot.Item
	return layout

func bind(inventory: InventoryModel) -> void:
	inventory.slot_changed.connect(_on_slot_changed)
	inventory.held_changed.connect(_on_held_changed)
	for group in _groups.keys():
		for index in inventory.slots[group].size():
			_on_slot_changed(group, index, inventory.item_in(group, index))

## The held item follows the pointer.
func move_held_to(pointer_position: Vector2) -> void:
	_pointer = pointer_position
	if _held != null:
		_held.global_position = _pointer

func _on_slot_changed(group: String, index: int, item_name: String) -> void:
	var slot: InventorySlot = _groups[group].get_child(index)
	slot.show_item(_new_item(item_name))

func _on_held_changed(item_name: String) -> void:
	if _held != null:
		_held.queue_free()
	_held = _new_item(item_name)
	if _held != null:
		add_child(_held)
		_held.global_position = _pointer

func _new_item(item_name: String) -> Node2D:
	if item_name == "" or not _item_scenes.has(item_name):
		return null
	return _item_scenes[item_name].instantiate()
