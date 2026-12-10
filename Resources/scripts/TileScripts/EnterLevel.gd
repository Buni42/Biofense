extends Area2D
## SENSOR on the level select: reports that something drove onto this level's entrance.
## LevelSelect decides what that means.

signal entered(level_name: String)

@export var level_name := "level"

func _ready() -> void:
	add_to_group("level_entrances")

func _on_EnterLevel_body_entered(_body: Node) -> void:
	entered.emit(level_name)
