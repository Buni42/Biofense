class_name MainMenu
extends Control
## VISUALIZATION: the main menu. Plays the music and the hover sound, shows the buttons and the "new game" button
## when the SessionModel says so. Button presses are read by MenuInput.

@export var button_hover_audio: AudioStream

@onready var audio_player := $AudioStreamPlayer
@onready var music_player := $AudioStreamPlayer2

@onready var newg = $VBoxContainer/newgame
@onready var play = $VBoxContainer/play
@onready var quit = $VBoxContainer/quit
@onready var options = $VBoxContainer/options
@onready var credits = $VBoxContainer/credits

func _ready():
	get_random_music()
	$AnimationPlayer.play("Sun")
	$AnimationPlayer2.play("UIScenesGasPlanet")

## Shows the "new game" button while the session says a new game can be started.
func bind(session: SessionModel) -> void:
	session.new_game_changed.connect(_show_new_game)
	_show_new_game(session.new_game)

func _show_new_game(visible_now: bool) -> void:
	newg.visible = visible_now

func play_music(stream):
	if not stream: return
	music_player.set_stream(stream)
	music_player.play(0.0)

func play_audio(stream):
	if not stream: return
	audio_player.set_stream(stream)
	audio_player.play(0.0)

func stop_audio():
	audio_player.stop()



func get_random_music():
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var tracks: Array = GameConfig.MENU_MUSIC.keys()
	var stream_name: String = tracks[rng.randi_range(0, tracks.size() - 1)]
	var stream = load("res://Assets/Audio/Music/MenuMusic/"+stream_name+".mp3")
	play_music(stream)
	$VBoxContainer2/Label.text = "Playing: " + GameConfig.MENU_MUSIC[stream_name]


func _on_AudioStreamPlayer2_finished() -> void:
	get_random_music()


func _mouse_entered_button() -> void:
	play_audio(button_hover_audio)


func _mouse_exited_button() -> void:
	stop_audio()
