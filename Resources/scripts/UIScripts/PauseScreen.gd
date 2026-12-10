class_name PauseScreen
extends Control
## VISUALIZATION: the pause screen. Plays the hover sound and exposes its buttons.
## Button presses are read by MenuInput; GameScene decides what they do.

@onready var audio_player := $AudioStreamPlayer
@export var button_hover_audio: AudioStream

@onready var continue_button: BaseButton = $HBoxContainer/continue
@onready var options_button: BaseButton = $HBoxContainer/options
@onready var exit_button: BaseButton = $HBoxContainer/exit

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
