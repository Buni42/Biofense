@tool
extends "res://Resources/scripts/MainScripts/SpriteStacking.gd"

@export var rerender_sprites: bool = false # renamed: "render_sprites" is also a function in SpriteStacking.gd

func _process(_delta: float) -> void:
	get_parent().get_child(2).play("PrototypeSceneshypoc")
	if rerender_sprites:
		render_sprites()
	else:
		pass
