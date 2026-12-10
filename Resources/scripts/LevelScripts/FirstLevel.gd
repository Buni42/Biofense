extends Node2D
# all the dialogic is here
# Godot 4: Dialogic 1.x only works in Godot 3, so the tutorial dialogue is switched off for now.
# The old addon is parked in res://_godot3_unused/dialogic and the timeline data is still in res://dialogic/.
# To bring it back, install Dialogic 2 (Godot 4) and start the "TutorialTalk" timeline here again.
func _ready() -> void:
	pass


func dialog_listener(string):
	match string:
		"TutorialTalk_done":
			get_tree().paused = false
			pass
