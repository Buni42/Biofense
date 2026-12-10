extends Node
## Composition root of the app flow: main menu, level select, level and the options screen.
## Sends MenuInput intents to the models (GameData.session, the save file) and shows the right screen.
## It is the only script that decides which screen comes next.

const MAIN_MENU_SCENE := "res://Scenes/UIScenes/MainMenu.tscn"
const LEVEL_SELECT_SCENE := "res://Scenes/Levels/level_opener.tscn"
const GAME_SCENE := "res://Scenes/MainScenes/GameScene.tscn"
const OPTIONS_SCENE := "res://Scenes/UIScenes/Options.tscn"

var _menu_input := MenuInput.new()
var _main_menu: MainMenu
var _level_select: LevelSelect
var _game_scene: Node
var _next_scene: Node # shown when the transition has closed over the current screen

func _ready():
	get_window().move_to_center()
	add_child(_menu_input)
	_menu_input.play_requested.connect(_on_play_requested)
	_menu_input.new_game_requested.connect(_on_new_game_requested)
	_menu_input.options_requested.connect(_on_options_requested)
	_menu_input.quit_requested.connect(get_tree().quit)
	_show_main_menu($MainMenu)

func _show_main_menu(menu: MainMenu) -> void:
	get_tree().paused = false
	_main_menu = menu
	menu.bind(GameData.session)
	_menu_input.bind_main_menu(menu)

# --- main menu intents ---

func _on_play_requested():
	_fade_to(_new_level_select())

func _on_new_game_requested():
	if FileAccess.file_exists(GameConfig.SAVE_PATH):
		DirAccess.remove_absolute(GameConfig.SAVE_PATH)
	_fade_to(_new_level_select())

func _on_options_requested():
	get_tree().paused = true
	var options: OptionsScreen = load(OPTIONS_SCENE).instantiate()
	options.closed.connect(func(): get_tree().paused = false)
	add_child(options)

# --- screens ---

func _new_level_select() -> LevelSelect:
	_level_select = load(LEVEL_SELECT_SCENE).instantiate()
	_level_select.level_chosen.connect(_on_level_chosen)
	return _level_select

func _fade_to(scene: Node) -> void:
	_next_scene = scene
	$Transition.fade_in(_menu_input.pointer_position())

func _on_Transition_finished() -> void:
	_main_menu.queue_free()
	add_child(_next_scene)
	$Transition.fade_out(_menu_input.pointer_position())

func _on_level_chosen(level_name: String) -> void:
	if _level_select == null: # more than one entrance was touched in the same frame
		return
	GameData.session.level_name = level_name
	_level_select.queue_free()
	_level_select = null
	_game_scene = load(GAME_SCENE).instantiate()
	_game_scene.main_menu_requested.connect(_on_main_menu_requested)
	call_deferred("add_child", _game_scene)

func _on_main_menu_requested() -> void:
	var menu: MainMenu = load(MAIN_MENU_SCENE).instantiate()
	add_child(menu)
	_show_main_menu(menu)
	_game_scene.queue_free()
