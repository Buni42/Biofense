class_name InventoryModel
extends RefCounted
## MODEL: the inventory: which item is in which slot and which item the player holds.
## Items are just names. The view draws them, InventoryInput reports the clicks.

signal slot_changed(group: String, index: int, item: String)
signal held_changed(item: String)

## group name -> Array of item names, "" = empty slot
var slots := {}
## the item picked up by the player, "" = nothing
var held := ""

## layout: {group name: [item name or "", ...]}
func _init(layout: Dictionary = {}) -> void:
	for group in layout.keys():
		slots[group] = layout[group].duplicate()

func item_in(group: String, index: int) -> String:
	return slots[group][index]

## Click on a slot: pick its item up, put the held item down, or swap the two.
func click_slot(group: String, index: int) -> void:
	var slot_item: String = slots[group][index]
	if held == "" and slot_item == "":
		return
	slots[group][index] = held
	held = slot_item
	slot_changed.emit(group, index, slots[group][index])
	held_changed.emit(held)

## The held item is thrown away.
func drop_held() -> void:
	if held == "":
		return
	held = ""
	held_changed.emit(held)
