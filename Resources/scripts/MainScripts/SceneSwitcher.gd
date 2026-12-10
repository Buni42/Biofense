extends Node

var game_scene 
var options_scene 
var credits_scene 
var main_menu
var next_scene



func _ready():
	get_window().move_to_center()
	GameData.sceneswitcher = self
	load_menu()

func load_menu():
# warning-ignore:return_value_discarded
	get_node("MainMenu").play.pressed.connect(on_play_pressed)
# warning-ignore:return_value_discarded
	get_node("MainMenu").quit.pressed.connect(on_quit_pressed)
	get_node("MainMenu").newg.pressed.connect(on_newg_pressed)
	get_node("MainMenu").options.pressed.connect(on_options_pressed)


func on_newg_pressed():
	$Transition.fade_in()
	print('newgame')
	if FileAccess.file_exists("user://saves/save_01.tres"):
		DirAccess.remove_absolute("user://saves/save_01.tres")

	game_scene = load("res://Scenes/Levels/level_opener.tscn").instantiate()
	next_scene = game_scene

func on_play_pressed():
	$Transition.fade_in()
	game_scene = load("res://Scenes/Levels/level_opener.tscn").instantiate()
	next_scene = game_scene


func on_options_pressed():
	get_tree().paused = true
	var options = load("res://Scenes/UIScenes/Options.tscn").instantiate()
	add_child(options)


func on_mainmenubutton_pressed():
#	$Transition.fade_in()
	print("main menu")
	
	main_menu = load("res://Scenes/UIScenes/MainMenu.tscn").instantiate()
	next_scene = main_menu
	
	add_child(next_scene)
	load_menu()
	get_node("GameScene").queue_free()



func _on_Transition_finished() -> void:
	if next_scene != main_menu:
		get_node("MainMenu").queue_free()
	add_child(next_scene)
	$Transition.fade_out()


func on_quit_pressed():
	get_tree().quit()
