extends Node2D
var item_name = "Orsini"

func _on_TextureRect_mouse_entered() -> void:
	$Sprite2D.rotate_sprites = true


func _on_TextureRect_mouse_exited() -> void:
	$Sprite2D.rotate_sprites = false
