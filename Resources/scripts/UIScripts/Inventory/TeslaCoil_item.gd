extends Node2D
var item_name = "TeslaCoil"

func _on_TextureRect_mouse_entered() -> void:
	$Sprite2D.rotate_sprites = true


func _on_TextureRect_mouse_exited() -> void:
	$Sprite2D.rotate_sprites = false
