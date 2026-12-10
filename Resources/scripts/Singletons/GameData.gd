extends Node2D
## App-wide state shared by the menus, level select, scene transitions and inventory.
## Gameplay data and rules live in Resources/scripts/Model (GameConfig, LevelModel, ...), not here.

var mousepos

func _process(_delta: float) -> void:
	mousepos = get_local_mouse_position()

var music_data = {
	'music0': "A Thousend Exotic Places",
	'music1': "Rising Tension",
	'music2': "Someday I Will"
}

var new_game # shows the "new game" button in the main menu, see MainMenu.gd
var sceneswitcher # see SceneSwitcher.gd
var level_name # level chosen on the level select, see EnterLevel.gd
var holding_bomb_item # see Inventory.gd
var holding_tower_item # see Inventory.gd
