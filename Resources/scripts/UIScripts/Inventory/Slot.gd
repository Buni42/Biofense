class_name InventorySlot
extends Panel
## VISUALIZATION: one inventory slot. Shows an item node (or nothing) and the matching slot picture.
## "Item" is the item the slot starts with, set in the editor. What is in the slot later comes from InventoryModel.

@export var Item: PackedScene
@export var default_texture: Texture2D
@export var empty_texture: Texture2D
var default_style: StyleBoxTexture = null
var empty_style: StyleBoxTexture = null
var item: Node = null

func _ready() -> void:
	default_style = StyleBoxTexture.new()
	empty_style = StyleBoxTexture.new()
	default_style.texture = default_texture
	empty_style.texture = empty_texture

## Name of the item the slot starts with ("" for none), read from the item scene.
func starting_item_name() -> String:
	if Item == null:
		return ""
	var probe := Item.instantiate()
	var item_name: String = probe.item_name
	probe.free()
	return item_name

## Shows p_item in the slot (null = empty slot) and removes the item shown before.
func show_item(p_item: Node) -> void:
	if item != null:
		item.queue_free()
	item = p_item
	if item != null:
		item.position = Vector2.ZERO
		add_child(item)
	set("theme_override_styles/panel", default_style if item != null else empty_style)
