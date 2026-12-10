extends Control

@onready var mainmenubutton = $VBoxContainer/TextureButton
@onready var audio_player := $AudioStreamPlayer
@export var button_hover_audio: AudioStream

func play_audio(stream):
	if not stream: return
	audio_player.set_stream(stream)
	audio_player.play(0.0)

func stop_audio():
	audio_player.stop()

func _on_AnimationPlayer_animation_finished(anim_name: String) -> void:
	mainmenubutton.connect("pressed", Callable(GameData.sceneswitcher, "on_mainmenubutton_pressed"))
	get_tree().paused = true

func _mouse_entered_button() -> void:
	play_audio(button_hover_audio)

func _mouse_exited_button() -> void:
	stop_audio()
