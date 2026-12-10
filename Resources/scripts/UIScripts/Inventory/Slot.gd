extends Panel

@export var Item: PackedScene 
@export var default_texture: Texture2D
@export var empty_texture: Texture2D
var default_style: StyleBoxTexture = null
var empty_style: StyleBoxTexture = null
var item

func _ready() -> void:
	default_style = StyleBoxTexture.new()
	empty_style = StyleBoxTexture.new()
	default_style.texture = default_texture
	empty_style.texture = empty_texture
	refresh_style()


func refresh_style():
	if Item:
		item = Item.instantiate()
		add_child(item)
		if item:
			set("theme_override_styles/panel", default_style)
		else:
			set("theme_override_styles/panel", empty_style)
	else:
		push_warning("no item (PackedScene) in "+ str(get_name()))


func pickFromSlot():
	remove_child(item)
	var inventoryNode = find_parent("Inventory")
	inventoryNode.add_child(item)
	item = null
	refresh_style()

func putIntoSlot(new_item):
	item = new_item
	item.position = Vector2(0, 0)
	var inventoryNode = find_parent("Inventory")
	inventoryNode.remove_child(item)
	add_child(item)
	refresh_style()
