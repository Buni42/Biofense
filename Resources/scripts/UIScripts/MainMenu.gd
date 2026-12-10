extends Control

@export var button_hover_audio: AudioStream

@onready var audio_player := $AudioStreamPlayer
@onready var music_player := $AudioStreamPlayer2

@onready var newg = $VBoxContainer/newgame
@onready var play = $VBoxContainer/play
@onready var quit = $VBoxContainer/quit
@onready var options = $VBoxContainer/options
@onready var credits = $VBoxContainer/credits

func _ready():
	get_tree().paused = false
	get_random_music()
	$AnimationPlayer.play("Sun")
	$AnimationPlayer2.play("UIScenesGasPlanet")
	var path = "res://Assets/Audio/Music/MenuMusic/"
#	dir_contents(path)


func _process(delta: float) -> void:
	if GameData.new_game:
		get_node("VBoxContainer/newgame").show()
	else:
		get_node("VBoxContainer/newgame").hide()


func dir_contents(path):
	var dir = DirAccess.open(path)
	if dir != null:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				print("Found directory: " + file_name)
			else:
				print("Found file: " + file_name)
			file_name = dir.get_next()
	else:
		push_error("An error occurred when trying to access res://Assets/Audio/Music/MenuMusic/")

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
	var random_index = rng.randi_range(0,2)
	print(random_index)
	var stream_name = "music" + str(random_index)
	var stream = load("res://Assets/Audio/Music/MenuMusic/"+stream_name+".mp3")
	play_music(stream)
	$VBoxContainer2/Label.text = "Playing: " + GameData.music_data[stream_name]


func _on_AudioStreamPlayer2_finished() -> void:
	get_random_music()


func _mouse_entered_button() -> void:
	play_audio(button_hover_audio)


func _mouse_exited_button() -> void:
	stop_audio()
