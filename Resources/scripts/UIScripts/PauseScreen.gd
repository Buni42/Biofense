extends Control

@onready var audio_player := $AudioStreamPlayer
@export var button_hover_audio: AudioStream

func play_audio(stream):
	if not stream: return
	audio_player.set_stream(stream)
	audio_player.play(0.0)

func stop_audio():
	audio_player.stop()

func _mouse_entered_button() -> void:
	play_audio(button_hover_audio)

func _mouse_exited_button() -> void:
	stop_audio()


func _on_exit_pressed() -> void:
	get_tree().paused = false
# warning-ignore:return_value_discarded
	get_tree().change_scene_to_file("res://Scenes/MainScenes/SceneSwitcher.tscn")

func _on_continue_pressed() -> void:
	get_tree().paused = false
	self.queue_free()


func _on_options_pressed() -> void:
	var options = load("res://Scenes/UIScenes/Options.tscn").instantiate()
	add_child(options)
