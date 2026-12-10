extends Control

const SlotClass = preload("res://Resources/scripts/UIScripts/Inventory/Slot.gd")
@onready var inventory_slots_towers = $TextureRect/inventory_slots_towers
@onready var inventory_slots_bombs = $TextureRect/inventory_slots_bombs
var holding_item = null


func _ready() -> void:
	for slot in inventory_slots_towers.get_children():
		slot.connect("gui_input", Callable(self, "tower_slot_gui_input").bind(slot))
	for slot in inventory_slots_bombs.get_children():
		slot.connect("gui_input", Callable(self, "bomb_slot_gui_input").bind(slot))


func tower_slot_gui_input(event: InputEvent, slot: SlotClass):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			if holding_item != null:
				if !slot.item: # Place holding item to slot
					slot.putIntoSlot(holding_item)
					holding_item = null
				else: # Swap holding item with item in slot
					var temp_item = slot.item
					slot.pickFromSlot()
					temp_item.global_position = event.global_position
					slot.putIntoSlot(holding_item)
					holding_item = temp_item
			elif slot.item:
				holding_item = slot.item
				GameData.holding_tower_item = holding_item
				slot.pickFromSlot()
				holding_item.global_position = get_global_mouse_position()
				print(slot.item.name)

func bomb_slot_gui_input(event: InputEvent, slot: SlotClass):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
			if holding_item != null:
				if !slot.item: # Place holding item to slot
					slot.putIntoSlot(holding_item)
					holding_item = null
				else: # Swap holding item with item in slot
					var temp_item = slot.item
					slot.pickFromSlot()
					temp_item.global_position = event.global_position
					slot.putIntoSlot(holding_item)
					holding_item = temp_item
			elif slot.item:
				holding_item = slot.item
				GameData.holding_bomb_item = holding_item
				slot.pickFromSlot()
				holding_item.global_position = get_global_mouse_position()
				print(slot.item.name)


func _input(event):
	if holding_item:
		holding_item.global_position = get_global_mouse_position()
	if holding_item:
		if event.is_action_pressed("build_cancel"):
			holding_item.queue_free()
			holding_item = null
			
