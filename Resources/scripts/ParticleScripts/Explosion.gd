extends Node2D
## VISUALIZATION: explosion particles of the main tower.

@onready var parts := [
	get_node("MainExplosion"),
	get_node("MainExplosion/Shards"),
	get_node("MainExplosion/Smoke"),
	get_node("MainExplosion/Smoke2"),
]
