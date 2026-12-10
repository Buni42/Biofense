extends Area2D

@export var level_name := "level"


func _on_EnterLevel_body_entered(_body: Node) -> void:
	GameData.level_name = level_name
	
	get_parent().queue_free()
	var game_scene = load("res://Scenes/MainScenes/GameScene.tscn").instantiate()
	GameData.sceneswitcher.call_deferred("add_child", game_scene)
	
	var _level_nr = level_name.right(5)
