class_name DeathScreen
extends Control
## VISUALIZATION: the game over screen. Plays the hover sound and exposes its main menu button.
## The button press is read by MenuInput; GameScene decides what it does.

@onready var main_menu_button: BaseButton = $VBoxContainer/TextureButton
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
